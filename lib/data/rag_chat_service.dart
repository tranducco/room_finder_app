import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../domain/models/room.dart';
import '../domain/models/search_intent.dart';

/// Kết quả trả về sau quy trình RAG 3 bước.
class RagChatResult {
  final String botReply;
  final List<String> suggestedRoomIds;
  final List<Room> topRooms;
  final UserSearchIntent intent;

  const RagChatResult({
    required this.botReply,
    required this.suggestedRoomIds,
    required this.topRooms,
    required this.intent,
  });
}

/// Dịch vụ RAG (Retrieval-Augmented Generation) chuẩn cho Chatbot AI Trọ Tốt.
///
/// Kiến trúc 3 bước tối ưu Context Window:
/// - Bước 1: Trích xuất ý định (Intent Extraction) từ câu hỏi thành JSON có cấu trúc.
/// - Bước 2: Truy vấn Firestore collection `rooms` và xếp hạng để chỉ lấy TOP 5 phòng tốt nhất.
/// - Bước 3: Inject gọn 5 phòng này vào System Prompt để sinh câu trả lời tự nhiên, thân thiện.
class RagChatService {
  final FirebaseFirestore? _customFirestore;

  RagChatService({FirebaseFirestore? firestore}) : _customFirestore = firestore;

  FirebaseFirestore get _firestore => _customFirestore ?? FirebaseFirestore.instance;

  static const String _envPaymentApiUrl = String.fromEnvironment('PAYMENT_API_URL');

  String get _backendBaseUrl {
    if (_envPaymentApiUrl.isNotEmpty) return _envPaymentApiUrl;
    return AppConstants.defaultBackendApiUrl;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // MODEL NORMALIZATION & AUTO-FALLBACK
  // ─────────────────────────────────────────────────────────────────────────

  /// Chuẩn hóa tên model Gemini:
  /// - Mặc định sử dụng alias ổn định: "gemini-flash-latest".
  /// - Giữ nguyên các dòng hợp lệ: "gemini-flash-latest", "gemini-flash-lite-latest",
  ///   "gemini-3.8-flash", "gemini-3.6-flash", "gemini-3.5-flash",
  ///   "gemini-3.5-flash-lite", "gemini-2.5-flash", "gemini-2.5-flash-lite".
  /// - Tự động chuyển các model cũ đã ngừng hoạt động (1.5 / 2.0) sang "gemini-flash-latest".
  static String normalizeModelName(String? rawModel) {
    if (rawModel == null || rawModel.trim().isEmpty) {
      return 'gemini-flash-latest';
    }
    final s = rawModel.trim().toLowerCase();
    if (s.contains('flash-lite-latest') ||
        (s.contains('latest') && s.contains('lite')) ||
        s.contains('3.1')) {
      return 'gemini-flash-lite-latest';
    }
    if (s == 'gemini-flash-latest' ||
        s == 'latest' ||
        s == 'flash' ||
        s == 'gemini-flash') {
      return 'gemini-flash-latest';
    }
    if (s.contains('3.8')) {
      return 'gemini-3.8-flash';
    }
    if (s.contains('3.6')) {
      return 'gemini-3.6-flash';
    }
    if (s.contains('3.5')) {
      if (s.contains('lite')) return 'gemini-3.5-flash-lite';
      return 'gemini-3.5-flash';
    }
    if (s.contains('2.5')) {
      if (s.contains('lite')) return 'gemini-2.5-flash-lite';
      return 'gemini-2.5-flash';
    }
    if (s.startsWith('gemini-')) {
      // Các model cũ đã ngừng hỗ trợ (1.5 / 2.0) -> tự động ánh xạ sang gemini-flash-latest
      if (s.contains('1.5') || s.contains('2.0')) {
        return 'gemini-flash-latest';
      }
      return s;
    }
    return 'gemini-flash-latest';
  }

  // ===========================================================================
  // BƯỚC 1: TRÍCH XUẤT Ý ĐỊNH NGƯỜI DÙNG (STRUCTURED INTENT EXTRACTION)
  // ===========================================================================

  /// Phân tích câu hỏi để trích xuất các tiêu chí tìm phòng dưới dạng JSON.
  /// Tối ưu tốc độ:
  /// - Phân tích cục bộ theo bộ quy tắc (không gọi LLM, 0 Token) cho các mẫu câu tìm phòng rõ ý định.
  /// - Chỉ gọi Gemini Proxy phía server khi câu hỏi mơ hồ và có [idToken] hợp lệ.
  Future<UserSearchIntent> extractIntent({
    required String userMessage,
    String? idToken,
    String modelName = 'gemini-flash-latest',
  }) async {
    // 1. Phân tích ngữ nghĩa cục bộ theo bộ quy tắc (không gọi LLM)
    final localIntent = _extractIntentFallback(userMessage);

    // Nếu đã phát hiện rõ tiêu chí (Quận, Giá, Tiện nghi, Loại phòng)
    // hoặc là câu chào hỏi / hỏi thủ tục FAQ -> Trả về ngay lập tức để tiết kiệm thời gian!
    if (localIntent.district != null ||
        localIntent.maxPrice != null ||
        localIntent.amenities.isNotEmpty ||
        localIntent.roomType != null ||
        !localIntent.isRoomSearchQuery) {
      return localIntent;
    }

    final cleanToken = (idToken ?? '').trim();
    if (cleanToken.isEmpty) {
      return localIntent;
    }

    // 2. Dự phòng: Câu hỏi quá phức tạp, gọi Gemini Proxy phía server với timeout ngắn
    try {
      final result = await _callExtractIntentViaProxy(
        userMessage: userMessage,
        idToken: cleanToken,
        modelName: normalizeModelName(modelName),
      ).timeout(const Duration(seconds: 6));
      if (result != null) {
        return result;
      }
    } catch (_) {}

    return localIntent;
  }

  Future<UserSearchIntent?> _callExtractIntentViaProxy({
    required String userMessage,
    required String idToken,
    required String modelName,
  }) async {
    const intentSystemInstruction =
        'Bạn là bộ phân tích ý định (Intent Extractor) cho ứng dụng tìm phòng trọ Trọ Tốt tại Hà Nội. '
        'Hãy phân tích câu hỏi của người dùng và trả về DUY NHẤT một JSON object hợp lệ với các trường: '
        '{"isRoomSearchQuery": boolean, "maxPrice": number|null, "district": string|null, '
        '"roomType": string|null, "amenities": string[]}. '
        'Không thêm markdown hay text giải thích.';

    final response = await http.post(
      Uri.parse('$_backendBaseUrl/aiChatProxy'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
      body: jsonEncode({
        'mode': 'intent',
        'modelName': modelName,
        'temperature': 0.1,
        'systemInstruction': intentSystemInstruction,
        'userMessage': 'Phân tích câu nói sau của người dùng: "$userMessage"',
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final rawText = (body['text'] as String? ?? '').trim();
    if (rawText.isEmpty) {
      return null;
    }

    String cleanedJson = rawText;
    if (cleanedJson.startsWith('```json')) {
      cleanedJson = cleanedJson.replaceFirst('```json', '');
    } else if (cleanedJson.startsWith('```')) {
      cleanedJson = cleanedJson.replaceFirst('```', '');
    }
    if (cleanedJson.endsWith('```')) {
      cleanedJson = cleanedJson.substring(0, cleanedJson.length - 3);
    }
    cleanedJson = cleanedJson.trim();

    final Map<String, dynamic> decoded = jsonDecode(cleanedJson) as Map<String, dynamic>;
    return UserSearchIntent.fromJson(decoded);
  }

  /// Bộ trích xuất ý định cục bộ theo bộ quy tắc (không gọi LLM, 0 Token) hỗ trợ khu vực Hà Nội và 15 tỉnh/TP.
  UserSearchIntent _extractIntentFallback(String message) {
    final lower = message.toLowerCase().trim();

    // 0. Phát hiện các câu chào hỏi hoặc hỏi thủ tục (không phải tìm phòng)
    final isGreeting = lower == 'chào' ||
        lower == 'alo' ||
        lower == 'hi' ||
        lower == 'hello' ||
        lower.startsWith('xin chào') ||
        lower.startsWith('chào bạn') ||
        lower.startsWith('bạn là ai') ||
        lower.startsWith('bot ơi');

    final isFaqQuery = lower.contains('hợp đồng') ||
        lower.contains('tiền cọc') ||
        lower.contains('đặt cọc') ||
        lower.contains('đóng cọc') ||
        lower.contains('quy định') ||
        lower.contains('giá điện') ||
        lower.contains('giá nước') ||
        lower.contains('tiền nước') ||
        lower.contains('tiền điện') ||
        lower.contains('tiền mạng') ||
        lower.contains('phí dịch vụ') ||
        lower.contains('phí gửi xe') ||
        lower.contains('vệ sinh') ||
        lower.contains('thủ tục') ||
        lower.contains('kiểm tra') ||
        lower.contains('kinh nghiệm') ||
        lower.contains('lưu ý') ||
        lower.contains('chú ý') ||
        lower.contains('cần xem gì') ||
        lower.contains('xem phòng cần') ||
        lower.contains('lừa đảo') ||
        lower.contains('tránh lừa') ||
        lower.contains('tạm trú') ||
        lower.contains('giấy tờ') ||
        lower.contains('cách đặt lịch') ||
        lower.contains('gói vip') ||
        lower.contains('cách đăng tin');

    // 1. Nhận diện quận/huyện trước -> ánh xạ trường ĐH -> tỉnh/thành phố toàn quốc
    final districtAliases = <String, String>{
      // Quận/Huyện Hà Nội
      'cầu giấy': 'Cầu Giấy',
      'đống đa': 'Đống Đa',
      'thanh xuân': 'Thanh Xuân',
      'ba đình': 'Ba Đình',
      'hai bà trưng': 'Hai Bà Trưng',
      'hoàn kiếm': 'Hoàn Kiếm',
      'nam từ liêm': 'Nam Từ Liêm',
      'bắc từ liêm': 'Bắc Từ Liêm',
      'hoàng mai': 'Hoàng Mai',
      'hà đông': 'Hà Đông',
      'tây hồ': 'Tây Hồ',
      'long biên': 'Long Biên',
      'gia lâm': 'Gia Lâm',
      'hoài đức': 'Hoài Đức',
      'thanh trì': 'Thanh Trì',
      // Quận/Thành phố thuộc tỉnh tiêu biểu
      'thủ đức': 'Thủ Đức',
      'bình thạnh': 'Bình Thạnh',
      'gò vấp': 'Gò Vấp',
      'tân bình': 'Tân Bình',
      'phú nhuận': 'Phú Nhuận',
      'quận 10': 'Quận 10',
      'quận 1': 'Quận 1',
      'quận 3': 'Quận 3',
      'quận 7': 'Quận 7',
      'hải châu': 'Hải Châu',
      'sơn trà': 'Sơn Trà',
      'ngũ hành sơn': 'Ngũ Hành Sơn',
      'liên chiểu': 'Liên Chiểu',
      'tp. huế': 'TP. Huế',
      'tp. vinh': 'TP. Vinh',
      'tp vinh': 'TP. Vinh',
      'cửa lò': 'Cửa Lò',
      'ninh kiều': 'Ninh Kiều',
      'thủ dầu một': 'Thủ Dầu Một',
      'dĩ an': 'Dĩ An',
      'thuận an': 'Thuận An',
      'biên hòa': 'Biên Hòa',
      'nha trang': 'Nha Trang',
      'đà lạt': 'Đà Lạt',
      'hạ long': 'Hạ Long',
    };
    final provinceAliases = <String, String>{
      'tp. hồ chí minh': 'TP. Hồ Chí Minh',
      'tp hồ chí minh': 'TP. Hồ Chí Minh',
      'hồ chí minh': 'TP. Hồ Chí Minh',
      'tphcm': 'TP. Hồ Chí Minh',
      'sài gòn': 'TP. Hồ Chí Minh',
      'đà nẵng': 'Đà Nẵng',
      'thừa thiên huế': 'Thừa Thiên Huế',
      'huế': 'Huế',
      'nghệ an': 'Nghệ An',
      'hải phòng': 'Hải Phòng',
      'cần thơ': 'Cần Thơ',
      'bình dương': 'Bình Dương',
      'đồng nai': 'Đồng Nai',
      'khánh hòa': 'Khánh Hòa',
      'lâm đồng': 'Lâm Đồng',
      'quảng ninh': 'Quảng Ninh',
      'thanh hóa': 'Thanh Hóa',
      'bắc ninh': 'Bắc Ninh',
      'thái nguyên': 'Thái Nguyên',
      'hà nội': 'Hà Nội',
    };
    String? matchedDistrict;

    for (final entry in districtAliases.entries) {
      if (lower.contains(entry.key)) {
        matchedDistrict = entry.value;
        break;
      }
    }

    // Ánh xạ địa danh đại học phổ biến tại Hà Nội nếu chưa tìm thấy quận
    if (matchedDistrict == null) {
      if (lower.contains('thủy lợi') || lower.contains('công đoàn') || lower.contains('ngoại thương') || lower.contains('ngoại giao') || lower.contains('luật hà nội') || lower.contains('ngân hàng') || lower.contains('hvnh') || lower.contains('y hà nội')) {
        matchedDistrict = 'Đống Đa';
      } else if (lower.contains('bách khoa') || lower.contains('kinh tế quốc dân') || lower.contains('ktqd') || lower.contains('xây dựng')) {
        matchedDistrict = 'Hai Bà Trưng';
      } else if (lower.contains('quốc gia') || lower.contains('đhqg') || lower.contains('sư phạm') || lower.contains('báo chí') || lower.contains('thương mại')) {
        matchedDistrict = 'Cầu Giấy';
      } else if (lower.contains('kiến trúc') || lower.contains('bưu chính') || lower.contains('ptit') || lower.contains('đh hà nội')) {
        matchedDistrict = 'Hà Đông';
      } else if (lower.contains('mỏ địa chất') || lower.contains('tài chính')) {
        matchedDistrict = 'Bắc Từ Liêm';
      }
    }

    // Nếu vẫn chưa khớp quận/trường ĐH thì đối chiếu tên Tỉnh/Thành phố toàn quốc
    if (matchedDistrict == null) {
      for (final entry in provinceAliases.entries) {
        if (lower.contains(entry.key)) {
          matchedDistrict = entry.value;
          break;
        }
      }
    }

    // 2. Nhận diện ngân sách tối đa (Hỗ trợ 3.5tr, 3tr5, 3 triệu, 3000k...)
    double? maxPrice;
    final complexPriceRegex = RegExp(r'(\d+)\s*(tr|triệu)\s*(\d+)', caseSensitive: false);
    final complexMatch = complexPriceRegex.firstMatch(lower);

    if (complexMatch != null) {
      final whole = double.tryParse(complexMatch.group(1) ?? '0') ?? 0;
      final frac = double.tryParse(complexMatch.group(3) ?? '0') ?? 0;
      maxPrice = (whole * 1000000) + (frac * 100000);
    } else {
      final priceRegex = RegExp(r'(\d+([.,]\d+)?)\s*(triệu|tr|k|nghìn)', caseSensitive: false);
      final match = priceRegex.firstMatch(lower);
      if (match != null) {
        final numStr = match.group(1)!.replaceAll(',', '.');
        final val = double.tryParse(numStr);
        final unit = match.group(3)!.toLowerCase();
        if (val != null) {
          if (unit == 'triệu' || unit == 'tr') {
            maxPrice = val * 1000000;
          } else if (unit == 'k' || unit == 'nghìn') {
            final parsedK = val * 1000;
            // Bỏ qua các khoản phí nhỏ (như 100k tiền nước, 4k tiền điện) để không nhầm với giá thuê phòng
            if (parsedK >= 500000) {
              maxPrice = parsedK;
            }
          }
        }
      }
    }

    // Phân biệt "dưới X triệu" (nghiêm ngặt <) với "không quá / tối đa / tầm X triệu" (<=)
    final isStrictMaxPrice = maxPrice != null &&
        RegExp(r'(dưới|nhỏ hơn|ít hơn|thấp hơn|<)\s*\d', caseSensitive: false).hasMatch(lower) &&
        !RegExp(r'(không quá|tối đa|trở xuống|<=)', caseSensitive: false).hasMatch(lower);

    // 3. Nhận diện loại hình phòng
    String? matchedRoomType;
    if (lower.contains('chung cư mini') || lower.contains('ccmn')) {
      matchedRoomType = 'Chung cư mini';
    } else if (lower.contains('studio')) {
      matchedRoomType = 'Studio';
    } else if (lower.contains('khép kín')) {
      matchedRoomType = 'Phòng khép kín';
    } else if (lower.contains('căn hộ')) {
      matchedRoomType = 'Căn hộ';
    } else if (lower.contains('ký túc xá') || lower.contains('ktx')) {
      matchedRoomType = 'Ký túc xá';
    } else if (lower.contains('homestay')) {
      matchedRoomType = 'Homestay';
    }

    // 4. Nhận diện tiện ích
    final List<String> amenities = [];
    if (lower.contains('điều hòa') || lower.contains('máy lạnh')) amenities.add('Điều hòa');
    if (lower.contains('nóng lạnh') || lower.contains('bình nóng lạnh')) amenities.add('Nóng lạnh');
    if (lower.contains('ban công')) amenities.add('Ban công');
    if (lower.contains('máy giặt')) amenities.add('Máy giặt');
    if (lower.contains('thang máy')) amenities.add('Thang máy');
    if (lower.contains('tủ lạnh')) amenities.add('Tủ lạnh');
    if (lower.contains('gác lửng') || lower.contains('gác xép')) amenities.add('Gác lửng');
    if (lower.contains('khép kín')) amenities.add('Khép kín');
    if (lower.contains('nội thất') || lower.contains('full đồ')) amenities.add('Đầy đủ nội thất');
    if (lower.contains('bếp') || lower.contains('nấu ăn')) amenities.add('Bếp nấu');
    if (lower.contains('để xe')) amenities.add('Chỗ để xe');
    if (lower.contains('wifi') || lower.contains('mạng')) amenities.add('Wifi');

    final bool isSearch = !isGreeting &&
        !isFaqQuery &&
        (matchedDistrict != null ||
            maxPrice != null ||
            matchedRoomType != null ||
            amenities.isNotEmpty ||
            lower.contains('tìm phòng') ||
            lower.contains('thuê phòng') ||
            lower.contains('có phòng') ||
            lower.contains('còn phòng') ||
            lower.contains('giá phòng') ||
            lower.contains('ở đâu') ||
            lower.contains('gợi ý phòng') ||
            lower.contains('phòng'));

    return UserSearchIntent(
      maxPrice: maxPrice,
      isStrictMaxPrice: isStrictMaxPrice,
      district: matchedDistrict,
      roomType: matchedRoomType,
      amenities: amenities,
      isRoomSearchQuery: isSearch,
    );
  }

  // ===========================================================================
  // BƯỚC 2: TRUY VẤN CSDL VÀ LỌC TOP 5 PHÒNG KHỚP NHẤT (DATABASE RETRIEVAL)
  // ===========================================================================

  // Bộ nhớ đệm (In-memory Cache) danh sách phòng khả dụng (TTL 5 phút),
  // tách riêng cache tổng quát và cache theo từng khu vực để không bị nhiễu khi đổi quận/tỉnh.
  static const Duration _roomsCacheTtl = Duration(minutes: 5);
  static List<Room>? _cachedAvailableRooms;
  static DateTime? _lastRoomsCacheTime;
  static final Map<String, List<Room>> _cachedDistrictRooms = {};
  static final Map<String, DateTime> _lastDistrictCacheTimes = {};

  /// Xóa cache phòng để tải mới dữ liệu khi người dùng đăng bài mới
  static void clearRoomsCache() {
    _cachedAvailableRooms = null;
    _lastRoomsCacheTime = null;
    _cachedDistrictRooms.clear();
    _lastDistrictCacheTimes.clear();
  }

  /// Truy vấn Firestore collection `rooms` (`status == 'available'`).
  /// Áp dụng thuật toán tính điểm tương đồng (Relevance Scoring) để chọn ra TOP 5 phòng tối ưu nhất.
  Future<List<Room>> retrieveTopRooms(UserSearchIntent intent) async {
    // Nếu không phải câu hỏi tìm kiếm phòng trọ (hỏi chào hỏi, FAQ thủ tục),
    // không cần lấy phòng nào -> Tiết kiệm token inject!
    if (!intent.isRoomSearchQuery) {
      return [];
    }

    try {
      final now = DateTime.now();
      List<Room> allAvailableRooms;
      final districtKey = intent.district?.trim();

      if (districtKey != null && districtKey.isNotEmpty) {
        final cacheKey = districtKey.toLowerCase();
        final cachedAt = _lastDistrictCacheTimes[cacheKey];
        if (_cachedDistrictRooms.containsKey(cacheKey) &&
            cachedAt != null &&
            now.difference(cachedAt) < _roomsCacheTtl) {
          allAvailableRooms = _cachedDistrictRooms[cacheKey]!;
        } else {
          // Truy vấn trực tiếp theo quận (chỉ tải tối đa 40 phòng thay vì 1.500 phòng)
          final districtSnap = await _firestore
              .collection('rooms')
              .where('status', isEqualTo: 'available')
              .where('district', isEqualTo: districtKey)
              .limit(40)
              .get();

          if (districtSnap.docs.isNotEmpty) {
            allAvailableRooms = districtSnap.docs
                .map((doc) => Room.fromMap(doc.data(), doc.id))
                .toList();
            _cachedDistrictRooms[cacheKey] = allAvailableRooms;
            _lastDistrictCacheTimes[cacheKey] = now;
          } else if (_cachedAvailableRooms != null &&
              _lastRoomsCacheTime != null &&
              now.difference(_lastRoomsCacheTime!) < _roomsCacheTtl) {
            allAvailableRooms = _cachedAvailableRooms!;
          } else {
            // Fallback nếu tên quận/tỉnh lưu khác định dạng (VD: "Quận Cầu Giấy" hoặc tìm theo tỉnh)
            final fallbackSnap = await _firestore
                .collection('rooms')
                .where('status', isEqualTo: 'available')
                .limit(120)
                .get();
            allAvailableRooms = fallbackSnap.docs
                .map((doc) => Room.fromMap(doc.data(), doc.id))
                .toList();
            _cachedAvailableRooms = allAvailableRooms;
            _lastRoomsCacheTime = now;
          }
        }
      } else if (_cachedAvailableRooms != null &&
          _lastRoomsCacheTime != null &&
          now.difference(_lastRoomsCacheTime!) < _roomsCacheTtl) {
        allAvailableRooms = _cachedAvailableRooms!;
      } else {
        // Không chỉ định quận -> tải tối đa 120 phòng khả dụng và cache 5 phút
        final snapshot = await _firestore
            .collection('rooms')
            .where('status', isEqualTo: 'available')
            .limit(120)
            .get();

        if (snapshot.docs.isEmpty) {
          return [];
        }

        allAvailableRooms = snapshot.docs
            .map((doc) => Room.fromMap(doc.data(), doc.id))
            .toList();

        _cachedAvailableRooms = allAvailableRooms;
        _lastRoomsCacheTime = now;
      }

      return rankRoomsForIntent(allAvailableRooms, intent);
    } catch (_) {
      return [];
    }
  }

  /// Thuật toán chấm điểm & xếp hạng TOP 5 phòng phù hợp nhất từ danh sách ứng viên.
  List<Room> rankRoomsForIntent(
    List<Room> allAvailableRooms,
    UserSearchIntent intent,
  ) {
    if (!intent.isRoomSearchQuery || allAvailableRooms.isEmpty) {
      return [];
    }

    // Chấm điểm tương đồng cho từng phòng dựa trên các tiêu chí trích xuất
    final scoredRooms = <_ScoredRoom>[];

    for (final room in allAvailableRooms) {
      double score = 0.0;

      // Chuẩn hóa giá của phòng về đơn vị VNĐ để so sánh
      final roomPriceVnd = room.price < 1000 ? room.price * 1000000 : room.price;

      // Tiêu chí 1: Khớp quận / tỉnh thành (Bắt buộc khớp nếu người dùng chỉ định khu vực)
      if (intent.district != null && intent.district!.isNotEmpty) {
        final targetDist = intent.district!.toLowerCase().trim();
        final roomDist = room.district.toLowerCase();
        final roomProv = room.province.toLowerCase();
        final roomAddr = room.address.toLowerCase();

        final matchesDist =
            roomDist.contains(targetDist) || targetDist.contains(roomDist) && roomDist.isNotEmpty;
        final matchesProv =
            roomProv.contains(targetDist) || targetDist.contains(roomProv) && roomProv.isNotEmpty;
        final matchesAddr = roomAddr.contains(targetDist);

        if (matchesDist || matchesProv) {
          score += 40.0;
        } else if (matchesAddr) {
          score += 30.0;
        } else {
          // Không khớp khu vực người dùng yêu cầu -> loại bỏ để không gợi ý nhầm quận/tỉnh khác
          continue;
        }
      } else {
        // Người dùng không nêu quận cụ thể -> chia đều cơ hội
        score += 15.0;
      }

      // Tiêu chí 2: Khớp ngân sách tối đa (Điều kiện lọc cứng - không tự ý nới ngân sách)
      if (intent.maxPrice != null && intent.maxPrice! > 0) {
        final fitsBudget = intent.isStrictMaxPrice
            ? roomPriceVnd < intent.maxPrice!
            : roomPriceVnd <= intent.maxPrice!;
        if (!fitsBudget) {
          continue;
        }
        score += 30.0;
      } else {
        score += 10.0;
      }

      // Tiêu chí 3: Khớp tiện nghi (Trọng số 20 điểm)
      if (intent.amenities.isNotEmpty) {
        int matchAmenityCount = 0;
        for (final am in intent.amenities) {
          final target = am.toLowerCase();
          final hasMatch = room.amenities.any(
            (a) => a.toLowerCase().contains(target) || target.contains(a.toLowerCase()),
          );
          if (hasMatch) matchAmenityCount++;
        }
        final matchRatio = matchAmenityCount / intent.amenities.length;
        score += matchRatio * 20.0;
      } else {
        score += 10.0;
      }

      // Tiêu chí 4: Khớp loại hình phòng (Trọng số 10 điểm)
      if (intent.roomType != null && intent.roomType!.isNotEmpty) {
        final targetType = intent.roomType!.toLowerCase();
        final rType = room.roomType.toLowerCase();
        if (rType.contains(targetType) || targetType.contains(rType)) {
          score += 10.0;
        }
      }

      // Thưởng nhẹ cho phòng có đánh giá sao cao (0 - 5 điểm)
      score += (room.averageRating / 5.0) * 5.0;

      scoredRooms.add(_ScoredRoom(room: room, score: score));
    }

    // Sắp xếp điểm giảm dần và chỉ lấy TOP 5 phòng cao nhất
    scoredRooms.sort((a, b) => b.score.compareTo(a.score));

    // Lọc các phòng có điểm phù hợp > 20
    final topList = scoredRooms
        .where((sr) => sr.score > 20.0)
        .take(5)
        .map((sr) => sr.room)
        .toList();

    // Chỉ fallback cùng quận khi người dùng KHÔNG giới hạn ngân sách (tránh đưa phòng vượt giá vào kết quả)
    if (topList.isEmpty && intent.district != null && intent.maxPrice == null) {
      final sameDistrict = allAvailableRooms
          .where((r) => r.district.toLowerCase().contains(intent.district!.toLowerCase()))
          .take(3)
          .toList();
      if (sameDistrict.isNotEmpty) return sameDistrict;
    }

    return topList;
  }

  // ===========================================================================
  // BƯỚC 3: INJECT VÀO PROMPT VÀ SINH CÂU TRẢ LỜI (GENERATION)
  // ===========================================================================

  /// Định dạng ngắn gọn danh sách 5 phòng trọ thành đoạn text ngữ cảnh để inject vào System Prompt.
  /// Giúp giảm tới 90% số lượng token so với việc inject toàn bộ CSDL.
  String formatRoomsContext(List<Room> rooms) {
    if (rooms.isEmpty) {
      return 'KẾT QUẢ TÌM KIẾM TRONG HỆ THỐNG: Hiện tại KHÔNG TÌM THẤY phòng nào phù hợp 100% với các tiêu chí người dùng đưa ra.';
    }

    final buf = StringBuffer();
    buf.writeln('DANH SÁCH ${rooms.length} PHÒNG PHÙ HỢP NHẤT TÌM THẤY TỪ HỆ THỐNG TROTOT:');
    for (int i = 0; i < rooms.length; i++) {
      final r = rooms[i];
      final priceDisplay = r.price >= 1000000
          ? '${(r.price / 1000000).toStringAsFixed(1)} triệu'
          : '${r.price} triệu';

      buf.writeln('${i + 1}. [MÃ: ${r.roomId}] "${r.title}"');
      buf.writeln('   - Giá: $priceDisplay/tháng | Diện tích: ${r.area}m²');
      buf.writeln('   - Địa chỉ: ${r.address} (Quận: ${r.district})');
      buf.writeln('   - Loại phòng: ${r.roomType.isNotEmpty ? r.roomType : "Phòng trọ"}');
      if (r.deposit > 0 || r.electricityPrice > 0 || r.waterPrice > 0) {
        final costs = <String>[];
        if (r.deposit > 0) {
          costs.add(
            'Cọc: ${r.deposit >= 1000000 ? "${(r.deposit / 1000000).toStringAsFixed(1)}tr" : "${r.deposit.toStringAsFixed(0)}đ"}',
          );
        }
        if (r.electricityPrice > 0) {
          costs.add('Điện: ${r.electricityPrice.toStringAsFixed(0)}đ/kWh');
        }
        if (r.waterPrice > 0) {
          costs.add('Nước: ${r.waterPrice.toStringAsFixed(0)}đ/m³');
        }
        buf.writeln('   - Chi phí: ${costs.join(" | ")}');
      }
      if (r.amenities.isNotEmpty) {
        buf.writeln('   - Tiện nghi: ${r.amenities.join(", ")}');
      }
      if (r.averageRating > 0) {
        buf.writeln('   - Đánh giá: ${r.averageRating}/5⭐ (${r.totalReviews} lượt)');
      }
    }
    return buf.toString();
  }

  /// Thực hiện quy trình RAG hoàn chỉnh:
  /// Bước 1 (Intent) -> Bước 2 (Retrieval Top 5) -> Bước 3 (Sinh câu trả lời qua Server Proxy)
  Future<RagChatResult> executeRagChat({
    required String userMessage,
    String? idToken,
    required String botName,
    required String systemPrompt,
    required List<Map<String, dynamic>> faqs,
    required List<Map<String, String>> chatHistory,
    String modelName = 'gemini-flash-latest',
    double temperature = 0.5,
  }) async {
    final cleanToken = (idToken ?? '').trim();
    final normalized = normalizeModelName(modelName);

    // ── BƯỚC 1: Trích xuất tiêu chí (Structured Extraction) ──────────────────
    final intent = await extractIntent(
      userMessage: userMessage,
      idToken: cleanToken,
      modelName: normalized,
    );

    // ── BƯỚC 2: Truy vấn CSDL để lấy TOP 5 phòng phù hợp ───────────────────
    final topRooms = await retrieveTopRooms(intent);

    // ── BƯỚC 3: Xây dựng System Prompt với Context tối ưu ───────────────────
    final roomsContext = formatRoomsContext(topRooms);

    final StringBuffer faqsContext = StringBuffer();
    if (faqs.isNotEmpty) {
      faqsContext.writeln('CÂU HỎI THƯỜNG GẶP (FAQ) & GIẢI ĐÁP:');
      for (var f in faqs) {
        faqsContext.writeln('- Q: ${f['question']}');
        faqsContext.writeln('  A: ${f['answer']}');
      }
    }

    final fullInstruction = '''
$systemPrompt

Tên của bạn: $botName.
Bạn là trợ lý ảo bất động sản chuyên nghiệp của nền tảng Trọ Tốt.
Hãy trả lời lịch sự, thân thiện, súc tích bằng tiếng Việt tự nhiên.

$faqsContext

$roomsContext

QUY TẮC PHẢN HỒI QUAN TRỌNG:
1. Khi người dùng muốn tìm phòng:
   - Dựa vào DANH SÁCH PHÒNG PHÙ HỢP ở trên để tư vấn các căn tốt nhất.
   - BẮT BUỘC: Khi nhắc tới hoặc gợi ý bất kỳ phòng nào, PHẢI đính kèm mã phòng theo đúng cú pháp: [ROOM_ID: <Mã_phòng>]. Ví dụ: "Căn phòng này rất thoáng: [ROOM_ID: ${topRooms.isNotEmpty ? topRooms.first.roomId : 'room_01'}]".
2. Trường hợp KHÔNG CÓ PHÒNG PHÙ HỢP:
   - Hãy giải thích lịch sự, nhẹ nhàng rằng hiện chưa có phòng trùng khớp hoàn toàn các tiêu chí trên hệ thống.
   - Gợi ý người dùng mở rộng khu vực tìm kiếm sang quận lân cận hoặc nâng ngân sách một chút để có thêm lựa chọn.
3. Nếu người dùng chỉ chào hỏi hoặc hỏi thủ tục, chi phí sinh hoạt (đặt cọc, hợp đồng, tiền điện nước, giấy tờ):
   - Trả lời dựa trên thông tin FAQ hoặc kinh nghiệm thuê trọ chuẩn xác, không tự ý bịa đặt và không gán ghép phòng không liên quan.
4. Quy tắc trình bày chuyên nghiệp:
   - Mở đầu trực tiếp vào nội dung tư vấn, KHÔNG tự xưng hay lặp lại tiền tố kiểu "🤖 Trợ lý ảo:" hay "Trợ lý Trọ Tốt:".
   - Trình bày ngắn gọn, rõ ràng theo đoạn hoặc gạch đầu dòng; chỉ in đậm thật tiết chế những từ khóa hoặc con số quan trọng nhất.
''';

    String botResponseText = '';
    final List<String> suggestedRoomIds = [];

    // Gọi Gemini Proxy phía Server (API Key được bảo vệ hoàn toàn trên Server)
    if (cleanToken.isNotEmpty) {
      try {
        final response = await http
            .post(
              Uri.parse('$_backendBaseUrl/aiChatProxy'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $cleanToken',
              },
              body: jsonEncode({
                'userMessage': userMessage,
                'systemInstruction': fullInstruction,
                'history': chatHistory,
                'modelName': normalized,
                'temperature': temperature,
                'mode': 'chat',
              }),
            )
            .timeout(const Duration(seconds: 24));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
          final text = (body['text'] as String? ?? '').trim();
          if (text.isNotEmpty) {
            botResponseText = text;
          }
        }
      } catch (_) {
        // Fallback offline bên dưới nếu server không phản hồi hoặc chưa cấu hình key
      }
    }

    if (botResponseText.isEmpty) {
      botResponseText = _generateSmartOfflineResponse(
        userMessage: userMessage,
        botName: botName,
        topRooms: topRooms,
        faqs: faqs,
        intent: intent,
      );
    }

    // Trích xuất mã [ROOM_ID: ...] từ câu trả lời của bot (chỉ nhận các phòng nằm trong topRooms hợp lệ)
    final validIds = topRooms.map((r) => r.roomId).toSet();
    final regExp = RegExp(r'\[ROOM_ID:\s*([a-zA-Z0-9_\-]+)\]');
    final matches = regExp.allMatches(botResponseText);
    for (var m in matches) {
      final rId = m.group(1);
      if (rId != null &&
          validIds.contains(rId) &&
          !suggestedRoomIds.contains(rId)) {
        suggestedRoomIds.add(rId);
      }
    }

    // Nếu bot quên gắn mã ROOM_ID nhưng topRooms có sẵn, tự động bổ sung danh sách ID gợi ý
    if (suggestedRoomIds.isEmpty && topRooms.isNotEmpty && intent.isRoomSearchQuery) {
      suggestedRoomIds.addAll(topRooms.take(2).map((r) => r.roomId));
    }

    // Làm sạch tag [ROOM_ID: ...] / [MÃ: ...] (kể cả khi LLM chèn địa chỉ/dấu cách hoặc bọc **) và tiền tố thừa
    var cleanedReply = botResponseText
        .replaceAll(
          RegExp(
            r'^[ \t]*(?:👉[ \t]*)?(?:Xem chi tiết(?: ngay)?:[ \t]*)?(?:\*{1,2}|_{1,2})?\[(?:ROOM_ID|MÃ)\s*:\s*[^\]]+\](?:\*{1,2}|_{1,2})?[ \t]*$',
            multiLine: true,
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'(?:\*{1,2}|_{1,2})?\s*\[(?:ROOM_ID|MÃ)\s*:\s*[^\]]+\]\s*(?:\*{1,2}|_{1,2})?',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'(?<=[^\s])[ \t]{2,}'), ' ')
        .replaceAll(RegExp(r' ([.,;:?!])'), r'$1')
        .replaceFirst(
          RegExp(
            r'^\s*(?:🤖\s*)?(?:\*{1,2}|_{1,2})?(?:Trợ lý(?:\s+ảo)?(?:\s+(?:Trọ Tốt|TroTot(?:\s+AI)?))?|TroTot AI)\s*:\s*(?:\*{1,2}|_{1,2})?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    if (cleanedReply.isEmpty) {
      cleanedReply = botResponseText.trim();
    }

    return RagChatResult(
      botReply: cleanedReply,
      suggestedRoomIds: suggestedRoomIds,
      topRooms: topRooms,
      intent: intent,
    );
  }

  /// Sinh phản hồi offline chuẩn xác (dùng cho fallback và kiểm thử chống ảo giác).
  String buildOfflineResponse({
    required String userMessage,
    required String botName,
    required List<Room> topRooms,
    required List<Map<String, dynamic>> faqs,
    required UserSearchIntent intent,
  }) =>
      _generateSmartOfflineResponse(
        userMessage: userMessage,
        botName: botName,
        topRooms: topRooms,
        faqs: faqs,
        intent: intent,
      );

  /// Bộ sinh phản hồi Offline dự phòng thông minh (Đảm bảo demo đồ án không bao giờ lỗi)
  String _generateSmartOfflineResponse({
    required String userMessage,
    required String botName,
    required List<Room> topRooms,
    required List<Map<String, dynamic>> faqs,
    required UserSearchIntent intent,
  }) {
    final lower = userMessage.toLowerCase().trim();

    // 1. Khớp FAQ (ưu tiên khớp trực tiếp, sau đó chấm điểm trùng từ khóa ý nghĩa)
    for (var f in faqs) {
      final q = (f['question'] as String? ?? '').toLowerCase().trim();
      if (q.isNotEmpty && (lower.contains(q) || q.contains(lower))) {
        return '${f['answer']}';
      }
    }
    if (faqs.isNotEmpty) {
      const stopWords = {
        'là', 'gì', 'có', 'không', 'và', 'của', 'cho', 'khi', 'tại', 'ở',
        'đi', 'cần', 'nên', 'thế', 'nào', 'bao', 'nhiêu', 'những', 'các',
        'một', 'được', 'với', 'trong', 'ra', 'sao', 'về', 'phòng', 'trọ',
      };
      final userTokens = lower
          .split(RegExp(r'[^a-zA-Z0-9À-ỹ]+'))
          .where((t) => t.length >= 2 && !stopWords.contains(t))
          .toSet();
      if (userTokens.length >= 2) {
        Map<String, dynamic>? bestFaq;
        double bestScore = 0;
        for (var f in faqs) {
          final q = (f['question'] as String? ?? '').toLowerCase();
          final qTokens = q
              .split(RegExp(r'[^a-zA-Z0-9À-ỹ]+'))
              .where((t) => t.length >= 2 && !stopWords.contains(t))
              .toSet();
          if (qTokens.isEmpty) continue;
          final overlap = userTokens.intersection(qTokens).length;
          final ratio = overlap / qTokens.length;
          if (overlap >= 2 && ratio >= 0.45 && ratio > bestScore) {
            bestScore = ratio;
            bestFaq = f;
          }
        }
        if (bestFaq != null && (bestFaq['answer'] as String? ?? '').isNotEmpty) {
          return '${bestFaq['answer']}';
        }
      }
    }

    // 2. Nếu tìm được phòng từ topRooms
    if (topRooms.isNotEmpty) {
      final buf = StringBuffer();
      buf.writeln('Chào bạn! Dựa trên yêu cầu của bạn, $botName đã tìm thấy các căn phòng phù hợp nhất dưới đây:\n');
      for (var r in topRooms.take(3)) {
        final priceDisplay = r.price >= 1000000
            ? '${(r.price / 1000000).toStringAsFixed(1)} triệu'
            : '${r.price} triệu';
        buf.writeln('🏠 **${r.title}**');
        buf.writeln('- Khu vực: **${r.district}** (${r.address})');
        buf.writeln('- Giá thuê: **$priceDisplay/tháng** | Diện tích: ${r.area}m²');
        if (r.deposit > 0 || r.electricityPrice > 0 || r.waterPrice > 0) {
          final costs = <String>[];
          if (r.deposit > 0) {
            costs.add(
              'Cọc: ${r.deposit >= 1000000 ? "${(r.deposit / 1000000).toStringAsFixed(1)}tr" : "${r.deposit.toStringAsFixed(0)}đ"}',
            );
          }
          if (r.electricityPrice > 0) {
            costs.add('Điện: ${r.electricityPrice.toStringAsFixed(0)}đ/kWh');
          }
          if (r.waterPrice > 0) {
            costs.add('Nước: ${r.waterPrice.toStringAsFixed(0)}đ/m³');
          }
          buf.writeln('- Chi phí: ${costs.join(" | ")}');
        }
        if (r.amenities.isNotEmpty) {
          buf.writeln('- Tiện nghi: ${r.amenities.join(", ")}');
        }
        buf.writeln('👉 Xem chi tiết ngay: [ROOM_ID: ${r.roomId}]\n');
      }
      buf.writeln('Bạn có thể bấm vào thẻ phòng bên dưới để xem hình ảnh và đặt lịch hẹn xem phòng trực tiếp nhé!');
      return buf.toString();
    }

    // 3. Nếu không có phòng nào khớp
    if (intent.isRoomSearchQuery) {
      final districtStr = intent.district != null ? ' tại khu vực ${intent.district}' : '';
      return 'Chào bạn! Hiện tại Trọ Tốt chưa tìm thấy phòng trọ nào khớp chính xác với tiêu chí của bạn$districtStr. '
          'Bạn thử nới rộng ngân sách một chút hoặc tìm kiếm thêm ở các khu vực lân cận để xem thêm các phòng đẹp nhé!';
    }

    // 4. Tư vấn chuyên sâu cục bộ cho các câu hỏi kinh nghiệm / thủ tục thuê trọ
    if (lower.contains('kiểm tra') ||
        lower.contains('kinh nghiệm') ||
        lower.contains('cần xem') ||
        lower.contains('xem phòng') ||
        lower.contains('lưu ý') ||
        lower.contains('chú ý')) {
      return 'Khi đi xem và nhận phòng trọ, bạn nên kiểm tra kỹ **6 hạng mục quan trọng** sau:\n\n'
          '- **Hệ thống điện & nước:** Mở thử vòi sen, vòi rửa, xả bồn cầu để kiểm tra áp lực nước và độ thoát nước; thử toàn bộ ổ cắm, bóng đèn, điều hòa, bình nóng lạnh và xem công tơ điện/nước có dùng riêng hay không.\n'
          '- **Kết cấu & độ thông thoáng:** Quan sát trần nhà, góc tường, gầm tủ xem có dấu hiệu ẩm mốc, thấm dột; kiểm tra cửa sổ, ban công, độ cách âm và sóng điện thoại/Wi-Fi trong phòng.\n'
          '- **An ninh & PCCC:** Kiểm tra ổ khóa cửa phòng, cổng vân tay/khóa chung, camera hành lang, khu vực để xe, lối thoát hiểm và bình chữa cháy.\n'
          '- **Hiện trạng nội thất:** Chụp ảnh hoặc quay video toàn bộ đồ đạc sẵn có (giường, tủ, tường, máy lạnh...) và ghi rõ vào biên bản bàn giao để tránh tranh chấp tiền cọc khi trả phòng.\n'
          '- **Minh bạch chi phí:** Xác nhận rõ giá điện/kWh, giá nước/m³ (hoặc theo người), phí mạng, rác, vệ sinh, gửi xe và chu kỳ đóng tiền hàng tháng.\n'
          '- **Chủ nhà & hợp đồng:** Xác minh đúng chủ nhà chính chủ, đọc kỹ điều khoản hoàn cọc, thời gian báo trước khi chuyển đi và thủ tục đăng ký tạm trú.';
    }

    if (lower.contains('hợp đồng') ||
        lower.contains('tiền cọc') ||
        lower.contains('đặt cọc') ||
        lower.contains('đóng cọc') ||
        lower.contains('lừa đảo') ||
        lower.contains('giấy tờ') ||
        lower.contains('tạm trú')) {
      return 'Một số lưu ý quan trọng về **hợp đồng, tiền cọc và giấy tờ** khi thuê phòng trọ:\n\n'
          '- **Tuyệt đối không chuyển cọc trước** khi chưa đến xem phòng trực tiếp và gặp đúng chủ nhà.\n'
          '- **Mức đặt cọc hợp lý:** Thông thường chỉ cọc **1 tháng tiền phòng**, có giấy biên nhận hoặc ghi rõ ngay trong hợp đồng kèm điều kiện hoàn cọc khi kết thúc hợp đồng.\n'
          '- **Điều khoản bắt buộc trong hợp đồng:** Ghi rõ giá thuê, đơn giá điện/nước/dịch vụ, ngày đóng tiền, thời hạn hợp đồng, số ngày cần báo trước (thường 15–30 ngày) và danh mục tài sản bàn giao.\n'
          '- **Giấy tờ & tạm trú:** Chuẩn bị CCCD gắn chip để ký hợp đồng và yêu cầu chủ trọ hỗ trợ khai báo tạm trú qua VNeID hoặc Công an phường/xã.';
    }

    if (lower.contains('giá điện') ||
        lower.contains('giá nước') ||
        lower.contains('tiền điện') ||
        lower.contains('tiền nước') ||
        lower.contains('phí dịch vụ') ||
        lower.contains('gửi xe') ||
        lower.contains('tiền mạng')) {
      return 'Mặt bằng **chi phí điện nước & dịch vụ phòng trọ** phổ biến hiện nay bạn có thể tham khảo:\n\n'
          '- **Tiền điện:** Thường dao động **3.500 – 4.000 đ/kWh** (hoặc tính theo bậc thang giá nhà nước nếu có công tơ riêng).\n'
          '- **Tiền nước:** Khoảng **25.000 – 35.000 đ/m³** theo đồng hồ, hoặc khoán **80.000 – 120.000 đ/người/tháng**.\n'
          '- **Internet / Wi-Fi & vệ sinh:** Thường **50.000 – 100.000 đ/phòng** cho Wi-Fi và **20.000 – 50.000 đ/người** cho rác/vệ sinh chung.\n'
          '- **Mẹo nhỏ:** Hãy chụp lại chỉ số công tơ điện, nước ngay ngày nhận phòng và ghi vào hợp đồng để đối chiếu cuối tháng.';
    }

    return 'Chào bạn! Tôi là $botName. Bạn đang muốn tìm phòng trọ tại khu vực nào (hỗ trợ 15 tỉnh/thành phố), khoảng giá bao nhiêu hoặc cần tư vấn kinh nghiệm thuê phòng để tôi hỗ trợ ngay nhé!';
  }
}

/// Helper class hỗ trợ chấm điểm tương quan của phòng
class _ScoredRoom {
  final Room room;
  final double score;

  const _ScoredRoom({required this.room, required this.score});
}

