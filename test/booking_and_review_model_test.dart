import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/domain/models/booking.dart';
import 'package:room_finder_app/domain/models/chat_message.dart';
import 'package:room_finder_app/domain/models/chat_session.dart';
import 'package:room_finder_app/domain/models/review.dart';

void main() {
  group('Booking model', () {
    test('status boolean getters reflect pending/confirmed/cancelled/completed', () {
      final dt = DateTime(2026, 12, 20, 10, 0);
      expect(Booking(id: 'b1', roomId: 'r1', userId: 'u1', ownerId: 'o1', appointmentDate: dt, phone: '0912345678', status: 'pending').isPending, isTrue);
      expect(Booking(id: 'b2', roomId: 'r1', userId: 'u1', ownerId: 'o1', appointmentDate: dt, phone: '0912345678', status: 'confirmed').isConfirmed, isTrue);
      expect(Booking(id: 'b3', roomId: 'r1', userId: 'u1', ownerId: 'o1', appointmentDate: dt, phone: '0912345678', status: 'cancelled').isCancelled, isTrue);
      expect(Booking(id: 'b4', roomId: 'r1', userId: 'u1', ownerId: 'o1', appointmentDate: dt, phone: '0912345678', status: 'completed').isCompleted, isTrue);
    });

    test('fromMap parses Timestamp and ISO String dates cleanly', () {
      final ts = Timestamp.fromDate(DateTime(2026, 12, 22, 14, 30));
      final b1 = Booking.fromMap({
        'roomId': 'room_1',
        'roomTitle': 'Phòng Cầu Giấy',
        'roomPrice': 3500000,
        'userId': 'u1',
        'ownerId': 'o1',
        'appointmentDate': ts,
        'phone': '0987654321',
        'status': 'confirmed',
        'createdAt': ts,
      }, 'bk_1');

      expect(b1.id, 'bk_1');
      expect(b1.roomPrice, 3500000.0);
      expect(b1.isConfirmed, isTrue);
      expect(b1.appointmentDate, DateTime(2026, 12, 22, 14, 30));
      expect(b1.createdAt, DateTime(2026, 12, 22, 14, 30));

      final b2 = Booking.fromMap({
        'roomId': 'room_2',
        'userId': 'u2',
        'ownerId': 'o2',
        'appointmentDate': '2026-12-25T09:00:00.000',
        'phone': '0911223344',
      }, 'bk_2');
      expect(b2.appointmentDate.year, 2026);
      expect(b2.appointmentDate.month, 12);
      expect(b2.appointmentDate.day, 25);
      expect(b2.status, 'pending');
    });

    test('toMap serializes all required booking fields', () {
      final dt = DateTime(2026, 12, 21, 15, 0);
      final booking = Booking(
        id: 'bk_3',
        roomId: 'room_9',
        roomTitle: 'Studio Đống Đa',
        roomPrice: 4000000,
        userId: 'u9',
        ownerId: 'o9',
        appointmentDate: dt,
        phone: '0901234567',
        note: 'Xem chiều thứ 7',
        createdAt: dt,
      );
      final map = booking.toMap();
      expect(map['roomId'], 'room_9');
      expect(map['ownerId'], 'o9');
      expect(map['note'], 'Xem chiều thứ 7');
      expect(map['appointmentDate'], isA<Timestamp>());
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('Review model', () {
    test('fromMap clamps out-of-range rating safely to [1.0, 5.0]', () {
      final low = Review.fromMap({'roomId': 'r1', 'userId': 'u1', 'ownerId': 'o1', 'rating': 0, 'comment': 'Tệ'}, 'rv1');
      final high = Review.fromMap({'roomId': 'r1', 'userId': 'u1', 'ownerId': 'o1', 'rating': 9.5, 'comment': 'Tuyệt'}, 'rv2');
      expect(low.rating, 1.0);
      expect(high.rating, 5.0);
    });

    test('fromMap uses default userName when omitted', () {
      final rv = Review.fromMap({'roomId': 'r1', 'userId': 'u1', 'ownerId': 'o1', 'rating': 4.5, 'comment': 'Tốt'}, 'rv3');
      expect(rv.userName, 'Người dùng');
      expect(rv.rating, 4.5);
    });

    test('copyWith updates selected fields without mutating original', () {
      final orig = Review(reviewId: 'rv4', roomId: 'r1', userId: 'u1', ownerId: 'o1', rating: 4.0, comment: 'Ổn');
      final updated = orig.copyWith(rating: 5.0, comment: 'Rất hài lòng');
      expect(orig.rating, 4.0);
      expect(updated.rating, 5.0);
      expect(updated.comment, 'Rất hài lòng');
      expect(updated.reviewId, 'rv4');
    });

    test('toMap serializes review fields properly', () {
      final dt = DateTime(2026, 12, 10);
      final rv = Review(reviewId: 'rv5', roomId: 'r2', userId: 'u2', userName: 'Minh', ownerId: 'o2', rating: 4.5, comment: 'Sạch sẽ', createdAt: dt);
      final m = rv.toMap();
      expect(m['roomId'], 'r2');
      expect(m['userName'], 'Minh');
      expect(m['rating'], 4.5);
      expect(m['createdAt'], isA<Timestamp>());
    });
  });

  group('ChatMessage & ChatSession models', () {
    test('ChatMessage identifies user vs model sender', () {
      final userMsg = ChatMessage(id: 'm1', sender: 'user', text: 'Tìm phòng Cầu Giấy');
      final aiMsg = ChatMessage(id: 'm2', sender: 'model', text: 'Gợi ý 3 phòng phù hợp', suggestedRoomIds: ['r1', 'r2']);
      expect(userMsg.isUser, isTrue);
      expect(userMsg.isModel, isFalse);
      expect(aiMsg.isModel, isTrue);
      expect(aiMsg.suggestedRoomIds, ['r1', 'r2']);
    });

    test('ChatMessage.fromMap filters empty/null suggestedRoomIds cleanly', () {
      final msg = ChatMessage.fromMap({
        'sender': 'model',
        'text': 'Kết quả',
        'suggestedRoomIds': ['room_1', null, '  ', 'room_2'],
        'createdAt': '2026-12-15T10:00:00.000',
      }, 'm3');
      expect(msg.suggestedRoomIds, ['room_1', 'room_2']);
      expect(msg.createdAt?.year, 2026);
    });

    test('ChatMessage.toMap includes suggestedRoomIds and optional createdAt', () {
      final msg = ChatMessage(id: 'm4', sender: 'model', text: 'Hello', suggestedRoomIds: ['r9']);
      final map = msg.toMap();
      expect(map['sender'], 'model');
      expect(map['suggestedRoomIds'], ['r9']);
      expect(map.containsKey('createdAt'), isFalse);
    });

    test('ChatSession.fromMap applies default title when missing', () {
      final s = ChatSession.fromMap({'userId': 'u1', 'lastMessage': 'Xin chào'}, 's1');
      expect(s.id, 's1');
      expect(s.title, 'Đoạn hội thoại mới');
      expect(s.lastMessage, 'Xin chào');
    });

    test('ChatSession.toMap serializes timestamps when provided', () {
      final now = DateTime(2026, 12, 15, 8, 0);
      final s = ChatSession(id: 's2', userId: 'u2', title: 'Tìm phòng Hà Đông', lastMessage: 'Cảm ơn', createdAt: now, updatedAt: now);
      final m = s.toMap();
      expect(m['userId'], 'u2');
      expect(m['title'], 'Tìm phòng Hà Đông');
      expect(m['createdAt'], isA<Timestamp>());
      expect(m['updatedAt'], isA<Timestamp>());
    });
  });
}
