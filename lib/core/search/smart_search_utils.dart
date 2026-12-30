import 'dart:math' as math;

import 'package:flutter/material.dart' show RangeValues;

import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';

/// Kết quả phân tích ràng buộc giá thuê từ câu truy vấn tự nhiên.
class ParsedPriceConstraint {
  final double? minPriceVnd;
  final double? maxPriceVnd;
  final bool isStrictMin;
  final bool isStrictMax;
  final String? matchedText;

  const ParsedPriceConstraint({
    this.minPriceVnd,
    this.maxPriceVnd,
    this.isStrictMin = false,
    this.isStrictMax = false,
    this.matchedText,
  });

  bool get hasPrice => minPriceVnd != null || maxPriceVnd != null;
}

/// Kết quả phân tích truy vấn tìm kiếm thông minh (dùng chung cho Thanh tìm kiếm & Chatbot RAG).
class ParsedSearchQuery {
  final String rawQuery;
  final String normalizedQuery;
  final String expandedQuery;
  final String? province;
  final String? district;
  final String? ward;
  final double? minPriceVnd;
  final double? maxPriceVnd;
  final bool isStrictMinPrice;
  final bool isStrictMaxPrice;
  final String? roomType;
  final List<String> amenities;
  final List<String> residualTokens;
  final String? didYouMean;
  final bool isRoomSearchQuery;
  final bool isGreetingOrFaq;

  const ParsedSearchQuery({
    required this.rawQuery,
    required this.normalizedQuery,
    required this.expandedQuery,
    this.province,
    this.district,
    this.ward,
    this.minPriceVnd,
    this.maxPriceVnd,
    this.isStrictMinPrice = false,
    this.isStrictMaxPrice = false,
    this.roomType,
    this.amenities = const [],
    this.residualTokens = const [],
    this.didYouMean,
    this.isRoomSearchQuery = true,
    this.isGreetingOrFaq = false,
  });

  bool get hasLocation => province != null || district != null || ward != null;
  bool get hasPrice => minPriceVnd != null || maxPriceVnd != null;
  bool get hasStructuredIntent =>
      hasLocation || hasPrice || roomType != null || amenities.isNotEmpty;

  static String _fmtMillion(double vnd) {
    final tr = vnd / 1000000.0;
    return tr == tr.roundToDouble()
        ? tr.toInt().toString()
        : tr.toStringAsFixed(1);
  }

  /// Tóm tắt ngắn gọn các tiêu chí đã nhận diện để hiển thị gợi ý cho người dùng.
  String summaryLabel() {
    final parts = <String>[];
    if (district != null) {
      parts.add(district!);
    } else if (province != null) {
      parts.add(province!);
    }
    if (minPriceVnd != null && maxPriceVnd != null) {
      parts.add('${_fmtMillion(minPriceVnd!)} - ${_fmtMillion(maxPriceVnd!)} triệu');
    } else if (maxPriceVnd != null) {
      final trStr = _fmtMillion(maxPriceVnd!);
      parts.add(isStrictMaxPrice ? 'Dưới $trStr triệu' : 'Tối đa $trStr triệu');
    } else if (minPriceVnd != null) {
      final trStr = _fmtMillion(minPriceVnd!);
      parts.add(isStrictMinPrice ? 'Trên $trStr triệu' : 'Từ $trStr triệu');
    }
    if (roomType != null) parts.add(roomType!);
    if (amenities.isNotEmpty) parts.addAll(amenities);
    return parts.join(' • ');
  }
}

/// Một mục gợi ý hiển thị trong danh sách autocomplete của thanh tìm kiếm.
enum SearchSuggestionKind {
  history,
  intentSummary,
  didYouMean,
  location,
  amenity,
  roomType,
  popular,
}

class SearchSuggestionItem {
  final SearchSuggestionKind kind;
  final String title;
  final String subtitle;
  final String queryToSubmit;

  const SearchSuggestionItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.queryToSubmit,
  });
}

/// Bộ xử lý tìm kiếm tiếng Việt thông minh:
/// - Chuẩn hóa không dấu, ký tự đặc biệt, khoảng trắng
/// - Từ điển viết tắt nhận diện theo ngữ cảnh (ranh giới từ)
/// - Chuẩn hóa giá thuê (3tr, 2tr5, 2500k, dưới 3tr, không quá 3tr)
/// - Fuzzy Search (Levenshtein) có ngưỡng an toàn + "Có phải bạn muốn tìm"
/// - Phân tích truy vấn tự nhiên dùng chung với Chatbot RAG
class SmartSearchUtils {
  const SmartSearchUtils._();

  static const String _vietnameseChars =
      'àáạảãâầấậẩẫăằắặẳẵ'
      'èéẹẻẽêềếệểễ'
      'ìíịỉĩ'
      'òóọỏõôồốộổỗơờớợởỡ'
      'ùúụủũưừứựửữ'
      'ỳýỵỷỹ'
      'đ';

  static const String _asciiReplacement =
      'aaaaaaaaaaaaaaaaa'
      'eeeeeeeeeee'
      'iiiii'
      'ooooooooooooooooo'
      'uuuuuuuuuuu'
      'yyyyy'
      'd';

  static final Map<String, String> _diacriticMap = {
    for (int i = 0; i < _vietnameseChars.length; i++)
      _vietnameseChars[i]: _asciiReplacement[i],
  };

  /// Chuẩn hóa chuỗi tiếng Việt: lowercase -> bỏ dấu -> thay ký tự đặc biệt -> gom khoảng trắng.
  /// Giữ dấu thập phân giữa 2 chữ số (`2.5` hoặc `2,5`) nếu [preserveDecimals] = true.
  static String normalizeVietnamese(
    String input, {
    bool preserveDecimals = false,
  }) {
    if (input.isEmpty) return '';
    final lower = input.toLowerCase();
    final sb = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      // Bỏ combining diacritical marks (NFD) nếu có
      final code = ch.codeUnitAt(0);
      if (code >= 0x0300 && code <= 0x036F) {
        continue;
      }
      sb.write(_diacriticMap[ch] ?? ch);
    }

    var text = sb.toString();
    if (preserveDecimals) {
      text = text.replaceAllMapped(
        RegExp(r'(\d)[,.](\d)'),
        (m) => '${m.group(1)}.${m.group(2)}',
      );
      text = text.replaceAll(RegExp(r'[^\w\s.<>=]'), ' ');
      // Bỏ dấu chấm đơn lẻ không nằm giữa hai chữ số
      text = text.replaceAll(RegExp(r'(?<!\d)\.(?!\d)'), ' ');
    } else {
      text = text.replaceAll(RegExp(r'[^\w\s]'), ' ');
    }

    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Từ điển viết tắt an toàn (chỉ khớp theo ranh giới từ).
  static const Map<String, String> abbreviationDictionary = {
    'pt': 'phong tro',
    'nt': 'nha tro',
    'cc': 'chung cu',
    'ccmn': 'chung cu mini',
    'ktx': 'ky tuc xa',
    'nl': 'nong lanh',
    'vs': 've sinh',
    'nvs': 'nha ve sinh',
    'bc': 'ban cong',
    'mg': 'may giat',
    'tm': 'thang may',
    'tl': 'tu lanh',
    'kk': 'khep kin',
    'hn': 'ha noi',
    'hcm': 'ho chi minh',
    'tphcm': 'ho chi minh',
    'sg': 'ho chi minh',
    'dn': 'da nang',
  };

  /// Các từ đứng sau `dh` mang nghĩa "Đại học", KHÔNG phải "Điều hòa".
  static const Set<String> _universityAfterDhTokens = {
    'quoc',
    'qg',
    'bach',
    'bk',
    'kinh',
    'ktqd',
    'xay',
    'su',
    'sp',
    'ngoai',
    'thuong',
    'tm',
    'thuy',
    'cong',
    'giao',
    'luat',
    'ngan',
    'y',
    'mo',
    'tai',
    'kien',
    'buu',
    'ha',
    'hn',
    'fpt',
    'rmit',
    'phenikaa',
    'vinh',
    'hue',
    'can',
    'da',
  };

  /// Mở rộng viết tắt có nhận diện ngữ cảnh để tránh thay thế máy móc.
  /// Ví dụ:
  /// - `co dh`, `phong dh`, `dh` -> `dieu hoa`
  /// - `dh thuy loi`, `dh qg`, `dh bach khoa` -> giữ nguyên ngữ cảnh trường đại học
  /// - `2tr5`, `3tr` -> giữ đơn vị giá hoặc mở rộng an toàn khi đứng sau số
  static String expandAbbreviations(String input, {bool preserveDecimals = false}) {
    final norm = normalizeVietnamese(input, preserveDecimals: preserveDecimals);
    if (norm.isEmpty) return '';

    final tokens = norm.split(' ');
    final expanded = <String>[];

    for (int i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      final next = i + 1 < tokens.length ? tokens[i + 1] : '';

      // Xử lý riêng 'dh': phân biệt "điều hòa" vs "đại học ..."
      if (t == 'dh') {
        if (_universityAfterDhTokens.contains(next)) {
          expanded.add('dai hoc');
        } else {
          expanded.add('dieu hoa');
        }
        continue;
      }

      // 'tr' đứng một mình ngay sau số (vd: "3 tr") -> "trieu"
      if (t == 'tr' && i > 0 && RegExp(r'^\d+(\.\d+)?$').hasMatch(tokens[i - 1])) {
        expanded.add('trieu');
        continue;
      }

      // 'cc' đứng cạnh "mini" -> "chung cu" (kết hợp thành chung cu mini)
      final replacement = abbreviationDictionary[t];
      if (replacement != null) {
        expanded.add(replacement);
      } else {
        expanded.add(t);
      }
    }

    return expanded.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Tính khoảng cách Levenshtein giữa 2 chuỗi đã chuẩn hóa.
  static int levenshteinDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final la = a.length;
    final lb = b.length;
    var prev = List<int>.generate(lb + 1, (j) => j);
    var curr = List<int>.filled(lb + 1, 0);

    for (int i = 1; i <= la; i++) {
      curr[0] = i;
      for (int j = 1; j <= lb; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[lb];
  }

  /// Độ tương đồng chuẩn hóa trong khoảng [0.0, 1.0].
  static double similarityScore(String a, String b) {
    final na = normalizeVietnamese(a);
    final nb = normalizeVietnamese(b);
    if (na.isEmpty && nb.isEmpty) return 1.0;
    if (na.isEmpty || nb.isEmpty) return 0.0;
    if (na == nb) return 1.0;
    final maxLen = math.max(na.length, nb.length);
    return 1.0 - (levenshteinDistance(na, nb) / maxLen);
  }

  /// Danh sách tất cả địa danh chuẩn (Tỉnh/TP -> Quận/Huyện) từ [VietnamAreaCatalog].
  static List<({String province, String district, String normDistrict, String normProvince})>
      get allLocations {
    final list = <({String province, String district, String normDistrict, String normProvince})>[];
    for (final pEntry in VietnamAreaCatalog.provinceToDistricts.entries) {
      final normProv = normalizeVietnamese(
        VietnamAreaCatalog.normalizeAreaName(pEntry.key),
      );
      for (final dName in pEntry.value.keys) {
        list.add((
          province: pEntry.key,
          district: dName,
          normDistrict: normalizeVietnamese(VietnamAreaCatalog.normalizeAreaName(dName)),
          normProvince: normProv,
        ));
      }
    }
    return list;
  }

  static const Map<String, String> _districtAliases = {
    'cau giay': 'Cầu Giấy',
    'dong da': 'Đống Đa',
    'thanh xuan': 'Thanh Xuân',
    'ba dinh': 'Ba Đình',
    'hai ba trung': 'Hai Bà Trưng',
    'hbt': 'Hai Bà Trưng',
    'hoan kiem': 'Hoàn Kiếm',
    'nam tu liem': 'Nam Từ Liêm',
    'bac tu liem': 'Bắc Từ Liêm',
    'hoang mai': 'Hoàng Mai',
    'ha dong': 'Hà Đông',
    'tay ho': 'Tây Hồ',
    'long bien': 'Long Biên',
    'gia lam': 'Gia Lâm',
    'hoai duc': 'Hoài Đức',
    'thanh tri': 'Thanh Trì',
    'thu duc': 'TP. Thủ Đức',
    'binh thanh': 'Bình Thạnh',
    'go vap': 'Gò Vấp',
    'tan binh': 'Tân Bình',
    'phu nhuan': 'Phú Nhuận',
    'quan 10': 'Quận 10',
    'q10': 'Quận 10',
    'quan 1': 'Quận 1',
    'q1': 'Quận 1',
    'quan 3': 'Quận 3',
    'q3': 'Quận 3',
    'quan 7': 'Quận 7',
    'q7': 'Quận 7',
    'hai chau': 'Hải Châu',
    'son tra': 'Sơn Trà',
    'ngu hanh son': 'Ngũ Hành Sơn',
    'lien chieu': 'Liên Chiểu',
    'thanh khe': 'Thanh Khê',
    'cam le': 'Cẩm Lệ',
    'tp hue': 'TP. Huế',
    'tp vinh': 'TP. Vinh',
    'cua lo': 'TX. Cửa Lò',
    'ninh kieu': 'Ninh Kiều',
    'thu dau mot': 'Thủ Dầu Một',
    'di an': 'Dĩ An',
    'thuan an': 'Thuận An',
    'bien hoa': 'Biên Hòa',
    'nha trang': 'Nha Trang',
    'da lat': 'Đà Lạt',
    'ha long': 'Hạ Long',
  };

  static const Map<String, String> _provinceAliases = {
    'tp ho chi minh': 'TP. Hồ Chí Minh',
    'ho chi minh': 'TP. Hồ Chí Minh',
    'tphcm': 'TP. Hồ Chí Minh',
    'sai gon': 'TP. Hồ Chí Minh',
    'da nang': 'Đà Nẵng',
    'thua thien hue': 'Thừa Thiên Huế',
    'hue': 'Thừa Thiên Huế',
    'nghe an': 'Nghệ An',
    'hai phong': 'Hải Phòng',
    'can tho': 'Cần Thơ',
    'binh duong': 'Bình Dương',
    'dong nai': 'Đồng Nai',
    'khanh hoa': 'Khánh Hòa',
    'lam dong': 'Lâm Đồng',
    'quang ninh': 'Quảng Ninh',
    'thanh hoa': 'Thanh Hóa',
    'bac ninh': 'Bắc Ninh',
    'thai nguyen': 'Thái Nguyên',
    'ha noi': 'Hà Nội',
  };

  static final Map<String, String> _universityToDistrict = {
    'thuy loi': 'Đống Đa',
    'cong doan': 'Đống Đa',
    'ngoai thuong': 'Đống Đa',
    'ngoai giao': 'Đống Đa',
    'luat ha noi': 'Đống Đa',
    'ngan hang': 'Đống Đa',
    'hvnh': 'Đống Đa',
    'y ha noi': 'Đống Đa',
    'bach khoa': 'Hai Bà Trưng',
    'bkhn': 'Hai Bà Trưng',
    'kinh te quoc dan': 'Hai Bà Trưng',
    'ktqd': 'Hai Bà Trưng',
    'xay dung': 'Hai Bà Trưng',
    'quoc gia': 'Cầu Giấy',
    'dhqg': 'Cầu Giấy',
    'su pham': 'Cầu Giấy',
    'bao chi': 'Cầu Giấy',
    'thuong mai': 'Cầu Giấy',
    'kien truc': 'Hà Đông',
    'buu chinh': 'Hà Đông',
    'ptit': 'Hà Đông',
    'dh ha noi': 'Hà Đông',
    'mo dia chat': 'Bắc Từ Liêm',
    'tai chinh': 'Bắc Từ Liêm',
  };

  /// Phân tích ràng buộc giá thuê từ truy vấn thô.
  /// Hỗ trợ: `3tr`, `2tr5`, `2.5tr`, `2500k`, `dưới 3tr`, `không quá 3tr`,
  /// `trên 3tr`, `từ 3tr`, `từ 2tr đến 4tr`, `2tr - 3tr5`.
  static ParsedPriceConstraint parsePriceConstraint(String rawQuery) {
    final norm = normalizeVietnamese(rawQuery, preserveDecimals: true);
    if (norm.isEmpty) return const ParsedPriceConstraint();

    // Giữ dấu gạch ngang trong bản phụ để bắt được khoảng giá dạng "2tr - 3tr5" hoặc "2-4tr"
    final dashNorm = _normalizeForPriceRange(rawQuery);

    // 1. Dạng khoảng giá: "tu 2tr den 4tr", "tu 2tr5 toi 3tr5", "2tr - 3tr5", "2 - 4 trieu"
    final rangeRegex = RegExp(
      r'(?:tu\s+)?(\d+(?:\.\d+)?)\s*(?:(trieu|tr|k|nghin|ngan)(?:\s*(\d+))?)?\s*(?:den|toi|-)\s*(\d+(?:\.\d+)?)\s*(trieu|tr|k|nghin|ngan)(?:\s*(\d+))?\b',
    );
    final rangeMatch = rangeRegex.firstMatch(dashNorm);
    if (rangeMatch != null) {
      final unitA = rangeMatch.group(2) ?? rangeMatch.group(5)!;
      final fracA = rangeMatch.group(3);
      final unitB = rangeMatch.group(5)!;
      final fracB = rangeMatch.group(6);
      final a = _parsePriceAmount(rangeMatch.group(1)!, unitA, fracA);
      final b = _parsePriceAmount(rangeMatch.group(4)!, unitB, fracB);
      if (a != null && b != null && a >= 500000 && b >= a) {
        final cleanedMatched = rangeMatch
            .group(0)!
            .replaceAll('-', ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        return ParsedPriceConstraint(
          minPriceVnd: a,
          maxPriceVnd: b,
          isStrictMin: false,
          isStrictMax: false,
          matchedText: cleanedMatched,
        );
      }
    }

    // 2. Giá đơn lẻ: `2tr5`, `3 tr 2`, `2 trieu 5`, `3tr`, `2.5 triệu`, `2500k`
    double? amount;
    String? matchedText;
    final complexPriceRegex = RegExp(r'\b(\d+)\s*(?:tr|trieu)\s*(\d+)\b');
    final complexMatch = complexPriceRegex.firstMatch(norm);
    if (complexMatch != null) {
      amount = _parsePriceAmount(
        complexMatch.group(1)!,
        'tr',
        complexMatch.group(2),
      );
      matchedText = complexMatch.group(0);
    } else {
      final priceRegex =
          RegExp(r'\b(\d+(?:\.\d+)?)\s*(trieu|tr|k|nghin|ngan)\b');
      for (final m in priceRegex.allMatches(norm)) {
        final vnd = _toVnd(m.group(1)!, m.group(2)!);
        if (vnd != null && vnd >= 500000) {
          amount = vnd;
          matchedText = m.group(0);
          break;
        }
      }
    }

    if (amount == null || amount < 500000) {
      return const ParsedPriceConstraint();
    }

    // 3. Kiểm tra cận dưới: "trên 3tr", "> 3tr", "lớn hơn 3tr", "từ 3tr (trở lên)", ">= 3tr"
    final isStrictMin = RegExp(
      r'(\b(tren|lon hon|cao hon)\b|>(?!=))\s*\d',
    ).hasMatch(norm);
    final isInclusiveMin = !isStrictMin &&
        (RegExp(r'(\b(tu|toi thieu|it nhat)\b|>=)\s*\d').hasMatch(norm) ||
            RegExp(r'\btro len\b').hasMatch(norm));

    if (isStrictMin || isInclusiveMin) {
      return ParsedPriceConstraint(
        minPriceVnd: amount,
        isStrictMin: isStrictMin,
        matchedText: matchedText,
      );
    }

    // 4. Cận trên (mặc định): phân biệt chặt (<) vs bao gồm (<=)
    final isInclusiveMax = RegExp(
      r'\b(khong qua|toi da|tro xuong|tam|khoang)\b|<=',
    ).hasMatch(norm);
    final isStrictMax = !isInclusiveMax &&
        RegExp(r'(\b(duoi|nho hon|it hon|thap hon)\b|<(?!=))\s*\d')
            .hasMatch(norm);

    return ParsedPriceConstraint(
      maxPriceVnd: amount,
      isStrictMax: isStrictMax,
      matchedText: matchedText,
    );
  }

  static String _normalizeForPriceRange(String input) {
    if (input.isEmpty) return '';
    final lower = input.toLowerCase();
    final sb = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      final code = ch.codeUnitAt(0);
      if (code >= 0x0300 && code <= 0x036F) continue;
      if (ch == '–' || ch == '—') {
        sb.write('-');
      } else {
        sb.write(_diacriticMap[ch] ?? ch);
      }
    }
    var text = sb.toString();
    text = text.replaceAllMapped(
      RegExp(r'(\d)[,.](\d)'),
      (m) => '${m.group(1)}.${m.group(2)}',
    );
    text = text.replaceAll(RegExp(r'[^\w\s.<>=-]'), ' ');
    text = text.replaceAll(RegExp(r'(?<!\d)\.(?!\d)'), ' ');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static double? _parsePriceAmount(String wholeStr, String unit, String? fracStr) {
    if (fracStr != null && fracStr.isNotEmpty && (unit == 'tr' || unit == 'trieu')) {
      final whole = double.tryParse(wholeStr) ?? 0;
      final frac = double.tryParse(fracStr) ?? 0;
      final fracVnd = fracStr.length == 1
          ? frac * 100000
          : (fracStr.length == 2 ? frac * 10000 : frac * 1000);
      return (whole * 1000000) + fracVnd;
    }
    return _toVnd(wholeStr, unit);
  }

  static double? _toVnd(String numStr, String unit) {
    final val = double.tryParse(numStr.replaceAll(',', '.'));
    if (val == null) return null;
    if (unit == 'tr' || unit == 'trieu') return val * 1000000;
    if (unit == 'k' || unit == 'nghin' || unit == 'ngan') return val * 1000;
    return null;
  }

  static bool _containsWholePhrase(String haystack, String phrase) {
    return RegExp('(^|\\s)${RegExp.escape(phrase)}(\\s|\$)').hasMatch(haystack);
  }

  /// Fuzzy-match tên quận hoặc tỉnh trên chuỗi không dấu khi exact match không có kết quả.
  /// Trả về `(province, district, score, label, matchedSubstr)` hoặc `null`.
  static ({
    String? province,
    String? district,
    double score,
    String label,
    String matchedSubstr,
  })? fuzzyMatchLocation(String normalizedPhrase) {
    final cleaned = normalizedPhrase.trim();
    if (cleaned.length < 4) return null;

    // Tạo các n-gram 1..3 từ liên tiếp từ chuỗi để bắt lỗi gõ ngay cả trong câu dài ("pt ha dng duoi 3tr")
    final words = cleaned.split(' ').where((w) => w.isNotEmpty).toList();
    final candidates = <String>{cleaned};
    for (int len = 1; len <= math.min(3, words.length); len++) {
      for (int start = 0; start <= words.length - len; start++) {
        final sub = words.sublist(start, start + len).join(' ');
        if (sub.length >= 4) candidates.add(sub);
      }
    }

    double bestScore = 0.0;
    String? bestProv;
    String? bestDist;
    String bestLabel = '';
    String bestCand = '';

    for (final cand in candidates) {
      for (final entry in _districtAliases.entries) {
        if (entry.key.length <= 3) continue; // Không fuzzy trên viết tắt 2-3 ký tự
        final sc = similarityScore(cand, entry.key);
        if (sc > bestScore) {
          bestScore = sc;
          bestDist = entry.value;
          bestProv = null;
          bestLabel = entry.value;
          bestCand = cand;
        }
      }
      for (final entry in _provinceAliases.entries) {
        final sc = similarityScore(cand, entry.key);
        if (sc > bestScore) {
          bestScore = sc;
          bestProv = entry.value;
          bestDist = null;
          bestLabel = entry.value;
          bestCand = cand;
        }
      }
    }

    if (bestScore >= 0.58 && bestLabel.isNotEmpty) {
      return (
        province: bestProv,
        district: bestDist,
        score: bestScore,
        label: bestLabel,
        matchedSubstr: bestCand,
      );
    }
    return null;
  }

  /// Phân tích toàn diện câu truy vấn tự nhiên thành cấu trúc [ParsedSearchQuery].
  static ParsedSearchQuery parse(String rawQuery) {
    final norm = normalizeVietnamese(rawQuery, preserveDecimals: true);
    final expanded = expandAbbreviations(rawQuery, preserveDecimals: true);

    if (norm.isEmpty) {
      return const ParsedSearchQuery(
        rawQuery: '',
        normalizedQuery: '',
        expandedQuery: '',
      );
    }

    // 0. Chào hỏi / FAQ chung (phục vụ Chatbot RAG)
    final isGreeting = norm == 'chao' ||
        norm == 'alo' ||
        norm == 'hi' ||
        norm == 'hello' ||
        norm.startsWith('xin chao') ||
        norm.startsWith('chao ban') ||
        norm.startsWith('ban la ai') ||
        norm.startsWith('bot oi');

    final isFaq = norm.contains('hop dong') ||
        norm.contains('tien coc') ||
        norm.contains('dat coc') ||
        norm.contains('dong coc') ||
        norm.contains('quy dinh') ||
        norm.contains('gia dien') ||
        norm.contains('gia nuoc') ||
        norm.contains('tien nuoc') ||
        norm.contains('tien dien') ||
        norm.contains('tien mang') ||
        norm.contains('phi dich vu') ||
        norm.contains('phi gui xe') ||
        norm.contains('phi ve sinh') ||
        norm.contains('tien ve sinh') ||
        norm.contains('thu tuc') ||
        norm.contains('kinh nghiem') ||
        norm.contains('luu y') ||
        norm.contains('chu y') ||
        norm.contains('lua dao') ||
        norm.contains('tam tru') ||
        norm.contains('giay to') ||
        norm.contains('cach dat lich') ||
        norm.contains('goi vip') ||
        norm.contains('cach dang tin');

    // 1. Giá thuê
    final price = parsePriceConstraint(rawQuery);

    // 2. Địa điểm (ưu tiên khớp chính xác Quận -> ĐH -> Tỉnh/TP, sau đó mới Fuzzy an toàn)
    String? matchedDistrict;
    String? matchedProvince;
    final matchedLocationPhrases = <String>[];
    String? didYouMean;

    for (final entry in _districtAliases.entries) {
      if (_containsWholePhrase(expanded, entry.key) ||
          _containsWholePhrase(norm, entry.key)) {
        matchedDistrict = entry.value;
        matchedLocationPhrases.add(entry.key);
        break;
      }
    }

    if (matchedDistrict == null) {
      for (final entry in _universityToDistrict.entries) {
        if (expanded.contains(entry.key) || norm.contains(entry.key)) {
          matchedDistrict = entry.value;
          matchedLocationPhrases.add(entry.key);
          break;
        }
      }
    }

    for (final entry in _provinceAliases.entries) {
      if (_containsWholePhrase(expanded, entry.key) ||
          _containsWholePhrase(norm, entry.key)) {
        matchedProvince = entry.value;
        matchedLocationPhrases.add(entry.key);
        break;
      }
    }

    // Nếu chưa khớp chính xác địa điểm -> thử Fuzzy Search trên cụm từ (bỏ phần giá & từ chung)
    if (matchedDistrict == null && matchedProvince == null) {
      var probe = expanded;
      if (price.matchedText != null) {
        probe = probe.replaceAll(price.matchedText!, ' ');
      }
      probe = _stripPriceTokens(probe);
      for (final stop in [
        'phong tro',
        'nha tro',
        'tim phong',
        'thue phong',
        'duoi',
        'tren',
        'khong qua',
        'toi da',
        'co',
        'dieu hoa',
        'nong lanh',
        'ban cong',
        'may giat',
        've sinh',
        'khep kin',
        'gia re',
      ]) {
        probe = probe.replaceAll(RegExp('\\b$stop\\b'), ' ');
      }
      probe = probe.replaceAll(RegExp(r'\s+'), ' ').trim();

      final fuzzy = fuzzyMatchLocation(probe);
      if (fuzzy != null) {
        if (fuzzy.score >= 0.78) {
          // Độ tương đồng cao (vd: "ha dng" -> 0.86, "cau giy" -> 0.88): tự nhận diện
          matchedDistrict = fuzzy.district;
          matchedProvince = fuzzy.province;
          matchedLocationPhrases.add(fuzzy.matchedSubstr);
          didYouMean = fuzzy.label;
        } else {
          // Độ tương đồng trung bình: KHÔNG tự sửa cứng, chỉ gợi ý cho người dùng
          didYouMean = fuzzy.label;
        }
      }
    }

    // Suy ra tỉnh từ quận nếu cần (vd: Hà Đông -> Hà Nội)
    if (matchedDistrict != null && matchedProvince == null) {
      for (final loc in allLocations) {
        if (loc.district == matchedDistrict) {
          matchedProvince = loc.province;
          break;
        }
      }
    }

    // 3. Loại hình phòng (chỉ bắt các loại cụ thể, KHÔNG gán roomType cho "phong tro"/"nha tro" chung)
    String? matchedRoomType;
    if (expanded.contains('chung cu mini')) {
      matchedRoomType = 'Chung cư mini';
    } else if (expanded.contains('studio')) {
      matchedRoomType = 'Studio';
    } else if (expanded.contains('phong khep kin') ||
        expanded.contains('khep kin') ||
        expanded.contains('ve sinh khep kin') ||
        expanded.contains('ve sinh rieng')) {
      matchedRoomType = 'Phòng khép kín';
    } else if (expanded.contains('can ho')) {
      matchedRoomType = 'Căn hộ dịch vụ';
    } else if (expanded.contains('ky tuc xa')) {
      matchedRoomType = 'Ký túc xá cao cấp';
    } else if (expanded.contains('homestay')) {
      matchedRoomType = 'Homestay';
    } else if (expanded.contains('chung cu')) {
      matchedRoomType = 'Chung cư mini';
    }

    // 4. Tiện ích
    final amenities = <String>[];
    void addAmenityIf(bool cond, String label) {
      if (cond && !amenities.contains(label)) amenities.add(label);
    }

    addAmenityIf(
      expanded.contains('dieu hoa') || expanded.contains('may lanh'),
      'Điều hòa',
    );
    addAmenityIf(expanded.contains('nong lanh'), 'Nóng lạnh');
    addAmenityIf(expanded.contains('ban cong'), 'Ban công');
    addAmenityIf(expanded.contains('may giat'), 'Máy giặt');
    addAmenityIf(expanded.contains('thang may'), 'Thang máy');
    addAmenityIf(expanded.contains('tu lanh'), 'Tủ lạnh');
    addAmenityIf(
      expanded.contains('gac lung') || expanded.contains('gac xep'),
      'Gác lửng',
    );
    addAmenityIf(
      expanded.contains('khep kin') ||
          (!isFaq &&
              (expanded.contains('ve sinh') ||
                  expanded.contains('nha ve sinh'))),
      'Khép kín',
    );
    addAmenityIf(
      expanded.contains('noi that') || expanded.contains('full do'),
      'Đầy đủ nội thất',
    );
    addAmenityIf(
      expanded.contains('bep') || expanded.contains('nau an'),
      'Bếp nấu',
    );
    addAmenityIf(expanded.contains('de xe'), 'Chỗ để xe');
    addAmenityIf(
      expanded.contains('wifi') ||
          (!isFaq && expanded.contains('mang internet')),
      'Wifi',
    );

    // 5. Trích xuất các từ khóa dư (tên đường, từ khóa đặc thù chưa nằm trong structured intent)
    var residual = expanded;
    if (price.hasPrice) {
      residual = _stripPriceTokens(residual);
    }
    if (price.matchedText != null) {
      residual = residual.replaceAll(
        RegExp('\\b${RegExp.escape(price.matchedText!)}\\b'),
        ' ',
      );
    }
    for (final locPhrase in matchedLocationPhrases) {
      residual = residual.replaceAll(
        RegExp('\\b${RegExp.escape(locPhrase)}\\b'),
        ' ',
      );
    }
    final consumedPhrases = <String>[
      'phong tro',
      'nha tro',
      'tim phong',
      'thue phong',
      'chung cu mini',
      'chung cu',
      'studio',
      've sinh khep kin',
      'nha ve sinh rieng',
      'nha ve sinh',
      've sinh rieng',
      've sinh',
      'khep kin',
      'can ho dich vu',
      'can ho',
      'ky tuc xa',
      'homestay',
      'dieu hoa',
      'may lanh',
      'nong lanh',
      'ban cong',
      'may giat',
      'thang may',
      'tu lanh',
      'gac lung',
      'gac xep',
      'noi that',
      'full do',
      'bep nau',
      'nau an',
      'cho de xe',
      'de xe',
      'wifi',
      'khong qua',
      'tro xuong',
      'tro len',
      'toi da',
      'toi thieu',
      'it nhat',
      'duoi',
      'tren',
      'lon hon',
      'cao hon',
      'nho hon',
      'thap hon',
      'it hon',
      'tu',
      'den',
      'toi',
      'tam',
      'khoang',
      'co',
      'va',
      'tai',
      'o',
      'gan',
      'quanh',
      'dai hoc',
      'hoc vien',
      'truong',
      'khu vuc',
      'quan',
      'phuong',
      'gia re',
      'gia',
      'phong',
    ];
    for (final cp in consumedPhrases) {
      residual = residual.replaceAll(RegExp('\\b$cp\\b'), ' ');
    }
    // Bỏ các dấu so sánh đơn lẻ (<, >, <=, >=)
    residual = residual.replaceAll(RegExp(r'[<>=]'), ' ');
    final residualTokens = residual
        .split(' ')
        .map((e) => e.trim())
        .where((e) => e.length >= 2)
        .toList();

    final isSearch = !isGreeting &&
        !isFaq &&
        (matchedDistrict != null ||
            matchedProvince != null ||
            price.hasPrice ||
            matchedRoomType != null ||
            amenities.isNotEmpty ||
            expanded.contains('tim phong') ||
            expanded.contains('thue phong') ||
            expanded.contains('phong tro') ||
            expanded.contains('nha tro') ||
            expanded.contains('phong'));

    return ParsedSearchQuery(
      rawQuery: rawQuery,
      normalizedQuery: norm,
      expandedQuery: expanded,
      province: matchedProvince,
      district: matchedDistrict,
      minPriceVnd: price.minPriceVnd,
      maxPriceVnd: price.maxPriceVnd,
      isStrictMinPrice: price.isStrictMin,
      isStrictMaxPrice: price.isStrictMax,
      roomType: matchedRoomType,
      amenities: amenities,
      residualTokens: residualTokens,
      didYouMean: didYouMean,
      isRoomSearchQuery: isSearch,
      isGreetingOrFaq: isGreeting || isFaq,
    );
  }

  static String _stripPriceTokens(String text) {
    var s = text;
    s = s.replaceAll(
      RegExp(
        r'\b\d+(?:\.\d+)?\s*(?:trieu|tr|k|nghin|ngan)(?:\s*\d+)?\b',
      ),
      ' ',
    );
    return s;
  }

  /// Chuyển đổi truy vấn tự nhiên thành [RoomSearchCriteria] giữ nguyên các bộ lọc cứng.
  static RoomSearchCriteria buildCriteriaFromNaturalQuery(
    String rawQuery, {
    RoomSearchCriteria base = const RoomSearchCriteria(),
  }) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) {
      return base.copyWith(
        query: '',
        displayQuery: '',
        clearExactPrice: true,
        isStrictMinPrice: false,
        isStrictMaxPrice: false,
      );
    }

    final parsed = parse(trimmed);
    var nextProvince = base.province;
    var nextDistrict = base.district;
    var nextRoomType = base.roomType;
    var nextPriceRange = base.priceRange;
    var nextStrictMin = false;
    var nextStrictMax = false;
    double? nextExactMaxVnd;
    double? nextExactMinVnd;
    final nextAmenities = Set<String>.from(base.requiredAmenities);

    if (parsed.province != null) {
      nextProvince = parsed.province!;
    }
    if (parsed.district != null) {
      nextDistrict = parsed.district!;
    }
    if (parsed.roomType != null) {
      nextRoomType = parsed.roomType!;
    }
    if (parsed.amenities.isNotEmpty) {
      nextAmenities.addAll(parsed.amenities);
    }
    if (parsed.maxPriceVnd != null || parsed.minPriceVnd != null) {
      final minTr = parsed.minPriceVnd != null
          ? (parsed.minPriceVnd! / 1000000.0).clamp(1.0, 15.0)
          : base.priceRange.start;
      final maxTr = parsed.maxPriceVnd != null
          ? (parsed.maxPriceVnd! / 1000000.0).clamp(minTr, 15.0)
          : base.priceRange.end;
      nextPriceRange = RangeValues(minTr, maxTr);
      nextStrictMin = parsed.isStrictMinPrice;
      nextStrictMax = parsed.isStrictMaxPrice;
      nextExactMaxVnd = parsed.maxPriceVnd;
      nextExactMinVnd = parsed.minPriceVnd;
    }

    // Nếu nhận diện được cấu trúc (vd: Hà Đông + dưới 3tr + điều hòa) thì chỉ giữ residualTokens làm từ khóa tự do
    // (nhằm không bắt lỗi exact string toàn câu). Nếu không có token dư -> query = ''.
    final nextQuery = parsed.hasStructuredIntent
        ? parsed.residualTokens.join(' ')
        : trimmed;

    return base.copyWith(
      query: nextQuery,
      displayQuery: trimmed,
      province: nextProvince,
      district: nextDistrict,
      roomType: nextRoomType,
      priceRange: nextPriceRange,
      exactMinPriceVnd: nextExactMinVnd,
      exactMaxPriceVnd: nextExactMaxVnd,
      isStrictMinPrice: nextStrictMin,
      isStrictMaxPrice: nextStrictMax,
      requiredAmenities: nextAmenities,
    );
  }

  /// Kiểm tra một phòng có khớp từ khóa tự do [rawQuery] (hỗ trợ không dấu, viết tắt, nhiều từ) hay không.
  static bool matchesRoomKeyword(Room room, String rawQuery) {
    final expandedQuery = expandAbbreviations(rawQuery);
    if (expandedQuery.isEmpty) return true;

    final searchable = normalizeVietnamese(
      '${room.title} ${room.address} ${room.province} ${room.district} ${room.ward} ${room.street} ${room.roomType} ${room.amenities.join(' ')}',
    );

    if (searchable.contains(expandedQuery)) return true;

    // Tách token (bỏ từ nối phổ biến) và yêu cầu tất cả token quan trọng đều xuất hiện trong searchable
    final tokens = expandedQuery
        .split(' ')
        .where((t) => t.length >= 2 && !_genericStopWords.contains(t))
        .toList();
    if (tokens.isEmpty) return true;

    return tokens.every((tok) {
      if (searchable.contains(tok)) return true;
      // Hỗ trợ fuzzy nhẹ cho từng token >= 5 ký tự so với các từ trong địa chỉ/tiêu đề
      if (tok.length >= 5) {
        final roomWords = searchable.split(' ');
        for (final rw in roomWords) {
          if (rw.length >= 4 && levenshteinDistance(tok, rw) <= 1) {
            return true;
          }
        }
      }
      return false;
    });
  }

  static const Set<String> _genericStopWords = {
    'phong',
    'tro',
    'nha',
    'tim',
    'thue',
    'tai',
    'khu',
    'vuc',
    'gia',
    're',
    'co',
  };

  /// Sinh danh sách gợi ý tìm kiếm (lịch sử, ý định tự nhiên, sửa lỗi, địa điểm, tiện ích).
  /// Chạy hoàn toàn cục bộ trên bộ nhớ, không gọi Firestore hay Gemini API.
  static List<SearchSuggestionItem> buildSuggestions(
    String input, {
    List<String> recentHistory = const [],
    int maxItems = 7,
  }) {
    final trimmed = input.trim();
    final items = <SearchSuggestionItem>[];
    final seenQueries = <String>{};

    void addItem(SearchSuggestionItem item) {
      final key = normalizeVietnamese(item.queryToSubmit);
      if (seenQueries.contains(key)) return;
      seenQueries.add(key);
      items.add(item);
    }

    if (trimmed.isEmpty) {
      for (final h in recentHistory.take(4)) {
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.history,
          title: h,
          subtitle: 'Tìm kiếm gần đây',
          queryToSubmit: h,
        ));
      }
      for (final pop in const [
        'Phòng trọ Hà Đông dưới 3tr có điều hòa',
        'Chung cư mini Cầu Giấy',
        'Phòng trọ Đống Đa giá dưới 3.5tr',
        'Phòng trọ Bình Thạnh có máy giặt',
      ]) {
        if (items.length >= maxItems) break;
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.popular,
          title: pop,
          subtitle: 'Gợi ý phổ biến',
          queryToSubmit: pop,
        ));
      }
      return items.take(maxItems).toList();
    }

    final norm = normalizeVietnamese(trimmed, preserveDecimals: true);
    final parsed = parse(trimmed);

    // 1. Gợi ý hiểu truy vấn tự nhiên (khi có >= 2 tiêu chí, có ràng buộc giá, hoặc có mở rộng viết tắt)
    final intentDimensions = (parsed.hasLocation ? 1 : 0) +
        (parsed.hasPrice ? 1 : 0) +
        (parsed.roomType != null ? 1 : 0) +
        (parsed.amenities.isNotEmpty ? 1 : 0);
    if (parsed.hasStructuredIntent &&
        (intentDimensions >= 2 || parsed.hasPrice || parsed.expandedQuery != norm)) {
      final summary = parsed.summaryLabel();
      if (summary.isNotEmpty) {
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.intentSummary,
          title: 'Tìm theo: $summary',
          subtitle: 'Nhận diện tự động (nhấn để tìm ngay)',
          queryToSubmit: trimmed,
        ));
      }
    }

    // 2. Gợi ý sửa lỗi chính tả ("Có phải bạn muốn tìm...")
    if (parsed.didYouMean != null &&
        normalizeVietnamese(parsed.didYouMean!) != norm) {
      addItem(SearchSuggestionItem(
        kind: SearchSuggestionKind.didYouMean,
        title: 'Có phải bạn muốn tìm: ${parsed.didYouMean}',
        subtitle: 'Sửa lỗi chính tả gợi ý',
        queryToSubmit: parsed.didYouMean!,
      ));
    }

    // 3. Lịch sử khớp từ khóa
    for (final h in recentHistory) {
      if (normalizeVietnamese(h).contains(norm)) {
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.history,
          title: h,
          subtitle: 'Lịch sử tìm kiếm',
          queryToSubmit: h,
        ));
      }
    }

    // 4. Gợi ý địa điểm (Quận/Huyện & Tỉnh/TP)
    final addedLocations = <String>{};
    for (final loc in allLocations) {
      if (items.length >= maxItems) break;
      final fullLabel = '${loc.district}, ${loc.province}';
      if (addedLocations.contains(fullLabel)) continue;
      if (loc.normDistrict.contains(norm) ||
          loc.normProvince.contains(norm) ||
          similarityScore(norm, loc.normDistrict) >= 0.62) {
        addedLocations.add(fullLabel);
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.location,
          title: fullLabel,
          subtitle: 'Khu vực',
          queryToSubmit: loc.district,
        ));
      }
    }

    // 5. Gợi ý loại hình phòng
    const roomTypeCatalog = [
      'Phòng khép kín',
      'Chung cư mini',
      'Studio',
      'Gác lửng',
      'Căn hộ dịch vụ',
      'Ký túc xá cao cấp',
      'Nhà nguyên căn',
    ];
    for (final rt in roomTypeCatalog) {
      if (items.length >= maxItems) break;
      final nrt = normalizeVietnamese(rt);
      if (nrt.contains(norm) ||
          parsed.expandedQuery.contains(nrt) ||
          similarityScore(norm, nrt) >= 0.65) {
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.roomType,
          title: rt,
          subtitle: 'Loại hình phòng',
          queryToSubmit: rt,
        ));
      }
    }

    // 6. Gợi ý tiện ích
    const amenityCatalog = [
      'Điều hòa',
      'Nóng lạnh',
      'Ban công',
      'Máy giặt',
      'Thang máy',
      'Gác lửng',
      'Đầy đủ nội thất',
      'Chỗ để xe',
    ];
    for (final am in amenityCatalog) {
      if (items.length >= maxItems) break;
      final nam = normalizeVietnamese(am);
      if (nam.contains(norm) ||
          parsed.expandedQuery.contains(nam) ||
          similarityScore(norm, nam) >= 0.65) {
        addItem(SearchSuggestionItem(
          kind: SearchSuggestionKind.amenity,
          title: 'Phòng có $am',
          subtitle: 'Tiện ích',
          queryToSubmit: 'Phòng có $am',
        ));
      }
    }

    return items.take(maxItems).toList();
  }
}
