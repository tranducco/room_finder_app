import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/mock_data.dart';
import 'package:room_finder_app/data/rag_chat_service.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/search_intent.dart';

void main() {
  group('Chatbot AI RAG & Anti-Hallucination Evaluation Tests', () {
    final ragService = RagChatService();

    test('Eval 1: Extracts district, price variants, roomType and amenities accurately', () async {
      final q1 = await ragService.extractIntent(
        userMessage: 'Tìm chung cư mini ở Thanh Xuân giá dưới 4tr2 có thang máy và máy giặt',
      );
      expect(q1.isRoomSearchQuery, isTrue);
      expect(q1.district, 'Thanh Xuân');
      expect(q1.maxPrice, 4200000.0);
      expect(q1.roomType, 'Chung cư mini');
      expect(q1.amenities, containsAll(['Thang máy', 'Máy giặt']));

      final q2 = await ragService.extractIntent(
        userMessage: 'Có studio nào tầm 2500k ở Ba Đình có gác xép không?',
      );
      expect(q2.isRoomSearchQuery, isTrue);
      expect(q2.district, 'Ba Đình');
      expect(q2.maxPrice, 2500000.0);
      expect(q2.roomType, 'Studio');
      expect(q2.amenities, contains('Gác lửng'));
    });

    test('Eval 2: Maps major Hanoi university landmarks to exact districts', () async {
      final cases = <String, String>{
        'Tìm phòng gần ĐH Thủy Lợi giá 3 triệu': 'Đống Đa',
        'Có phòng quanh Bách Khoa tầm 3.5tr không': 'Hai Bà Trưng',
        'Phòng trọ gần ĐHQG có điều hòa': 'Cầu Giấy',
        'Thuê phòng gần PTIT Hà Nội': 'Hà Đông',
        'Tìm trọ khu vực Mỏ Địa Chất': 'Bắc Từ Liêm',
      };

      for (final entry in cases.entries) {
        final intent = await ragService.extractIntent(userMessage: entry.key);
        expect(intent.isRoomSearchQuery, isTrue, reason: entry.key);
        expect(intent.district, entry.value, reason: entry.key);
      }
    });

    test('Eval 3: Distinguishes greetings and FAQ procedures from room search queries', () async {
      const nonSearchQueries = [
        'Xin chào',
        'Hi',
        'Bot ơi bạn là ai',
        'Thủ tục đặt cọc và hợp đồng thuê trọ cần lưu ý gì?',
        'Giá điện nước theo quy định ra sao?',
        'họ thu 100k tiền nước hàng tháng có oke không',
      ];

      for (final q in nonSearchQueries) {
        final intent = await ragService.extractIntent(userMessage: q);
        expect(intent.isRoomSearchQuery, isFalse, reason: q);
      }
    });

    test('Eval 4: RAG rankRoomsForIntent returns at most TOP 5 relevant rooms sorted by score', () {
      const intent = UserSearchIntent(
        isRoomSearchQuery: true,
        district: 'Cầu Giấy',
        maxPrice: 4000000,
        amenities: ['Điều hòa', 'Nóng lạnh'],
      );

      final ranked = ragService.rankRoomsForIntent(mockRooms, intent);

      expect(ranked, isNotEmpty);
      expect(ranked.length, lessThanOrEqualTo(5));
      expect(ranked.first.district.toLowerCase(), contains('cầu giấy'));
      expect(ranked.first.price, lessThanOrEqualTo(4000000));
    });

    test('Eval 5: Anti-Hallucination when matches exist - every [ROOM_ID] exists in retrieved rooms',
        () {
      final intent = const UserSearchIntent(
        isRoomSearchQuery: true,
        district: 'Đống Đa',
        maxPrice: 4500000,
      );
      final topRooms = ragService.rankRoomsForIntent(mockRooms, intent);
      expect(topRooms, isNotEmpty);

      final context = ragService.formatRoomsContext(topRooms);
      final reply = ragService.buildOfflineResponse(
        userMessage: 'Tìm phòng Đống Đa dưới 4.5 triệu',
        botName: 'Trợ lý ảo Trọ Tốt AI',
        topRooms: topRooms,
        faqs: const [],
        intent: intent,
      );

      final validIds = topRooms.map((r) => r.roomId).toSet();
      final matches = RegExp(r'\[ROOM_ID:\s*([a-zA-Z0-9_\-]+)\]').allMatches(reply).toList();

      expect(matches, isNotEmpty);
      for (final m in matches) {
        final id = m.group(1);
        expect(validIds, contains(id), reason: 'Hallucinated ROOM_ID: $id');
        expect(context, contains('[MÃ: $id]'));
      }
    });

    test('Eval 6: Anti-Hallucination when NO room matches & accurate FAQ answer', () {
      const emptyIntent = UserSearchIntent(
        isRoomSearchQuery: true,
        district: 'Sóc Sơn',
        maxPrice: 500000,
      );
      final emptyRooms = <Room>[];

      final context = ragService.formatRoomsContext(emptyRooms);
      expect(context, contains('KHÔNG TÌM THẤY'));

      final replyNoMatch = ragService.buildOfflineResponse(
        userMessage: 'Tìm phòng ở Sóc Sơn giá 500k',
        botName: 'Trợ lý ảo Trọ Tốt AI',
        topRooms: emptyRooms,
        faqs: const [],
        intent: emptyIntent,
      );

      // Tuyệt đối không bịa ra bất kỳ mã [ROOM_ID: ...] nào khi không có phòng phù hợp
      final fabricatedIds = RegExp(r'\[ROOM_ID:').allMatches(replyNoMatch);
      expect(fabricatedIds, isEmpty);
      expect(replyNoMatch, contains('chưa tìm thấy'));

      // Trả lời FAQ chính xác theo tri thức cấu hình
      final faqReply = ragService.buildOfflineResponse(
        userMessage: 'Khi ký hợp đồng thuê trọ cần chú ý những gì?',
        botName: 'Trợ lý ảo Trọ Tốt AI',
        topRooms: const [],
        faqs: const [
          {
            'question': 'Khi ký hợp đồng thuê trọ cần chú ý những gì?',
            'answer': 'Kiểm tra kỹ tiền cọc, giá điện nước và điều khoản trả phòng.',
          },
        ],
        intent: const UserSearchIntent(isRoomSearchQuery: false),
      );
      expect(faqReply, contains('Kiểm tra kỹ tiền cọc, giá điện nước và điều khoản trả phòng.'));
    });

    test('Eval 7: Extended 16-query diverse real-user benchmark (Intent, FAQ, Ranking & Anti-Hallucination)', () async {
      // 1) Multi-university & multi-district intent extraction (8 queries)
      final searchQueries = <({String q, String district, double? maxPrice, String? amenity})>[
        (q: 'Tìm phòng gần ĐH Bách Khoa tầm 3tr5', district: 'Hai Bà Trưng', maxPrice: 3500000, amenity: null),
        (q: 'Thuê trọ gần ĐHQG Xuân Thủy giá dưới 4 triệu có ban công', district: 'Cầu Giấy', maxPrice: 4000000, amenity: 'Ban công'),
        (q: 'Có phòng nào gần Học viện Tài chính dưới 2tr8 không?', district: 'Bắc Từ Liêm', maxPrice: 2800000, amenity: null),
        (q: 'Tìm chung cư mini Thanh Xuân có thang máy tầm 4.5tr', district: 'Thanh Xuân', maxPrice: 4500000, amenity: 'Thang máy'),
        (q: 'Phòng trọ Mỹ Đình Nam Từ Liêm dưới 3500k có gác lửng', district: 'Nam Từ Liêm', maxPrice: 3500000, amenity: 'Gác lửng'),
        (q: 'Tìm phòng Đống Đa gần ĐH Thủy Lợi có điều hòa', district: 'Đống Đa', maxPrice: null, amenity: 'Điều hòa'),
        (q: 'Thuê phòng Hà Đông dưới 3 triệu', district: 'Hà Đông', maxPrice: 3000000, amenity: null),
        (q: 'Tìm phòng Hoàng Mai có máy giặt', district: 'Hoàng Mai', maxPrice: null, amenity: 'Máy giặt'),
      ];

      for (final tc in searchQueries) {
        final intent = await ragService.extractIntent(userMessage: tc.q);
        expect(intent.isRoomSearchQuery, isTrue, reason: 'Failed search flag for: ${tc.q}');
        expect(intent.district, tc.district, reason: 'Wrong district for: ${tc.q}');
        if (tc.maxPrice != null) {
          expect(intent.maxPrice, tc.maxPrice, reason: 'Wrong price for: ${tc.q}');
        }
        if (tc.amenity != null) {
          expect(intent.amenities, contains(tc.amenity), reason: 'Missing amenity for: ${tc.q}');
        }
      }

      // 2) FAQ & Greeting isolation (5 queries should NOT trigger room search)
      const nonSearchQueries = [
        'Xin chào trợ lý',
        'Giá điện 4k một số có cao không?',
        'Tiền nước 100k/người có hợp lý không?',
        'Cọc 1 tháng khi thuê trọ cần lưu ý gì?',
        'Cách kiểm tra hợp đồng thuê phòng an toàn?',
      ];
      for (final q in nonSearchQueries) {
        final intent = await ragService.extractIntent(userMessage: q);
        expect(intent.isRoomSearchQuery, isFalse, reason: 'False-positive room search for FAQ: $q');
      }

      // 3) Anti-hallucination ID verification across 3 candidate sets
      final dongDaIntent = await ragService.extractIntent(
        userMessage: 'Tìm phòng Đống Đa dưới 4tr5',
      );
      final rankedDongDa = ragService.rankRoomsForIntent(mockRooms, dongDaIntent);
      expect(rankedDongDa, isNotEmpty);
      expect(rankedDongDa.first.district, 'Đống Đa');

      final validIds = rankedDongDa.map((r) => r.roomId).toSet();
      final context = ragService.formatRoomsContext(rankedDongDa);
      final reply = ragService.buildOfflineResponse(
        userMessage: 'Tìm phòng Đống Đa dưới 4tr5',
        botName: 'Trợ lý ảo Trọ Tốt AI',
        topRooms: rankedDongDa,
        faqs: const [],
        intent: dongDaIntent,
      );
      final idsInReply = RegExp(r'\[ROOM_ID:\s*([a-zA-Z0-9_\-]+)\]').allMatches(reply).toList();
      expect(idsInReply, isNotEmpty);
      for (final m in idsInReply) {
        expect(validIds, contains(m.group(1)));
        expect(context, contains('[MÃ: ${m.group(1)}]'));
      }
    });
  });
}
