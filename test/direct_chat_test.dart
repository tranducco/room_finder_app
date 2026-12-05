import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/direct_chat_service.dart';
import 'package:room_finder_app/data/room_service.dart';
import 'package:room_finder_app/domain/models/direct_chat.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/presentation/chat/chat_detail_screen.dart';
import 'package:room_finder_app/presentation/chat/chat_list_screen.dart';

class _FakeDirectChatService implements DirectChatService {
  final List<DirectChatMessage> messages;

  _FakeDirectChatService(this.messages);

  @override
  Stream<List<DirectChatMessage>> getMessagesStream(String chatId) =>
      Stream.value(messages);

  @override
  Future<void> markAsRead({required String chatId, required String userId}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRoomService implements RoomService {
  @override
  Future<Room?> getRoomById(String roomId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

    test('DirectChatMessage supports image messages with optional caption', () {
      final sentAt = DateTime(2026, 12, 5, 19, 45);
      final imgMsg = DirectChatMessage.fromMap({
        'senderId': 'u_owner',
        'senderName': 'Chú Hùng',
        'text': 'Ảnh phòng thực tế ạ',
        'imageUrl': 'data:image/png;base64,iVBORw0KGgo=',
        'type': 'image',
        'isRead': false,
        'createdAt': Timestamp.fromDate(sentAt),
      }, 'msg_img_1');

      expect(imgMsg.hasImage, isTrue);
      expect(imgMsg.isImageMessage, isTrue);
      expect(imgMsg.imageUrl, 'data:image/png;base64,iVBORw0KGgo=');
      expect(imgMsg.text, 'Ảnh phòng thực tế ạ');

      final out = imgMsg.toMap();
      expect(out['type'], 'image');
      expect(out['imageUrl'], 'data:image/png;base64,iVBORw0KGgo=');
    });

    testWidgets('ChatDetailPane toggles emoji picker and inserts emoji into input', (tester) async {
      final conv = DirectChatConversation(
        chatId: 'room_1_u_tenant_u_owner',
        roomId: 'room_1',
        roomTitle: 'Phòng trọ Cầu Giấy',
        roomPrice: 3500000,
        tenantId: 'u_tenant',
        tenantName: 'Nguyễn Văn A',
        ownerId: 'u_owner',
        ownerName: 'Chú Hùng',
        participants: const ['u_tenant', 'u_owner'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatDetailPane(
              conversation: conv,
              currentUserId: 'u_tenant',
              chatService: _FakeDirectChatService(const []),
              roomService: _FakeRoomService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify image button & emoji button exist
      expect(find.byTooltip('Gửi ảnh'), findsOneWidget);
      expect(find.byTooltip('Chèn biểu tượng cảm xúc'), findsOneWidget);

      // Open emoji picker & tap an emoji
      await tester.tap(find.byTooltip('Chèn biểu tượng cảm xúc'));
      await tester.pumpAndSettle();
      expect(find.text('Cảm xúc'), findsOneWidget);
      expect(find.text('😊'), findsOneWidget);

      await tester.tap(find.text('😊'));
      await tester.pump();

      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.controller?.text, contains('😊'));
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
