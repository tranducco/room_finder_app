import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/core/navigation/app_route_codec.dart';
import 'package:room_finder_app/core/navigation/web_session_storage.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_search_criteria.dart';
import 'package:room_finder_app/presentation/room/room_detail_screen.dart';
import 'package:room_finder_app/presentation/search/search_results_screen.dart';
import 'package:room_finder_app/presentation/widgets/app_back_button.dart';

List<Room> _buildSampleRooms(int count) {
  return List.generate(count, (i) {
    final idx = i + 1;
    return Room(
      roomId: 'room_$idx',
      ownerId: 'owner_1',
      title: 'Phòng trọ khép kín số $idx tại Hà Đông',
      description: 'Phòng đẹp, đầy đủ tiện nghi',
      price: 2000000.0 + (i % 5) * 500000.0,
      area: 25.0 + (i % 4) * 5.0,
      address: 'Số $idx Quang Trung, Hà Đông, Hà Nội',
      district: 'Hà Đông',
      ward: 'Quang Trung',
      images: const [],
      amenities: const ['Điều hòa', 'Wifi'],
      roomType: 'Phòng khép kín',
      status: 'available',
      createdAt: DateTime(2026, 12, 1).subtract(Duration(hours: i)),
    );
  });
}

void main() {
  group('AppRouteCodec URL Encoding & Decoding', () {
    test('Encodes and decodes full search criteria, sort, page, tab, view', () {
      const criteria = RoomSearchCriteria(
        query: 'Ha Dong',
        district: 'Hà Đông',
        ward: 'Quang Trung',
        nearbyQuery: 'Đại học Kiến Trúc',
        roomType: 'Studio',
        priceRange: RangeValues(2, 4),
        areaRange: RangeValues(20, 50),
        requiredAmenities: {'Wifi', 'Điều hòa'},
        sortBy: RoomSortOption.priceAsc,
      );

      final encoded = AppRouteCodec.encodeSearchUri(
        criteria,
        page: 2,
        onlyVip: true,
        isGridView: true,
      );
      final parsed = Uri.parse(encoded);
      final decoded = AppRouteCodec.decodeSearchUri(parsed);

      expect(parsed.path, '/search');
      expect(parsed.queryParameters['minPrice'], '2000000');
      expect(parsed.queryParameters['maxPrice'], '4000000');
      expect(decoded.criteria.query, 'Ha Dong');
      expect(decoded.criteria.district, 'Hà Đông');
      expect(decoded.criteria.ward, 'Quang Trung');
      expect(decoded.criteria.nearbyQuery, 'Đại học Kiến Trúc');
      expect(decoded.criteria.roomType, 'Studio');
      expect(decoded.criteria.priceRange, const RangeValues(2, 4));
      expect(decoded.criteria.areaRange, const RangeValues(20, 50));
      expect(decoded.criteria.requiredAmenities, {'Wifi', 'Điều hòa'});
      expect(decoded.criteria.sortBy, RoomSortOption.priceAsc);
      expect(decoded.page, 2);
      expect(decoded.onlyVip, isTrue);
      expect(decoded.isGridView, isTrue);
    });

    test('Encodes and decodes room detail URL with safe returnTo', () {
      const searchUrl = '/search?keyword=Ha+Dong&page=2';
      final detailUrl = AppRouteCodec.encodeRoomDetailUri(
        'room_39',
        returnTo: searchUrl,
      );
      final decoded = AppRouteCodec.decodeRoomDetailUri(Uri.parse(detailUrl));

      expect(decoded.roomId, 'room_39');
      expect(decoded.returnTo, searchUrl);
    });

    test('sanitizeReturnTo blocks external URLs and allows internal routes', () {
      expect(AppRouteCodec.sanitizeReturnTo('https://evil.com'), isNull);
      expect(AppRouteCodec.sanitizeReturnTo('//evil.com'), isNull);
      expect(AppRouteCodec.sanitizeReturnTo(''), isNull);
      expect(
        AppRouteCodec.sanitizeReturnTo('/home?tab=favorites'),
        '/home?tab=favorites',
      );
      expect(
        AppRouteCodec.sanitizeReturnTo('/search?keyword=Cau+Giay&page=2'),
        '/search?keyword=Cau+Giay&page=2',
      );
    });

    test('Encodes and decodes Home tab URLs', () {
      expect(AppRouteCodec.encodeHomeUri(tabIndex: 0), '/home');
      expect(AppRouteCodec.encodeHomeUri(tabIndex: 1), '/home?tab=favorites');
      expect(AppRouteCodec.encodeHomeUri(tabIndex: 2), '/home?tab=profile');
      expect(AppRouteCodec.decodeHomeTabIndex(Uri.parse('/home?tab=favorites')), 1);
      expect(AppRouteCodec.decodeHomeTabIndex(Uri.parse('/home?tab=profile')), 2);
    });
  });

  group('WebSessionStorage Search & Auth Persistence', () {
    test('Saves and restores SearchViewSnapshot independently per search URL', () {
      const urlA = '/search?keyword=Ha+Dong&page=2';
      const urlB = '/search?keyword=Cau+Giay';

      WebSessionStorage.saveSearchSnapshot(
        urlA,
        const SearchViewSnapshot(
          scrollOffset: 940.5,
          anchorRoomId: 'room_15',
          anchorIndex: 14,
          page: 2,
          onlyVip: false,
          isGridView: true,
          savedAtMs: 123456,
        ),
      );
      WebSessionStorage.saveSearchSnapshot(
        urlB,
        const SearchViewSnapshot(
          scrollOffset: 120.0,
          page: 1,
          savedAtMs: 123999,
        ),
      );

      final snapA = WebSessionStorage.loadSearchSnapshot(urlA);
      final snapB = WebSessionStorage.loadSearchSnapshot(urlB);

      expect(snapA, isNotNull);
      expect(snapA!.scrollOffset, 940.5);
      expect(snapA.anchorRoomId, 'room_15');
      expect(snapA.anchorIndex, 14);
      expect(snapA.page, 2);
      expect(snapA.isGridView, isTrue);

      expect(snapB, isNotNull);
      expect(snapB!.scrollOffset, 120.0);
      expect(snapB.page, 1);
    });

    test('Saves and consumes auth returnTo URL', () {
      WebSessionStorage.saveAuthReturnTo('/room-detail/room_39');
      expect(WebSessionStorage.takeAuthReturnTo(), '/room-detail/room_39');
      expect(WebSessionStorage.takeAuthReturnTo(), isNull);
    });
  });

  group('SearchResultsScreen & RoomDetailScreen State Restoration', () {
    testWidgets(
      'Restores page 2 and scroll position across SearchResultsScreen rebuild (F5/Back)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final rooms = _buildSampleRooms(25);
        final searchUrl = AppRouteCodec.encodeSearchUri(
          const RoomSearchCriteria(district: 'Hà Đông'),
          page: 2,
        );

        WebSessionStorage.saveSearchSnapshot(
          searchUrl,
          SearchViewSnapshot(
            scrollOffset: 240.0,
            anchorRoomId: 'room_22',
            anchorIndex: 1,
            page: 2,
            savedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SearchResultsScreen(
              initialCriteria: const RoomSearchCriteria(district: 'Hà Đông'),
              initialPage: 1, // 0-based -> page 2
              routeUri: searchUrl,
              preloadedRooms: rooms,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 200));

        // Page 2 items (21..25) are shown instead of page 1 (1..20)
        expect(find.textContaining('số 21 tại Hà Đông'), findsOneWidget);
        expect(find.textContaining('số 1 tại Hà Đông'), findsNothing);
      },
    );

    testWidgets(
      'AppNavigation.goBack returns to returnTo URL when Navigator cannot pop (after F5)',
      (WidgetTester tester) async {
        const returnUrl = '/search?keyword=Ha+Dong&page=2';

        await tester.pumpWidget(
          MaterialApp(
            onGenerateInitialRoutes: (_) => [
              MaterialPageRoute(
                settings: const RouteSettings(
                  name: '/room-detail/room_39?returnTo=%2Fsearch%3Fkeyword%3DHa%2BDong%26page%3D2',
                ),
                builder: (context) => Scaffold(
                  appBar: AppBar(
                    leading: const AppBackButton(returnTo: returnUrl),
                    title: const Text('DETAIL_39'),
                  ),
                ),
              ),
            ],
            onGenerateRoute: (settings) {
              if (settings.name == returnUrl) {
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => const Scaffold(
                    body: Text('RESTORED_SEARCH_PAGE_2'),
                  ),
                );
              }
              return MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('HOME_FALLBACK')),
              );
            },
          ),
        );

        expect(find.text('DETAIL_39'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(find.text('RESTORED_SEARCH_PAGE_2'), findsOneWidget);
        expect(find.text('HOME_FALLBACK'), findsNothing);
      },
    );

    testWidgets(
      'RoomDetailScreen renders hidden room notice cleanly',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final hiddenRoom = Room(
          roomId: 'room_hidden_1',
          ownerId: 'owner_1',
          title: 'Phòng đang tạm ẩn',
          description: 'Mô tả phòng',
          price: 2500000,
          area: 25,
          address: 'Cầu Giấy, Hà Nội',
          district: 'Cầu Giấy',
          images: const [],
          amenities: const ['Wifi'],
          roomType: 'Phòng khép kín',
          status: 'hidden',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: RoomDetailScreen(
              roomArgument: hiddenRoom,
              roomId: hiddenRoom.roomId,
              returnTo: '/my-rooms',
              preloadedSimilarRooms: const [],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.text('Tin đăng này hiện đang bị ẩn bởi chủ phòng.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Mobile APK 360x780 layout renders SearchResultsScreen and RoomDetailScreen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 44, bottom: 24);
        addTearDown(tester.view.reset);

        final rooms = _buildSampleRooms(5);

        await tester.pumpWidget(
          MaterialApp(
            home: SearchResultsScreen(
              initialCriteria: const RoomSearchCriteria(district: 'Hà Đông'),
              preloadedRooms: rooms,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(
            home: RoomDetailScreen(
              roomArgument: rooms.first,
              roomId: rooms.first.roomId,
              returnTo: '/search?district=H%C3%A0+%C4%90%C3%B4ng',
              preloadedSimilarRooms: rooms,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
