import 'package:flutter/material.dart';

import '../../core/navigation/app_route_codec.dart';

/// Điều hướng quay lại tác vụ/màn hình trước đó một cách nhất quán trên cả Web và Mobile.
class AppNavigation {
  const AppNavigation._();

  static Future<void> goBack(
    BuildContext context, {
    VoidCallback? onBack,
    String? returnTo,
    String fallbackRoute = '/home',
  }) async {
    if (onBack != null) {
      onBack();
      return;
    }
    if (Navigator.canPop(context)) {
      await Navigator.maybePop(context);
      return;
    }
    if (!context.mounted) return;
    final safeReturn = AppRouteCodec.sanitizeReturnTo(returnTo);
    Navigator.pushReplacementNamed(context, safeReturn ?? fallbackRoute);
  }
}

/// Nút Back thống nhất cho các trang/tab, luôn đưa người dùng về tác vụ trước đó.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color color;
  final String tooltip;
  final String? returnTo;
  final String fallbackRoute;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.color = const Color(0xFF1A1A2E),
    this.tooltip = 'Quay lại',
    this.returnTo,
    this.fallbackRoute = '/home',
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(Icons.arrow_back_rounded, color: color),
      onPressed: () => AppNavigation.goBack(
        context,
        onBack: onPressed,
        returnTo: returnTo,
        fallbackRoute: fallbackRoute,
      ),
    );
  }
}
