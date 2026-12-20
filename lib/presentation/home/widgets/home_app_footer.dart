import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/app_logo.dart';

class HomeAppFooter extends StatelessWidget {
  const HomeAppFooter({super.key});

  Future<void> _launchExternal(
    BuildContext context,
    String url, {
    String? fallbackCopyValue,
    String? fallbackLabel,
  }) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && fallbackCopyValue != null && context.mounted) {
        await Clipboard.setData(ClipboardData(text: fallbackCopyValue));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã sao chép ${fallbackLabel ?? fallbackCopyValue}: $fallbackCopyValue'),
            backgroundColor: const Color(0xFF00897B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (fallbackCopyValue != null && context.mounted) {
        await Clipboard.setData(ClipboardData(text: fallbackCopyValue));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã sao chép ${fallbackLabel ?? fallbackCopyValue}: $fallbackCopyValue'),
            backgroundColor: const Color(0xFF00897B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _copyAndNotify(
    BuildContext context,
    String value,
    String label,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép $label: $value'),
        backgroundColor: const Color(0xFF00897B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showBcttVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Color(0xFF00897B)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Thông tin minh bạch nền tảng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Text(
          'Nền tảng Trọ Tốt (Đồ án tốt nghiệp - Khoa CNTT, Trường Đại học Thủy lợi) tuân thủ quy trình kiểm duyệt tin đăng, bảo vệ dữ liệu người dùng và quy chế giải quyết khiếu nại công khai.\n\n'
          '• Địa chỉ liên hệ: 175 Tây Sơn, Đống Đa, Hà Nội\n'
          '• Email: trotot@gmail.com • Hotline: 1900 1234',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/info/regulations');
            },
            child: const Text('Xem Quy chế hoạt động'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFB),
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Main footer content (căn giữa tối đa 1140px, trải đều 3 cột trên Desktop) ----
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final colBrand = ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                padding: const EdgeInsets.all(4),
                                clipBehavior: Clip.antiAlias,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const AppLogo(size: 30),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Trọ Tốt',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Ứng dụng tìm phòng trọ uy tín, an toàn và nhanh chóng trên toàn quốc.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _StoreBadge(
                                icon: Icons.apple,
                                label: 'App Store',
                                sublabel: 'Download on the',
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/info/download-app',
                                  arguments: 'ios',
                                ),
                              ),
                              _StoreBadge(
                                icon: Icons.android,
                                label: 'Google Play',
                                sublabel: 'Get it on',
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/info/download-app',
                                  arguments: 'android',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );

                    final colAbout = SizedBox(
                      width: 190,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Về Trọ Tốt',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _FooterLink(
                            'Về chúng tôi',
                            onTap: () =>
                                Navigator.pushNamed(context, '/info/about'),
                          ),
                          _FooterLink(
                            'Quy chế hoạt động',
                            onTap: () => Navigator.pushNamed(
                                context, '/info/regulations'),
                          ),
                          _FooterLink(
                            'Chính sách bảo mật',
                            onTap: () =>
                                Navigator.pushNamed(context, '/info/privacy'),
                          ),
                          _FooterLink(
                            'Giải quyết tranh chấp',
                            onTap: () =>
                                Navigator.pushNamed(context, '/info/dispute'),
                          ),
                          _FooterLink(
                            'Điều khoản sử dụng',
                            onTap: () =>
                                Navigator.pushNamed(context, '/info/terms'),
                          ),
                        ],
                      ),
                    );

                    final colContact = SizedBox(
                      width: 260,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Liên kết',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _SocialBtn(
                                customText: 'in',
                                color: const Color(0xFF0A66C2),
                                tooltip: 'LinkedIn Trọ Tốt',
                                onTap: () => _launchExternal(
                                  context,
                                  'https://www.linkedin.com',
                                ),
                              ),
                              const SizedBox(width: 8),
                              _SocialBtn(
                                icon: Icons.play_circle_fill,
                                color: const Color(0xFFFF0000),
                                tooltip: 'YouTube Trọ Tốt',
                                onTap: () => _launchExternal(
                                  context,
                                  'https://www.youtube.com',
                                ),
                              ),
                              const SizedBox(width: 8),
                              _SocialBtn(
                                icon: Icons.facebook,
                                color: const Color(0xFF1877F2),
                                tooltip: 'Facebook Trọ Tốt',
                                onTap: () => _launchExternal(
                                  context,
                                  'https://www.facebook.com',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _FooterInfoRow(
                            Icons.email_outlined,
                            'trotot@gmail.com',
                            onTap: () {
                              _copyAndNotify(
                                  context, 'trotot@gmail.com', 'email');
                              _launchExternal(
                                  context, 'mailto:trotot@gmail.com');
                            },
                          ),
                          const SizedBox(height: 6),
                          _FooterInfoRow(
                            Icons.support_agent_rounded,
                            'CSKH: 1900 1234 (1.000đ/phút)',
                            onTap: () => _copyAndNotify(
                              context,
                              '1900 1234',
                              'tổng đài CSKH',
                            ),
                          ),
                          const SizedBox(height: 6),
                          _FooterInfoRow(
                            Icons.location_on_outlined,
                            'Tầng 5, Tòa nhà ABC,\n175 Tây Sơn, Đống Đa,\nHà Nội, Việt Nam',
                            onTap: () => _launchExternal(
                              context,
                              'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent("175 Tây Sơn, Đống Đa, Hà Nội")}',
                              fallbackCopyValue: '175 Tây Sơn, Đống Đa, Hà Nội',
                              fallbackLabel: 'địa chỉ',
                            ),
                          ),
                        ],
                      ),
                    );

                    if (constraints.maxWidth >= 760) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          colBrand,
                          colAbout,
                          colContact,
                        ],
                      );
                    }
                    return Wrap(
                      spacing: 32,
                      runSpacing: 28,
                      children: [
                        colBrand,
                        colAbout,
                        colContact,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // ---- Bottom bar ----
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E).withAlpha(8),
              border: Border(
                top: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        '© 2026 Trọ Tốt. Đồ án tốt nghiệp - Đại học Thủy lợi.',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 11.5),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => _showBcttVerificationDialog(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF00897B),
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Đã đăng ký BCTT',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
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
}

class _StoreBadge extends StatefulWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final VoidCallback? onTap;

  const _StoreBadge({
    required this.icon,
    required this.label,
    required this.sublabel,
    this.onTap,
  });

  @override
  State<_StoreBadge> createState() => _StoreBadgeState();
}

class _StoreBadgeState extends State<_StoreBadge> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered
                ? const Color(0xFF1A1A2E).withAlpha(230)
                : const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(8),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(40),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.sublabel,
                    style: const TextStyle(color: Colors.white70, fontSize: 9),
                  ),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  const _FooterLink(this.label, {this.onTap});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: TextStyle(
              fontSize: 13,
              color: _hovered ? const Color(0xFF00897B) : Colors.grey.shade600,
              fontWeight: _hovered ? FontWeight.w500 : FontWeight.normal,
              decoration:
                  _hovered ? TextDecoration.underline : TextDecoration.none,
              decorationColor: const Color(0xFF00897B),
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class _SocialBtn extends StatefulWidget {
  final IconData? icon;
  final String? customText;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;

  const _SocialBtn({
    this.icon,
    this.customText,
    required this.color,
    required this.tooltip,
    this.onTap,
  });

  @override
  State<_SocialBtn> createState() => _SocialBtnState();
}

class _SocialBtnState extends State<_SocialBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36,
            height: 36,
            transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
            decoration: BoxDecoration(
              color: _hovered ? widget.color : widget.color.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: widget.color.withAlpha(_hovered ? 0 : 60)),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: widget.color.withAlpha(60),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [],
            ),
            child: Center(
              child: widget.customText != null
                  ? Text(
                      widget.customText!,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: _hovered ? Colors.white : widget.color,
                      ),
                    )
                  : Icon(
                      widget.icon,
                      size: 18,
                      color: _hovered ? Colors.white : widget.color,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _FooterInfoRow(this.icon, this.text, {this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF00897B)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
