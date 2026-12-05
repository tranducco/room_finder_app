import 'package:flutter/material.dart';

import '../../widgets/app_button_style.dart';

/// Circular header action button with optional notification badge.
class HomeNotificationBellButton extends StatelessWidget {
  final int notificationCount;
  final VoidCallback onTap;

  const HomeNotificationBellButton({
    super.key,
    required this.notificationCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Thông báo',
      child: HoverWidget(
        onTap: onTap,
        builder: (context, isHovered) {
          final isDesk = MediaQuery.of(context).size.width >= 1024;
          final btnSize = isDesk ? 40.0 : 36.0;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: btnSize,
            height: btnSize,
            transform: Matrix4.translationValues(0, isHovered ? -2 : 0, 0),
            decoration: BoxDecoration(
              color: isHovered ? const Color(0xFFE0F2F1) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isHovered ? const Color(0xFF80CBC4) : Colors.white,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isHovered ? 48 : 34),
                  blurRadius: isHovered ? 10 : 7,
                  offset: Offset(0, isHovered ? 4 : 2),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_outlined,
                  color: isHovered ? const Color(0xFF00695C) : const Color(0xFF1A1A2E),
                  size: isDesk ? 20 : 19,
                ),
                if (notificationCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        notificationCount > 99 ? '99+' : '$notificationCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Circular header icon button shared across mobile & desktop home headers.
class HomeHeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  const HomeHeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: HoverWidget(
        onTap: onTap,
        builder: (context, isHovered) {
          final isDesk = MediaQuery.of(context).size.width >= 1024;
          final btnSize = isDesk ? 40.0 : 36.0;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: btnSize,
            height: btnSize,
            transform: Matrix4.translationValues(0, isHovered ? -2 : 0, 0),
            decoration: BoxDecoration(
              color: isHovered ? const Color(0xFFE0F2F1) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isHovered ? const Color(0xFF80CBC4) : Colors.white,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isHovered ? 48 : 34),
                  blurRadius: isHovered ? 10 : 7,
                  offset: Offset(0, isHovered ? 4 : 2),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  color: isHovered ? const Color(0xFF00695C) : const Color(0xFF1A1A2E),
                  size: isDesk ? 20 : 19,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// High-contrast location summary pill shown inside the home hero header.
class HomeStatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const HomeStatChip(
    this.icon,
    this.label, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(32),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF00897B), size: 15),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1A1A2E),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Removable active filter tag chip shown above the room list.
class HomeActiveFilterTag extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const HomeActiveFilterTag(
    this.label,
    this.onRemove, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF00897B))),
      deleteIcon: const Icon(Icons.close, size: 14, color: Color(0xFF00897B)),
      onDeleted: onRemove,
      backgroundColor: const Color(0xFF00897B).withAlpha(20),
      side: BorderSide(color: const Color(0xFF00897B).withAlpha(60)),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
