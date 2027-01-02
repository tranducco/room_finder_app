import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/navigation/app_route_codec.dart';
import '../../core/navigation/web_session_storage.dart';
import '../../core/utils/app_validator.dart';
import '../../data/auth_service.dart';
import '../widgets/app_button_style.dart';
import '../widgets/app_logo.dart';

class LoginScreen extends StatefulWidget {
  final String? returnTo;
  final String? initialEmail;

  const LoginScreen({
    super.key,
    this.returnTo,
    this.initialEmail,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _brandPrimary = Color(0xFF0F766E);
  static const _brandDark = Color(0xFF115E59);
  static const _textPrimary = Color(0xFF0F172A);
  static const _textSecondary = Color(0xFF64748B);
  static const _borderColor = Color(0xFFCBD5E1);
  static const _bgAsset = 'assets/images/login_bg.jpg';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: widget.initialEmail?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─────────────────────── Xử lý đăng nhập ───────────────────────
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    try {
      await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;

      final role = await _authService.getCurrentUserRole();
      if (!mounted) return;

      final savedReturnTo = AppRouteCodec.sanitizeReturnTo(
        widget.returnTo ?? WebSessionStorage.takeAuthReturnTo(),
      );

      if (savedReturnTo != null) {
        nav.pushReplacementNamed(savedReturnTo);
      } else if (role == 'admin') {
        nav.pushReplacementNamed('/admin');
      } else {
        nav.pushReplacementNamed('/home');
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final String message = switch (e.code) {
        'user-not-found' => 'Không tìm thấy tài khoản với email này!',
        'wrong-password' => 'Mật khẩu không đúng, vui lòng thử lại!',
        'invalid-credential' => 'Email hoặc mật khẩu không chính xác!',
        'too-many-requests' =>
          'Quá nhiều lần thử. Vui lòng đợi một lúc rồi thử lại!',
        'user-disabled' => 'Tài khoản này đã bị vô hiệu hóa!',
        'network-request-failed' => 'Lỗi kết nối mạng, vui lòng thử lại!',
        _ => 'Đã xảy ra lỗi: ${e.message ?? e.code}',
      };
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            msg.contains('bị khóa')
                ? 'Tài khoản của bạn đã bị khóa bởi Quản trị viên!'
                : 'Đã xảy ra lỗi: $msg',
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─────────────────────── Hỗ trợ người dùng ───────────────────────
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hỗ trợ đăng nhập',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: _textPrimary,
          ),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nếu bạn gặp sự cố khi đăng nhập vào hệ thống Trọ Tốt, vui lòng liên hệ:',
              style: TextStyle(fontSize: 14, color: _textSecondary, height: 1.5),
            ),
            SizedBox(height: 16),
            _HelpRow(label: 'Email hỗ trợ', value: 'trotot@gmail.com'),
            SizedBox(height: 10),
            _HelpRow(label: 'Đơn vị thực hiện', value: 'Khoa CNTT – ĐH Thủy lợi (Đồ án TN)'),
            SizedBox(height: 10),
            _HelpRow(
              label: 'Quên mật khẩu',
              value: 'Chọn "Quên mật khẩu?" để nhận liên kết khôi phục qua email.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              foregroundColor: _brandPrimary,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── Input Decoration ───────────────────────
  InputDecoration _inputDecoration({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _brandPrimary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  // ─────────────────────── Form Card tối giản, chuyên nghiệp ───────────────────────
  Widget _buildLoginFormCard({required bool isDesktop}) {
    return Container(
      width: isDesktop ? 410 : double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 36 : 24,
        vertical: isDesktop ? 36 : 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(248),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(220)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withAlpha(isDesktop ? 46 : 36),
            blurRadius: isDesktop ? 40 : 28,
            offset: Offset(0, isDesktop ? 16 : 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Đăng nhập',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Nhập email và mật khẩu để tiếp tục',
              style: TextStyle(fontSize: 14, color: _textSecondary),
            ),
            const SizedBox(height: 26),

            // Email
            _buildFieldLabel('Email'),
            TextFormField(
              controller: _emailController,
              validator: AppValidator.validateGeneralEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: const TextStyle(fontSize: 14, color: _textPrimary),
              decoration: _inputDecoration(hint: 'name@example.com'),
            ),
            const SizedBox(height: 18),

            // Mật khẩu
            _buildFieldLabel('Mật khẩu'),
            TextFormField(
              controller: _passwordController,
              validator: AppValidator.validateLoginPassword,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _handleLogin(),
              style: const TextStyle(fontSize: 14, color: _textPrimary),
              decoration: _inputDecoration(
                hint: 'Nhập mật khẩu',
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: _textSecondary,
                    size: 19,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Duy trì đăng nhập & Quên mật khẩu
            Row(
              children: [
                SizedBox(
                  height: 22,
                  width: 22,
                  child: Checkbox(
                    value: _rememberMe,
                    onChanged: (val) =>
                        setState(() => _rememberMe = val ?? true),
                    activeColor: _brandPrimary,
                    side: const BorderSide(color: _borderColor, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  child: const Text(
                    'Duy trì đăng nhập',
                    style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final typedEmail = _emailController.text.trim();
                    Navigator.pushNamed(
                      context,
                      '/forgot-password',
                      arguments: typedEmail.isNotEmpty ? typedEmail : null,
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      fontSize: 13,
                      color: _brandPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Nút Đăng nhập
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brandPrimary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _brandPrimary.withAlpha(140),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.2,
                        ),
                      )
                    : const Text(
                        'Đăng nhập',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 22),
            const Divider(color: Color(0xFFE2E8F0), height: 1),
            const SizedBox(height: 18),

            // Chuyển sang Đăng ký
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Chưa có tài khoản? ',
                  style: TextStyle(fontSize: 13.5, color: _textSecondary),
                ),
                HoverWidget(
                  onTap: () => Navigator.pushNamed(context, '/register'),
                  builder: (context, isHovered) => Text(
                    'Đăng ký ngay',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isHovered ? _brandDark : _brandPrimary,
                      fontWeight: FontWeight.w600,
                      decoration: isHovered
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Giao diện Desktop / Web (Full-bleed 100%) ───────────────────────
  Widget _buildDesktopLayout(BoxConstraints viewport) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Toàn màn hình dùng ảnh nền login_bg.jpg (không viền trắng trên/dưới)
          Image.asset(
            _bgAsset,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),

          // Lớp chuyển sắc nhẹ bên phải và sát đáy để form và chữ phụ luôn rõ nét
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: const [0.0, 0.52, 1.0],
                colors: [
                  Colors.transparent,
                  Colors.black.withAlpha(14),
                  Colors.black.withAlpha(50),
                ],
              ),
            ),
          ),

          // Nội dung chính: nửa trái giữ trống để ảnh thương hiệu hiển thị trọn vẹn, nửa phải là thẻ đăng nhập
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 36),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Row(
                  children: [
                    const Expanded(child: SizedBox.shrink()),
                    _buildLoginFormCard(isDesktop: true),
                  ],
                ),
              ),
            ),
          ),

          // Nút Trợ giúp tối giản góc trên phải (không thanh bar trắng, không lặp logo)
          Positioned(
            top: 20,
            right: 28,
            child: TextButton(
              onPressed: _showHelpDialog,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black.withAlpha(45),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Trợ giúp',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Liên kết pháp lý trên thanh nền tối bán trong suốt đảm bảo độ tương phản rõ nét
          Positioned(
            left: 24,
            right: 24,
            bottom: 14,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(145),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withAlpha(30)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      Text(
                        '© 2026 Trọ Tốt',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withAlpha(240),
                        ),
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _buildFooterLink(
                              'Chính sách bảo mật', '/info/privacy'),
                          _buildFooterDot(),
                          _buildFooterLink(
                              'Điều khoản dịch vụ', '/info/terms'),
                          _buildFooterDot(),
                          _buildFooterLink(
                            'Quy chế hoạt động',
                            '/info/regulations',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterLink(String title, String route) {
    return HoverWidget(
      onTap: () => Navigator.pushNamed(context, route),
      builder: (context, isHovered) => Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isHovered ? Colors.white : Colors.white.withAlpha(220),
          decoration:
              isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.white,
          shadows: const [Shadow(color: Colors.black45, blurRadius: 4)],
        ),
      ),
    );
  }

  Widget _buildFooterDot() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        '·',
        style: TextStyle(
          color: Colors.white.withAlpha(180),
          shadows: const [Shadow(color: Colors.black45, blurRadius: 4)],
        ),
      ),
    );
  }

  // ─────────────────────── Giao diện Mobile / Tablet nhỏ ───────────────────────
  Widget _buildMobileLayout() {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _bgAsset,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0F4C45).withAlpha(185),
                  const Color(0xFF0F172A).withAlpha(140),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppLogo(size: 40, isCircle: true),
                          SizedBox(width: 10),
                          Text(
                            'Trọ Tốt',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildLoginFormCard(isDesktop: false),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _showHelpDialog,
                        child: Text(
                          'Bạn cần trợ giúp?',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withAlpha(230),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 850) {
          return _buildDesktopLayout(constraints);
        }
        return _buildMobileLayout();
      },
    );
  }
}

class _HelpRow extends StatelessWidget {
  final String label;
  final String value;

  const _HelpRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF475569),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
