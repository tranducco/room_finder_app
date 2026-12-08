import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/guards/auth_guard.dart';
import '../../../data/auth_service.dart';
import '../../../data/direct_chat_service.dart';
import '../../../data/notification_service.dart';
import '../../../data/room_service.dart';
import '../../../domain/models/app_notification.dart';
import '../../widgets/app_button_style.dart';
import '../../widgets/app_logo.dart';
import '../home_tab.dart';

class DesktopHeader extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final TextEditingController? searchController;
  final VoidCallback? onRefresh;
  final VoidCallback? onOpenFilter;
  final VoidCallback? onSubmitSearch;
  final VoidCallback? onOpenAreaPicker;
  final String selectedAreaLabel;
  final int activeFilterCount;

  const DesktopHeader({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.searchController,
    this.onRefresh,
    this.onOpenFilter,
    this.onSubmitSearch,
    this.onOpenAreaPicker,
    this.selectedAreaLabel = 'Hà Nội',
    this.activeFilterCount = 0,
  });

  @override
  State<DesktopHeader> createState() => _DesktopHeaderState();
}

class _DesktopHeaderState extends State<DesktopHeader> {
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();
  final RoomService _roomService = RoomService();
  final DirectChatService _directChatService = DirectChatService();
  final GlobalKey _notifBellKey = GlobalKey();

  Map<String, dynamic>? _userProfile;
  String _userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted) {
        _loadUserProfile();
      }
    });
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final profile = await _authService.getUserProfile(user.uid);
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _userRole = profile?['role'] as String? ?? 'user';
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _userProfile = null;
          _userRole = 'user';
        });
      }
    }
  }

  void _openNotificationsDialog(BuildContext context) {
    final RenderBox? bellBox =
        _notifBellKey.currentContext?.findRenderObject() as RenderBox?;
    final screenWidth = MediaQuery.of(context).size.width;
    double topOffset = 68;
    double rightOffset = 24;

    if (bellBox != null) {
      final pos = bellBox.localToGlobal(Offset.zero);
      topOffset = pos.dy + bellBox.size.height + 8;
      rightOffset =
          (screenWidth - (pos.dx + bellBox.size.width)).clamp(12.0, screenWidth - 412);
    }

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Đóng thông báo',
      barrierColor: Colors.black.withAlpha(28),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (ctx, _, _) {
        return Stack(
          children: [
            Positioned(
              top: topOffset,
              right: rightOffset,
              width: 400,
              child: Material(
                color: Colors.transparent,
                child: NotificationSheet(
                  isDropdown: true,
                  onNavigateToBookings: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/my-bookings');
                  },
                  onNavigateToLogin: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/login');
                  },
                ),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Widget _statChip(IconData icon, String label, {VoidCallback? onTap}) {
    return HoverWidget(
      onTap: onTap ?? () {},
      builder: (context, isHovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isHovered ? const Color(0xFFE0F2F1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: const Color(0xFF00897B)),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1A1A2E),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 3),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Color(0xFF1A1A2E),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompactDesktop = screenWidth < 1100;
    final horizontalPad = isCompactDesktop ? 16.0 : 24.0;
    final actionGap = isCompactDesktop ? 5.0 : 7.0;
    final displayName = _userProfile?['fullName'] as String? ??
        user?.displayName ??
        (user?.email != null ? user!.email!.split('@').first : 'Người dùng');
    final avatarUrl = _userProfile?['avatarUrl'] as String? ?? user?.photoURL ?? '';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF00695C),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background image: header_bg.png (Dùng ảnh header-bg làm toàn bộ nền header)
          Positioned.fill(
            child: Image.asset(
              'assets/images/header_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, _, _) => Image.network(
                'header_bg.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
          ),

          // Lớp phủ gradient nhẹ giúp tiêu đề & các nút trên header nổi bật, dễ đọc
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF004D40).withAlpha(115),
                      const Color(0xFF00695C).withAlpha(70),
                      const Color(0xFF004D40).withAlpha(95),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Nội dung Header
          Padding(
            padding: EdgeInsets.fromLTRB(horizontalPad, 10, horizontalPad, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── 1. HÀNG ĐIỀU HƯỚNG & TIỆN ÍCH TRÊN CÙNG ───
                Row(
                  children: [
                    // LOGO & TÊN THƯƠNG HIỆU (Bấm để về Home)
                    InkWell(
                      onTap: () => widget.onTabSelected(0),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const AppLogo(size: 30),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Trọ Tốt',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                Text(
                                  'Tìm phòng trọ Hà Nội',
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(210),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(width: isCompactDesktop ? 10 : 16),

                    // CÁC NÚT ĐIỀU HƯỚNG TRANG CHỦ & ĐÃ LƯU
                    _navItem(
                      icon: Icons.home_rounded,
                      label: 'Trang chủ',
                      isSelected: widget.currentIndex == 0,
                      onTap: () => widget.onTabSelected(0),
                      compact: isCompactDesktop,
                    ),
                    SizedBox(width: actionGap),

                    // Nút "Đã lưu" có badge đếm số phòng yêu thích
                    if (user != null)
                      StreamBuilder<List<String>>(
                        stream: _roomService.getFavoriteRoomIdsStream(user.uid),
                        builder: (context, snapshot) {
                          final count = (snapshot.data ?? []).length;
                          final isFavSelected = widget.currentIndex == 1;
                          return _navItem(
                            icon: count > 0 || isFavSelected
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            label: 'Đã lưu',
                            badgeCount: count,
                            isSelected: isFavSelected,
                            accentIconColor: count > 0 ? const Color(0xFFEF4444) : null,
                            onTap: () => widget.onTabSelected(1),
                            compact: isCompactDesktop,
                          );
                        },
                      )
                    else
                      _navItem(
                        icon: Icons.favorite_border_rounded,
                        label: 'Đã lưu',
                        isSelected: widget.currentIndex == 1,
                        onTap: () {
                          // Guest: hiện bottom sheet yêu cầu đăng nhập
                          AuthGuard.requireLogin(
                            context,
                            featureName: 'Danh sách phòng đã lưu',
                          );
                        },
                        compact: isCompactDesktop,
                      ),
                    SizedBox(width: actionGap),
                    _navItem(
                      icon: Icons.bolt_rounded,
                      label: 'Gói VIP',
                      isSelected: false,
                      accentIconColor: const Color(0xFFFFD54F),
                      onTap: () => Navigator.pushNamed(context, '/packages'),
                      compact: isCompactDesktop,
                    ),

                    const Spacer(),

                    // CÁC TIỆN ÍCH PHẢI: THÔNG BÁO, TIN NHẮN, LỊCH HẸN, DỮ LIỆU MẪU, LÀM MỚI
                    if (user != null)
                      StreamBuilder<List<AppNotification>>(
                        stream: _notificationService.getUserNotificationsStream(user.uid, user.email),
                        builder: (context, snapshot) {
                          final unreadCount = (snapshot.data ?? []).where((n) => !n.isRead).length;
                          return KeyedSubtree(
                            key: _notifBellKey,
                            child: _headerIconButton(
                              icon: Icons.notifications_outlined,
                              tooltip: 'Thông báo',
                              badgeCount: unreadCount,
                              onTap: () => _openNotificationsDialog(context),
                            ),
                          );
                        },
                      )
                    else
                      _headerIconButton(
                        icon: Icons.notifications_outlined,
                        tooltip: 'Thông báo',
                        onTap: () => AuthGuard.requireLogin(
                          context,
                          featureName: 'Xem thông báo',
                        ),
                      ),
                    SizedBox(width: actionGap),

                    if (user != null)
                      StreamBuilder<int>(
                        stream: _directChatService.getTotalUnreadCountStream(user.uid),
                        builder: (context, snapshot) {
                          return _headerIconButton(
                            icon: Icons.chat_bubble_outline_rounded,
                            tooltip: 'Tin nhắn',
                            badgeCount: snapshot.data ?? 0,
                            onTap: () => Navigator.pushNamed(context, '/chats'),
                          );
                        },
                      )
                    else
                      _headerIconButton(
                        icon: Icons.chat_bubble_outline_rounded,
                        tooltip: 'Tin nhắn',
                        onTap: () => AuthGuard.requireLogin(
                          context,
                          featureName: 'Nhắn tin với chủ trọ',
                        ),
                      ),
                    SizedBox(width: actionGap),

                    _headerIconButton(
                      icon: Icons.calendar_month_outlined,
                      tooltip: 'Lịch hẹn xem phòng',
                      onTap: () {
                        if (!AuthGuard.requireLogin(
                          context,
                          featureName: 'Lịch hẹn xem phòng',
                        )) {
                          return;
                        }
                        Navigator.pushNamed(context, '/my-bookings');
                      },
                    ),
                    SizedBox(width: actionGap),

                    if (widget.onRefresh != null) ...[
                      _headerIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: 'Làm mới',
                        onTap: widget.onRefresh!,
                      ),
                      SizedBox(width: isCompactDesktop ? 6 : 10),
                    ],

                    // TÀI KHOẢN NGƯỜI DÙNG (SOLID WHITE PILL STYLE)
                    if (user == null)
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                        icon: const Icon(Icons.login_rounded, size: 17),
                        label: const Text(
                          'Đăng nhập',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1A1A2E),
                          elevation: 3,
                          shadowColor: Colors.black38,
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompactDesktop ? 12 : 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      )
                    else
                      Theme(
                        data: Theme.of(context).copyWith(
                          hoverColor: Colors.transparent,
                        ),
                        child: PopupMenuButton<String>(
                          offset: const Offset(0, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 8,
                          onSelected: (value) async {
                            if (value == 'profile') {
                              widget.onTabSelected(2);
                            } else if (value == 'my_rooms') {
                              Navigator.pushNamed(context, '/my-rooms');
                            } else if (value == 'chats') {
                              Navigator.pushNamed(context, '/chats');
                            } else if (value == 'bookings') {
                              Navigator.pushNamed(context, '/my-bookings');
                            } else if (value == 'admin') {
                              Navigator.pushNamed(context, '/admin');
                            } else if (value == 'logout') {
                              await _authService.logout();
                              if (context.mounted) {
                                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                              }
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem<String>(
                              enabled: false,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: const Color(0xFF00695C).withAlpha(40),
                                      backgroundImage: (avatarUrl.isNotEmpty && avatarUrl.startsWith('http'))
                                          ? NetworkImage(avatarUrl)
                                          : null,
                                      child: (avatarUrl.isEmpty || !avatarUrl.startsWith('http'))
                                          ? Text(
                                              displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF00695C),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Color(0xFF1A1A2E),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            user.email ?? '',
                                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: _userRole == 'admin' ? Colors.amber.shade100 : const Color(0xFFE0F2F1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              _userRole == 'admin' ? 'Quản trị viên (Admin)' : 'Người dùng',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: _userRole == 'admin' ? Colors.amber.shade900 : const Color(0xFF00796B),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'profile',
                              child: Row(
                                children: [
                                  Icon(Icons.person_outline_rounded, size: 18, color: Color(0xFF00897B)),
                                  SizedBox(width: 10),
                                  Text('Trang cá nhân', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'my_rooms',
                              child: Row(
                                children: [
                                  Icon(Icons.home_work_outlined, size: 18, color: Color(0xFF00897B)),
                                  SizedBox(width: 10),
                                  Text('Tin đăng của tôi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'chats',
                              child: Row(
                                children: [
                                  Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Color(0xFF00897B)),
                                  SizedBox(width: 10),
                                  Text('Tin nhắn', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'bookings',
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_month_outlined, size: 18, color: Color(0xFF00897B)),
                                  SizedBox(width: 10),
                                  Text('Lịch hẹn xem phòng', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            if (_userRole == 'admin') ...[
                              const PopupMenuDivider(),
                              const PopupMenuItem<String>(
                                value: 'admin',
                                child: Row(
                                  children: [
                                    Icon(Icons.admin_panel_settings_outlined, size: 18, color: Colors.amber),
                                    SizedBox(width: 10),
                                    Text('Admin Dashboard', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amber)),
                                  ],
                                ),
                              ),
                            ],
                            const PopupMenuDivider(),
                            const PopupMenuItem<String>(
                              value: 'logout',
                              child: Row(
                                children: [
                                  Icon(Icons.logout_rounded, size: 18, color: Colors.redAccent),
                                  SizedBox(width: 10),
                                  Text('Đăng xuất', style: TextStyle(fontSize: 13, color: Colors.redAccent, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(38),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: const Color(0xFFE0F2F1),
                                  backgroundImage: (avatarUrl.isNotEmpty && avatarUrl.startsWith('http'))
                                      ? NetworkImage(avatarUrl)
                                      : null,
                                  child: (avatarUrl.isEmpty || !avatarUrl.startsWith('http'))
                                      ? Text(
                                          displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00695C),
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 7),
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: isCompactDesktop ? 68 : 96),
                                  child: Text(
                                    displayName,
                                    style: const TextStyle(
                                      color: Color(0xFF1A1A2E),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF1A1A2E),
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    SizedBox(width: isCompactDesktop ? 8 : 12),

                    // NÚT NỔI BẬT ĐĂNG TIN (HIGH-CONTRAST PILL STYLE)
                    ElevatedButton.icon(
                      onPressed: () {
                        if (!AuthGuard.requireLogin(
                          context,
                          featureName: 'Đăng tin phòng trọ',
                        )) {
                          return;
                        }
                        Navigator.pushNamed(context, '/create-room');
                      },
                      icon: const Icon(Icons.post_add_rounded, size: 18),
                      label: const Text(
                        'ĐĂNG TIN',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 0.4,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6F00),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: Colors.black45,
                        side: BorderSide(color: Colors.white.withAlpha(90), width: 1),
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompactDesktop ? 13 : 17,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                    ),
                  ],
                ),

                // ─── 2. SLOGAN & THANH TÌM KIẾM (CHỈ KHI Ở TRANG CHỦ) ───
                if (widget.currentIndex == 0) ...[
                  const SizedBox(height: 8),
                  // Slogan & Location
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hệ thống Tìm kiếm & Cho thuê Phòng trọ Hà Nội',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _statChip(
                        Icons.location_on_rounded,
                        widget.selectedAreaLabel,
                        onTap: widget.onOpenAreaPicker,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Thanh tìm kiếm + Nút Lọc nổi bật
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(32),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: widget.searchController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) => widget.onSubmitSearch?.call(),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Tìm theo khu vực, tên đường, trường đại học...',
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 13.5,
                                    ),
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.only(left: 14, right: 6),
                                      child: Icon(
                                        Icons.search_rounded,
                                        color: Color(0xFF1A1A2E),
                                        size: 21,
                                      ),
                                    ),
                                    prefixIconConstraints:
                                        const BoxConstraints(minWidth: 42),
                                    suffixIcon: (widget.searchController != null)
                                        ? ValueListenableBuilder<TextEditingValue>(
                                            valueListenable:
                                                widget.searchController!,
                                            builder: (context, value, _) {
                                              if (value.text.isEmpty) {
                                                return const SizedBox.shrink();
                                              }
                                              return IconButton(
                                                icon: const Icon(
                                                  Icons.clear,
                                                  size: 18,
                                                ),
                                                onPressed: () =>
                                                    widget.searchController!.clear(),
                                                color: const Color(0xFF4B5563),
                                              );
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding:
                                        const EdgeInsets.symmetric(vertical: 13),
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: widget.onSubmitSearch,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00897B),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  minimumSize: const Size(0, 38),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text(
                                  'Tìm kiếm',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      HoverWidget(
                        onTap: widget.onOpenFilter ?? () {},
                        builder: (context, isHovered) {
                          final hasFilters = widget.activeFilterCount > 0;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            transform: Matrix4.translationValues(0, isHovered ? -1.5 : 0, 0),
                            decoration: BoxDecoration(
                              color: hasFilters
                                  ? const Color(0xFF00897B)
                                  : (isHovered ? const Color(0xFFE0F2F1) : Colors.white),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: hasFilters
                                    ? Colors.white.withAlpha(180)
                                    : (isHovered ? const Color(0xFF80CBC4) : Colors.white),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(isHovered ? 45 : 32),
                                  blurRadius: isHovered ? 14 : 10,
                                  offset: Offset(0, isHovered ? 5 : 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.tune_rounded,
                                  color: hasFilters ? Colors.white : const Color(0xFF1A1A2E),
                                  size: 19,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Bộ lọc',
                                  style: TextStyle(
                                    color: hasFilters ? Colors.white : const Color(0xFF1A1A2E),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (hasFilters) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.white, width: 1.2),
                                    ),
                                    child: Text(
                                      '${widget.activeFilterCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int badgeCount = 0,
    Color? accentIconColor,
    bool compact = false,
  }) {
    return HoverWidget(
      onTap: onTap,
      builder: (context, isHovered) {
        final bgColor = isSelected
            ? Colors.white
            : (isHovered ? Colors.white.withAlpha(55) : Colors.black.withAlpha(55));
        final textColor = isSelected ? const Color(0xFF00695C) : Colors.white;
        final iconColor = isSelected
            ? (accentIconColor ?? const Color(0xFF00695C))
            : (accentIconColor ?? Colors.white);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 13,
            vertical: 7.5,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? Colors.white
                  : (isHovered ? Colors.white : Colors.white.withAlpha(115)),
              width: 1.2,
            ),
            boxShadow: isSelected || isHovered
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: iconColor, size: 18),
                  if (badgeCount > 0)
                    Positioned(
                      top: -5,
                      right: -7,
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
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Tooltip(
      message: tooltip,
      child: HoverWidget(
        onTap: onTap,
        builder: (context, isHovered) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            transform: Matrix4.translationValues(0, isHovered ? -1.5 : 0, 0),
            decoration: BoxDecoration(
              color: isHovered ? const Color(0xFFE0F2F1) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isHovered ? const Color(0xFF80CBC4) : Colors.white,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isHovered ? 50 : 36),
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
                  size: 19.5,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -3,
                    right: -3,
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
