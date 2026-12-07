import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Nút Chatbot AI nổi góc màn hình với hiệu ứng rung nhẹ định kỳ để thu hút chú ý.
class AnimatedAiChatFab extends StatefulWidget {
  final VoidCallback onPressed;

  const AnimatedAiChatFab({
    super.key,
    required this.onPressed,
  });

  @override
  State<AnimatedAiChatFab> createState() => _AnimatedAiChatFabState();
}

class _AnimatedAiChatFabState extends State<AnimatedAiChatFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          double angle = 0.0;
          double offsetY = 0.0;
          double scale = _isHovered ? 1.08 : 1.0;

          // Rung nhẹ trong 32% đầu mỗi chu kỳ (khoảng 0.9s), nghỉ êm ở phần còn lại
          if (t < 0.32 && !_isHovered) {
            final p = t / 0.32; // 0.0 -> 1.0
            final envelope = math.sin(p * math.pi);
            angle = math.sin(p * math.pi * 5) * 0.09 * envelope;
            offsetY = -3.0 * envelope;
            scale = 1.0 + 0.05 * envelope;
          }

          return Transform.translate(
            offset: Offset(0, offsetY),
            child: Transform.rotate(
              angle: angle,
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          );
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00897B).withAlpha(_isHovered ? 120 : 85),
                blurRadius: _isHovered ? 16 : 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            tooltip: 'Trợ lý ảo Trọ Tốt AI',
            onPressed: widget.onPressed,
            backgroundColor: Colors.white,
            elevation: 0,
            highlightElevation: 2,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: ClipOval(
              child: Image.asset(
                'assets/images/ai_bot.png',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.smart_toy_rounded,
                  color: Color(0xFF00897B),
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
