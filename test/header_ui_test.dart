import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/presentation/home/widgets/home_header_widgets.dart';

void main() {
  group('High-Contrast Header Widgets Tests', () {
    testWidgets('HomeHeaderIconButton, HomeNotificationBellButton and HomeStatChip render cleanly with badges', (
      WidgetTester tester,
    ) async {
      var chatTapped = false;
      var bellTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: const Color(0xFF00695C),
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const HomeStatChip(Icons.location_on_rounded, 'Hà Nội'),
                  const SizedBox(width: 8),
                  HomeHeaderIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    tooltip: 'Tin nhắn',
                    badgeCount: 12,
                    onTap: () => chatTapped = true,
                  ),
                  const SizedBox(width: 8),
                  HomeNotificationBellButton(
                    notificationCount: 120,
                    onTap: () => bellTapped = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hà Nội'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);

      final chatIcon = tester.widget<Icon>(find.byIcon(Icons.chat_bubble_outline_rounded));
      expect(chatIcon.color, const Color(0xFF1A1A2E));

      final bellIcon = tester.widget<Icon>(find.byIcon(Icons.notifications_outlined));
      expect(bellIcon.color, const Color(0xFF1A1A2E));

      await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(chatTapped, isTrue);
      expect(bellTapped, isTrue);
    });
  });
}
