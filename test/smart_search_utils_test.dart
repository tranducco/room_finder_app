import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/core/navigation/app_route_codec.dart';
import 'package:room_finder_app/core/search/search_history_service.dart';
import 'package:room_finder_app/core/search/smart_search_utils.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_search_criteria.dart';
import 'package:room_finder_app/presentation/search/search_results_screen.dart';
import 'package:room_finder_app/presentation/widgets/search_suggestions_overlay.dart';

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
      expect(parsed.residualTokens, isEmpty);
    });

    test('Viết tắt "vs" và "vệ sinh khép kín" KHÔNG bị nhận nhầm là câu hỏi FAQ', () {
      final parsedShort = SmartSearchUtils.parse('pt ha dong co dh vs');
      expect(parsedShort.isGreetingOrFaq, isFalse);
      expect(parsedShort.isRoomSearchQuery, isTrue);
      expect(parsedShort.district, 'Hà Đông');
      expect(parsedShort.amenities, containsAll(['Điều hòa', 'Khép kín']));
      expect(parsedShort.residualTokens, isEmpty);

      final parsedFull = SmartSearchUtils.parse('phòng trọ vệ sinh khép kín Cầu Giấy');
      expect(parsedFull.isRoomSearchQuery, isTrue);
      expect(parsedFull.district, 'Cầu Giấy');
      expect(parsedFull.roomType, 'Phòng khép kín');

      // Hỏi phí vệ sinh thực sự vẫn phân loại là FAQ
      final parsedFee = SmartSearchUtils.parse('phí vệ sinh hàng tháng bao nhiêu?');
      expect(parsedFee.isGreetingOrFaq, isTrue);
      expect(parsedFee.isRoomSearchQuery, isFalse);
    });
  });

  group('3. Nhận diện & chuẩn hóa giá thuê + So sánh nghiêm ngặt', () {
    test('Parse 3tr, 2tr5, 2500k, dưới 3tr, không quá 3tr, trên 3tr, từ 3tr, khoảng giá', () {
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

      final pAbove = SmartSearchUtils.parsePriceConstraint('trên 3tr');
      expect(pAbove.minPriceVnd, 3000000);
      expect(pAbove.maxPriceVnd, isNull);
      expect(pAbove.isStrictMin, isTrue);

      final pFrom = SmartSearchUtils.parsePriceConstraint('từ 3tr trở lên');
      expect(pFrom.minPriceVnd, 3000000);
      expect(pFrom.maxPriceVnd, isNull);
      expect(pFrom.isStrictMin, isFalse);

      final pRange = SmartSearchUtils.parsePriceConstraint('2tr - 3tr5');
      expect(pRange.minPriceVnd, 2000000);
      expect(pRange.maxPriceVnd, 3500000);

      final pRangeWords = SmartSearchUtils.parsePriceConstraint('từ 2tr5 đến 4tr');
      expect(pRangeWords.minPriceVnd, 2500000);
      expect(pRangeWords.maxPriceVnd, 4000000);

      // Không nhầm tiền nước/điện nhỏ (< 500k) thành giá thuê
      final pSmall = SmartSearchUtils.parsePriceConstraint('tiền nước 100k');
      expect(pSmall.hasPrice, isFalse);
    });

    test('Không nới lỏng điều kiện giá: dưới 3tr (<), không quá 3tr (<=), trên 3tr (>), từ 3tr (>=)', () {
      final rooms = [
        _makeRoom(id: 'r09', title: 'KTX 900k', price: 900000),
        _makeRoom(id: 'r28', title: 'Phòng 2.8tr', price: 2800000),
        _makeRoom(id: 'r30', title: 'Phòng đúng 3tr', price: 3000000),
        _makeRoom(id: 'r32', title: 'Phòng 3.2tr', price: 3200000),
      ];

      final strictMax = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông dưới 3tr',
      );
      expect(strictMax.priceChipLabel, 'Dưới 3 triệu');
      expect(strictMax.filterAndSort(rooms).map((r) => r.roomId), ['r09', 'r28']);

      final inclusiveMax = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông không quá 3tr',
      );
      expect(inclusiveMax.priceChipLabel, 'Tối đa 3 triệu');
      expect(
        inclusiveMax.filterAndSort(rooms).map((r) => r.roomId),
        ['r09', 'r28', 'r30'],
      );

      final strictMin = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông trên 3tr',
      );
      expect(strictMin.priceChipLabel, 'Trên 3 triệu');
      expect(strictMin.filterAndSort(rooms).map((r) => r.roomId), ['r32']);

      final inclusiveMin = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phòng trọ Hà Đông từ 3tr',
      );
      expect(inclusiveMin.priceChipLabel, 'Từ 3 triệu');
      expect(
        inclusiveMin.filterAndSort(rooms).map((r) => r.roomId),
        ['r30', 'r32'],
      );
    });

    test('Chuỗi có khoảng trắng "pt ha dong 3 tr" không để sót token "trieu" làm mất kết quả', () {
      final rooms = [
        _makeRoom(id: 'hd_25', title: 'Phòng Mộ Lao', price: 2500000),
        _makeRoom(id: 'hd_35', title: 'Phòng Văn Quán', price: 3500000),
      ];
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery('pt ha dong 3 tr');
      expect(criteria.query, isEmpty);
      expect(criteria.filterAndSort(rooms).map((r) => r.roomId), ['hd_25']);
    });
  });

  group('4. Fuzzy Search (Levenshtein)', () {
    final dataset = [
      _makeRoom(id: 'hd_1', title: 'Phòng đẹp Hà Đông', price: 2600000, district: 'Hà Đông'),
      _makeRoom(id: 'hd_2', title: 'Phòng đắt Hà Đông', price: 3500000, district: 'Hà Đông'),
      _makeRoom(id: 'cg_1', title: 'Phòng Xuân Thủy', price: 3200000, district: 'Cầu Giấy'),
    ];

    test('Nhận diện lỗi chính tả phổ biến ha dng -> Hà Đông, cau giy -> Cầu Giấy và trả đúng kết quả', () {
      final p1 = SmartSearchUtils.parse('ha dng');
      expect(p1.district, 'Hà Đông');
      expect(p1.residualTokens, isEmpty);

      final res1 = SmartSearchUtils.buildCriteriaFromNaturalQuery('ha dng')
          .filterAndSort(dataset);
      expect(res1.map((r) => r.roomId), ['hd_1', 'hd_2']);

      final res1Budget = SmartSearchUtils.buildCriteriaFromNaturalQuery('pt ha dng duoi 3tr')
          .filterAndSort(dataset);
      expect(res1Budget.map((r) => r.roomId), ['hd_1']);

      final p2 = SmartSearchUtils.parse('cau giy');
      expect(p2.district, 'Cầu Giấy');
      final res2 = SmartSearchUtils.buildCriteriaFromNaturalQuery('cau giy')
          .filterAndSort(dataset);
      expect(res2.map((r) => r.roomId), ['cg_1']);
    });

    test('Độ tương đồng trung bình chỉ gợi ý (didYouMean), độ thấp không tự sửa cứng', () {
      final pMedium = SmartSearchUtils.parse('ha dngg');
      expect(pMedium.district, isNull);
      expect(pMedium.didYouMean, 'Hà Đông');

      final pLow = SmartSearchUtils.parse('xyz123 abc');
      expect(pLow.district, isNull);
      expect(pLow.province, isNull);
      expect(pLow.didYouMean, isNull);
    });
  });

  group('5. Truy vấn tự nhiên, URL Codec & Không làm mất kết quả hợp lệ', () {
    final dataset = [
      _makeRoom(
        id: 'hd_ktx',
        title: 'Ở ghép Hà Đông',
        price: 900000,
        district: 'Hà Đông',
        amenities: const ['Điều hòa', 'Wifi'],
      ),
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
      _makeRoom(
        id: 'dd_tl',
        title: 'Phòng Tây Sơn sạch đẹp',
        price: 2900000,
        district: 'Đống Đa',
        ward: 'Trung Liệt',
        street: 'Tây Sơn',
        amenities: const ['Điều hòa', 'Nóng lạnh'],
      ),
    ];

    test('Parse & lọc: phòng trọ Hà Đông dưới 3 triệu có điều hòa', () {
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
      expect(res.map((r) => r.roomId), ['hd_ktx', 'hd_ok']);
    });

    test('Truy vấn "pt ha dong co dh vs" vẫn giữ phòng có roomType Phòng khép kín', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'pt ha dong co dh vs',
      );
      final res = criteria.filterAndSort(dataset);
      expect(res.map((r) => r.roomId), containsAll(['hd_ktx', 'hd_ok', 'hd_exact_3m']));
    });

    test('Truy vấn theo tên trường ĐH "pt gần đh thủy lợi dưới 3tr" trả về phòng Đống Đa', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'pt gần đh thủy lợi dưới 3tr',
      );
      final res = criteria.filterAndSort(dataset);
      expect(res.map((r) => r.roomId), ['dd_tl']);
    });

    test('Tìm kiếm không dấu "phong tro ha noi" không làm mất phòng khép kín/CCMN', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'phong tro ha noi',
      );
      final res = criteria.filterAndSort(dataset);
      expect(res.length, dataset.length);
    });

    test('Lọc trực tiếp bằng RoomSearchCriteria(query: "cau giay") vẫn ra Cầu Giấy', () {
      const criteria = RoomSearchCriteria(query: 'cau giay');
      final res = criteria.filterAndSort(dataset);
      expect(res.map((r) => r.roomId), ['cg_ccmn']);
    });

    test('AppRouteCodec giữ nguyên strictMax=1 và không tự ép minPrice=1tr làm rơi phòng 900k', () {
      final criteria = SmartSearchUtils.buildCriteriaFromNaturalQuery(
        'pt ha dong duoi 2tr8',
      );
      final uriStr = AppRouteCodec.encodeSearchUri(criteria);
      expect(uriStr, contains('strictMax=1'));
      expect(uriStr.contains('minPrice='), isFalse);

      final decoded = AppRouteCodec.decodeSearchUri(Uri.parse(uriStr));
      expect(decoded.criteria.isStrictMaxPrice, isTrue);
      expect(decoded.criteria.exactMaxPriceVnd, 2800000);
      expect(decoded.criteria.exactMinPriceVnd, isNull);
      expect(decoded.criteria.searchInputText, 'pt ha dong duoi 2tr8');

      final resAfterReload = decoded.criteria.filterAndSort(dataset);
      expect(resAfterReload.map((r) => r.roomId), containsAll(['hd_ktx', 'hd_ok']));
    });
  });

  group('6. Lịch sử tìm kiếm & Gợi ý', () {
    test('Lưu, xóa lịch sử và sinh gợi ý địa điểm/loại phòng/tiện ích/chính tả', () {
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

      final roomTypeSuggestions = SmartSearchUtils.buildSuggestions('studio');
      expect(
        roomTypeSuggestions.any((s) => s.kind == SearchSuggestionKind.roomType),
        isTrue,
      );

      SearchHistoryService.removeQuery('Cầu Giấy dưới 3tr');
      expect(SearchHistoryService.getHistory(), ['Hà Đông có điều hòa']);
      SearchHistoryService.clearAll();
    });
  });

  group('7. Widget Tests — Gợi ý tìm kiếm & Luồng tìm kiếm chỉ chạy khi Submit', () {
    testWidgets(
      'SearchSuggestionsAnchor hiển thị gợi ý sau debounce 200ms, hỗ trợ chọn gợi ý và trạng thái rỗng',
      (WidgetTester tester) async {
        SearchHistoryService.clearAll();
        SearchHistoryService.addQuery('Hà Đông dưới 3tr');
        final ctrl = TextEditingController();
        final focus = FocusNode();
        String? submitted;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: SearchSuggestionsAnchor(
                  controller: ctrl,
                  focusNode: focus,
                  onSuggestionSelected: (q) => submitted = q,
                  child: TextField(controller: ctrl, focusNode: focus),
                ),
              ),
            ),
          ),
        );

        // Chạm ô nhập -> hiện lịch sử tìm kiếm gần đây
        await tester.tap(find.byType(TextField));
        await tester.pumpAndSettle();
        expect(find.text('Hà Đông dưới 3tr'), findsOneWidget);

        // Nhập từ khóa không khớp gợi ý nào -> hiện trạng thái rỗng rõ ràng sau debounce 200ms
        await tester.enterText(find.byType(TextField), 'zzqq9988');
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.textContaining('Không có gợi ý khớp'), findsOneWidget);

        // Nhập câu tự nhiên -> hiện gợi ý nhận diện tự động và chọn được
        await tester.enterText(find.byType(TextField), 'pt ha dong duoi 3tr');
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.textContaining('Tìm theo: Hà Đông • Dưới 3 triệu'), findsOneWidget);

        await tester.tap(find.textContaining('Tìm theo: Hà Đông • Dưới 3 triệu'));
        await tester.pumpAndSettle();
        expect(submitted, 'pt ha dong duoi 3tr');

        ctrl.dispose();
        focus.dispose();
        SearchHistoryService.clearAll();
      },
    );

    testWidgets(
      'SearchResultsScreen không tự lọc khi đang gõ; lọc chặt khi Submit và cho phép ghi đè bộ lọc giá thủ công',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1366, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final rooms = [
          _makeRoom(
            id: 'r_ok',
            title: 'Phòng đẹp 2.7tr Hà Đông',
            price: 2700000,
            district: 'Hà Đông',
            amenities: const ['Điều hòa', 'Wifi'],
          ),
          _makeRoom(
            id: 'r_3tr',
            title: 'Phòng đúng 3tr Hà Đông',
            price: 3000000,
            district: 'Hà Đông',
            amenities: const ['Điều hòa'],
          ),
          _makeRoom(
            id: 'r_cg',
            title: 'Phòng Cầu Giấy 4tr',
            price: 4000000,
            district: 'Cầu Giấy',
            amenities: const ['Điều hòa'],
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: SearchResultsScreen(
              initialCriteria: const RoomSearchCriteria(),
              preloadedRooms: rooms,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Tất cả (3)'), findsOneWidget);

        // 1. Gõ vào ô tìm kiếm nhưng CHƯA nhấn Enter / Tìm kiếm -> danh sách giữ nguyên 3 phòng
        await tester.enterText(
          find.byType(TextField).first,
          'phòng trọ Hà Đông dưới 3tr có điều hòa',
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Tất cả (3)'), findsOneWidget);

        // 2. Nhấn Enter (TextInputAction.search) -> áp dụng lọc chặt (< 3tr, Hà Đông, Điều hòa) -> còn 1 phòng
        // đồng thời vẫn giữ nguyên câu vừa nhập trong ô tìm kiếm để người dùng dễ chỉnh sửa tiếp
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Tất cả (1)'), findsOneWidget);
        expect(find.text('Phòng đẹp 2.7tr Hà Đông'), findsOneWidget);
        expect(find.text('Phòng đúng 3tr Hà Đông'), findsNothing);
        final searchField = tester.widget<TextField>(find.byType(TextField).first);
        expect(
          searchField.controller?.text,
          'phòng trọ Hà Đông dưới 3tr có điều hòa',
        );

        // 3. Đổi bộ lọc giá thủ công sang "Tất cả mức giá" -> phải bỏ được exactMaxPriceVnd cũ -> hiện lại cả phòng 3tr!
        await tester.tap(find.text('Dưới 3 triệu'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Tất cả mức giá').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Tất cả (2)'), findsOneWidget);
        expect(find.text('Phòng đúng 3tr Hà Đông'), findsOneWidget);
      },
    );
  });
}
