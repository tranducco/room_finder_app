import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/app_validator.dart';
import '../../data/auth_service.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_button_style.dart';

enum _ForgotStep {
  enterEmail,
  emailSent,
  resetWithCode,
  completed,
}

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  final String? initialOobCode;
  final Future<void> Function(String email)? onSendResetEmail;
  final Future<String> Function(String codeOrUrl)? onVerifyResetCode;
  final Future<void> Function(String codeOrUrl, String newPassword)?
      onConfirmPasswordReset;

  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
    this.initialOobCode,
    this.onSendResetEmail,
    this.onVerifyResetCode,
    this.onConfirmPasswordReset,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _brandPrimary = Color(0xFF0F766E);
  static const _brandLight = Color(0xFFE6F4F1);
  static const _textPrimary = Color(0xFF0F172A);
  static const _textSecondary = Color(0xFF64748B);
  static const _borderColor = Color(0xFFCBD5E1);

  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  late final TextEditingController _emailController;
  late final TextEditingController _codeController;
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  AuthService? _cachedAuthService;
  AuthService get _authService => _cachedAuthService ??= AuthService();

  late _ForgotStep _step;
  bool _isLoading = false;
  bool _isVerifyingCode = false;
  bool _obscureNewPass = true;
  bool _obscureConfirmPass = true;

  String _sentEmail = '';
  String? _verifiedEmail;
  String? _errorMessage;

  Timer? _resendTimer;
  int _resendCooldown = 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: widget.initialEmail?.trim() ?? '',
    );
    final initCode = widget.initialOobCode?.trim() ?? '';
    _codeController = TextEditingController(text: initCode);
    _step = initCode.isNotEmpty
        ? _ForgotStep.resetWithCode
        : _ForgotStep.enterEmail;

    if (initCode.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleVerifyCode();
      });
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendCooldown = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown--);
      }
    });
  }

  Future<void> _sendResetEmail({required String email, bool isResend = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final sender = widget.onSendResetEmail ?? _authService.resetPassword;
      await sender(email);
      if (!mounted) return;
      setState(() {
        _sentEmail = email;
        _step = _ForgotStep.emailSent;
      });
      _startResendCooldown();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isResend
                ? 'Đã gửi lại liên kết khôi phục tới $email'
                : 'Đã gửi liên kết đặt lại mật khẩu tới $email',
          ),
          backgroundColor: _brandPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = AuthService.mapPasswordResetError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSubmitEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    await _sendResetEmail(email: _emailController.text.trim());
  }

  Future<void> _handleVerifyCode() async {
    final raw = _codeController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng dán liên kết khôi phục hoặc mã oobCode từ email.';
        _verifiedEmail = null;
      });
      return;
    }

    setState(() {
      _isVerifyingCode = true;
      _errorMessage = null;
    });

    try {
      final verifier =
          widget.onVerifyResetCode ?? _authService.verifyPasswordResetCode;
      final accountEmail = await verifier(raw);
      if (!mounted) return;
      setState(() {
        _verifiedEmail = accountEmail;
        if (_sentEmail.isEmpty) _sentEmail = accountEmail;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _verifiedEmail = null;
        _errorMessage = AuthService.mapPasswordResetError(e);
      });
    } finally {
      if (mounted) setState(() => _isVerifyingCode = false);
    }
  }

  Future<void> _handleConfirmReset() async {
    if (!_resetFormKey.currentState!.validate()) return;
    final rawCode = _codeController.text.trim();
    if (rawCode.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng dán liên kết khôi phục hoặc mã oobCode từ email.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final confirmer = widget.onConfirmPasswordReset ??
          (code, pass) => _authService.confirmPasswordReset(
                codeOrUrl: code,
                newPassword: pass,
              );
      await confirmer(rawCode, _newPasswordController.text);
      if (!mounted) return;
      setState(() => _step = _ForgotStep.completed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = AuthService.mapPasswordResetError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || !mounted) return;
    setState(() {
      _codeController.text = text;
      _errorMessage = null;
    });
    await _handleVerifyCode();
  }

  void _goToLogin() {
    final emailToPass = (_verifiedEmail?.isNotEmpty == true)
        ? _verifiedEmail!
        : (_sentEmail.isNotEmpty ? _sentEmail : _emailController.text.trim());
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
      arguments: emailToPass.isNotEmpty ? emailToPass : null,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, color: _brandPrimary, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _brandPrimary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _buildErrorBanner() {
    if (_errorMessage == null || _errorMessage!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded,
              color: Colors.red.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.red.shade900,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/login'),
        title: const Text('Quên mật khẩu'),
        backgroundColor: Colors.white,
        foregroundColor: _textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE2E8F0)),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 24 : 16,
              vertical: isWide ? 36 : 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: EdgeInsets.all(isWide ? 30 : 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withAlpha(14),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: switch (_step) {
                  _ForgotStep.enterEmail => _buildEnterEmailStep(),
                  _ForgotStep.emailSent => _buildEmailSentStep(),
                  _ForgotStep.resetWithCode => _buildResetWithCodeStep(),
                  _ForgotStep.completed => _buildCompletedStep(),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon, {Color bg = _brandLight, Color fg = _brandPrimary}) {
    return Center(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 36, color: fg),
      ),
    );
  }

  // ─────────────────────── BƯỚC 1: NHẬP EMAIL ───────────────────────
  Widget _buildEnterEmailStep() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeaderIcon(Icons.lock_reset_rounded),
          const SizedBox(height: 20),
          const Text(
            'Khôi phục mật khẩu',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Nhập địa chỉ email đã đăng ký tài khoản Trọ Tốt. Hệ thống sẽ gửi liên kết đặt lại mật khẩu trực tiếp qua Firebase Authentication.',
            style: TextStyle(
              fontSize: 13.5,
              color: _textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildErrorBanner(),
          TextFormField(
            controller: _emailController,
            validator: AppValidator.validateGeneralEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!_isLoading) _handleSubmitEmail();
            },
            decoration: _inputDecoration(
              label: 'Email đăng ký',
              hint: 'vd: nguyenvana@gmail.com',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmitEmail,
              style: AppButtonStyle.primary(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'GỬI LIÊN KẾT KHÔI PHỤC',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: _isLoading
                ? null
                : () {
                    setState(() {
                      _errorMessage = null;
                      _step = _ForgotStep.resetWithCode;
                    });
                  },
            icon: const Icon(Icons.vpn_key_outlined, size: 17),
            label: const Text('Đã có liên kết / mã khôi phục? Đặt mật khẩu ngay'),
            style: TextButton.styleFrom(
              foregroundColor: _brandPrimary,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 24, color: Color(0xFFE2E8F0)),
          Center(
            child: TextButton(
              onPressed: () =>
                  AppNavigation.goBack(context, fallbackRoute: '/login'),
              child: const Text(
                'Quay lại trang đăng nhập',
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── BƯỚC 2: ĐÃ GỬI EMAIL ───────────────────────
  Widget _buildEmailSentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeaderIcon(
          Icons.mark_email_read_rounded,
          bg: const Color(0xFFDCFCE7),
          fg: const Color(0xFF15803D),
        ),
        const SizedBox(height: 18),
        const Text(
          'Kiểm tra hộp thư của bạn',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Hệ thống đã gửi yêu cầu khôi phục mật khẩu tới:',
          style: TextStyle(fontSize: 13.5, color: _textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: _brandLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _brandPrimary.withAlpha(60)),
            ),
            child: Text(
              _sentEmail,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: _brandPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _buildErrorBanner(),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hướng dẫn nhanh:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
              SizedBox(height: 8),
              _StepHintRow(
                number: '1',
                text:
                    'Mở hộp thư đến (và kiểm tra mục Thư rác / Spam nếu chưa thấy sau 1–2 phút, người gửi: noreply@phongtro-ai.firebaseapp.com).',
              ),
              SizedBox(height: 6),
              _StepHintRow(
                number: '2',
                text:
                    'Nhấn trực tiếp vào liên kết trong email để đặt mật khẩu mới (nên dài ≥ 8 ký tự, gồm chữ HOA, chữ số và ký tự đặc biệt !@#\$%^&*).',
              ),
              SizedBox(height: 6),
              _StepHintRow(
                number: '3',
                text:
                    'Lưu ý: Email chỉ gửi tới địa chỉ thật đã đăng ký tài khoản trên Trọ Tốt.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 46,
          child: ElevatedButton(
            onPressed: _goToLogin,
            style: AppButtonStyle.primary(),
            child: const Text(
              'QUAY LẠI ĐĂNG NHẬP',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _errorMessage = null;
                _step = _ForgotStep.resetWithCode;
              });
            },
            icon: const Icon(Icons.password_rounded, size: 18),
            label: const Text('Đặt mật khẩu mới ngay trong ứng dụng'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _brandPrimary,
              side: const BorderSide(color: _brandPrimary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: (_resendCooldown > 0 || _isLoading)
                  ? null
                  : () => _sendResetEmail(email: _sentEmail, isResend: true),
              child: Text(
                _resendCooldown > 0
                    ? 'Gửi lại sau ${_resendCooldown}s'
                    : 'Gửi lại liên kết',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      setState(() {
                        _errorMessage = null;
                        _step = _ForgotStep.enterEmail;
                      });
                    },
              child: const Text(
                'Đổi email khác',
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────── BƯỚC 3: ĐẶT MẬT KHẨU MỚI BẰNG MÃ OOBCODE ───────────────────────
  Widget _buildResetWithCodeStep() {
    final pass = _newPasswordController.text;
    final hasLen = pass.length >= 8;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(pass);
    final hasDigit = RegExp(r'[0-9]').hasMatch(pass);
    final hasSpecial = RegExp(r'[!@#\$%^&*]').hasMatch(pass);

    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeaderIcon(Icons.vpn_key_rounded),
          const SizedBox(height: 16),
          const Text(
            'Đặt mật khẩu mới',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Dán toàn bộ liên kết đặt lại mật khẩu nhận được trong email (hoặc mã oobCode) để đổi mật khẩu trực tiếp trên Trọ Tốt.',
            style: TextStyle(
              fontSize: 13,
              color: _textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          _buildErrorBanner(),
          if (_verifiedEmail != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded,
                      color: Color(0xFF15803D), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mã hợp lệ cho tài khoản: $_verifiedEmail',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          TextFormField(
            controller: _codeController,
            onChanged: (_) {
              if (_verifiedEmail != null) {
                setState(() => _verifiedEmail = null);
              }
            },
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Vui lòng dán liên kết hoặc mã khôi phục từ email';
              }
              return null;
            },
            decoration: _inputDecoration(
              label: 'Liên kết hoặc mã khôi phục (oobCode)',
              hint: 'https://phongtro-ai.firebaseapp.com/__/auth/action?...',
              icon: Icons.link_rounded,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Dán từ bộ nhớ tạm',
                    icon: const Icon(Icons.content_paste_rounded,
                        size: 18, color: _brandPrimary),
                    onPressed: _isVerifyingCode ? null : _pasteFromClipboard,
                  ),
                  TextButton(
                    onPressed: _isVerifyingCode ? null : _handleVerifyCode,
                    child: _isVerifyingCode
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Kiểm tra',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _newPasswordController,
            obscureText: _obscureNewPass,
            validator: AppValidator.validatePassword,
            onChanged: (_) => setState(() {}),
            decoration: _inputDecoration(
              label: 'Mật khẩu mới',
              hint: 'VD: TroTot@2026',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNewPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 19,
                  color: _textSecondary,
                ),
                onPressed: () =>
                    setState(() => _obscureNewPass = !_obscureNewPass),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              _PassRuleChip(label: '≥ 8 ký tự', ok: hasLen),
              _PassRuleChip(label: 'Chữ HOA', ok: hasUpper),
              _PassRuleChip(label: 'Chữ số', ok: hasDigit),
              _PassRuleChip(label: 'Ký tự đặc biệt', ok: hasSpecial),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPass,
            validator: (v) => AppValidator.validateConfirmPassword(
              v,
              _newPasswordController.text,
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (!_isLoading) _handleConfirmReset();
            },
            decoration: _inputDecoration(
              label: 'Xác nhận mật khẩu mới',
              hint: 'Nhập lại mật khẩu mới',
              icon: Icons.lock_reset_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 19,
                  color: _textSecondary,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirmPass = !_obscureConfirmPass),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleConfirmReset,
              style: AppButtonStyle.primary(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'XÁC NHẬN ĐỔI MẬT KHẨU',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      setState(() {
                        _errorMessage = null;
                        _step = _sentEmail.isNotEmpty
                            ? _ForgotStep.emailSent
                            : _ForgotStep.enterEmail;
                      });
                    },
              child: const Text(
                'Quay lại gửi liên kết qua email',
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── BƯỚC 4: HOÀN TẤT ───────────────────────
  Widget _buildCompletedStep() {
    final targetEmail = _verifiedEmail ?? _sentEmail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeaderIcon(
          Icons.check_circle_rounded,
          bg: const Color(0xFFDCFCE7),
          fg: const Color(0xFF15803D),
        ),
        const SizedBox(height: 18),
        const Text(
          'Đặt lại mật khẩu thành công!',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: _textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          targetEmail.isNotEmpty
              ? 'Mật khẩu cho tài khoản $targetEmail đã được cập nhật trên Firebase Authentication. Bạn có thể đăng nhập ngay bằng mật khẩu mới.'
              : 'Mật khẩu tài khoản của bạn đã được cập nhật thành công. Hãy đăng nhập lại bằng mật khẩu mới.',
          style: const TextStyle(
            fontSize: 13.5,
            color: _textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: _goToLogin,
            style: AppButtonStyle.primary(),
            child: const Text(
              'ĐĂNG NHẬP NGAY',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepHintRow extends StatelessWidget {
  final String number;
  final String text;

  const _StepHintRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF0F766E),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF475569),
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _PassRuleChip extends StatelessWidget {
  final String label;
  final bool ok;

  const _PassRuleChip({required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 14,
          color: ok ? const Color(0xFF15803D) : const Color(0xFF94A3B8),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: ok ? FontWeight.w600 : FontWeight.w400,
            color: ok ? const Color(0xFF166534) : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }
}
