import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/notification_service.dart';
import '../../../domain/models/app_notification.dart';

enum _NotifFilter { all, unread, system }

class NotificationSheet extends StatefulWidget {
  final VoidCallback onNavigateToBookings;
  final VoidCallback onNavigateToLogin;
  final bool isDropdown;
  final Stream<List<AppNotification>>? notificationsStream;
  final NotificationService? notificationService;

  const NotificationSheet({
    super.key,
    required this.onNavigateToBookings,
    required this.onNavigateToLogin,
    this.isDropdown = false,
    this.notificationsStream,
    this.notificationService,
  });

  @override
  State<NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends State<NotificationSheet> {
  _NotifFilter _filter = _NotifFilter.all;
  final Set<String> _hiddenLocallyIds = {};
  final Set<String> _markedReadLocallyIds = {};

  User? get _currentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  late final NotificationService _notificationService =
      widget.notificationService ?? NotificationService();

  String _formatNotifTime(DateTime? dt) {
    if (dt == null) return 'Gần đây';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút';
    if (diff.inHours < 24) return '${diff.inHours} giờ';
    if (diff.inDays < 7) return '${diff.inDays} ngày';
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'room_approved':
        return Icons.verified_rounded;
      case 'room_rejected':
        return Icons.error_outline_rounded;
      case 'booking':
        return Icons.calendar_today_rounded;
      case 'review':
        return Icons.star_rounded;
      case 'package_activated':
        return Icons.workspace_premium_rounded;
      case 'system':
      default:
        return Icons.campaign_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'room_approved':
        return Colors.green.shade700;
      case 'room_rejected':
        return Colors.red.shade700;
      case 'booking':
        return const Color(0xFF00897B);
      case 'review':
        return Colors.amber.shade700;
      case 'package_activated':
        return Colors.orange.shade700;
      case 'system':
      default:
        return const Color(0xFF0284C7);
    }
  }

  Future<void> _handleMarkAsRead(AppNotification n) async {
    setState(() => _markedReadLocallyIds.add(n.id));
    await _notificationService.markAsRead(n.id, recipientId: n.recipientId);
  }

  Future<void> _handleMarkAllAsRead(List<AppNotification> visible) async {
    final unread = visible
        .where((n) => !n.isRead && !_markedReadLocallyIds.contains(n.id))
        .toList();
    if (unread.isEmpty) return;

    setState(() {
      for (final n in unread) {
        _markedReadLocallyIds.add(n.id);
      }
    });
    await _notificationService.markAllAsRead(unread);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đánh dấu tất cả thông báo là đã đọc.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleDeleteNotification(AppNotification n) async {
    setState(() => _hiddenLocallyIds.add(n.id));
    if (n.recipientId != 'all') {
      await _notificationService.deleteNotification(n.id);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã xóa thông báo.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleClearRead(List<AppNotification> visible) async {
    final readItems = visible
        .where((n) => n.isRead || _markedReadLocallyIds.contains(n.id))
        .toList();
    if (readItems.isEmpty) return;

    setState(() {
      for (final n in readItems) {
        _hiddenLocallyIds.add(n.id);
      }
    });
    for (final n in readItems) {
      if (n.recipientId != 'all') {
        await _notificationService.deleteNotification(n.id);
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa ${readItems.length} thông báo đã đọc.'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;
    final screenHeight = MediaQuery.of(context).size.height;

    final Stream<List<AppNotification>> stream = widget.notificationsStream ??
        (user != null
            ? _notificationService.getUserNotificationsStream(
                user.uid,
                user.email,
              )
            : const Stream.empty());

    return Container(
      height: widget.isDropdown ? null : screenHeight * 0.82,
      constraints: widget.isDropdown
          ? const BoxConstraints(maxHeight: 560, minHeight: 280)
          : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: widget.isDropdown
            ? BorderRadius.circular(16)
            : const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
        border: widget.isDropdown
            ? Border.all(color: const Color(0xFFE2E8F0))
            : null,
        boxShadow: widget.isDropdown
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(36),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: StreamBuilder<List<AppNotification>>(
        stream: stream,
        builder: (context, snapshot) {
          final rawNotifs = snapshot.data ?? [];
          final visibleNotifs = rawNotifs
              .where((n) => !_hiddenLocallyIds.contains(n.id))
              .toList();

          bool isEffectiveRead(AppNotification n) =>
              n.isRead || _markedReadLocallyIds.contains(n.id);

          final unreadCount =
              visibleNotifs.where((n) => !isEffectiveRead(n)).length;

          final filteredNotifs = visibleNotifs.where((n) {
            switch (_filter) {
              case _NotifFilter.unread:
                return !isEffectiveRead(n);
              case _NotifFilter.system:
                return n.recipientId == 'all' || n.type == 'system';
              case _NotifFilter.all:
                return true;
            }
          }).toList();

          return Column(
            mainAxisSize: widget.isDropdown ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isDropdown)
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

              // ─── HEADER KIỂU FACEBOOK ("Thông báo" + Menu "...") ───
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  widget.isDropdown ? 14 : 12,
                  10,
                  6,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Thông báo',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Tùy chọn thông báo',
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        color: Colors.grey.shade700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (val) {
                        if (val == 'mark_all_read') {
                          _handleMarkAllAsRead(visibleNotifs);
                        } else if (val == 'clear_read') {
                          _handleClearRead(visibleNotifs);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem<String>(
                          value: 'mark_all_read',
                          child: Row(
                            children: [
                              Icon(
                                Icons.done_all_rounded,
                                size: 18,
                                color: Color(0xFF00897B),
                              ),
                              SizedBox(width: 10),
                              Text('Đánh dấu tất cả là đã đọc'),
                            ],
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'clear_read',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_sweep_outlined,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                              SizedBox(width: 10),
                              Text('Xóa thông báo đã đọc'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!widget.isDropdown)
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                  ],
                ),
              ),

              // ─── FILTER PILLS ("Tất cả" | "Chưa đọc" | "Hệ thống") ───
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _filterPill(
                      label: 'Tất cả',
                      selected: _filter == _NotifFilter.all,
                      onTap: () => setState(() => _filter = _NotifFilter.all),
                    ),
                    _filterPill(
                      label: unreadCount > 0
                          ? 'Chưa đọc ($unreadCount)'
                          : 'Chưa đọc',
                      selected: _filter == _NotifFilter.unread,
                      onTap: () => setState(() => _filter = _NotifFilter.unread),
                    ),
                    _filterPill(
                      label: 'Hệ thống',
                      selected: _filter == _NotifFilter.system,
                      onTap: () => setState(() => _filter = _NotifFilter.system),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFEFF3F6)),

              // ─── SUBHEADER: "Mới nhất" + Link nhanh "Đánh dấu đã đọc" ───
              if (visibleNotifs.isNotEmpty &&
                  (user != null || widget.notificationsStream != null))
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 14, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mới nhất',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      if (unreadCount > 0)
                        InkWell(
                          onTap: () => _handleMarkAllAsRead(visibleNotifs),
                          borderRadius: BorderRadius.circular(6),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            child: Text(
                              'Đánh dấu đã đọc',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF00897B),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              // ─── DANH SÁCH THÔNG BÁO ───
              Flexible(
                child: (user == null && widget.notificationsStream == null)
                    ? _buildLoginPrompt()
                    : _buildNotificationList(
                        filteredNotifs,
                        isEffectiveRead: isEffectiveRead,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF00897B).withAlpha(28)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? const Color(0xFF00695C)
                : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationList(
    List<AppNotification> list, {
    required bool Function(AppNotification) isEffectiveRead,
  }) {
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 46,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              _filter == _NotifFilter.unread
                  ? 'Bạn đã đọc hết tất cả thông báo.'
                  : 'Chưa có thông báo nào.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: widget.isDropdown,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final n = list[index];
        final isBooking = n.type == 'booking';
        final isRoomUpdate =
            n.type == 'room_approved' || n.type == 'room_rejected';
        final effectiveRead = isEffectiveRead(n);

        return _NotifTile(
          icon: _iconForType(n.type),
          iconColor: _colorForType(n.type),
          title: n.title,
          body: n.body,
          time: _formatNotifTime(n.createdAt),
          isRead: effectiveRead,
          actionLabel: isBooking
              ? 'Xem lịch hẹn →'
              : isRoomUpdate
                  ? 'Xem tin của tôi →'
                  : null,
          onMarkAsRead: effectiveRead ? null : () => _handleMarkAsRead(n),
          onDelete: () => _handleDeleteNotification(n),
          onTap: () async {
            final nav = Navigator.of(context);
            if (!effectiveRead) {
              await _handleMarkAsRead(n);
            }
            if (isBooking) {
              widget.onNavigateToBookings();
            } else if (isRoomUpdate) {
              nav.pop();
              nav.pushNamed('/my-rooms');
            }
          },
        );
      },
    );
  }

  Widget _buildLoginPrompt() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 34,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Vui lòng đăng nhập để xem thông báo',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: widget.onNavigateToLogin,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF1A1A2E), width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Đăng ký / Đăng nhập',
                style: TextStyle(
                  color: Color(0xFF1A1A2E),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifTile extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final bool isRead;
  final VoidCallback? onTap;
  final VoidCallback? onMarkAsRead;
  final VoidCallback onDelete;
  final String? actionLabel;

  const _NotifTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
    required this.actionLabel,
  });

  @override
  State<_NotifTile> createState() => _NotifTileState();
}

class _NotifTileState extends State<_NotifTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: _hovered
                ? const Color(0xFFF1F5F9)
                : widget.isRead
                    ? Colors.transparent
                    : const Color(0xFF00897B).withAlpha(10),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar tròn kiểu Facebook + badge nhỏ góc dưới phải
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: widget.iconColor.withAlpha(26),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.icon, color: widget.iconColor, size: 22),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: widget.iconColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Icon(
                          widget.icon,
                          color: Colors.white,
                          size: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Nội dung
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight:
                            widget.isRead ? FontWeight.w500 : FontWeight.w700,
                        fontSize: 13.5,
                        height: 1.3,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.time,
                          style: TextStyle(
                            color: widget.isRead
                                ? Colors.grey.shade500
                                : const Color(0xFF00897B),
                            fontSize: 11.5,
                            fontWeight: widget.isRead
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                        ),
                        if (widget.actionLabel != null)
                          Text(
                            widget.actionLabel!,
                            style: const TextStyle(
                              color: Color(0xFF00897B),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Nút '...' thao tác (Đánh dấu đã đọc / Xóa) + Chấm xanh unread
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<String>(
                    tooltip: 'Tùy chọn',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _hovered ? Colors.white : Colors.transparent,
                        shape: BoxShape.circle,
                        border: _hovered
                            ? Border.all(color: const Color(0xFFE2E8F0))
                            : null,
                      ),
                      child: Icon(
                        Icons.more_horiz_rounded,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (value) {
                      if (value == 'read') {
                        widget.onMarkAsRead?.call();
                      } else if (value == 'delete') {
                        widget.onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      if (widget.onMarkAsRead != null)
                        const PopupMenuItem<String>(
                          value: 'read',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 17,
                                color: Color(0xFF00897B),
                              ),
                              SizedBox(width: 8),
                              Text('Đánh dấu là đã đọc'),
                            ],
                          ),
                        ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                              color: Colors.redAccent,
                            ),
                            SizedBox(width: 8),
                            Text('Xóa thông báo'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 10,
                    child: widget.isRead
                        ? null
                        : Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFF00897B),
                              shape: BoxShape.circle,
                            ),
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
