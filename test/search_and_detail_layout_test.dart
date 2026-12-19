import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:room_finder_app/data/mock_data.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_search_criteria.dart';
import 'package:room_finder_app/presentation/room/room_detail_screen.dart';
import 'package:room_finder_app/presentation/room/widgets/room_seller_sidebar_card.dart';
import 'package:room_finder_app/presentation/room/widgets/similar_rooms_section.dart';
import 'package:room_finder_app/presentation/search/search_results_screen.dart';
import 'package:room_finder_app/presentation/search/widgets/search_right_sidebar.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi', null);
  });

  group('RoomSearchCriteria & Similar Rooms Logic', () {
    test('Filters by district, price range, roomType and sorts by priceAsc/priceDesc', () {
      const criteriaAsc = RoomSearchCriteria(
        district: 'Cầu Giấy',
        priceRange: RangeValues(1, 6.5),
        sortBy: RoomSortOption.priceAsc,
      );
      final resultsAsc = criteriaAsc.filterAndSort(mockRooms);
      expect(resultsAsc, isNotEmpty);
      for (int i = 0; i < resultsAsc.length; i++) {
        expect(resultsAsc[i].district, 'Cầu Giấy');
        expect(resultsAsc[i].price, lessThanOrEqualTo(6500000));
        if (i > 0) {
          expect(resultsAsc[i].price, greaterThanOrEqualTo(resultsAsc[i - 1].price));
        }
      }

      final resultsDesc = criteriaAsc
          .copyWith(sortBy: RoomSortOption.priceDesc)
          .filterAndSort(mockRooms);
      expect(resultsDesc.first.price, greaterThanOrEqualTo(resultsDesc.last.price));
    });

    test('findSimilarRooms excludes current room and prioritizes same district', () {
      final target = mockRooms.first;
      final similar = RoomSearchCriteria.findSimilarRooms(
        target,
        mockRooms,
        limit: 6,
      );
      expect(similar, isNotEmpty);
      expect(similar.length, lessThanOrEqualTo(6));
      expect(similar.any((r) => r.roomId == target.roomId), isFalse);
      expect(similar.first.district, target.district);
    });
  });

  group('SearchResultsScreen & RoomDetailScreen Desktop UI', () {
    final sampleRooms = List<Room>.generate(6, (i) {
      return Room(
        roomId: 'test_room_$i',
        ownerId: 'owner_test',
        title: 'Phòng trọ Studio hiện đại số ${i + 1} Quận Hà Đông',
        description: 'Phòng rộng thoáng, ban công lớn, đầy đủ nội thất.',
        price: 3200000 + i * 300000,
        area: 25 + i.toDouble(),
        address: 'Số ${10 + i} Đường Nguyễn Trãi, Phường Văn Quán, Quận Hà Đông',
        district: 'Hà Đông',
        ward: 'Văn Quán',
        street: 'Nguyễn Trãi',
        images: const [],
        amenities: const ['Điều hòa', 'Nóng lạnh', 'Wifi tốc độ cao'],
        roomType: i.isEven ? 'Studio' : 'Phòng khép kín',
        status: 'available',
        createdAt: DateTime(2026, 12, 1 + i),
      );
    });

    testWidgets('SearchResultsScreen renders filter bar, right sidebar, and AreaPickerDialog',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: SearchResultsScreen(
            initialCriteria: const RoomSearchCriteria(district: 'Hà Đông'),
            preloadedRooms: sampleRooms,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.textContaining('Cho Thuê Phòng Trọ Quận Hà Đông Giá Tốt'),
        findsOneWidget,
      );
      expect(find.text('Lưu tìm kiếm'), findsOneWidget);
      expect(find.byType(SearchRightSidebar), findsOneWidget);
      expect(find.text('Thuê phòng trọ theo giá'), findsOneWidget);
      expect(find.text('Tất cả (6)'), findsOneWidget);

      // Mở bộ lọc "Loại phòng" trên thanh filter và chọn "Phòng khép kín"
      await tester.tap(find.text('Loại phòng').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Phòng khép kín').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      // Mở hộp thoại "Tìm theo khu vực"
      await tester.tap(find.text('Quận Hà Đông').first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Tìm theo khu vực'), findsOneWidget);
      expect(find.text('Chọn tỉnh / thành phố'), findsOneWidget);
      expect(find.text('Chọn quận huyện'), findsOneWidget);
      expect(find.text('Chọn phường xã'), findsOneWidget);
      expect(find.text('Tìm kiếm gần tôi'), findsOneWidget);
    });

    testWidgets('RoomDetailScreen renders 2-column seller sidebar on right and similar rooms at bottom',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      RoomSearchCriteria? navigatedSearch;

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            final uri = Uri.tryParse(settings.name ?? '');
            if (uri?.path == '/search') {
              navigatedSearch = settings.arguments as RoomSearchCriteria?;
              return MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('Opened Search Page')),
              );
            }
            return null;
          },
          home: RoomDetailScreen(
            roomArgument: sampleRooms.first,
            preloadedSimilarRooms: sampleRooms,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Kiểm tra cột phải thông tin người đăng & Chat nhanh (Ảnh 4)
      expect(find.byType(RoomSellerSidebarCard), findsOneWidget);
      expect(find.text('Chat với chủ phòng'), findsOneWidget);
      expect(find.text('Chat nhanh:'), findsOneWidget);

      // Kiểm tra vị trí cột phải nằm bên phải nội dung chính
      final titleBox = tester.getTopLeft(
        find.text(sampleRooms.first.title).last,
      );
      final sellerBox = tester.getTopLeft(find.byType(RoomSellerSidebarCard));
      expect(sellerBox.dx, greaterThan(titleBox.dx));

      // Kiểm tra khối "Tin đăng tương tự" ở cuối trang + nút "Xem thêm" (Ảnh 5)
      expect(find.byType(SimilarRoomsSection), findsOneWidget);
      expect(find.text('Tin đăng tương tự'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Xem thêm'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Xem thêm'));
      await tester.pumpAndSettle();

      expect(find.text('Opened Search Page'), findsOneWidget);
      expect(navigatedSearch?.district, 'Hà Đông');
    });
  });
}
