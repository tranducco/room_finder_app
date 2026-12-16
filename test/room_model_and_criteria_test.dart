import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_finder_app/domain/models/room.dart';
import 'package:room_finder_app/domain/models/room_search_criteria.dart';

Room _makeRoom({
  required String id,
  required String title,
  required double price,
  required double area,
  required String district,
  String province = 'Hà Nội',
  String ward = 'Dịch Vọng',
  String address = 'Số 10 Xuân Thủy, Cầu Giấy, Hà Nội',
  String roomType = 'Phòng khép kín',
  List<String> amenities = const ['Điều hòa', 'Nóng lạnh', 'Wifi'],
  String status = 'available',
  String packageType = 'normal',
  int priority = 0,
  DateTime? packageExpiresAt,
  DateTime? createdAt,
}) {
  return Room(
    roomId: id,
    title: title,
    description: 'Phòng đẹp, sạch sẽ, an ninh tốt',
    price: price,
    area: area,
    address: address,
    province: province,
    district: district,
    ward: ward,
    images: const ['https://example.com/1.jpg'],
    amenities: amenities,
    roomType: roomType,
    ownerId: 'owner_1',
    status: status,
    packageType: packageType,
    priority: priority,
    packageExpiresAt: packageExpiresAt,
    createdAt: createdAt ?? DateTime(2026, 12, 1),
  );
}

void main() {
  group('VietnamAreaCatalog utilities', () {
    test('contains major nationwide provinces including Ha Noi, HCM, Da Nang, Hue, Nghe An', () {
      final provinces = VietnamAreaCatalog.provinceToDistricts.keys;
      expect(provinces, containsAll(['Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Thừa Thiên Huế', 'Nghệ An']));
    });

    test('cleanWardLabel strips Phường/Xã/P. prefixes cleanly', () {
      expect(VietnamAreaCatalog.cleanWardLabel('Phường Dịch Vọng'), 'Dịch Vọng');
      expect(VietnamAreaCatalog.cleanWardLabel('P. Trung Hòa'), 'Trung Hòa');
      expect(VietnamAreaCatalog.cleanWardLabel('Xã Cổ Bi'), 'Cổ Bi');
      expect(VietnamAreaCatalog.cleanWardLabel('Mỹ Đình 1'), 'Mỹ Đình 1');
    });

    test('formatDistrictTitle adds Quận/Huyện prefix appropriately', () {
      expect(VietnamAreaCatalog.formatDistrictTitle('Cầu Giấy'), 'Quận Cầu Giấy');
      expect(VietnamAreaCatalog.formatDistrictTitle('Gia Lâm'), 'Huyện Gia Lâm');
      expect(VietnamAreaCatalog.formatDistrictTitle('Quận 1'), 'Quận 1');
    });
  });

  group('RoomSearchCriteria chip labels & counts', () {
    test('default criteria has 0 active filters and default chip labels', () {
      const c = RoomSearchCriteria();
      expect(c.activeFilterCount, 0);
      expect(c.locationChipLabel, 'Toàn quốc');
      expect(c.priceChipLabel, 'Khoảng giá');
      expect(c.areaChipLabel, 'Diện tích');
      expect(c.pageHeadingTitle, contains('Toàn Quốc'));
    });

    test('computes activeFilterCount accurately with multiple filters', () {
      const c = RoomSearchCriteria(
        province: 'Hà Nội',
        district: 'Cầu Giấy',
        ward: 'Dịch Vọng',
        roomType: 'Chung cư mini',
        priceRange: RangeValues(2, 5),
        areaRange: RangeValues(20, 40),
        requiredAmenities: {'Điều hòa', 'Ban công'},
      );
      expect(c.activeFilterCount, 8);
      expect(c.locationChipLabel, 'P. Dịch Vọng, Cầu Giấy');
      expect(c.priceChipLabel, '2 - 5 triệu');
      expect(c.areaChipLabel, '20 - 40 m²');
    });

    test('priceChipLabel formats upper-bound-only filter as Dưới X triệu', () {
      const c = RoomSearchCriteria(priceRange: RangeValues(1, 3.5));
      expect(c.priceChipLabel, 'Dưới 3.5 triệu');
    });

    test('clearFiltersKeepQuery resets all filters while keeping query and sortBy', () {
      const c = RoomSearchCriteria(
        query: 'Thủy Lợi',
        province: 'Hà Nội',
        district: 'Đống Đa',
        priceRange: RangeValues(2, 4),
        sortBy: RoomSortOption.priceAsc,
      );
      final cleared = c.clearFiltersKeepQuery();
      expect(cleared.query, 'Thủy Lợi');
      expect(cleared.sortBy, RoomSortOption.priceAsc);
      expect(cleared.activeFilterCount, 0);
    });

    test('pageHeadingTitle adapts to province, district, ward, and keyword', () {
      const byProvince = RoomSearchCriteria(province: 'Đà Nẵng');
      expect(byProvince.pageHeadingTitle, contains('Đà Nẵng'));

      const byKeyword = RoomSearchCriteria(query: 'Bách Khoa');
      expect(byKeyword.pageHeadingTitle, contains('Bách Khoa'));
    });
  });

  group('RoomSearchCriteria.filterAndSort', () {
    final now = DateTime.now();
    final sampleRooms = [
      _makeRoom(
        id: 'r1',
        title: 'Phòng trọ khép kín Cầu Giấy',
        price: 3000000,
        area: 25,
        district: 'Cầu Giấy',
        ward: 'Dịch Vọng',
        address: 'Số 10 Xuân Thủy, Cầu Giấy, Hà Nội',
        packageType: 'gold',
        priority: 3,
        packageExpiresAt: now.add(const Duration(days: 10)),
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      _makeRoom(
        id: 'r2',
        title: 'Chung cư mini Hà Đông giá rẻ',
        price: 2200000,
        area: 22,
        district: 'Hà Đông',
        ward: 'Mộ Lao',
        address: 'Số 20 Trần Phú, Hà Đông, Hà Nội',
        roomType: 'Chung cư mini',
        amenities: const ['Điều hòa', 'Ban công', 'Máy giặt'],
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      _makeRoom(
        id: 'r3',
        title: 'Studio hiện đại Hải Châu Đà Nẵng',
        price: 4500000,
        area: 35,
        province: 'Đà Nẵng',
        district: 'Hải Châu',
        ward: 'Thạch Thang',
        address: 'Số 55 Lê Duẩn, Hải Châu, Đà Nẵng',
        roomType: 'Studio',
        amenities: const ['Điều hòa', 'Thang máy'],
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      _makeRoom(
        id: 'r4',
        title: 'Phòng ẩn không được hiển thị',
        price: 1800000,
        area: 18,
        district: 'Cầu Giấy',
        status: 'hidden',
      ),
    ];

    test('excludes hidden/rejected rooms from search results', () {
      const c = RoomSearchCriteria();
      final res = c.filterAndSort(sampleRooms);
      expect(res.map((r) => r.roomId), isNot(contains('r4')));
      expect(res.length, 3);
    });

    test('filters accurately by district and ward', () {
      const c = RoomSearchCriteria(district: 'Cầu Giấy', ward: 'Dịch Vọng');
      final res = c.filterAndSort(sampleRooms);
      expect(res.length, 1);
      expect(res.first.roomId, 'r1');
    });

    test('filters accurately by nationwide province (Đà Nẵng)', () {
      const c = RoomSearchCriteria(province: 'Đà Nẵng');
      final res = c.filterAndSort(sampleRooms);
      expect(res.length, 1);
      expect(res.first.roomId, 'r3');
    });

    test('filters accurately by price range and area range', () {
      const c = RoomSearchCriteria(
        priceRange: RangeValues(2, 3.5),
        areaRange: RangeValues(20, 30),
      );
      final res = c.filterAndSort(sampleRooms);
      expect(res.map((r) => r.roomId), containsAll(['r1', 'r2']));
      expect(res.map((r) => r.roomId), isNot(contains('r3')));
    });

    test('filters accurately by roomType and requiredAmenities', () {
      const c = RoomSearchCriteria(
        roomType: 'Chung cư mini',
        requiredAmenities: {'Điều hòa', 'Ban công'},
      );
      final res = c.filterAndSort(sampleRooms);
      expect(res.length, 1);
      expect(res.first.roomId, 'r2');
    });

    test('sorts by priceAsc and priceDesc correctly', () {
      final asc = const RoomSearchCriteria(sortBy: RoomSortOption.priceAsc).filterAndSort(sampleRooms);
      expect(asc.map((r) => r.roomId).toList(), ['r2', 'r1', 'r3']);

      final desc = const RoomSearchCriteria(sortBy: RoomSortOption.priceDesc).filterAndSort(sampleRooms);
      expect(desc.map((r) => r.roomId).toList(), ['r3', 'r1', 'r2']);
    });

    test('relevant sort places active VIP Gold listing first', () {
      final rel = const RoomSearchCriteria(sortBy: RoomSortOption.relevant).filterAndSort(sampleRooms);
      expect(rel.first.roomId, 'r1');
    });

    test('Room.fromMap and toMap preserve core room attributes', () {
      final orig = sampleRooms.first;
      final restored = Room.fromMap(orig.toMap(), orig.roomId);
      expect(restored.roomId, orig.roomId);
      expect(restored.title, orig.title);
      expect(restored.price, orig.price);
      expect(restored.district, orig.district);
      expect(restored.effectivePackageType, 'gold');
    });
  });
}
