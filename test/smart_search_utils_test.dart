import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/core/navigation/app_route_codec.dart';
import 'package:room_finder_app/core/search/search_history_service.dart';
import 'package:room_finder_app/core/search/smart_search_utils.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_search_criteria.dart';

Room _makeRoom({
  required String id,
  required String title,
  required double price,
  String province = 'Hà Nội',
  String district = 'Hà Đông',
  String ward = 'Mộ Lao',
  String street = 'Trần Phú',
  String roomType = 'Phòng khép kín',
  List<String> amenities = const ['Điều hòa', 'Nóng lạnh'],
  String status = 'available',
}) {
  return Room(
    roomId: id,
    ownerId: 'owner_1',
    title: title,
    description: 'Phòng đẹp sạch sẽ, gần trung tâm.',
    price: price,
    area: 25,
    address: '$street, $ward, $district, $province',
    province: province,
    district: district,
    ward: ward,
    street: street,
    images: const [],
    amenities: amenities,
    roomType: roomType,
    status: status,
  );
}

void main() {
  group('1. Chuẩn hóa tiếng Việt không dấu', () {
    test('Chuẩn hóa chữ hoa, dấu tiếng Việt, ký tự đặc biệt và khoảng trắng', () {
      expect(SmartSearchUtils.normalizeVietnamese('  Hà   Đông  '), 'ha dong');
      expect(SmartSearchUtils.normalizeVietnamese('Cầu Giấy!'), 'cau giay');
      expect(
        SmartSearchUtils.normalizeVietnamese('Phòng trọ - Hà Nội / 2026'),
        'phong tro ha noi 2026',
      );
      expect(
        SmartSearchUtils.normalizeVietnamese('ha dong'),
        SmartSearchUtils.normalizeVietnamese('Hà Đông'),
      );
    });
  });

  group('2. Nhận diện từ viết tắt theo ngữ cảnh', () {
    test('Mở rộng pt, cc, nt, đh, vs, tr đúng ngữ cảnh', () {
      expect(
        SmartSearchUtils.expandAbbreviations('pt ha dong co dh vs'),
        'phong tro ha dong co dieu hoa ve sinh',
      );
      expect(
        SmartSearchUtils.expandAbbreviations('cc mini cau giay'),
        'chung cu mini cau giay',
      );
      expect(
        SmartSearchUtils.expandAbbreviations('nt gia re 3 tr'),
        'nha tro gia re 3 trieu',
      );
    });

    test('Không thay thế máy móc dh khi đứng trước tên trường Đại học', () {
      final exp = SmartSearchUtils.expandAbbreviations('pt gan dh thuy loi');
      expect(exp, contains('dai hoc thuy loi'));
      expect(exp.contains('dieu hoa'), isFalse);

      final parsed = SmartSearchUtils.parse('phòng gần đh thủy lợi');
      expect(parsed.district, 'Đống Đa');
      expect(parsed.amenities.contains('Điều hòa'), isFalse);
    });
  });

  group('3. Nhận diện & chuẩn hóa giá thuê + So sánh nghiêm ngặt', () {
    test('Parse 3tr, 2tr5, 2500k, dưới 3tr, không quá 3tr', () {
      final p1 = SmartSearchUtils.parsePriceConstraint('3tr');
      expect(p1.maxPriceVnd, 3000000);
      expect(p1.isStrictMax, isFalse);

      final p2 = SmartSearchUtils.parsePriceConstraint('2tr5');
      expect(p2.maxPriceVnd, 2500000);

      final p3 = SmartSearchUtils.parsePriceConstraint('2500k');
      expect(p3.maxPriceVnd, 2500000);

      final pStrict = SmartSearchUtils.parsePriceConstraint('dưới 3tr');
      expect(pStrict.maxPriceVnd, 3000000);
      expect(pStrict.isStrictMax, isTrue);

      final pInclusive = SmartSearchUtils.parsePriceConstraint('không quá 3tr');
      expect(pInclusive.maxPriceVnd, 3000000);
      expect(pInclusive.isStrictMax, isFalse);

      // Không nhầm tiền nước/điện nhỏ (< 500k) thành giá thuê
      final pSmall = SmartSearchUtils.parsePriceConstraint('tiền nước 100k');
      expect(pSmall.hasPrice, isFalse);
    });

    test('Không nới lỏng điều kiện giá: dưới 3tr loại 3.0tr, không quá 3tr giữ 3.0tr', () {
      final rooms = [
        _makeRoom(id: 'r28', title: 'Phòng 2.8tr', price: 2800000),
        _makeRoom(id: 'r30', title: 'Phòng đúng 3tr', price: 3000000),
        _makeRoom(id: 'r32', title: 'Phòng 3.2tr', price: 3200000),
      ];

      final strictCriteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông dưới 3tr',
      );
      final strictResults = strictCriteria.filterAndSort(rooms);
      expect(strictResults.map((r) => r.roomId), ['r28']);

      final inclusiveCriteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông không quá 3tr',
      );
      final inclusiveResults = inclusiveCriteria.filterAndSort(rooms);
      expect(inclusiveResults.map((r) => r.roomId), ['r28', 'r30']);
    });
  });

  group('4. Fuzzy Search (Levenshtein)', () {
    test('Nhận diện lỗi chính tả phổ biến ha dng -> Hà Đông, cau giy -> Cầu Giấy', () {
      final p1 = SmartSearchUtils.parse('ha dng');
      expect(p1.district, 'Hà Đông');

      final p2 = SmartSearchUtils.parse('cau giy');
      expect(p2.district, 'Cầu Giấy');
    });

    test('Không tự động sửa cứng khi độ tương đồng quá thấp', () {
      final pLow = SmartSearchUtils.parse('xyz123 abc');
      expect(pLow.district, isNull);
      expect(pLow.province, isNull);
    });
  });

  group('5. Truy vấn tự nhiên & Không làm mất kết quả hợp lệ', () {
    final dataset = [
      _makeRoom(
        id: 'hd_ok',
        title: 'Phòng khép kín Mỗ Lao',
        price: 2600000,
        district: 'Hà Đông',
        amenities: const ['Điều hòa', 'Wifi'],
      ),
      _makeRoom(
        id: 'hd_exact_3m',
        title: 'Phòng đẹp Trần Phú',
        price: 3000000,
        district: 'Hà Đông',
        amenities: const ['Điều hòa'],
      ),
      _makeRoom(
        id: 'hd_no_ac',
        title: 'Phòng giá rẻ Hà Đông',
        price: 2200000,
        district: 'Hà Đông',
        amenities: const ['Nóng lạnh'],
      ),
      _makeRoom(
        id: 'cg_ccmn',
        title: 'Chung cư mini Xuân Thủy',
        price: 4200000,
        district: 'Cầu Giấy',
        ward: 'Dịch Vọng Hậu',
        street: 'Xuân Thủy',
        roomType: 'Chung cư mini',
        amenities: const ['Điều hòa', 'Thang máy'],
      ),
    ];

    test('Parse: phòng trọ Hà Đông dưới 3 triệu có điều hòa', () {
      final parsed = SmartSearchUtils.parse(
        'phòng trọ Hà Đông dưới 3 triệu có điều hòa',
      );
      expect(parsed.district, 'Hà Đông');
      expect(parsed.province, 'Hà Nội');
      expect(parsed.maxPriceVnd, 3000000);
      expect(parsed.isStrictMaxPrice, isTrue);
      expect(parsed.amenities, contains('Điều hòa'));

      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông dưới 3 triệu có điều hòa',
      );
      final res = criteria.filterAndSort(dataset);
      expect(res.map((r) => r.roomId), ['hd_ok']);
    });

    test('Tìm kiếm không dấu "phong tro ha noi" không làm mất phòng khép kín/CCMN', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phong tro ha noi',
      );
      final res = criteria.filterAndSort(dataset);
      expect(res.length, 4);
    });

    test('Lọc trực tiếp bằng RoomSearchCriteria(query: "cau giay") vẫn ra Cầu Giấy', () {
      const criteria = RoomSearchCriteria(query: 'cau giay');
      final res = criteria.filterAndSort(dataset);
      expect(res.map((r) => r.roomId), ['cg_ccmn']);
    });

    test('AppRouteCodec giữ nguyên strictMax=1 qua URL', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'pt ha dong duoi 2tr8',
      );
      final uriStr = AppRouteCodec.encodeSearchUri(criteria);
      expect(uriStr, contains('strictMax=1'));
      final decoded = AppRouteCodec.decodeSearchUri(Uri.parse(uriStr));
      expect(decoded.criteria.isStrictMaxPrice, isTrue);
      expect(decoded.criteria.exactMaxPriceVnd, 2800000);
    });
  });

  group('6. Lịch sử tìm kiếm & Gợi ý', () {
    test('Lưu, xóa lịch sử và sinh gợi ý địa điểm/tiện ích/chính tả', () {
      SearchHistoryService.clearAll();
      SearchHistoryService.addQuery('Cầu Giấy dưới 3tr');
      SearchHistoryService.addQuery('Hà Đông có điều hòa');

      final history = SearchHistoryService.getHistory();
      expect(history.length, 2);
      expect(history.first, 'Hà Đông có điều hòa');

      final emptySuggestions = SmartSearchUtils.buildSuggestions(
        '',
        recentHistory: history,
      );
      expect(
        emptySuggestions.any((s) => s.kind == SearchSuggestionKind.history),
        isTrue,
      );

      final typoSuggestions = SmartSearchUtils.buildSuggestions('ha dng');
      expect(
        typoSuggestions.any((s) => s.title.contains('Hà Đông')),
        isTrue,
      );

      SearchHistoryService.removeQuery('Cầu Giấy dưới 3tr');
      expect(SearchHistoryService.getHistory(), ['Hà Đông có điều hòa']);
      SearchHistoryService.clearAll();
    });
  });
}
