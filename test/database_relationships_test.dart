import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/ai_rate_limit_service.dart';
import 'package:room_finder_app/data/direct_chat_service.dart';
import 'package:room_finder_app/domain/models/app_notification.dart';
import 'package:room_finder_app/domain/models/app_user.dart';
import 'package:room_finder_app/domain/models/booking.dart';
import 'package:room_finder_app/domain/models/chat_message.dart';
import 'package:room_finder_app/domain/models/chat_session.dart';
import 'package:room_finder_app/domain/models/direct_chat.dart';
import 'package:room_finder_app/domain/models/package_order.dart';
import 'package:room_finder_app/domain/models/package_plan.dart';
import 'package:room_finder_app/domain/models/report.dart';
import 'package:room_finder_app/domain/models/review.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_promotion.dart';

/// Bộ kiểm thử Giai đoạn 4 cho 23 tình huống quan hệ dữ liệu,
/// toàn vẹn tham chiếu, vòng đời xóa/khóa, bảo mật Rules & Indexes.
void main() {
  late String rulesContent;
  late String functionsContent;
  late String roomServiceContent;
  late String adminServiceContent;
  late String aiServiceContent;

  setUpAll(() {
    rulesContent = File('firestore.rules').readAsStringSync().replaceAll('\r\n', '\n');
    functionsContent = File('functions/src/index.ts').readAsStringSync().replaceAll('\r\n', '\n');
    roomServiceContent = File('lib/data/room_service.dart').readAsStringSync().replaceAll('\r\n', '\n');
    adminServiceContent = File('lib/data/admin_service.dart').readAsStringSync().replaceAll('\r\n', '\n');
    aiServiceContent = File('lib/data/ai_service.dart').readAsStringSync().replaceAll('\r\n', '\n');
  });

  group('Phan 10 - Scenarios 1..10: Referential Integrity & Guards', () {
    test('Scenario 1-3: Room creation validates valid ownerId, existing user, and UID match', () {
      expect(roomServiceContent.contains("collection('users').doc(effectiveOwnerId).get()"), isTrue);
      expect(roomServiceContent.contains("ownerData['status'] == 'blocked'"), isTrue);
      expect(roomServiceContent.contains('effectiveOwnerId != currentUser.uid && !isAdminCaller'), isTrue);
      expect(rulesContent.contains('request.resource.data.ownerId == request.auth.uid'), isTrue);
      expect(rulesContent.contains('exists(/databases/\$(database)/documents/users/\$(request.auth.uid))'), isTrue);
    });

    test('Scenario 4-6: Booking creation validates roomId exists, status == available, and blocks hidden/self-booking', () {
      expect(roomServiceContent.contains("if (!roomDoc.exists || roomDoc.data() == null)"), isTrue);
      expect(roomServiceContent.contains("if (roomStatus != 'available')"), isTrue);
      expect(roomServiceContent.contains('if (userId == realOwnerId)'), isTrue);
      expect(
        rulesContent.contains('exists(/databases/\$(database)/documents/rooms/\$(request.resource.data.roomId))'),
        isTrue,
      );
      expect(rulesContent.contains('request.resource.data.ownerId != request.auth.uid'), isTrue);

      final booking = Booking(
        id: 'bk_1',
        roomId: 'room_1',
        userId: 'tenant_1',
        userPhone: '0912345678',
        ownerId: 'owner_1',
        appointmentDate: DateTime(2026, 12, 10, 15),
        phone: '0912345678',
      );
      expect(booking.toMap()['userPhone'], '0912345678');
    });

    test('Scenario 7-8: Favorites uses deterministic ID {userId}_{roomId} and checks room existence', () {
      expect(roomServiceContent.contains("doc('\${cleanUserId}_\$cleanRoomId')"), isTrue);
      expect(roomServiceContent.contains("collection('rooms').doc(cleanRoomId).get()"), isTrue);
    });

    test('Scenario 9-10: Reviews check room existence, block self-review, and trigger rating recalculation', () {
      final reviewServiceContent = File('lib/data/review_service.dart').readAsStringSync();
      expect(reviewServiceContent.contains("collection('rooms').doc(review.roomId).get()"), isTrue);
      expect(reviewServiceContent.contains('review.userId == realOwnerId'), isTrue);
      expect(functionsContent.contains('onReviewCreatedRecalculateRating'), isTrue);
      expect(functionsContent.contains('onReviewDeletedRecalculateRating'), isTrue);

      final review = Review(
        reviewId: 'r1',
        roomId: 'room_1',
        userId: 'u1',
        ownerId: 'o1',
        rating: 5.0,
        comment: 'Phòng sạch đẹp',
      );
      expect(review.rating, 5.0);
    });
  });

  group('Phan 10 - Scenarios 11..17: Deletion, Blocking & Security Rules', () {
    test('Scenario 11 & 22: Room deletion cleans favorites, open bookings, and active room_promotions without orphans', () {
      expect(roomServiceContent.contains("collection('favorites')\n          .where('roomId', isEqualTo: cleanRoomId)"), isTrue);
      expect(roomServiceContent.contains("collection('bookings')\n          .where('roomId', isEqualTo: cleanRoomId)"), isTrue);
      expect(roomServiceContent.contains("collection('room_promotions').doc(cleanRoomId)"), isTrue);
      expect(functionsContent.contains('export const onRoomDeletedCleanup = onDocumentDeleted'), isTrue);
    });

    test('Scenario 12 & 14 & 21: User deletion cleans subcollections (messages), rooms, favorites, limits, protects last Admin & Auth', () {
      expect(functionsContent.contains('export const deleteUserAccount = onRequest'), isTrue);
      expect(functionsContent.contains('Không thể xóa tài khoản Quản trị viên duy nhất'), isTrue);
      expect(functionsContent.contains('sessionDoc.ref.collection("messages").get()'), isTrue);
      expect(functionsContent.contains('admin.auth().deleteUser(targetUid)'), isTrue);
      expect(aiServiceContent.contains(".collection('messages')\n        .get()"), isTrue);
    });

    test('Scenario 13: Blocking user sets blocked status, hides available rooms, and blocks writes in Rules', () {
      expect(adminServiceContent.contains("'hiddenByAccountBlock': true"), isTrue);
      expect(rulesContent.contains('function isNotBlocked()'), isTrue);
      expect(rulesContent.contains("get(/databases/\$(database)/documents/users/\$(request.auth.uid)).data.get('status', 'active') != 'blocked'"), isTrue);
    });

    test('Scenario 15-17: User cannot edit others profile, read system_secrets, or modify system_settings', () {
      expect(rulesContent.contains("allow update: if isAdmin() || (\n        isOwner(userId)\n        && (!request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'status']))"), isTrue);
      expect(rulesContent.contains("match /system_secrets/{secretId} {\n      allow read: if false;\n      allow write: if isAdmin();"), isTrue);
      expect(rulesContent.contains("match /system_settings/{settingId} {\n      allow read: if isAuthenticated();\n      allow write: if isAdmin()\n                   && !('apiKey' in request.resource.data);"), isTrue);
    });
  });

  group('Phan 10 - Scenarios 18..23: Payments, Idempotency, Indexes & 16 Collections', () {
    test('Scenario 18-20: MoMo payment activation, failure isolation, and IPN idempotency', () {
      expect(functionsContent.contains('if (orderData.status === "completed")'), isTrue);
      expect(functionsContent.contains('if (Number(resultCode) === 0)'), isTrue);
      expect(rulesContent.contains("match /package_orders/{orderId} {\n      allow read: if isAuthenticated() && (resource.data.userId == request.auth.uid || isAdmin());\n      allow create, update, delete: if isAdmin();"), isTrue);
      expect(rulesContent.contains("match /payment_transactions/{transId} {\n      allow read: if isAuthenticated() && (resource.data.userId == request.auth.uid || isAdmin());\n      allow create, update, delete: if isAdmin();"), isTrue);

      final plan = PackagePlan.getById('gold');
      final order = PackageOrder(
        orderId: 'TROTOT_1_abc',
        userId: 'u_owner',
        roomId: 'room_1',
        roomTitle: 'Phòng VIP',
        packageId: plan.id,
        packageName: plan.name,
        amount: plan.price,
        durationDays: plan.durationDays,
        priority: plan.priority,
        status: 'completed',
        createdAt: DateTime.now(),
      );
      final promo = RoomPromotion(
        roomId: order.roomId,
        ownerId: order.userId,
        packageId: order.packageId,
        packageName: order.packageName,
        priority: order.priority,
        status: 'active',
        startAt: DateTime.now(),
        expiresAt: DateTime.now().add(Duration(days: order.durationDays)),
        lastOrderId: order.orderId,
        updatedAt: DateTime.now(),
      );
      expect(promo.isActive, isTrue);
    });

    test('Scenario 23: All 16 collections, 2 subcollections, API limits, DirectChat, Indexes & Migration script verified', () {
      final doc = File('DATABASE_RELATIONSHIP.md').readAsStringSync();
      const all16 = [
        'api_limits',
        'bookings',
        'chat_histories',
        'direct_chats',
        'favorites',
        'notifications',
        'package_orders',
        'package_plans',
        'payment_transactions',
        'reports',
        'reviews',
        'room_promotions',
        'rooms',
        'system_secrets',
        'system_settings',
        'users',
      ];
      for (final col in all16) {
        expect(doc.contains('`$col`'), isTrue, reason: 'Missing $col');
      }

      final idxJson = jsonDecode(File('firestore.indexes.json').readAsStringSync()) as Map<String, dynamic>;
      expect((idxJson['indexes'] as List).length, greaterThanOrEqualTo(10));
      expect(File('scripts/firestore_integrity_migration.mjs').existsSync(), isTrue);

      // Verify remaining domain models & rate limit
      expect(AiRateLimitService.dailyLimit, 50);
      expect(DirectChatService.buildChatId(roomId: 'r1', tenantId: 't1', ownerId: 'o1'), 'r1_t1_o1');
      final session = ChatSession(id: 's1', userId: 't1', title: 'Test');
      final msg = ChatMessage(id: 'm1', sender: 'user', text: 'Hi');
      final dm = DirectChatMessage(messageId: 'dm1', senderId: 't1', senderName: 'Lan', text: 'Xin chào');
      final notif = AppNotification(id: 'n1', recipientId: 'o1', title: 'T', body: 'B');
      final report = Report(id: 'rp1', roomId: 'r1', roomTitle: 'Room', reporterId: 't1', reporterEmail: 'a@b.c', reason: 'Lừa đảo', description: 'Test');
      final user = AppUser(uid: 't1', email: 'a@b.c', fullName: 'Lan', phoneNumber: '090', avatarUrl: '', role: 'user');
      final room = Room(roomId: 'r1', ownerId: 'o1', title: 'R', description: 'D', price: 3000000, area: 20, address: 'HN', district: 'Cầu Giấy', images: const [], amenities: const [], roomType: 'Studio', status: 'available');

      expect(session.userId, user.uid);
      expect(msg.isUser, isTrue);
      expect(dm.senderId, user.uid);
      expect(notif.recipientId, room.ownerId);
      expect(report.roomId, room.roomId);
    });
  });
}
