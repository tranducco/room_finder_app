import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/room_service.dart';
import 'package:room_finder_app/presentation/widgets/app_image.dart';

void main() {
  group('Web & Image Performance Optimization Tests', () {
    // 1x1 PNG pixel encoded as valid Base64 Data URI
    const samplePngDataUri =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

    testWidgets('AppImage decodes Base64 data URI via LRU cache with cacheWidth and gaplessPlayback',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppImage(
              imageUrl: samplePngDataUri,
              width: 120,
              height: 120,
              cacheWidth: 240,
            ),
          ),
        ),
      );
      await tester.pump();

      final imgFinder = find.byType(Image);
      expect(imgFinder, findsOneWidget);
      final imgWidget = tester.widget<Image>(imgFinder);
      expect(imgWidget.gaplessPlayback, isTrue);
      expect(imgWidget.image, isA<ResizeImage>());

      // Rebuild again with same URI to verify cached decode works seamlessly
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppImage(
              imageUrl: samplePngDataUri,
              width: 120,
              height: 120,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('AppImage renders broken image fallback for invalid Base64 payload',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppImage(
              imageUrl: 'data:image/png;base64,!!!invalid_base64!!!',
              width: 80,
              height: 80,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });

    test('RoomService.invalidateCache resets shared TTL cache safely without throwing', () {
      expect(() => RoomService.invalidateCache(), returnsNormally);
    });
  });
}
