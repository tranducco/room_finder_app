import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/ai_rate_limit_service.dart';
import 'package:room_finder_app/data/ai_service.dart';
import 'package:room_finder_app/data/rag_chat_service.dart';
import 'package:room_finder_app/domain/models/chat_message.dart';
import 'package:room_finder_app/domain/models/chat_session.dart';
import 'package:room_finder_app/domain/models/room.dart';

void main() {
  group('AI Service Model Normalization Tests', () {
    test('Normalizes flash aliases and version variations consistently', () {
      expect(AiService.normalizeModelName('gemini-flash-latest'), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('latest'), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('flash'), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('gemini-flash-lite-latest'), 'gemini-flash-lite-latest');
      expect(AiService.normalizeModelName('latest lite'), 'gemini-flash-lite-latest');
      expect(AiService.normalizeModelName('3.1'), 'gemini-flash-lite-latest');
      expect(AiService.normalizeModelName('3.8 flash'), 'gemini-3.8-flash');
      expect(AiService.normalizeModelName('gemini-3.8-flash'), 'gemini-3.8-flash');
      expect(AiService.normalizeModelName('3.8'), 'gemini-3.8-flash');
      expect(RagChatService.normalizeModelName('3.8 flash'), 'gemini-3.8-flash');
    });

    test('Preserves valid 2.5/3.5/3.6 models and maps deprecated 1.5/2.0 to gemini-flash-latest', () {
      expect(AiService.normalizeModelName('gemini-3.6-flash'), 'gemini-3.6-flash');
      expect(AiService.normalizeModelName('gemini-3.5-flash'), 'gemini-3.5-flash');
      expect(AiService.normalizeModelName('gemini-3.5-flash-lite'), 'gemini-3.5-flash-lite');
      expect(AiService.normalizeModelName('gemini-2.5-flash'), 'gemini-2.5-flash');
      expect(AiService.normalizeModelName('gemini-2.5-flash-lite'), 'gemini-2.5-flash-lite');
      expect(AiService.normalizeModelName('gemini-1.5-flash'), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('gemini-2.0-flash'), 'gemini-flash-latest');
    });

    test('Handles null and empty string with default gemini-flash-latest', () {
      expect(AiService.normalizeModelName(null), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('   '), 'gemini-flash-latest');
      expect(AiService.normalizeModelName('unknown-xyz'), 'gemini-flash-latest');
    });
  });

  group('RAG Context & Intent Offline Fallback Tests', () {
    final ragService = RagChatService();

    test('extractIntent fallback correctly detects district and maxPrice', () async {
      final intent = await ragService.extractIntent(
        userMessage: 'Tìm phòng trọ ở Cầu Giấy tầm 3 triệu có điều hòa',
      );

      expect(intent.isRoomSearchQuery, isTrue);
      expect(intent.district, 'Cầu Giấy');
      expect(intent.maxPrice, 3000000.0);
      expect(intent.amenities.contains('Điều hòa'), isTrue);
    });

    test('extractIntent fast maps university landmarks and fractional price', () async {
      final intentThuyLoi = await ragService.extractIntent(
        userMessage: 'Có phòng gần ĐH Thủy Lợi tầm 3tr5 có ban công không',
      );
      expect(intentThuyLoi.isRoomSearchQuery, isTrue);
      expect(intentThuyLoi.district, 'Đống Đa');
      expect(intentThuyLoi.maxPrice, 3500000.0);
      expect(intentThuyLoi.amenities.contains('Ban công'), isTrue);

      final greetingIntent = await ragService.extractIntent(
        userMessage: 'Xin chào bạn là ai',
      );
      expect(greetingIntent.isRoomSearchQuery, isFalse);
    });

    test('formatRoomsContext produces structured prompt context with ROOM_ID', () {
      final sampleRoom = Room(
        roomId: 'room_cau_giay_01',
        ownerId: 'owner_123',
        title: 'Phòng khép kín ban công Cầu Giấy',
        description: 'Đầy đủ tiện nghi',
        price: 3500000,
        area: 25,
        address: '123 Cầu Giấy',
        district: 'Cầu Giấy',
        ward: 'Dịch Vọng',
        street: 'Cầu Giấy',
        images: [],
        roomType: 'Phòng khép kín',
        amenities: ['Điều hòa', 'Nóng lạnh'],
        status: 'available',
        createdAt: DateTime.now(),
        averageRating: 4.8,
        totalReviews: 12,
      );

      final formatted = ragService.formatRoomsContext([sampleRoom]);
      expect(formatted.contains('[MÃ: room_cau_giay_01]'), isTrue);
      expect(formatted.contains('3.5 triệu'), isTrue);
      expect(formatted.contains('Cầu Giấy'), isTrue);
      expect(formatted.contains('4.8/5⭐'), isTrue);
    });
  });

  group('AI Rate Limit & Chat Model Resilience Tests', () {
    test('shouldResetQuota handles null, past, and future resetAt correctly', () {
      final now = DateTime(2026, 12, 5, 14, 0, 0);

      expect(AiRateLimitService.shouldResetQuota(now: now, resetAt: null), isTrue);
      expect(
        AiRateLimitService.shouldResetQuota(
          now: now,
          resetAt: DateTime(2026, 12, 4, 23, 59, 59, 999),
        ),
        isTrue,
      );
      expect(
        AiRateLimitService.shouldResetQuota(
          now: now,
          resetAt: DateTime(2026, 12, 5, 23, 59, 59, 999),
        ),
        isFalse,
      );
    });

    test('computeEndOfDay returns same day end normally and rolls forward near midnight', () {
      final daytime = DateTime(2026, 12, 5, 14, 20, 0);
      expect(
        AiRateLimitService.computeEndOfDay(daytime),
        DateTime(2026, 12, 5, 23, 59, 59, 999),
      );

      final nearMidnight = DateTime(2026, 12, 5, 23, 59, 30);
      final rolled = AiRateLimitService.computeEndOfDay(nearMidnight);
      expect(rolled, DateTime(2026, 12, 6, 23, 59, 59, 999));
      expect(rolled.isAfter(nearMidnight.add(const Duration(minutes: 1))), isTrue);
    });

    test('ChatMessage.fromMap and ChatSession.fromMap parse legacy and malformed docs safely', () {
      final msg = ChatMessage.fromMap({
        'sender': null,
        'text': 12345,
        'suggestedRoomIds': [' room_1 ', null, '', 42],
        'createdAt': '2026-12-05T10:30:00.000Z',
      }, 'msg_1');

      expect(msg.id, 'msg_1');
      expect(msg.sender, 'user');
      expect(msg.text, '12345');
      expect(msg.suggestedRoomIds, ['room_1', '42']);
      expect(msg.createdAt, isNotNull);

      final msgBadRooms = ChatMessage.fromMap({
        'suggestedRoomIds': 'not-a-list',
      }, 'msg_2');
      expect(msgBadRooms.suggestedRoomIds, isEmpty);
      expect(msgBadRooms.createdAt, isNull);

      final session = ChatSession.fromMap({
        'userId': null,
        'title': null,
        'lastMessage': null,
        'updatedAt': '2026-12-05T12:00:00.000Z',
      }, 'sess_1');
      expect(session.id, 'sess_1');
      expect(session.userId, '');
      expect(session.title, 'Đoạn hội thoại mới');
      expect(session.lastMessage, '');
      expect(session.updatedAt, isNotNull);
    });
  });
}
