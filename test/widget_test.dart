import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/presentation/room/widgets/create_room_preview_card.dart';
import 'package:room_finder_app/presentation/widgets/room_card.dart';

void main() {
  test('Room postedTimeAgo and postedDateFormatted format buckets accurately', () {
    Room makeRoom(DateTime? createdAt) => Room(
          roomId: 'r1',
          ownerId: 'o1',
          title: 'Test',
          description: '',
          price: 3000000,
          area: 25,
          address: '10 Cầu Giấy',
          district: 'Cầu Giấy',
          images: [],
          amenities: [],
          roomType: 'Phòng trọ khép kín',
          status: 'available',
          createdAt: createdAt,
        );

    expect(makeRoom(null).postedTimeAgo, 'Mới đăng');
    expect(
      makeRoom(DateTime.now().subtract(const Duration(seconds: 20))).postedTimeAgo,
      'Vừa đăng',
    );
    expect(
      makeRoom(DateTime.now().subtract(const Duration(minutes: 15))).postedTimeAgo,
      '15 phút trước',
    );
    expect(
      makeRoom(DateTime.now().subtract(const Duration(hours: 3))).postedTimeAgo,
      '3 giờ trước',
    );
    expect(
      makeRoom(DateTime.now().subtract(const Duration(days: 4))).postedTimeAgo,
      '4 ngày trước',
    );
    expect(
      makeRoom(DateTime.now().subtract(const Duration(days: 14))).postedTimeAgo,
      '2 tuần trước',
    );
    expect(
      makeRoom(DateTime(2026, 11, 5)).postedTimeAgo,
      '05/11/2026',
    );
  });

  testWidgets('RoomCard smoke test', (WidgetTester tester) async {
    final testRoom = Room(
      roomId: 'test_1',
      ownerId: 'owner_1',
      title: 'Phòng trọ Cầu Giấy tiện nghi',
      description: 'Phòng đẹp đầy đủ đồ',
      price: 3500000,
      area: 25,
      address: 'Số 10 Dịch Vọng Hậu',
      district: 'Cầu Giấy',
      images: [],
      amenities: ['Wifi', 'Điều hòa'],
      roomType: 'Phòng trọ khép kín',
      status: 'available',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 250,
              child: RoomCard(
                room: testRoom,
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Phòng trọ Cầu Giấy tiện nghi'), findsOneWidget);
    expect(find.textContaining('3.500.000'), findsOneWidget);
    expect(find.text('Đăng 2 giờ trước'), findsOneWidget);
  });

  testWidgets('CreateRoomPreviewCard renders live fields and triggers submit',
      (WidgetTester tester) async {
    var submitted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 360,
              child: CreateRoomPreviewCard(
                title: 'Phòng khép kín ban công thoáng sáng gần ĐH Thủy Lợi',
                priceText: '3500000',
                areaText: '25',
                district: 'Đống Đa',
                ward: 'Trung Liệt',
                roomType: 'Phòng trọ khép kín',
                images: const [],
                isSubmitting: false,
                onSubmit: () => submitted = true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Xem trước thẻ tin'), findsOneWidget);
    expect(find.text('Cập nhật trực tiếp'), findsOneWidget);
    expect(find.text('Phòng khép kín'), findsOneWidget);
    expect(find.text('3.500.000 đ/tháng'), findsOneWidget);
    expect(find.text('25 m²'), findsOneWidget);
    expect(find.text('Trung Liệt, Đống Đa'), findsOneWidget);

    await tester.tap(find.text('Đăng tin ngay'));
    await tester.pump();
    expect(submitted, isTrue);
  });
}
