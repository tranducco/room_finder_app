import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/data/notification_service.dart';
import 'package:room_finder_app/domain/models/app_notification.dart';
import 'package:room_finder_app/presentation/home/widgets/ai_chat_sheet.dart';
import 'package:room_finder_app/presentation/home/widgets/home_header_widgets.dart';
import 'package:room_finder_app/presentation/home/widgets/notification_sheet.dart';
import 'package:room_finder_app/presentation/widgets/app_back_button.dart';

class _FakeNotificationService extends NotificationService {
  final List<String> markedReadIds = [];
  final List<String> deletedIds = [];

  @override
  Future<void> markAsRead(
    String notificationId, {
    String? recipientId,
    String? userId,
  }) async {
    markedReadIds.add(notificationId);
  }

  @override
  Future<int> markAllAsRead(
    List<AppNotification> notifications, {
    String? userId,
  }) async {
    for (final n in notifications.where((e) => !e.isRead)) {
      markedReadIds.add(n.id);
    }
    return notifications.length;
  }

  @override
  Future<bool> deleteNotification(String notificationId) async {
    deletedIds.add(notificationId);
    return true;
  }
}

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

    testWidgets(
      'NotificationSheet Facebook-style dropdown supports filter, mark as read, and delete',
      (WidgetTester tester) async {
        final fakeService = _FakeNotificationService();
        final sampleNotifs = [
          AppNotification(
            id: 'n1',
            recipientId: 'user_1',
            title: 'Lịch hẹn mới',
            body: 'Khách đặt lịch xem phòng lúc 15h',
            type: 'booking',
            isRead: false,
            createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
          ),
          AppNotification(
            id: 'n2',
            recipientId: 'all',
            title: 'Khuyến cáo an toàn',
            body: 'Không chuyển cọc trước khi xem phòng.',
            type: 'system',
            isRead: true,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.topRight,
                child: SizedBox(
                  width: 400,
                  child: NotificationSheet(
                    isDropdown: true,
                    notificationService: fakeService,
                    notificationsStream: Stream.value(sampleNotifs),
                    onNavigateToBookings: () {},
                    onNavigateToLogin: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Thông báo'), findsOneWidget);
        expect(find.text('Tất cả'), findsOneWidget);
        expect(find.text('Chưa đọc (1)'), findsOneWidget);
        expect(find.text('Lịch hẹn mới'), findsOneWidget);
        expect(find.text('Khuyến cáo an toàn'), findsOneWidget);

        // Filter unread -> only 'Lịch hẹn mới' visible
        await tester.tap(find.text('Chưa đọc (1)'));
        await tester.pumpAndSettle();
        expect(find.text('Lịch hẹn mới'), findsOneWidget);
        expect(find.text('Khuyến cáo an toàn'), findsNothing);

        // Mark all as read via quick button
        await tester.tap(find.text('Đánh dấu đã đọc'));
        await tester.pumpAndSettle();
        expect(fakeService.markedReadIds, contains('n1'));
        expect(find.text('Bạn đã đọc hết tất cả thông báo.'), findsOneWidget);

        // Switch back to 'Tất cả' and delete 'Lịch hẹn mới' via per-item '...' menu
        await tester.tap(find.text('Tất cả'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Tùy chọn').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xóa thông báo'));
        await tester.pumpAndSettle();

        expect(fakeService.deletedIds, contains('n1'));
        expect(find.text('Lịch hẹn mới'), findsNothing);
      },
    );

    testWidgets(
      'AiChatSheet opens as non-blocking bottom-right floating panel on desktop and closes via X',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          AiChatSheet.close();
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        var backgroundTaps = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                return Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () => AiChatSheet.show(context),
                          child: const Text('Mở Chatbot'),
                        ),
                        ElevatedButton(
                          onPressed: () => setState(() => backgroundTaps++),
                          child: Text('Tương tác nền: $backgroundTaps'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Mở Chatbot'));
        await tester.pumpAndSettle();

        expect(find.byType(AiChatSheet), findsOneWidget);
        expect(find.text('Trợ lý Trọ Tốt'), findsOneWidget);

        // Verify floating panel sits near bottom-right and is compact
        final sheetBox = tester.getRect(find.byType(AiChatSheet));
        expect(sheetBox.right, closeTo(1280 - 16, 1.0));
        expect(sheetBox.bottom, closeTo(800 - 16, 1.0));
        expect(sheetBox.width, lessThanOrEqualTo(390));
        expect(sheetBox.height, lessThanOrEqualTo(520));

        // Verify user can still interact with Home page controls while chatbot is open
        await tester.tap(find.text('Tương tác nền: 0'));
        await tester.pumpAndSettle();
        expect(backgroundTaps, 1);
        expect(find.text('Tương tác nền: 1'), findsOneWidget);
        expect(find.byType(AiChatSheet), findsOneWidget);

        // Close using the X button without popping the route
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.byType(AiChatSheet), findsNothing);
        expect(find.text('Mở Chatbot'), findsOneWidget);
      },
    );

    testWidgets(
      'AppBackButton pops when route can pop and falls back to /home otherwise',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            routes: {
              '/home': (context) => const Scaffold(body: Text('HOME_PAGE')),
              '/detail': (context) => Scaffold(
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      leading: const AppBackButton(),
                      title: const Text('DETAIL_PAGE'),
                    ),
                    body: const Text('BODY'),
                  ),
            },
            initialRoute: '/detail',
          ),
        );

        expect(find.text('DETAIL_PAGE'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.text('HOME_PAGE'), findsOneWidget);
      },
    );
  });
}
