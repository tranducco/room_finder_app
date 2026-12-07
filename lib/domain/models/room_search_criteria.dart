import 'package:flutter/material.dart';
import 'room.dart';

/// Các tuỳ chọn sắp xếp kết quả tìm kiếm phòng trọ (tương tự Nhà Tốt).
enum RoomSortOption {
  relevant('Liên quan trước'),
  newest('Tin mới nhất'),
  priceAsc('Giá thấp trước'),
  priceDesc('Giá cao trước');

  final String label;
  const RoomSortOption(this.label);
}

/// Danh mục loại hình phòng trọ chuẩn của Trọ Tốt kèm icon minh hoạ.
class RoomCategoryOption {
  final String label;
  final String shortLabel;
  final IconData icon;

  const RoomCategoryOption({
    required this.label,
    required this.shortLabel,
    required this.icon,
  });

  static const List<RoomCategoryOption> items = [
    RoomCategoryOption(
      label: 'Phòng khép kín',
      shortLabel: 'Phòng khép kín',
      icon: Icons.meeting_room_outlined,
    ),
    RoomCategoryOption(
      label: 'Chung cư mini',
      shortLabel: 'Chung cư mini',
      icon: Icons.apartment_rounded,
    ),
    RoomCategoryOption(
      label: 'Studio',
      shortLabel: 'Studio',
      icon: Icons.weekend_outlined,
    ),
    RoomCategoryOption(
      label: 'Gác lửng',
      shortLabel: 'Gác lửng',
      icon: Icons.stairs_outlined,
    ),
    RoomCategoryOption(
      label: 'Căn hộ dịch vụ',
      shortLabel: 'Căn hộ dịch vụ',
      icon: Icons.domain_rounded,
    ),
    RoomCategoryOption(
      label: 'Ký túc xá cao cấp',
      shortLabel: 'Ký túc xá / Ở ghép',
      icon: Icons.single_bed_outlined,
    ),
    RoomCategoryOption(
      label: 'Nhà nguyên căn',
      shortLabel: 'Nhà nguyên căn',
      icon: Icons.home_work_outlined,
    ),
  ];
}

/// Danh mục Quận/Huyện và Phường/Xã tiêu biểu tại Hà Nội phục vụ bộ lọc khu vực.
class HanoiAreaCatalog {
  static const Map<String, List<String>> districtToWards = {
    'Cầu Giấy': [
      'Dịch Vọng',
      'Dịch Vọng Hậu',
      'Mai Dịch',
      'Nghĩa Đô',
      'Nghĩa Tân',
      'Quan Hoa',
      'Trung Hòa',
      'Yên Hòa',
    ],
    'Đống Đa': [
      'Cát Linh',
      'Hàng Bột',
      'Khâm Thiên',
      'Kim Liên',
      'Láng Hạ',
      'Láng Thượng',
      'Nam Đồng',
      'Ngã Tư Sở',
      'Ô Chợ Dừa',
      'Phương Mai',
      'Quang Trung',
      'Thịnh Quang',
      'Thổ Quan',
      'Trung Liệt',
      'Trung Tự',
    ],
    'Thanh Xuân': [
      'Hạ Đình',
      'Khương Đình',
      'Khương Mai',
      'Khương Trung',
      'Nhân Chính',
      'Phương Liệt',
      'Thanh Xuân Bắc',
      'Thanh Xuân Nam',
      'Thanh Xuân Trung',
      'Thượng Đình',
    ],
    'Hà Đông': [
      'Biên Giang',
      'Dương Nội',
      'Đồng Mai',
      'Hà Cầu',
      'Kiến Hưng',
      'La Khê',
      'Mộ Lao',
      'Nguyễn Trãi',
      'Phú La',
      'Phú Lãm',
      'Phú Lương',
      'Phúc La',
      'Quang Trung',
      'Vạn Phúc',
      'Văn Quán',
      'Yên Nghĩa',
      'Yết Kiêu',
    ],
    'Nam Từ Liêm': [
      'Cầu Diễn',
      'Đại Mỗ',
      'Mễ Trì',
      'Mỹ Đình 1',
      'Mỹ Đình 2',
      'Phú Đô',
      'Phương Canh',
      'Tây Mỗ',
      'Trung Văn',
      'Xuân Phương',
    ],
    'Bắc Từ Liêm': [
      'Cổ Nhuế 1',
      'Cổ Nhuế 2',
      'Đông Ngạc',
      'Đức Thắng',
      'Liên Mạc',
      'Minh Khai',
      'Phú Diễn',
      'Phúc Diễn',
      'Tây Tựu',
      'Thượng Cát',
      'Xuân Đỉnh',
      'Xuân Tảo',
    ],
    'Hai Bà Trưng': [
      'Bạch Đằng',
      'Bách Khoa',
      'Bạch Mai',
      'Cầu Dền',
      'Đồng Nhân',
      'Đồng Tâm',
      'Lê Đại Hành',
      'Minh Khai',
      'Ngô Thì Nhậm',
      'Phạm Đình Hổ',
      'Phố Huế',
      'Quỳnh Lôi',
      'Quỳnh Mai',
      'Thanh Lương',
      'Thanh Nhàn',
      'Trương Định',
      'Vĩnh Tuy',
    ],
    'Ba Đình': [
      'Cống Vị',
      'Điện Biên',
      'Đội Cấn',
      'Giảng Võ',
      'Kim Mã',
      'Liễu Giai',
      'Ngọc Hà',
      'Ngọc Khánh',
      'Nguyễn Trung Trực',
      'Phúc Xá',
      'Quán Thánh',
      'Thành Công',
      'Trúc Bạch',
      'Vĩnh Phúc',
    ],
    'Hoàng Mai': [
      'Đại Kim',
      'Định Công',
      'Giáp Bát',
      'Hoàng Liệt',
      'Hoàng Văn Thụ',
      'Lĩnh Nam',
      'Mai Động',
      'Tân Mai',
      'Thanh Trì',
      'Thịnh Liệt',
      'Trần Phú',
      'Tương Mai',
      'Vĩnh Hưng',
      'Yên Sở',
    ],
    'Tây Hồ': [
      'Bưởi',
      'Nhật Tân',
      'Phú Thượng',
      'Quảng An',
      'Thụy Khuê',
      'Tứ Liên',
      'Xuân La',
      'Yên Phụ',
    ],
    'Hoàn Kiếm': [
      'Chương Dương',
      'Cửa Đông',
      'Cửa Nam',
      'Đồng Xuân',
      'Hàng Bạc',
      'Hàng Bài',
      'Hàng Bồ',
      'Hàng Đào',
      'Hàng Gai',
      'Hàng Mã',
      'Hàng Trống',
      'Lý Thái Tổ',
      'Phan Chu Trinh',
      'Trần Hưng Đạo',
    ],
    'Long Biên': [
      'Bồ Đề',
      'Cự Khối',
      'Đức Giang',
      'Gia Thụy',
      'Giang Biên',
      'Long Biên',
      'Ngọc Lâm',
      'Ngọc Thụy',
      'Phúc Đồng',
      'Phúc Lợi',
      'Sài Đồng',
      'Thạch Bàn',
      'Thượng Thanh',
      'Việt Hưng',
    ],
    'Gia Lâm': [
      'Đa Tốn',
      'Đặng Xá',
      'Dương Xá',
      'Kiêu Kỵ',
      'Trâu Quỳ',
      'Yên Viên',
    ],
  };

  static List<String> get districts => districtToWards.keys.toList();

  /// Trả về danh sách phường/xã cho [district] kết hợp dữ liệu thực tế từ [rooms].
  static List<String> wardsForDistrict(String district, [List<Room> rooms = const []]) {
    if (district.isEmpty || district == 'Tất cả') return const [];
    final normalizedTarget = normalizeAreaName(district);
    final result = <String>{};

    for (final entry in districtToWards.entries) {
      if (normalizeAreaName(entry.key) == normalizedTarget) {
        result.addAll(entry.value);
      }
    }

    for (final r in rooms) {
      if (normalizeAreaName(r.district) == normalizedTarget &&
          r.ward.trim().isNotEmpty) {
        result.add(cleanWardLabel(r.ward));
      }
    }

    final sorted = result.toList()..sort();
    return sorted;
  }

  static String normalizeAreaName(String raw) {
    var s = raw.trim().toLowerCase();
    for (final prefix in [
      'quận ',
      'huyện ',
      'thị xã ',
      'phường ',
      'xã ',
      'thị trấn ',
      'q. ',
      'q.',
      'p. ',
      'p.',
    ]) {
      if (s.startsWith(prefix)) {
        s = s.substring(prefix.length).trim();
      }
    }
    return s;
  }

  static String cleanWardLabel(String ward) {
    final trimmed = ward.trim();
    if (trimmed.isEmpty) return '';
    for (final prefix in ['Phường ', 'phường ', 'Xã ', 'xã ', 'P. ', 'P.']) {
      if (trimmed.startsWith(prefix)) {
        return trimmed.substring(prefix.length).trim();
      }
    }
    return trimmed;
  }

  static String formatDistrictTitle(String district) {
    if (district.isEmpty || district == 'Tất cả') return 'Hà Nội';
    final clean = district.trim();
    if (clean.toLowerCase().startsWith('quận ') ||
        clean.toLowerCase().startsWith('huyện ')) {
      return clean;
    }
    if (clean == 'Gia Lâm' || clean == 'Đông Anh' || clean == 'Thanh Trì') {
      return 'Huyện $clean';
    }
    return 'Quận $clean';
  }
}

/// Tiêu chí tìm kiếm & lọc tin đăng truyền giữa Trang chủ -> Trang kết quả tìm kiếm.
class RoomSearchCriteria {
  static const RangeValues defaultPriceRange = RangeValues(1, 15);
  static const RangeValues defaultAreaRange = RangeValues(15, 80);

  final String query;
  final String district;
  final String ward;
  final String nearbyQuery;
  final String roomType;
  final RangeValues priceRange;
  final RangeValues areaRange;
  final Set<String> requiredAmenities;
  final RoomSortOption sortBy;

  const RoomSearchCriteria({
    this.query = '',
    this.district = 'Tất cả',
    this.ward = 'Tất cả',
    this.nearbyQuery = '',
    this.roomType = 'Tất cả',
    this.priceRange = defaultPriceRange,
    this.areaRange = defaultAreaRange,
    this.requiredAmenities = const {},
    this.sortBy = RoomSortOption.relevant,
  });

  RoomSearchCriteria copyWith({
    String? query,
    String? district,
    String? ward,
    String? nearbyQuery,
    String? roomType,
    RangeValues? priceRange,
    RangeValues? areaRange,
    Set<String>? requiredAmenities,
    RoomSortOption? sortBy,
  }) {
    return RoomSearchCriteria(
      query: query ?? this.query,
      district: district ?? this.district,
      ward: ward ?? this.ward,
      nearbyQuery: nearbyQuery ?? this.nearbyQuery,
      roomType: roomType ?? this.roomType,
      priceRange: priceRange ?? this.priceRange,
      areaRange: areaRange ?? this.areaRange,
      requiredAmenities: requiredAmenities ?? this.requiredAmenities,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  RoomSearchCriteria clearFiltersKeepQuery() {
    return RoomSearchCriteria(
      query: query,
      sortBy: sortBy,
    );
  }

  bool get hasPriceFilter =>
      priceRange.start > defaultPriceRange.start ||
      priceRange.end < defaultPriceRange.end;

  bool get hasAreaFilter =>
      areaRange.start > defaultAreaRange.start ||
      areaRange.end < defaultAreaRange.end;

  bool get hasDistrictFilter => district.isNotEmpty && district != 'Tất cả';

  bool get hasWardFilter => ward.isNotEmpty && ward != 'Tất cả';

  bool get hasRoomTypeFilter => roomType.isNotEmpty && roomType != 'Tất cả';

  int get activeFilterCount {
    int count = 0;
    if (hasDistrictFilter) count++;
    if (hasWardFilter) count++;
    if (nearbyQuery.trim().isNotEmpty) count++;
    if (hasPriceFilter) count++;
    if (hasAreaFilter) count++;
    if (hasRoomTypeFilter) count++;
    if (requiredAmenities.isNotEmpty) count += requiredAmenities.length;
    return count;
  }

  String get locationChipLabel {
    if (hasWardFilter && hasDistrictFilter) {
      return 'P. ${HanoiAreaCatalog.cleanWardLabel(ward)}, $district';
    }
    if (hasDistrictFilter) {
      return HanoiAreaCatalog.formatDistrictTitle(district);
    }
    return 'Toàn Hà Nội';
  }

  String get pageHeadingTitle {
    final typePart = hasRoomTypeFilter ? roomType : 'Phòng Trọ';
    if (hasWardFilter && hasDistrictFilter) {
      return 'Cho Thuê $typePart Phường ${HanoiAreaCatalog.cleanWardLabel(ward)}, ${HanoiAreaCatalog.formatDistrictTitle(district)} Giá Tốt';
    }
    if (hasDistrictFilter) {
      return 'Cho Thuê $typePart ${HanoiAreaCatalog.formatDistrictTitle(district)} Giá Tốt';
    }
    if (query.trim().isNotEmpty) {
      return 'Kết Quả Tìm Kiếm "$query" Tại Hà Nội';
    }
    return 'Cho Thuê $typePart Hà Nội Giá Tốt, Chính Chủ';
  }

  String get priceChipLabel {
    if (!hasPriceFilter) return 'Khoảng giá';
    final startStr = _formatMillion(priceRange.start);
    final endStr =
        priceRange.end >= 15 ? '15+ triệu' : '${_formatMillion(priceRange.end)} triệu';
    if (priceRange.start <= 1 && priceRange.end < 15) {
      return 'Dưới ${_formatMillion(priceRange.end)} triệu';
    }
    return '$startStr - $endStr';
  }

  String get areaChipLabel {
    if (!hasAreaFilter) return 'Diện tích';
    final startStr = areaRange.start.toStringAsFixed(0);
    final endStr =
        areaRange.end >= 80 ? '80+ m²' : '${areaRange.end.toStringAsFixed(0)} m²';
    return '$startStr - $endStr';
  }

  static String _formatMillion(double v) {
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  static bool _matchesRoomType(Room room, String filterType) {
    if (filterType.isEmpty || filterType == 'Tất cả') return true;
    final roomTypeLower = room.roomType.toLowerCase();
    final filterLower = filterType.toLowerCase();
    if (roomTypeLower == filterLower) return true;
    if (filterLower.contains('khép kín') && roomTypeLower.contains('khép kín')) {
      return true;
    }
    if ((filterLower.contains('ký túc xá') || filterLower.contains('ở ghép')) &&
        (roomTypeLower.contains('ký túc xá') || roomTypeLower.contains('ở ghép'))) {
      return true;
    }
    return roomTypeLower.contains(filterLower);
  }

  /// Lọc và sắp xếp danh sách phòng trọ theo toàn bộ tiêu chí hiện tại.
  List<Room> filterAndSort(List<Room> allRooms) {
    final q = query.trim().toLowerCase();
    final nearQ = nearbyQuery.trim().toLowerCase();
    final minPrice = priceRange.start <= 1 ? 0.0 : priceRange.start * 1000000;
    final maxPrice =
        priceRange.end >= 15 ? double.infinity : priceRange.end * 1000000;
    final minArea = areaRange.start <= 15 ? 0.0 : areaRange.start;
    final maxArea = areaRange.end >= 80 ? double.infinity : areaRange.end;
    final normDistrict = HanoiAreaCatalog.normalizeAreaName(district);
    final normWard = HanoiAreaCatalog.normalizeAreaName(ward);

    final filtered = allRooms.where((room) {
      final matchStatus = room.status != 'hidden' &&
          room.status != 'rejected' &&
          room.status != 'pending_approval';
      if (!matchStatus) return false;

      if (hasDistrictFilter) {
        final roomDistNorm = HanoiAreaCatalog.normalizeAreaName(room.district);
        final inAddr = room.address.toLowerCase().contains(normDistrict);
        if (roomDistNorm != normDistrict && !inAddr) return false;
      }

      if (hasWardFilter) {
        final roomWardNorm = HanoiAreaCatalog.normalizeAreaName(room.ward);
        final inAddr = room.address.toLowerCase().contains(normWard);
        if (roomWardNorm != normWard && !inAddr) return false;
      }

      if (q.isNotEmpty) {
        final searchable =
            '${room.title} ${room.address} ${room.district} ${room.ward} ${room.street} ${room.roomType}'
                .toLowerCase();
        if (!searchable.contains(q)) return false;
      }

      if (nearQ.isNotEmpty) {
        final searchable =
            '${room.title} ${room.address} ${room.district} ${room.ward} ${room.street} ${room.description}'
                .toLowerCase();
        if (!searchable.contains(nearQ)) return false;
      }

      if (room.price < minPrice ||
          (maxPrice != double.infinity && room.price > maxPrice)) {
        return false;
      }

      if (room.area < minArea ||
          (maxArea != double.infinity && room.area > maxArea)) {
        return false;
      }

      if (!_matchesRoomType(room, roomType)) {
        return false;
      }

      if (requiredAmenities.isNotEmpty) {
        final hasAll = requiredAmenities.every(
          (req) => room.amenities.any(
            (a) => a.toLowerCase().contains(req.toLowerCase()),
          ),
        );
        if (!hasAll) return false;
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (sortBy) {
        case RoomSortOption.relevant:
          final pCompare = b.effectivePriority.compareTo(a.effectivePriority);
          if (pCompare != 0) return pCompare;
          final timeA = a.packageStartAt ?? a.createdAt ?? DateTime(2000);
          final timeB = b.packageStartAt ?? b.createdAt ?? DateTime(2000);
          return timeB.compareTo(timeA);
        case RoomSortOption.newest:
          final timeA = a.createdAt ?? DateTime(2000);
          final timeB = b.createdAt ?? DateTime(2000);
          return timeB.compareTo(timeA);
        case RoomSortOption.priceAsc:
          final c = a.price.compareTo(b.price);
          if (c != 0) return c;
          return b.effectivePriority.compareTo(a.effectivePriority);
        case RoomSortOption.priceDesc:
          final c = b.price.compareTo(a.price);
          if (c != 0) return c;
          return b.effectivePriority.compareTo(a.effectivePriority);
      }
    });

    return filtered;
  }

  /// Tìm danh sách tin đăng tương tự/liên quan cho trang chi tiết phòng.
  static List<Room> findSimilarRooms(
    Room target,
    List<Room> allRooms, {
    int limit = 10,
  }) {
    final normTargetDistrict =
        HanoiAreaCatalog.normalizeAreaName(target.district);
    final normTargetWard = HanoiAreaCatalog.normalizeAreaName(target.ward);

    final candidates = allRooms.where((r) {
      if (r.roomId == target.roomId) return false;
      if (r.status != 'available') return false;
      return true;
    }).toList();

    double scoreOf(Room r) {
      double score = 0;
      if (HanoiAreaCatalog.normalizeAreaName(r.district) ==
          normTargetDistrict) {
        score += 50;
      }
      if (normTargetWard.isNotEmpty &&
          HanoiAreaCatalog.normalizeAreaName(r.ward) == normTargetWard) {
        score += 20;
      }
      if (_matchesRoomType(r, target.roomType)) {
        score += 25;
      }
      if (target.price > 0) {
        final diffRatio = (r.price - target.price).abs() / target.price;
        if (diffRatio <= 0.20) {
          score += 20;
        } else if (diffRatio <= 0.40) {
          score += 10;
        }
      }
      score += r.effectivePriority * 4;
      return score;
    }

    candidates.sort((a, b) {
      final sCompare = scoreOf(b).compareTo(scoreOf(a));
      if (sCompare != 0) return sCompare;
      final tA = a.createdAt ?? DateTime(2000);
      final tB = b.createdAt ?? DateTime(2000);
      return tB.compareTo(tA);
    });

    return candidates.take(limit).toList();
  }
}
