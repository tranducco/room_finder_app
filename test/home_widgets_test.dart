import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/presentation/home/widgets/home_pagination_bar.dart';
import 'package:room_finder_app/presentation/home/widgets/location_bento_section.dart';
import 'package:room_finder_app/presentation/widgets/app_logo.dart';

/// Minimal 1x1 transparent PNG bytes so NetworkImage precache succeeds in widget tests.
const List<int> _kTransparentImage = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

class _MockImageHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _kTransparentImage.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_kTransparentImage]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  group('HomePaginationBar', () {
    testWidgets('renders all page buttons when totalPages <= 7 and invokes callback', (tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomePaginationBar(
              currentPage: 1,
              totalPages: 5,
              onPageChanged: (p) => selected = p,
            ),
          ),
        ),
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('...'), findsNothing);

      await tester.tap(find.text('4'));
      expect(selected, 3);
    });

    testWidgets('renders ellipsis when totalPages > 7 and navigates via next/prev arrows', (tester) async {
      int selected = 4;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomePaginationBar(
              currentPage: 4,
              totalPages: 15,
              onPageChanged: (p) => selected = p,
            ),
          ),
        ),
      );
      expect(find.text('...'), findsNWidgets(2));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      expect(selected, 5);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      expect(selected, 3);
    });

    testWidgets('disables previous button on first page and next button on last page', (tester) async {
      int calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomePaginationBar(
              currentPage: 0,
              totalPages: 3,
              onPageChanged: (_) => calls++,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      expect(calls, 0);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomePaginationBar(
              currentPage: 2,
              totalPages: 3,
              onPageChanged: (_) => calls++,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      expect(calls, 0);
    });
  });

  group('LocationBentoSection', () {
    testWidgets('renders nationwide featured provinces with Hà Nội as primary card', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      String? pickedProvince;
      bool pickerOpened = false;

      final rooms = [
        Room(
          roomId: 'hn1',
          title: 'Phòng Hà Nội',
          description: 'Đẹp',
          price: 3000000,
          area: 25,
          address: '10 Xuân Thủy, Cầu Giấy, Hà Nội',
          district: 'Cầu Giấy',
          images: const [],
          amenities: const [],
          roomType: 'Phòng khép kín',
          status: 'available',
          ownerId: 'o1',
        ),
      ];

      await HttpOverrides.runZoned(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: LocationBentoSection(
                  allRooms: rooms,
                  onSelectProvince: (p) => pickedProvince = p,
                  onOpenAreaPicker: () => pickerOpened = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Hà Nội'), findsOneWidget);
        expect(find.text('TP. Hồ Chí Minh'), findsOneWidget);
        expect(find.text('Đà Nẵng'), findsOneWidget);
        expect(find.text('Bình Dương'), findsOneWidget);
        expect(find.text('Đồng Nai'), findsOneWidget);

        await tester.tap(find.text('Đà Nẵng'));
        await tester.pump();
        expect(pickedProvince, 'Đà Nẵng');
        expect(pickerOpened, isFalse);
      }, createHttpClient: (_) => _MockImageHttpOverrides().createHttpClient(null));
    });
  });

  group('AppLogo', () {
    testWidgets('renders TroTot brand widget without errors', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: AppLogo(size: 40)),
          ),
        ),
      );
      expect(find.byType(AppLogo), findsOneWidget);
    });
  });
}
