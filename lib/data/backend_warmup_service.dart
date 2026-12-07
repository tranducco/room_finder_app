import 'dart:async';
import 'package:http/http.dart' as http;

/// Dịch vụ giữ ấm nhẹ (Keep-alive) cho Backend Proxy trên Render Free Tier,
/// giúp hạn chế độ trễ cold-start ở lần gọi Chatbot AI hoặc MoMo đầu tiên.
class BackendWarmupService {
  static final BackendWarmupService instance = BackendWarmupService();

  static const String _envPaymentApiUrl =
      String.fromEnvironment('PAYMENT_API_URL');
  static const String _defaultRenderUrl =
      'https://room-finder-app-o3aq.onrender.com';

  final http.Client _client;
  Timer? _periodicTimer;
  bool _started = false;

  BackendWarmupService({http.Client? client})
      : _client = client ?? http.Client();

  String get healthUrl {
    final base =
        _envPaymentApiUrl.isNotEmpty ? _envPaymentApiUrl : _defaultRenderUrl;
    final cleanBase =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return '$cleanBase/health';
  }

  /// Gửi 1 request GET /health ngay lập tức (fire-and-forget) và định kỳ mỗi 12 phút.
  void start({Duration interval = const Duration(minutes: 12)}) {
    if (_started) return;
    _started = true;
    unawaited(pingOnce());
    _periodicTimer = Timer.periodic(interval, (_) {
      unawaited(pingOnce());
    });
  }

  /// Thực hiện 1 lần ping `/health` an toàn, không ném ngoại lệ ra UI.
  Future<bool> pingOnce({Duration timeout = const Duration(seconds: 8)}) async {
    try {
      final resp = await _client.get(Uri.parse(healthUrl)).timeout(timeout);
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _started = false;
  }
}
