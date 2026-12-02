import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/direct_chat_service.dart';
import 'package:room_finder_app/domain/models/direct_chat.dart';
import 'package:room_finder_app/presentation/chat/chat_list_screen.dart';

void main() {
  group('Direct Chat Domain & Widget Tests', () {
    test('DirectChatService.buildChatId is deterministic per room-tenant-owner', () {
      expect(
        DirectChatService.buildChatId(
          roomId: 'room_101',
          tenantId: 'tenant_a',
          ownerId: 'owner_b',
        ),
        'room_101_tenant_a_owner_b',
      );
    });

    test('DirectChatConversation parses Firestore fields and resolves role helpers', () {
      final now = DateTime(2026, 12, 3, 10, 30);
      final conv = DirectChatConversation.fromMap({
        'roomId': 'room_1',
        'roomTitle': 'Phòng trọ khép kín Xuân Thủy',
        'roomPrice': 3800000,
        'roomImage': 'https://example.com/room.jpg',
        'roomAddress': '120 Xuân Thủy',
        'roomDistrict': 'Cầu Giấy',
        'tenantId': 'u_tenant',
        'tenantName': 'Nguyễn Văn A',
        'tenantAvatar': '',
        'ownerId': 'u_owner',
        'ownerName': 'Chú Hùng',
        'ownerAvatar': 'https://example.com/avatar.jpg',
        'participants': ['u_tenant', 'u_owner'],
        'lastMessage': 'Phòng còn trống không chú?',
        'lastSenderId': 'u_tenant',
        'lastMessageAt': Timestamp.fromDate(now),
        'unreadCounts': {'u_tenant': 0, 'u_owner': 2},
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      }, 'room_1_u_tenant_u_owner');

      expect(conv.chatId, 'room_1_u_tenant_u_owner');
      expect(conv.isTenant('u_tenant'), isTrue);
      expect(conv.isTenant('u_owner'), isFalse);
      expect(conv.otherUserId('u_tenant'), 'u_owner');
      expect(conv.otherUserName('u_tenant'), 'Chú Hùng');
      expect(conv.otherUserRoleLabel('u_tenant'), 'Chủ trọ');
      expect(conv.otherUserName('u_owner'), 'Nguyễn Văn A');
      expect(conv.otherUserRoleLabel('u_owner'), 'Khách thuê');
      expect(conv.unreadCountFor('u_tenant'), 0);
      expect(conv.unreadCountFor('u_owner'), 2);
      expect(conv.sortTimestamp, now);

      final map = conv.toMap();
      expect(map['roomId'], 'room_1');
      expect(map['participants'], ['u_tenant', 'u_owner']);
      expect(map['unreadCounts'], {'u_tenant': 0, 'u_owner': 2});
    });

    test('DirectChatMessage serializes and parses timestamps accurately', () {
      final sentAt = DateTime(2026, 12, 3, 14, 15);
      final msg = DirectChatMessage.fromMap({
        'senderId': 'u_tenant',
        'senderName': 'Nguyễn Văn A',
        'text': 'Em muốn xem phòng chiều nay lúc 5h ạ.',
        'type': 'text',
        'isRead': true,
        'createdAt': Timestamp.fromDate(sentAt),
      }, 'msg_1');

      expect(msg.messageId, 'msg_1');
      expect(msg.senderId, 'u_tenant');
      expect(msg.text, 'Em muốn xem phòng chiều nay lúc 5h ạ.');
      expect(msg.isRead, isTrue);
      expect(msg.createdAt, sentAt);

      final out = msg.toMap();
      expect(out['senderId'], 'u_tenant');
      expect(out['type'], 'text');
      expect(out['createdAt'], isA<Timestamp>());
    });

    testWidgets('ChatListScreen displays guest prompt when signed out', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatListScreen(currentUserId: ''),
        ),
      );

      expect(find.text('Tin nhắn trực tiếp'), findsOneWidget);
      expect(find.text('Đăng nhập để nhắn tin với Chủ trọ'), findsOneWidget);
      expect(find.text('Đăng nhập ngay'), findsOneWidget);
    });
  });
}
