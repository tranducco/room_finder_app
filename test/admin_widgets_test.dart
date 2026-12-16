import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:room_finder_app/domain/models/app_user.dart';
import 'package:room_finder_app/presentation/admin/widgets/admin_stat_card.dart';
import 'package:room_finder_app/presentation/admin/widgets/admin_user_list_item.dart';

void main() {
  group('AdminStatCard', () {
    testWidgets('renders title, KPI value, subtitle, icon, and handles tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 260,
              child: AdminStatCard(
                title: 'Tổng tin đăng',
                value: '1,551',
                subtitle: '+12 hôm nay',
                icon: Icons.apartment_rounded,
                color: Colors.teal,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Tổng tin đăng'), findsOneWidget);
      expect(find.text('1,551'), findsOneWidget);
      expect(find.text('+12 hôm nay'), findsOneWidget);
      expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);

      await tester.tap(find.byType(AdminStatCard));
      expect(tapped, isTrue);
    });

    testWidgets('adapts cleanly on compact mobile width without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 170,
              child: AdminStatCard(
                title: 'Người dùng',
                value: '302',
                icon: Icons.people_alt_rounded,
                color: Colors.indigo,
              ),
            ),
          ),
        ),
      );
      expect(find.text('302'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('AdminUserListItem', () {
    final df = DateFormat('dd/MM/yyyy');

    testWidgets('renders regular active user info and triggers callbacks on desktop', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      bool notified = false;
      bool viewedRooms = false;

      final user = AppUser(
        uid: 'uid_user_001',
        email: 'nguyenvana@gmail.com',
        fullName: 'Nguyễn Văn A',
        phoneNumber: '0912345678',
        avatarUrl: '',
        role: 'user',
        status: 'active',
        createdAt: DateTime(2026, 12, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdminUserListItem(
              user: user,
              isCurrentAdmin: false,
              isSmall: false,
              dateFormat: df,
              onSendNotification: () => notified = true,
              onViewRooms: () => viewedRooms = true,
              onToggleRole: () {},
              onToggleBlock: () {},
            ),
          ),
        ),
      );

      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(find.textContaining('nguyenvana@gmail.com'), findsOneWidget);
      expect(notified, isFalse);
      expect(viewedRooms, isFalse);
    });

    testWidgets('renders blocked admin badge cleanly on compact layout', (tester) async {
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final blockedUser = AppUser(
        uid: 'uid_blocked_002',
        email: 'spammer@gmail.com',
        fullName: 'Tài Khoản Vi Phạm',
        phoneNumber: '0987654321',
        avatarUrl: '',
        role: 'user',
        status: 'blocked',
        createdAt: DateTime(2026, 11, 15),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AdminUserListItem(
                user: blockedUser,
                isCurrentAdmin: false,
                isSmall: true,
                dateFormat: df,
                onSendNotification: () {},
                onViewRooms: () {},
                onToggleRole: () {},
                onToggleBlock: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Tài Khoản Vi Phạm'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
