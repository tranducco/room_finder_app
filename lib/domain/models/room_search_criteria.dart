import 'package:flutter/material.dart';

import '../../core/search/smart_search_utils.dart';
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

/// Danh mục Tỉnh/Thành phố, Quận/Huyện và Phường/Xã trên toàn Việt Nam phục vụ bộ lọc khu vực.
class VietnamAreaCatalog {
  static const Map<String, Map<String, List<String>>> provinceToDistricts = {
    'Hà Nội': HanoiAreaCatalog.districtToWards,
    'TP. Hồ Chí Minh': {
      'Quận 1': ['Bến Nghé', 'Bến Thành', 'Đa Kao', 'Nguyễn Thái Bình', 'Tân Định'],
      'Quận 3': ['Võ Thị Sáu', 'Phường 1', 'Phường 4', 'Phường 5', 'Phường 9'],
      'Quận 7': ['Tân Phong', 'Tân Quy', 'Tân Hưng', 'Tân Thuận Đông', 'Phú Mỹ'],
      'Quận 10': ['Phường 1', 'Phường 2', 'Phường 4', 'Phường 12', 'Phường 14'],
      'Bình Thạnh': ['Phường 1', 'Phường 2', 'Phường 15', 'Phường 19', 'Phường 25'],
      'Gò Vấp': ['Phường 1', 'Phường 3', 'Phường 5', 'Phường 7', 'Phường 10'],
      'Tân Bình': ['Phường 1', 'Phường 2', 'Phường 4', 'Phường 12', 'Phường 13'],
      'Phú Nhuận': ['Phường 1', 'Phường 2', 'Phường 7', 'Phường 9', 'Phường 15'],
      'TP. Thủ Đức': ['Linh Trung', 'Linh Chiểu', 'Hiệp Bình Chánh', 'Thảo Điền', 'An Phú'],
    },
    'Đà Nẵng': {
      'Hải Châu': ['Hải Châu 1', 'Hải Châu 2', 'Thạch Thang', 'Hòa Thuận Đông', 'Thuận Phước'],
      'Thanh Khê': ['Tam Thuận', 'Thanh Khê Đông', 'Thanh Khê Tây', 'Xuân Hà', 'An Khê'],
      'Sơn Trà': ['An Hải Bắc', 'An Hải Đông', 'An Hải Tây', 'Mân Thái', 'Phước Mỹ'],
      'Ngũ Hành Sơn': ['Mỹ An', 'Khuê Mỹ', 'Hòa Hải', 'Hòa Quý'],
      'Liên Chiểu': ['Hòa Khánh Bắc', 'Hòa Khánh Nam', 'Hòa Minh'],
      'Cẩm Lệ': ['Khuê Trung', 'Hòa Thọ Đông', 'Hòa An'],
    },
    'Thừa Thiên Huế': {
      'TP. Huế': ['Phú Hội', 'Phú Nhuận', 'Vĩnh Ninh', 'Xuân Phú', 'An Đông', 'Thuận Thành', 'Tây Lộc'],
      'Hương Thủy': ['Phú Bài', 'Thủy Dương', 'Thủy Phương'],
      'Hương Trà': ['Tứ Hạ', 'Hương Văn', 'Hương Xuân'],
    },
    'Nghệ An': {
      'TP. Vinh': ['Bến Thủy', 'Trường Thi', 'Lê Lợi', 'Hưng Bình', 'Quang Trung', 'Hà Huy Tập', 'Hưng Dũng'],
      'TX. Cửa Lò': ['Nghi Hương', 'Nghi Thu', 'Thu Thủy'],
      'Diễn Châu': ['Thị trấn Diễn Châu', 'Diễn Thành', 'Diễn Ngọc'],
    },
    'Hải Phòng': {
      'Ngô Quyền': ['Cầu Đất', 'Lạch Tray', 'Đằng Giang', 'Gia Viên', 'Lê Lợi'],
      'Lê Chân': ['An Biên', 'Cát Dài', 'Hồ Nam', 'Kênh Dương', 'Niệm Nghĩa'],
      'Hồng Bàng': ['Hoàng Văn Thụ', 'Minh Khai', 'Quang Trung', 'Sở Dầu'],
      'Hải An': ['Đằng Hải', 'Đằng Lâm', 'Đông Hải 1'],
    },
    'Cần Thơ': {
      'Ninh Kiều': ['An Khánh', 'An Phú', 'Cái Khế', 'Hưng Lợi', 'Tân An', 'Xuân Khánh'],
      'Bình Thủy': ['An Thới', 'Bình Thủy', 'Bùi Hữu Nghĩa'],
      'Cái Răng': ['Hưng Phú', 'Hưng Thạnh', 'Lê Bình'],
    },
    'Bình Dương': {
      'Thủ Dầu Một': ['Chánh Nghĩa', 'Hiệp Thành', 'Phú Cường', 'Phú Hòa', 'Phú Lợi'],
      'Dĩ An': ['An Bình', 'Bình An', 'Dĩ An', 'Đông Hòa', 'Tân Đông Hiệp'],
      'Thuận An': ['An Phú', 'Bình Hòa', 'Lái Thiêu', 'Thuận Giao'],
    },
    'Đồng Nai': {
      'Biên Hòa': ['Bửu Long', 'Hố Nai', 'Quang Vinh', 'Tân Hiệp', 'Tân Phong', 'Trảng Dài'],
      'Long Thành': ['Thị trấn Long Thành', 'An Phước', 'Tam An'],
    },
    'Khánh Hòa': {
      'Nha Trang': ['Lộc Thọ', 'Phước Hải', 'Phước Hòa', 'Phước Tiến', 'Vĩnh Hải', 'Vĩnh Nguyên'],
      'Cam Ranh': ['Ba Ngòi', 'Cam Lộc', 'Cam Lợi'],
    },
    'Lâm Đồng': {
      'Đà Lạt': ['Phường 1', 'Phường 2', 'Phường 3', 'Phường 5', 'Phường 8', 'Phường 9'],
      'Bảo Lộc': ['Phường 1', 'Phường 2', 'B\'Lao', 'Lộc Sơn'],
    },
    'Quảng Ninh': {
      'Hạ Long': ['Bãi Cháy', 'Bạch Đằng', 'Cao Xanh', 'Hồng Gai', 'Hồng Hải', 'Hùng Thắng'],
      'Uông Bí': ['Quang Trung', 'Thanh Sơn', 'Trưng Vương'],
    },
    'Thanh Hóa': {
      'TP. Thanh Hóa': ['Ba Đình', 'Đông Hương', 'Đông Vệ', 'Lam Sơn', 'Ngọc Trạo', 'Phú Sơn'],
      'Sầm Sơn': ['Bắc Sơn', 'Quảng Cư', 'Trung Sơn'],
    },
    'Bắc Ninh': {
      'TP. Bắc Ninh': ['Đại Phúc', 'Ninh Xá', 'Suối Hoa', 'Tiền An', 'Vũ Ninh'],
      'Từ Sơn': ['Đình Bảng', 'Đồng Kỵ', 'Trang Hạ'],
    },
    'Thái Nguyên': {
      'TP. Thái Nguyên': ['Hoàng Văn Thụ', 'Phan Đình Phùng', 'Quang Trung', 'Tân Thịnh', 'Túc Duyên'],
      'Phổ Yên': ['Ba Hàng', 'Bãi Bông', 'Đồng Tiến'],
    },
  };

  static List<String> get provinces => provinceToDistricts.keys.toList();

  static List<String> provincesWithRooms([List<Room> rooms = const []]) {
    final set = <String>{...provinces};
    for (final r in rooms) {
      final p = r.province.trim();
      if (p.isNotEmpty) set.add(p);
    }
    return set.toList();
  }

  static List<String> districtsForProvince(
    String province, [
    List<Room> rooms = const [],
  ]) {
    final set = <String>{};
    if (province.isEmpty || province == 'Tất cả') {
      for (final dMap in provinceToDistricts.values) {
        set.addAll(dMap.keys);
      }
      for (final r in rooms) {
        if (r.district.trim().isNotEmpty) set.add(r.district.trim());
      }
      return set.toList();
    }

    final normProv = normalizeAreaName(province);
    for (final entry in provinceToDistricts.entries) {
      if (normalizeAreaName(entry.key) == normProv) {
        set.addAll(entry.value.keys);
      }
    }
    for (final r in rooms) {
      if (matchesProvince(r.province, province) && r.district.trim().isNotEmpty) {
        set.add(r.district.trim());
      }
    }
    return set.toList();
  }

  static List<String> wardsForDistrict(
    String district, [
    List<Room> rooms = const [],
    String province = 'Tất cả',
  ]) {
    if (district.isEmpty || district == 'Tất cả') return const [];
    final normalizedTarget = normalizeAreaName(district);
    final result = <String>{};

    for (final provEntry in provinceToDistricts.entries) {
      if (province.isNotEmpty &&
          province != 'Tất cả' &&
          normalizeAreaName(provEntry.key) != normalizeAreaName(province)) {
        continue;
      }
      for (final distEntry in provEntry.value.entries) {
        if (normalizeAreaName(distEntry.key) == normalizedTarget) {
          result.addAll(distEntry.value);
        }
      }
    }

    for (final r in rooms) {
      if (province.isNotEmpty &&
          province != 'Tất cả' &&
          !matchesProvince(r.province, province)) {
        continue;
      }
      if (normalizeAreaName(r.district) == normalizedTarget &&
          r.ward.trim().isNotEmpty) {
        result.add(cleanWardLabel(r.ward));
      }
    }

    final sorted = result.toList()..sort();
    return sorted;
  }

  static bool matchesProvince(String roomProvince, String filterProvince) {
    if (filterProvince.isEmpty || filterProvince == 'Tất cả') return true;
    final a = normalizeAreaName(roomProvince);
    final b = normalizeAreaName(filterProvince);
    if (a == b) return true;
    if ((a.contains('ho chi minh') || a.contains('hồ chí minh') || a == 'tphcm') &&
        (b.contains('ho chi minh') || b.contains('hồ chí minh') || b == 'tphcm')) {
      return true;
    }
    if ((a.contains('huế') || a.contains('hue')) &&
        (b.contains('huế') || b.contains('hue'))) {
      return true;
    }
    return a.contains(b) || b.contains(a);
  }

  static String normalizeAreaName(String raw) {
    var s = raw.trim().toLowerCase();
    for (final prefix in [
      'thành phố ',
      'tp. ',
      'tp.',
      'tp ',
      'tỉnh ',
      'tx. ',
      'tx ',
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
    return HanoiAreaCatalog.cleanWardLabel(ward);
  }

  static String formatDistrictTitle(String district) {
    if (district.isEmpty || district == 'Tất cả') return 'Toàn quốc';
    final clean = district.trim();
    final lower = clean.toLowerCase();
    if (lower.startsWith('quận ') ||
        lower.startsWith('huyện ') ||
        lower.startsWith('thành phố ') ||
        lower.startsWith('tp.') ||
        lower.startsWith('tp ') ||
        lower.startsWith('tx.') ||
        lower.startsWith('tx ') ||
        lower.startsWith('thị xã ')) {
      return clean;
    }
    if (clean == 'Gia Lâm' ||
        clean == 'Đông Anh' ||
        clean == 'Thanh Trì' ||
        clean == 'Diễn Châu' ||
        clean == 'Long Thành') {
      return 'Huyện $clean';
    }
    if (clean == 'Dĩ An' ||
        clean == 'Thuận An' ||
        clean == 'Thủ Dầu Một' ||
        clean == 'Biên Hòa' ||
        clean == 'Nha Trang' ||
        clean == 'Cam Ranh' ||
        clean == 'Đà Lạt' ||
        clean == 'Bảo Lộc' ||
        clean == 'Hạ Long' ||
        clean == 'Uông Bí' ||
        clean == 'Sầm Sơn' ||
        clean == 'Từ Sơn' ||
        clean == 'Phổ Yên' ||
        clean == 'Hương Thủy' ||
        clean == 'Hương Trà') {
      return clean;
    }
    return 'Quận $clean';
  }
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
    return VietnamAreaCatalog.formatDistrictTitle(district);
  }
}

/// Tiêu chí tìm kiếm & lọc tin đăng truyền giữa Trang chủ -> Trang kết quả tìm kiếm.
class RoomSearchCriteria {
  static const RangeValues defaultPriceRange = RangeValues(1, 15);
  static const RangeValues defaultAreaRange = RangeValues(15, 80);

  final String query;
  final String displayQuery;
  final String province;
  final String district;
  final String ward;
  final String nearbyQuery;
  final String roomType;
  final RangeValues priceRange;
  final double? exactMinPriceVnd;
  final double? exactMaxPriceVnd;
  final bool isStrictMinPrice;
  final bool isStrictMaxPrice;
  final RangeValues areaRange;
  final Set<String> requiredAmenities;
  final RoomSortOption sortBy;

  const RoomSearchCriteria({
    this.query = '',
    this.displayQuery = '',
    this.province = 'Tất cả',
    this.district = 'Tất cả',
    this.ward = 'Tất cả',
    this.nearbyQuery = '',
    this.roomType = 'Tất cả',
    this.priceRange = defaultPriceRange,
    this.exactMinPriceVnd,
    this.exactMaxPriceVnd,
    this.isStrictMinPrice = false,
    this.isStrictMaxPrice = false,
    this.areaRange = defaultAreaRange,
    this.requiredAmenities = const {},
    this.sortBy = RoomSortOption.relevant,
  });

  RoomSearchCriteria copyWith({
    String? query,
    String? displayQuery,
    String? province,
    String? district,
    String? ward,
    String? nearbyQuery,
    String? roomType,
    RangeValues? priceRange,
    double? exactMinPriceVnd,
    double? exactMaxPriceVnd,
    bool clearExactPrice = false,
    bool? isStrictMinPrice,
    bool? isStrictMaxPrice,
    RangeValues? areaRange,
    Set<String>? requiredAmenities,
    RoomSortOption? sortBy,
  }) {
    return RoomSearchCriteria(
      query: query ?? this.query,
      displayQuery: displayQuery ?? this.displayQuery,
      province: province ?? this.province,
      district: district ?? this.district,
      ward: ward ?? this.ward,
      nearbyQuery: nearbyQuery ?? this.nearbyQuery,
      roomType: roomType ?? this.roomType,
      priceRange: priceRange ?? this.priceRange,
      exactMinPriceVnd:
          clearExactPrice ? null : (exactMinPriceVnd ?? this.exactMinPriceVnd),
      exactMaxPriceVnd:
          clearExactPrice ? null : (exactMaxPriceVnd ?? this.exactMaxPriceVnd),
      isStrictMinPrice: isStrictMinPrice ?? this.isStrictMinPrice,
      isStrictMaxPrice: isStrictMaxPrice ?? this.isStrictMaxPrice,
      areaRange: areaRange ?? this.areaRange,
      requiredAmenities: requiredAmenities ?? this.requiredAmenities,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  RoomSearchCriteria clearFiltersKeepQuery() {
    return RoomSearchCriteria(
      query: query,
      displayQuery: displayQuery,
      sortBy: sortBy,
    );
  }

  /// Chuỗi hiển thị trong ô nhập tìm kiếm (ưu tiên câu gốc người dùng đã gõ để dễ chỉnh sửa tiếp).
  String get searchInputText =>
      displayQuery.trim().isNotEmpty ? displayQuery.trim() : query.trim();

  bool get hasPriceFilter =>
      exactMinPriceVnd != null ||
      exactMaxPriceVnd != null ||
      priceRange.start > defaultPriceRange.start ||
      priceRange.end < defaultPriceRange.end;

  bool get hasAreaFilter =>
      areaRange.start > defaultAreaRange.start ||
      areaRange.end < defaultAreaRange.end;

  bool get hasProvinceFilter => province.isNotEmpty && province != 'Tất cả';

  bool get hasDistrictFilter => district.isNotEmpty && district != 'Tất cả';

  bool get hasWardFilter => ward.isNotEmpty && ward != 'Tất cả';

  bool get hasRoomTypeFilter => roomType.isNotEmpty && roomType != 'Tất cả';

  int get activeFilterCount {
    int count = 0;
    if (hasProvinceFilter) count++;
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
      return 'P. ${VietnamAreaCatalog.cleanWardLabel(ward)}, $district';
    }
    if (hasDistrictFilter && hasProvinceFilter) {
      return '${VietnamAreaCatalog.formatDistrictTitle(district)}, $province';
    }
    if (hasDistrictFilter) {
      return VietnamAreaCatalog.formatDistrictTitle(district);
    }
    if (hasProvinceFilter) {
      return province;
    }
    return 'Toàn quốc';
  }

  String get pageHeadingTitle {
    final typePart = hasRoomTypeFilter ? roomType : 'Phòng Trọ';
    final provSuffix = hasProvinceFilter ? ', $province' : '';
    if (hasWardFilter && hasDistrictFilter) {
      return 'Cho Thuê $typePart Phường ${VietnamAreaCatalog.cleanWardLabel(ward)}, ${VietnamAreaCatalog.formatDistrictTitle(district)}$provSuffix Giá Tốt';
    }
    if (hasDistrictFilter) {
      return 'Cho Thuê $typePart ${VietnamAreaCatalog.formatDistrictTitle(district)}$provSuffix Giá Tốt';
    }
    if (hasProvinceFilter) {
      return 'Cho Thuê $typePart Tại $province Giá Tốt, Chính Chủ';
    }
    if (query.trim().isNotEmpty) {
      return 'Kết Quả Tìm Kiếm "$query" Toàn Quốc';
    }
    return 'Cho Thuê $typePart Toàn Quốc Giá Tốt, Chính Chủ';
  }

  String get priceChipLabel {
    if (!hasPriceFilter) return 'Khoảng giá';
    final minTr = exactMinPriceVnd != null
        ? exactMinPriceVnd! / 1000000.0
        : priceRange.start;
    final maxTr = exactMaxPriceVnd != null
        ? exactMaxPriceVnd! / 1000000.0
        : priceRange.end;
    final hasLower = exactMinPriceVnd != null || priceRange.start > defaultPriceRange.start;
    final hasUpper = exactMaxPriceVnd != null || priceRange.end < defaultPriceRange.end;

    if (!hasLower && hasUpper) {
      final prefix = (exactMaxPriceVnd != null && !isStrictMaxPrice)
          ? 'Tối đa'
          : 'Dưới';
      return '$prefix ${_formatMillion(maxTr)} triệu';
    }
    if (hasLower && !hasUpper) {
      final prefix = isStrictMinPrice ? 'Trên' : 'Từ';
      return '$prefix ${_formatMillion(minTr)} triệu';
    }
    final startStr = _formatMillion(minTr);
    final endStr =
        !hasUpper ? '15+ triệu' : '${_formatMillion(maxTr)} triệu';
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

  static bool _roomMatchesAmenity(Room room, String req) {
    final normReq = SmartSearchUtils.normalizeVietnamese(req);
    final inAmenities = room.amenities.any(
      (a) => SmartSearchUtils.normalizeVietnamese(a).contains(normReq),
    );
    if (inAmenities) return true;
    // Với tiêu chí "Khép kín" / "Vệ sinh khép kín", đối chiếu thêm loại phòng & tiêu đề để không bỏ sót phòng hợp lệ
    if (normReq == 'khep kin') {
      final typeAndTitle = SmartSearchUtils.normalizeVietnamese(
        '${room.roomType} ${room.title}',
      );
      if (typeAndTitle.contains('khep kin') || typeAndTitle.contains('ve sinh')) {
        return true;
      }
    }
    return false;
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
    final rawQ = query.trim();
    final parsedQ = rawQ.isNotEmpty ? SmartSearchUtils.parse(rawQ) : null;
    final nearQ = SmartSearchUtils.normalizeVietnamese(nearbyQuery.trim());

    var minPrice = exactMinPriceVnd ??
        (priceRange.start <= 1 ? 0.0 : priceRange.start * 1000000);
    var maxPrice = exactMaxPriceVnd ??
        (priceRange.end >= 15 ? double.infinity : priceRange.end * 1000000);
    var strictMin = isStrictMinPrice;
    var strictMax = isStrictMaxPrice;

    // Nếu query tự do chứa ràng buộc giá tự nhiên (vd: "ha dong duoi 3tr"), áp dụng chặt không nới lỏng
    if (parsedQ != null &&
        parsedQ.maxPriceVnd != null &&
        exactMaxPriceVnd == null &&
        !hasPriceFilter) {
      maxPrice = parsedQ.maxPriceVnd!;
      strictMax = parsedQ.isStrictMaxPrice;
    }
    if (parsedQ != null &&
        parsedQ.minPriceVnd != null &&
        exactMinPriceVnd == null &&
        !hasPriceFilter) {
      minPrice = parsedQ.minPriceVnd!;
      strictMin = parsedQ.isStrictMinPrice;
    }

    final minArea = areaRange.start <= 15 ? 0.0 : areaRange.start;
    final maxArea = areaRange.end >= 80 ? double.infinity : areaRange.end;
    final normProvince = SmartSearchUtils.normalizeVietnamese(
      VietnamAreaCatalog.normalizeAreaName(province),
    );
    final normDistrict = SmartSearchUtils.normalizeVietnamese(
      VietnamAreaCatalog.normalizeAreaName(district),
    );
    final normWard = SmartSearchUtils.normalizeVietnamese(
      VietnamAreaCatalog.normalizeAreaName(ward),
    );

    final filtered = allRooms.where((room) {
      final matchStatus = room.status != 'hidden' &&
          room.status != 'rejected' &&
          room.status != 'pending_approval';
      if (!matchStatus) return false;

      if (hasProvinceFilter) {
        final inProvince =
            VietnamAreaCatalog.matchesProvince(room.province, province);
        final inAddr = SmartSearchUtils.normalizeVietnamese(room.address)
            .contains(normProvince);
        if (!inProvince && !inAddr) return false;
      }

      if (hasDistrictFilter) {
        final roomDistNorm = SmartSearchUtils.normalizeVietnamese(
          VietnamAreaCatalog.normalizeAreaName(room.district),
        );
        final inAddr = SmartSearchUtils.normalizeVietnamese(room.address)
            .contains(normDistrict);
        if (roomDistNorm != normDistrict && !inAddr) return false;
      }

      if (hasWardFilter) {
        final roomWardNorm = SmartSearchUtils.normalizeVietnamese(
          VietnamAreaCatalog.normalizeAreaName(room.ward),
        );
        final inAddr = SmartSearchUtils.normalizeVietnamese(room.address)
            .contains(normWard);
        if (roomWardNorm != normWard && !inAddr) return false;
      }

      if (rawQ.isNotEmpty) {
        if (parsedQ != null && parsedQ.hasStructuredIntent) {
          if (parsedQ.district != null && !hasDistrictFilter) {
            final targetDist = SmartSearchUtils.normalizeVietnamese(
              VietnamAreaCatalog.normalizeAreaName(parsedQ.district!),
            );
            final roomDist = SmartSearchUtils.normalizeVietnamese(
              VietnamAreaCatalog.normalizeAreaName(room.district),
            );
            final inAddr = SmartSearchUtils.normalizeVietnamese(room.address)
                .contains(targetDist);
            if (roomDist != targetDist && !inAddr) return false;
          } else if (parsedQ.province != null && !hasProvinceFilter) {
            if (!VietnamAreaCatalog.matchesProvince(
                    room.province, parsedQ.province!) &&
                !SmartSearchUtils.normalizeVietnamese(room.address).contains(
                  SmartSearchUtils.normalizeVietnamese(
                    VietnamAreaCatalog.normalizeAreaName(parsedQ.province!),
                  ),
                )) {
              return false;
            }
          }
          if (parsedQ.roomType != null && !hasRoomTypeFilter) {
            if (!_matchesRoomType(room, parsedQ.roomType!)) return false;
          }
          if (parsedQ.amenities.isNotEmpty) {
            final hasParsedAmenities = parsedQ.amenities.every(
              (req) => _roomMatchesAmenity(room, req),
            );
            if (!hasParsedAmenities) return false;
          }
          if (parsedQ.residualTokens.isNotEmpty &&
              !SmartSearchUtils.matchesRoomKeyword(
                room,
                parsedQ.residualTokens.join(' '),
              )) {
            return false;
          }
        } else if (!SmartSearchUtils.matchesRoomKeyword(room, rawQ)) {
          return false;
        }
      }

      if (nearQ.isNotEmpty) {
        final searchable = SmartSearchUtils.normalizeVietnamese(
          '${room.title} ${room.address} ${room.province} ${room.district} ${room.ward} ${room.street} ${room.description}',
        );
        if (!searchable.contains(nearQ)) return false;
      }

      if (minPrice > 0) {
        if (strictMin ? room.price <= minPrice : room.price < minPrice) {
          return false;
        }
      }
      if (maxPrice != double.infinity) {
        if (strictMax ? room.price >= maxPrice : room.price > maxPrice) {
          return false;
        }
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
          (req) => _roomMatchesAmenity(room, req),
        );
        if (!hasAll) return false;
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      // Luôn ưu tiên phòng còn trống lên trước phòng đã thuê
      final availA = a.status == 'available' ? 0 : 1;
      final availB = b.status == 'available' ? 0 : 1;
      if (availA != availB) return availA.compareTo(availB);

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
