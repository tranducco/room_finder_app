import 'package:flutter/material.dart';

import '../../domain/models/room_search_criteria.dart';

/// Kết quả giải mã URL trang tìm kiếm `/search?...`.
class DecodedSearchRoute {
  final RoomSearchCriteria criteria;
  final int page; // 1-based
  final bool onlyVip;
  final bool isGridView;

  const DecodedSearchRoute({
    required this.criteria,
    this.page = 1,
    this.onlyVip = false,
    this.isGridView = false,
  });
}

/// Kết quả giải mã URL trang chi tiết phòng `/room-detail/:roomId?returnTo=...`.
class DecodedRoomDetailRoute {
  final String? roomId;
  final String? returnTo;

  const DecodedRoomDetailRoute({
    this.roomId,
    this.returnTo,
  });
}

/// Mã hóa và giải mã URL cho toàn bộ hệ thống điều hướng Web & Deep Link.
/// Đảm bảo mọi trạng thái tìm kiếm, ID phòng và `returnTo` được giữ nguyên qua F5.
class AppRouteCodec {
  const AppRouteCodec._();

  static String encodeSort(RoomSortOption sort) {
    switch (sort) {
      case RoomSortOption.relevant:
        return 'relevant';
      case RoomSortOption.newest:
        return 'newest';
      case RoomSortOption.priceAsc:
        return 'price_asc';
      case RoomSortOption.priceDesc:
        return 'price_desc';
    }
  }

  static RoomSortOption decodeSort(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'newest':
        return RoomSortOption.newest;
      case 'price_asc':
        return RoomSortOption.priceAsc;
      case 'price_desc':
        return RoomSortOption.priceDesc;
      case 'relevant':
      default:
        return RoomSortOption.relevant;
    }
  }

  /// Chỉ cho phép đường dẫn nội bộ bắt đầu bằng `/`, chống open-redirect và rò rỉ URL ngoài.
  static String? sanitizeReturnTo(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.startsWith('/') || trimmed.startsWith('//')) return null;
    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || parsed.hasScheme || parsed.hasAuthority) return null;
    return trimmed;
  }

  /// Tạo URL `/search?...` chứa đầy đủ bộ lọc, sắp xếp, phân trang và chế độ xem.
  static String encodeSearchUri(
    RoomSearchCriteria criteria, {
    int page = 1,
    bool onlyVip = false,
    bool isGridView = false,
  }) {
    final params = <String, String>{};
    final q = criteria.query.trim();
    if (q.isNotEmpty) params['keyword'] = q;
    final rawQ = criteria.displayQuery.trim();
    if (rawQ.isNotEmpty && rawQ != q) params['rawQuery'] = rawQ;
    if (criteria.hasProvinceFilter) params['province'] = criteria.province;
    if (criteria.hasDistrictFilter) params['district'] = criteria.district;
    if (criteria.hasWardFilter) params['ward'] = criteria.ward;
    final near = criteria.nearbyQuery.trim();
    if (near.isNotEmpty) params['nearby'] = near;
    if (criteria.hasRoomTypeFilter) params['roomType'] = criteria.roomType;

    if (criteria.hasPriceFilter) {
      final hasMin = criteria.exactMinPriceVnd != null ||
          criteria.priceRange.start > RoomSearchCriteria.defaultPriceRange.start;
      final hasMax = criteria.exactMaxPriceVnd != null ||
          criteria.priceRange.end < RoomSearchCriteria.defaultPriceRange.end;
      if (hasMin) {
        params['minPrice'] = (criteria.exactMinPriceVnd ??
                criteria.priceRange.start * 1000000)
            .round()
            .toString();
      }
      if (hasMax) {
        params['maxPrice'] = (criteria.exactMaxPriceVnd ??
                criteria.priceRange.end * 1000000)
            .round()
            .toString();
      }
      if (criteria.isStrictMinPrice) {
        params['strictMin'] = '1';
      }
      if (criteria.isStrictMaxPrice) {
        params['strictMax'] = '1';
      }
    }
    if (criteria.hasAreaFilter) {
      params['minArea'] = criteria.areaRange.start.round().toString();
      params['maxArea'] = criteria.areaRange.end.round().toString();
    }
    if (criteria.requiredAmenities.isNotEmpty) {
      final sorted = criteria.requiredAmenities.toList()..sort();
      params['amenities'] = sorted.join(',');
    }
    if (criteria.sortBy != RoomSortOption.relevant) {
      params['sort'] = encodeSort(criteria.sortBy);
    }
    if (page > 1) {
      params['page'] = page.toString();
    }
    if (onlyVip) {
      params['tab'] = 'vip';
    }
    if (isGridView) {
      params['view'] = 'grid';
    }

    return Uri(
      path: '/search',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  /// Khôi phục [RoomSearchCriteria], trang, tab VIP và chế độ lưới từ URL `/search?...`.
  static DecodedSearchRoute decodeSearchUri(Uri uri) {
    final qp = uri.queryParameters;
    final keyword = (qp['keyword'] ?? qp['q'] ?? '').trim();
    final rawQuery = (qp['rawQuery'] ?? '').trim();
    final province = (qp['province'] ?? '').trim();
    final district = (qp['district'] ?? '').trim();
    final ward = (qp['ward'] ?? '').trim();
    final nearby = (qp['nearby'] ?? '').trim();
    final roomType = (qp['roomType'] ?? '').trim();

    double? exactMinPriceVnd;
    double? exactMaxPriceVnd;
    final rawMinVnd = double.tryParse(qp['minPrice'] ?? '');
    final rawMaxVnd = double.tryParse(qp['maxPrice'] ?? '');
    final isStrictMinPrice = qp['strictMin'] == '1';
    final isStrictMaxPrice = qp['strictMax'] == '1';
    if (rawMinVnd != null &&
        rawMinVnd >= 1000 &&
        (rawMinVnd > RoomSearchCriteria.defaultPriceRange.start * 1000000 ||
            rawMaxVnd == null ||
            isStrictMinPrice)) {
      exactMinPriceVnd = rawMinVnd;
    }
    if (rawMaxVnd != null &&
        rawMaxVnd >= 1000 &&
        (rawMaxVnd < RoomSearchCriteria.defaultPriceRange.end * 1000000 ||
            rawMinVnd == null ||
            isStrictMaxPrice)) {
      exactMaxPriceVnd = rawMaxVnd;
    }
    double minPrice = rawMinVnd ?? RoomSearchCriteria.defaultPriceRange.start;
    double maxPrice = rawMaxVnd ?? RoomSearchCriteria.defaultPriceRange.end;
    // URL lưu giá theo VNĐ (vd: 2000000), chuyển về đơn vị triệu (2.0) của RoomSearchCriteria
    if (minPrice >= 1000) minPrice /= 1000000.0;
    if (maxPrice >= 1000) maxPrice /= 1000000.0;
    minPrice = minPrice.clamp(
      RoomSearchCriteria.defaultPriceRange.start,
      RoomSearchCriteria.defaultPriceRange.end,
    );
    maxPrice = maxPrice.clamp(
      minPrice,
      RoomSearchCriteria.defaultPriceRange.end,
    );

    double minArea = double.tryParse(qp['minArea'] ?? '') ??
        RoomSearchCriteria.defaultAreaRange.start;
    double maxArea = double.tryParse(qp['maxArea'] ?? '') ??
        RoomSearchCriteria.defaultAreaRange.end;
    minArea = minArea.clamp(
      RoomSearchCriteria.defaultAreaRange.start,
      RoomSearchCriteria.defaultAreaRange.end,
    );
    maxArea = maxArea.clamp(
      minArea,
      RoomSearchCriteria.defaultAreaRange.end,
    );

    final amenitiesRaw = (qp['amenities'] ?? '').trim();
    final amenities = amenitiesRaw.isEmpty
        ? const <String>{}
        : amenitiesRaw
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();

    final sort = decodeSort(qp['sort']);
    final page = (int.tryParse(qp['page'] ?? '') ?? 1).clamp(1, 999);
    final onlyVip = qp['tab'] == 'vip';
    final isGridView = qp['view'] == 'grid';

    return DecodedSearchRoute(
      criteria: RoomSearchCriteria(
        query: keyword,
        displayQuery: rawQuery,
        province: province.isEmpty ? 'Tất cả' : province,
        district: district.isEmpty ? 'Tất cả' : district,
        ward: ward.isEmpty ? 'Tất cả' : ward,
        nearbyQuery: nearby,
        roomType: roomType.isEmpty ? 'Tất cả' : roomType,
        priceRange: RangeValues(minPrice, maxPrice),
        exactMinPriceVnd: exactMinPriceVnd,
        exactMaxPriceVnd: exactMaxPriceVnd,
        isStrictMinPrice: isStrictMinPrice,
        isStrictMaxPrice: isStrictMaxPrice,
        areaRange: RangeValues(minArea, maxArea),
        requiredAmenities: amenities,
        sortBy: sort,
      ),
      page: page,
      onlyVip: onlyVip,
      isGridView: isGridView,
    );
  }

  /// Tạo URL chi tiết phòng `/room-detail/:roomId?returnTo=...`.
  static String encodeRoomDetailUri(String roomId, {String? returnTo}) {
    final cleanId = Uri.encodeComponent(roomId.trim());
    final safeReturn = sanitizeReturnTo(returnTo);
    return Uri(
      path: '/room-detail/$cleanId',
      queryParameters: safeReturn != null ? {'returnTo': safeReturn} : null,
    ).toString();
  }

  /// Trích xuất tham số `returnTo` một cách bền vững ngay cả khi trình duyệt
  /// hoặc Flutter Web tự giải mã `%26` thành `&` trên thanh địa chỉ hash.
  static String? extractReturnToFromUri(Uri uri) {
    final rawQuery = uri.query;
    if (rawQuery.isEmpty) return null;
    final match = RegExp(r'(?:^|&)returnTo=(.*)$').firstMatch(rawQuery);
    if (match != null) {
      final rawValue = match.group(1) ?? '';
      if (rawValue.isNotEmpty) {
        if (!rawValue.contains('&')) {
          return sanitizeReturnTo(uri.queryParameters['returnTo']);
        }
        String candidate = rawValue;
        if (candidate.startsWith('%2F') || candidate.startsWith('%2f')) {
          try {
            candidate = Uri.decodeQueryComponent(candidate);
          } catch (_) {}
        }
        return sanitizeReturnTo(candidate);
      }
    }
    return sanitizeReturnTo(uri.queryParameters['returnTo']);
  }

  /// Giải mã URL `/room-detail/:roomId` hoặc `/room-detail?id=...&returnTo=...`.
  static DecodedRoomDetailRoute decodeRoomDetailUri(Uri uri) {
    String? roomId;
    if (uri.pathSegments.length >= 2 && uri.pathSegments.first == 'room-detail') {
      final candidate = uri.pathSegments[1].trim();
      if (candidate.isNotEmpty) roomId = candidate;
    }
    roomId ??= uri.queryParameters['id']?.trim();
    if (roomId != null && roomId.isEmpty) roomId = null;

    final returnTo = extractReturnToFromUri(uri);
    return DecodedRoomDetailRoute(roomId: roomId, returnTo: returnTo);
  }

  static String encodeEditRoomUri(String roomId, {String? returnTo}) {
    final cleanId = Uri.encodeComponent(roomId.trim());
    final safeReturn = sanitizeReturnTo(returnTo);
    return Uri(
      path: '/create-room/$cleanId',
      queryParameters: safeReturn != null ? {'returnTo': safeReturn} : null,
    ).toString();
  }

  static String encodeChatDetailUri(String chatId, {String? returnTo}) {
    final cleanId = Uri.encodeComponent(chatId.trim());
    final safeReturn = sanitizeReturnTo(returnTo);
    return Uri(
      path: '/chat-detail/$cleanId',
      queryParameters: safeReturn != null ? {'returnTo': safeReturn} : null,
    ).toString();
  }

  static String encodeHomeUri({int tabIndex = 0}) {
    if (tabIndex == 1) return '/home?tab=favorites';
    if (tabIndex == 2) return '/home?tab=profile';
    return '/home';
  }

  static int decodeHomeTabIndex(Uri uri) {
    final tab = uri.queryParameters['tab'];
    if (tab == 'favorites' || tab == '1') return 1;
    if (tab == 'profile' || tab == '2') return 2;
    return 0;
  }
}
