import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/presentation/profile/guest_profile_tab.dart';
import 'package:room_finder_app/presentation/widgets/app_back_button.dart';
import 'package:room_finder_app/presentation/widgets/room_card.dart';

Room _cardRoom({
  String packageType = 'normal',
  int priority = 0,
  DateTime? packageExpiresAt,
}) {
  return Room(
    roomId: 'rc_1',
    ownerId: 'owner_1',
    title: 'Phòng trọ khép kín gần ĐH Thủy Lợi',
    description: 'Đầy đủ nội thất, an ninh 24/7',
    price: 3200000,
    area: 26,
    address: 'Số 175 Tây Sơn, Đống Đa, Hà Nội',
    district: 'Đống Đa',
    ward: 'Trung Liệt',
    images: const [],
    amenities: const ['Điều hòa', 'Nóng lạnh'],
    roomType: 'Phòng khép kín',
    status: 'available',
    packageType: packageType,
    priority: priority,
    packageExpiresAt: packageExpiresAt,
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  );
}

void main() {
  group('GuestProfileTab', () {
    testWidgets('renders Guest identity and login/register call-to-action buttons', (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: GuestProfileTab()));
      expect(find.text('Khách'), findsOneWidget);
      expect(find.textContaining('Đăng nhập'), findsWidgets);
    });

    testWidgets('renders GuestProfileTab cleanly on wide desktop viewport', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: GuestProfileTab()));
      expect(find.text('Khách'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('RoomCard widget', () {
    testWidgets('displays room title, district, area, and triggers onTap & onFavoriteTap', (tester) async {
      bool tapped = false;
      bool favTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 340,
              child: RoomCard(
                room: _cardRoom(),
                isFavorite: false,
                onTap: () => tapped = true,
                onFavoriteToggle: () => favTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('Phòng trọ khép kín gần ĐH Thủy Lợi'), findsOneWidget);
      expect(find.textContaining('Đống Đa'), findsOneWidget);
      expect(find.textContaining('26'), findsWidgets);

      await tester.tap(find.byIcon(Icons.favorite_border));
      expect(favTapped, isTrue);

      await tester.tap(find.textContaining('Phòng trọ khép kín'));
      expect(tapped, isTrue);
    });

    testWidgets('displays VIP VÀNG badge when room has active Gold package', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 340,
              child: RoomCard(
                room: _cardRoom(
                  packageType: 'gold',
                  priority: 3,
                  packageExpiresAt: DateTime.now().add(const Duration(days: 15)),
                ),
                isFavorite: true,
                onTap: () {},
                onFavoriteToggle: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('VÀNG'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });

  group('AppBackButton', () {
    testWidgets('renders back arrow icon and invokes custom onPressed', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              leading: AppBackButton(onPressed: () => pressed = true),
            ),
          ),
        ),
      );

      expect(find.byType(AppBackButton), findsOneWidget);
      await tester.tap(find.byType(AppBackButton));
      expect(pressed, isTrue);
    });
  });
}
