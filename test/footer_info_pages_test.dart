import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:room_finder_app/presentation/home/widgets/home_app_footer.dart';
import 'package:room_finder_app/presentation/info/info_page_data.dart';
import 'package:room_finder_app/presentation/info/info_page_screen.dart';

void main() {
  Widget buildTestApp() {
    return MaterialApp(
      home: const Scaffold(
        body: SingleChildScrollView(
          child: HomeAppFooter(),
        ),
      ),
      routes: {
        '/info/about': (_) => const InfoPageScreen(initialPage: InfoPageType.about),
        '/info/regulations': (_) => const InfoPageScreen(initialPage: InfoPageType.regulations),
        '/info/privacy': (_) => const InfoPageScreen(initialPage: InfoPageType.privacy),
        '/info/dispute': (_) => const InfoPageScreen(initialPage: InfoPageType.dispute),
        '/info/terms': (_) => const InfoPageScreen(initialPage: InfoPageType.terms),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/info/download-app') {
          return MaterialPageRoute(
            builder: (_) => InfoPageScreen(
              initialPage: InfoPageType.downloadApp,
              highlightedPlatform: settings.arguments as String?,
            ),
          );
        }
        return null;
      },
    );
  }

  group('Footer Navigation & Info Pages Tests', () {
    testWidgets('Footer links navigate cleanly to their respective InfoPageScreen views',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      expect(find.text('Đã đăng ký BCTT'), findsNothing);
      expect(find.textContaining('1900 1234'), findsNothing);
      expect(find.text('Quy chế & Minh bạch'), findsOneWidget);
      await tester.tap(find.text('Quy chế hoạt động'));
      await tester.pumpAndSettle();

      expect(find.text('Quy chế hoạt động sàn giao dịch Trọ Tốt'), findsOneWidget);
      expect(find.text('Gói Đồng'), findsOneWidget);
      expect(find.text('15.000đ'), findsOneWidget);
    });

    testWidgets('InfoPageScreen sidebar switches pages and dispute form creates ticket',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: const InfoPageScreen(initialPage: InfoPageType.privacy),
          routes: {
            '/chats': (_) => const Scaffold(body: Text('Chats')),
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chính sách bảo vệ dữ liệu cá nhân'), findsOneWidget);

      await tester.tap(find.text('Giải quyết tranh chấp'));
      await tester.pumpAndSettle();

      expect(
        find.text('Quy trình tiếp nhận & Giải quyết tranh chấp'),
        findsOneWidget,
      );

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'sinhvien@e.tlu.edu.vn');
      await tester.enterText(fields.at(1), '#10KLU8Z8');
      await tester.enterText(
        fields.at(2),
        'Chủ phòng báo hết phòng nhưng tin vẫn hiển thị giá cũ.',
      );

      await tester.ensureVisible(find.text('Gửi yêu cầu hỗ trợ'));
      await tester.tap(find.text('Gửi yêu cầu hỗ trợ'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Đã tiếp nhận phản ánh #TT-'), findsOneWidget);
    });

    testWidgets('Tapping Google Play badge opens Download App guide page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.text('Google Play'));
      await tester.pumpAndSettle();

      expect(
        find.text('Tải ứng dụng Trọ Tốt cho di động & máy tính'),
        findsOneWidget,
      );
      expect(find.text('Android (APK Release qua GitHub Actions)'), findsOneWidget);
    });
  });
}
