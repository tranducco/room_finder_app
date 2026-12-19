import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/rag_chat_service.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/search_intent.dart';

void main() {
  final rag = RagChatService();

  group('UserSearchIntent JSON parsing', () {
    test('converts shorthand million price (e.g. 3.5) to VND (3,500,000)', () {
      final intent = UserSearchIntent.fromJson({
        'isRoomSearchQuery': true,
        'maxPrice': 3.5,
        'district': 'Cầu Giấy',
        'amenities': ['Điều hòa', '  ', 'Ban công'],
      });
      expect(intent.maxPrice, 3500000);
      expect(intent.district, 'Cầu Giấy');
      expect(intent.amenities, ['Điều hòa', 'Ban công']);
      expect(intent.isRoomSearchQuery, isTrue);
    });

    test('keeps full VND price (>= 1000) unchanged and sanitizes "null" strings', () {
      final intent = UserSearchIntent.fromJson({
        'isRoomSearchQuery': true,
        'maxPrice': 4200000,
        'district': 'null',
        'roomType': '  ',
      });
      expect(intent.maxPrice, 4200000);
      expect(intent.district, isNull);
      expect(intent.roomType, isNull);
    });

    test('toJson round-trips all fields accurately', () {
      const intent = UserSearchIntent(
        isRoomSearchQuery: true,
        maxPrice: 3000000,
        district: 'Hà Đông',
        roomType: 'Phòng khép kín',
        amenities: ['Điều hòa'],
      );
      final json = intent.toJson();
      expect(json['district'], 'Hà Đông');
      expect(json['maxPrice'], 3000000);
      expect(json['roomType'], 'Phòng khép kín');
      expect(json['amenities'], ['Điều hòa']);
    });
  });

  group('RagChatService.normalizeModelName', () {
    test('maps legacy 1.5/2.0 models and empty strings to gemini-flash-latest', () {
      expect(RagChatService.normalizeModelName(null), 'gemini-flash-latest');
      expect(RagChatService.normalizeModelName(''), 'gemini-flash-latest');
      expect(RagChatService.normalizeModelName('gemini-1.5-flash'), 'gemini-flash-latest');
      expect(RagChatService.normalizeModelName('gemini-2.0-flash'), 'gemini-flash-latest');
    });

    test('preserves supported modern Gemini model aliases', () {
      expect(RagChatService.normalizeModelName('gemini-2.5-flash'), 'gemini-2.5-flash');
      expect(RagChatService.normalizeModelName('gemini-2.5-flash-lite'), 'gemini-2.5-flash-lite');
      expect(RagChatService.normalizeModelName('gemini-flash-lite-latest'), 'gemini-flash-lite-latest');
    });
  });

  group('RagChatService.extractIntent (local rule-based NLP)', () {
    test('extracts Cầu Giấy district and 3.5 million budget from natural query', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Tìm phòng trọ khép kín ở Cầu Giấy giá dưới 3.5 triệu có điều hòa',
      );
      expect(intent.isRoomSearchQuery, isTrue);
      expect(intent.district, 'Cầu Giấy');
      expect(intent.maxPrice, 3500000);
      expect(intent.amenities, contains('Điều hòa'));
    });

    test('extracts Hà Đông district from shorthand price "3tr"', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Có phòng nào ở Hà Đông tầm 3tr không?',
      );
      expect(intent.isRoomSearchQuery, isTrue);
      expect(intent.district, 'Hà Đông');
      expect(intent.maxPrice, 3000000);
    });

    test('maps university landmark (ĐH Thủy Lợi) to Đống Đa district', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Tìm phòng gần ĐH Thủy Lợi dưới 4 triệu',
      );
      expect(intent.isRoomSearchQuery, isTrue);
      expect(intent.district, 'Đống Đa');
      expect(intent.maxPrice, 4000000);
    });

    test('classifies pure greeting as non-room-search query', () async {
      final intent = await rag.extractIntent(userMessage: 'Xin chào trợ lý');
      expect(intent.isRoomSearchQuery, isFalse);
      expect(intent.district, isNull);
    });

    test('classifies contract/deposit FAQ without district as FAQ query', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Cần lưu ý gì khi ký hợp đồng đặt cọc thuê phòng trọ?',
      );
      expect(intent.isRoomSearchQuery, isFalse);
    });

    test('extracts roomType Chung cư mini and multiple amenities', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Tìm chung cư mini Thanh Xuân có ban công, máy giặt và thang máy',
      );
      expect(intent.isRoomSearchQuery, isTrue);
      expect(intent.district, 'Thanh Xuân');
      expect(intent.amenities, containsAll(['Ban công', 'Máy giặt']));
    });

    test('extracts district for average price inquiry in Cầu Giấy', () async {
      final intent = await rag.extractIntent(
        userMessage: 'Giá phòng trọ trung bình ở Cầu Giấy là bao nhiêu?',
      );
      expect(intent.district, 'Cầu Giấy');
    });
  });

  group('RagChatService strict budget filtering', () {
    Room makeRoom(String id, String district, double price) => Room(
          roomId: id,
          ownerId: 'owner_1',
          title: 'Phòng $id $district',
          description: 'Sạch đẹp',
          price: price,
          area: 25,
          address: 'Số 10, $district, Hà Nội',
          district: district,
          images: const [],
          amenities: const ['Điều hòa', 'Nóng lạnh'],
          roomType: 'Phòng khép kín',
          status: 'available',
        );

    final rooms = [
      makeRoom('r_2500', 'Hà Đông', 2500000),
      makeRoom('r_3000', 'Hà Đông', 3000000),
      makeRoom('r_3200', 'Hà Đông', 3200000),
      makeRoom('r_4000', 'Hà Đông', 4000000),
    ];

    test('"dưới 3 triệu" strictly excludes rooms >= 3,000,000 VND', () async {
      final intent = await rag.extractIntent(userMessage: 'Tìm phòng Hà Đông dưới 3 triệu');
      expect(intent.maxPrice, 3000000);
      expect(intent.isStrictMaxPrice, isTrue);

      final ranked = rag.rankRoomsForIntent(rooms, intent);
      expect(ranked.map((r) => r.roomId).toList(), ['r_2500']);
    });

    test('"không quá 3 triệu" includes 3,000,000 VND but excludes > 3,000,000 VND', () async {
      final intent = await rag.extractIntent(userMessage: 'Tìm phòng Hà Đông không quá 3 triệu');
      expect(intent.maxPrice, 3000000);
      expect(intent.isStrictMaxPrice, isFalse);

      final ranked = rag.rankRoomsForIntent(rooms, intent);
      expect(ranked.map((r) => r.roomId).toList(), containsAll(['r_2500', 'r_3000']));
      expect(ranked.map((r) => r.roomId), isNot(contains('r_3200')));
    });

    test('returns empty list without over-budget fallback when no room fits budget', () async {
      final intent = await rag.extractIntent(userMessage: 'Tìm phòng Hà Đông dưới 2 triệu');
      expect(intent.maxPrice, 2000000);
      expect(intent.isStrictMaxPrice, isTrue);

      final ranked = rag.rankRoomsForIntent(rooms, intent);
      expect(ranked, isEmpty);
    });
  });
}
