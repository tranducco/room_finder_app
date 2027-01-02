import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:room_finder_app/domain/models/app_user.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/presentation/room/widgets/room_owner_card.dart';
import 'package:room_finder_app/presentation/room/widgets/room_post_metadata_card.dart';
import 'package:room_finder_app/presentation/room/widgets/room_utility_costs_card.dart';

Room _sampleRoom({
  double deposit = 3000000,
  double electricityPrice = 3800,
  double waterPrice = 25000,
  String packageType = 'gold',
  DateTime? promotedUntil,
  DateTime? expiredAt,
}) {
  final now = DateTime.now();
  return Room(
    roomId: 'room_detail_1',
    title: 'Phòng khép kín Cầu Giấy',
    description: 'Đầy đủ nội thất, giờ giấc tự do',
    price: 3500000,
    area: 28,
    address: 'Số 79 Trần Thái Tông, Cầu Giấy, Hà Nội',
    district: 'Cầu Giấy',
    ward: 'Dịch Vọng',
    images: const ['https://example.com/room.jpg'],
    amenities: const ['Điều hòa', 'Nóng lạnh'],
    roomType: 'Phòng khép kín',
    status: 'available',
    ownerId: 'owner_1',
    deposit: deposit,
    electricityPrice: electricityPrice,
    waterPrice: waterPrice,
    packageType: packageType,
    priority: packageType == 'gold' ? 3 : (packageType == 'silver' ? 2 : (packageType == 'bronze' ? 1 : 0)),
    packageExpiresAt: promotedUntil ?? (packageType == 'normal' ? null : now.add(const Duration(days: 15))),
    createdAt: now.subtract(const Duration(days: 2)),
    expiredAt: expiredAt ?? now.add(const Duration(days: 28)),
  );
}

void main() {
  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

  group('RoomUtilityCostsCard', () {
    testWidgets('hides completely when all utility costs and deposit are zero', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoomUtilityCostsCard(
              room: _sampleRoom(deposit: 0, electricityPrice: 0, waterPrice: 0),
              currencyFormatter: formatter,
            ),
          ),
        ),
      );
      expect(find.textContaining('Chi phí & Tiền cọc'), findsNothing);
    });

    testWidgets('displays formatted deposit, electricity, and water costs', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoomUtilityCostsCard(
              room: _sampleRoom(deposit: 3000000, electricityPrice: 3800, waterPrice: 25000),
              currencyFormatter: formatter,
            ),
          ),
        ),
      );
      expect(find.text('Tiền đặt cọc'), findsOneWidget);
      expect(find.text('Giá điện'), findsOneWidget);
      expect(find.text('Giá nước'), findsOneWidget);
      expect(find.textContaining('/kWh'), findsOneWidget);
      expect(find.textContaining('/m³'), findsOneWidget);
      expect(
        RoomUtilityCostsCard.formatWaterPrice(100000, formatter),
        contains('/người/tháng'),
      );
      expect(
        Room.sanitizeAddress('Số 29 Bùi Thị Xuân, Phường Phường 2, Quận Đà Lạt, Lâm Đồng'),
        'Số 29 Bùi Thị Xuân, Phường 2, TP. Đà Lạt, Lâm Đồng',
      );
    });

    testWidgets('shows fallback labels Không cọc and Giá nhà nước when individual fields are 0', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoomUtilityCostsCard(
              room: _sampleRoom(deposit: 0, electricityPrice: 3800, waterPrice: 0),
              currencyFormatter: formatter,
            ),
          ),
        ),
      );
      expect(find.text('Không cọc'), findsOneWidget);
      expect(find.text('Giá nhà nước'), findsOneWidget);
    });
  });

  group('RoomPostMetadataCard', () {
    testWidgets('renders VIP VÀNG badge for active gold package', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomPostMetadataCard(room: _sampleRoom(packageType: 'gold')),
            ),
          ),
        ),
      );
      expect(find.text('TIN VIP VÀNG'), findsOneWidget);
    });

    testWidgets('renders VIP BẠC and VIP ĐỒNG badges accurately', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomPostMetadataCard(room: _sampleRoom(packageType: 'silver')),
            ),
          ),
        ),
      );
      expect(find.text('TIN VIP BẠC'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomPostMetadataCard(room: _sampleRoom(packageType: 'bronze')),
            ),
          ),
        ),
      );
      expect(find.text('TIN VIP ĐỒNG'), findsOneWidget);
    });

    testWidgets('renders Tin Tiêu Chuẩn for normal listing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomPostMetadataCard(room: _sampleRoom(packageType: 'normal')),
            ),
          ),
        ),
      );
      expect(find.text('Tin Tiêu Chuẩn'), findsOneWidget);
    });
  });

  group('RoomOwnerCard', () {
    testWidgets('shows loading indicator while owner profile is loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoomOwnerCard(
              room: _sampleRoom(),
              ownerUser: null,
              ownerOverview: null,
              isLoadingOwner: true,
              onCopyPhone: (_) {},
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays owner name and phone when loaded', (tester) async {
      final owner = AppUser(
        uid: 'owner_1',
        email: 'chutro@gmail.com',
        fullName: 'Nguyễn Minh An',
        phoneNumber: '0912345678',
        avatarUrl: '',
        role: 'user',
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RoomOwnerCard(
                room: _sampleRoom(),
                ownerUser: owner,
                ownerOverview: const {'totalRooms': 5, 'avgRating': 4.8},
                isLoadingOwner: false,
                onCopyPhone: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('Nguyễn Minh An'), findsOneWidget);
    });
  });
}
