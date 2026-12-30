import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/guards/auth_guard.dart';
import '../../../core/navigation/app_route_codec.dart';
import '../../../core/search/search_history_service.dart';
import '../../../core/search/smart_search_utils.dart';
import '../../../data/auth_service.dart';
import '../../../data/direct_chat_service.dart';
import '../../../data/notification_service.dart';
import '../../../data/room_service.dart';
import '../../../domain/models/app_notification.dart';
import '../../widgets/app_button_style.dart';
import '../../widgets/app_image.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/search_suggestions_overlay.dart';
import '../home_tab.dart';

class DesktopHeader extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int>? onTabSelected;
  final bool isSearchActive;
  final bool isVipActive;
  final TextEditingController? searchController;
  final VoidCallback? onRefresh;
  final VoidCallback? onOpenFilter;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSubmitSearch;
  final VoidCallback? onClearSearch;
  final VoidCallback? onOpenAreaPicker;
  final String selectedAreaLabel;
  final int activeFilterCount;

  const DesktopHeader({
    super.key,
    this.currentIndex = -1,
    this.onTabSelected,
    this.isSearchActive = false,
    this.isVipActive = false,
    this.searchController,
    this.onRefresh,
    this.onOpenFilter,
    this.onSearchChanged,
    this.onSubmitSearch,
    this.onClearSearch,
    this.onOpenAreaPicker,
    this.selectedAreaLabel = 'Hà Nội',
    this.activeFilterCount = 0,
  });

  @override
  State<DesktopHeader> createState() => _DesktopHeaderState();
}

class _DesktopHeaderState extends State<DesktopHeader> {
  AuthService? _authServiceInstance;
  AuthService get _authService => _authServiceInstance ??= AuthService();
  NotificationService? _notificationServiceInstance;
  NotificationService get _notificationService =>
      _notificationServiceInstance ??= NotificationService();
  RoomService? _roomServiceInstance;
  RoomService get _roomService => _roomServiceInstance ??= RoomService();
  DirectChatService? _directChatServiceInstance;
  DirectChatService get _directChatService =>
      _directChatServiceInstance ??= DirectChatService();

  final GlobalKey _notifBellKey = GlobalKey();
  TextEditingController? _ownedSearchCtrl;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  User? get _safeCurrentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  TextEditingController get _effectiveSearchCtrl {
    if (widget.searchController != null) return widget.searchController!;
    return _ownedSearchCtrl ??= TextEditingController();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    _searchFocusNode.dispose();
    _ownedSearchCtrl?.dispose();
    super.dispose();
  }

  void _handleTabTap(int index) {
    if (widget.onTabSelected != null) {
      widget.onTabSelected!(index);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouteCodec.encodeHomeUri(tabIndex: index),
      (route) => false,
    );
  }

  final FocusNode _searchFocusNode = FocusNode();

  void _handleSearchSubmit() {
    _searchFocusNode.unfocus();
    final raw = _effectiveSearchCtrl.text.trim();
    if (raw.isNotEmpty) {
      SearchHistoryService.addQuery(raw);
    }
    if (widget.onSubmitSearch != null) {
      widget.onSubmitSearch!();
      return;
    }
    Navigator.pushNamed(
      context,
      AppRouteCodec.encodeSearchUri(
        SmartSearchUtils.buildCriteriaFromNaturalQuery(raw),
      ),
    );
  }

  Map<String, dynamic>? _userProfile;
  String _userRole = 'user';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    try {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (mounted) {
          _loadUserProfile();
        }
      });
    } catch (_) {}
  }

  Future<void> _loadUserProfile() async {
    await _profileSub?.cancel();
    _profileSub = null;

    final user = _safeCurrentUser;
    if (user != null) {
      final profile = await _authService.getUserProfile(user.uid);
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _userRole = profile?['role'] as String? ?? 'user';
        });
      }
      try {
        _profileSub = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots()
            .listen((snap) {
          if (!mounted || !snap.exists) return;
          final data = snap.data();
          setState(() {
            _userProfile = data;
            _userRole = data?['role'] as String? ?? 'user';
          });
        });
      } catch (_) {}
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

  @override
  Widget build(BuildContext context) {
    final user = _safeCurrentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompactDesktop = screenWidth < 1100;
    final isNarrowDesktop = screenWidth < 980;
    final horizontalPad = isNarrowDesktop ? 12.0 : (isCompactDesktop ? 16.0 : 24.0);
    final actionGap = isNarrowDesktop ? 2.0 : (isCompactDesktop ? 5.0 : 7.0);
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

          // Nội dung Header (1 hàng gọn gàng)
          Padding(
            padding: EdgeInsets.fromLTRB(horizontalPad, 10, horizontalPad, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── 1. HÀNG ĐIỀU HƯỚNG & TIỆN ÍCH TRÊN CÙNG ───
                Row(
                  children: [
                    // LOGO & TÊN THƯƠNG HIỆU (Bấm để về Home)
                    InkWell(
                      onTap: () => _handleTabTap(0),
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
                            const SizedBox(width: 8),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Trọ Tốt',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                Text(
                                  'Tìm phòng toàn quốc',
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

                    SizedBox(width: isCompactDesktop ? 10 : 12),

                    // VẠCH NGĂN NHẸ GIỮA LOGO VÀ MENU GIỐNG ẢNH 1
                    Container(
                      width: 1,
                      height: 24,
                      color: Colors.white.withAlpha(70),
                    ),
                    SizedBox(width: isCompactDesktop ? 8 : 12),

                    // CÁC NÚT ĐIỀU HƯỚNG GỌN GÀNG: Trang chủ, Đã lưu, Gói VIP
                    _navItem(
                      label: 'Trang chủ',
                      isSelected: widget.currentIndex == 0,
                      onTap: () => _handleTabTap(0),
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
                            label: 'Đã lưu',
                            badgeCount: count,
                            isSelected: isFavSelected,
                            onTap: () => _handleTabTap(1),
                            compact: isCompactDesktop,
                          );
                        },
                      )
                    else
                      _navItem(
                        label: 'Đã lưu',
                        isSelected: widget.currentIndex == 1,
                        onTap: () {
                          AuthGuard.requireLogin(
                            context,
                            featureName: 'Danh sách phòng đã lưu',
                          );
                        },
                        compact: isCompactDesktop,
                      ),
                    SizedBox(width: actionGap),
                    _navItem(
                      label: 'Gói VIP',
                      isSelected: widget.isVipActive,
                      onTap: widget.isVipActive
                          ? () {}
                          : () => Navigator.pushNamed(context, '/packages'),
                      compact: isCompactDesktop,
                    ),

                    SizedBox(width: isCompactDesktop ? 10 : 14),

                    // THANH TÌM KIẾM PILL GIỐNG ẢNH 1 (TỰ CO GIÃN KHÔNG OVERFLOW)
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 96) {
                            return Align(
                              alignment: Alignment.centerRight,
                              child: _headerIconButton(
                                icon: Icons.search_rounded,
                                tooltip: 'Tìm kiếm',
                                onTap: _handleSearchSubmit,
                              ),
                            );
                          }
                          final showSearchLabel = constraints.maxWidth >= 210;
                          return Align(
                            alignment: Alignment.center,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: SearchSuggestionsAnchor(
                                controller: _effectiveSearchCtrl,
                                focusNode: _searchFocusNode,
                                onSuggestionSelected: (_) =>
                                    _handleSearchSubmit(),
                                child: Container(
                                  height: 40,
                                  padding: const EdgeInsets.only(right: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(26),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _effectiveSearchCtrl,
                                          focusNode: _searchFocusNode,
                                          textInputAction:
                                              TextInputAction.search,
                                          onChanged: widget.onSearchChanged,
                                          onSubmitted: (_) =>
                                              _handleSearchSubmit(),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF1A1A2E),
                                        ),
                                        decoration: InputDecoration(
                                          hintText: showSearchLabel
                                              ? 'Tìm phòng, khu vực, trường đại học...'
                                              : 'Tìm phòng...',
                                          hintStyle: const TextStyle(
                                            color: Color(0xFF6B7280),
                                            fontSize: 12.5,
                                          ),
                                          prefixIcon: const Padding(
                                            padding: EdgeInsets.only(
                                                left: 10, right: 4),
                                            child: Icon(
                                              Icons.search_rounded,
                                              color: Color(0xFFFF6F00),
                                              size: 19,
                                            ),
                                          ),
                                          prefixIconConstraints:
                                              const BoxConstraints(minWidth: 32),
                                          suffixIcon: ValueListenableBuilder<
                                              TextEditingValue>(
                                            valueListenable: _effectiveSearchCtrl,
                                            builder: (context, value, _) {
                                              if (value.text.isEmpty) {
                                                return const SizedBox.shrink();
                                              }
                                              return IconButton(
                                                icon: const Icon(
                                                  Icons.clear,
                                                  size: 16,
                                                ),
                                                onPressed: () {
                                                  _effectiveSearchCtrl.clear();
                                                  if (widget.onClearSearch != null) {
                                                    widget.onClearSearch!();
                                                  } else {
                                                    widget.onSearchChanged?.call('');
                                                  }
                                                },
                                                color: const Color(0xFF4B5563),
                                              );
                                            },
                                          ),
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 32,
                                      child: showSearchLabel
                                          ? ElevatedButton(
                                              onPressed: _handleSearchSubmit,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF00796B),
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 15,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                              ),
                                              child: const Text(
                                                'Tìm kiếm',
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            )
                                          : IconButton(
                                              onPressed: _handleSearchSubmit,
                                              tooltip: 'Tìm kiếm',
                                              style: IconButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF00796B),
                                                foregroundColor: Colors.white,
                                                padding: EdgeInsets.zero,
                                                minimumSize: const Size(32, 32),
                                              ),
                                              icon: const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 17,
                                              ),
                                            ),
                                    ),
                                  ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(width: isCompactDesktop ? 10 : 16),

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
                    SizedBox(width: isCompactDesktop ? 6 : 10),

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
                              _handleTabTap(2);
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
                                    _buildAvatarCircle(
                                      avatarUrl: avatarUrl,
                                      displayName: displayName,
                                      radius: 20,
                                      fontSize: 16,
                                      bgColor: const Color(0xFF00695C).withAlpha(40),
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
                                    Icon(Icons.admin_panel_settings_outlined, size: 18, color: Color(0xFFB45309)),
                                    SizedBox(width: 10),
                                    Text('Admin Dashboard', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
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
                                _buildAvatarCircle(
                                  avatarUrl: avatarUrl,
                                  displayName: displayName,
                                  radius: 14,
                                  fontSize: 12,
                                  bgColor: const Color(0xFFE0F2F1),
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

                    // NÚT ĐĂNG TIN 3D NỔI BẬT
                    HoverWidget(
                      onTap: () {
                        if (!AuthGuard.requireLogin(
                          context,
                          featureName: 'Đăng tin phòng trọ',
                        )) {
                          return;
                        }
                        Navigator.pushNamed(context, '/create-room');
                      },
                      builder: (context, isHovered) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          transform: Matrix4.translationValues(
                            0,
                            isHovered ? -1.0 : 0.0,
                            0,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompactDesktop ? 16 : 20,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: isHovered
                                  ? const [Color(0xFFD94E14), Color(0xFFB53B09)]
                                  : const [Color(0xFFC2410C), Color(0xFFA83507)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFE06A38),
                              width: 1,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF6B2406),
                                offset: Offset(0, 4),
                                blurRadius: 0,
                              ),
                              BoxShadow(
                                color: Colors.black38,
                                offset: Offset(0, 6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_square,
                                color: Colors.white,
                                size: 17,
                              ),
                              SizedBox(width: 7),
                              Text(
                                'ĐĂNG TIN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarCircle({
    required String avatarUrl,
    required String displayName,
    required double radius,
    required double fontSize,
    required Color bgColor,
  }) {
    final size = radius * 2;
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF00695C),
        ),
      ),
    );
    final trimmed = avatarUrl.trim();
    if (trimmed.isEmpty) return fallback;
    return ClipOval(
      child: AppImage(
        imageUrl: trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: fallback,
        errorWidget: fallback,
      ),
    );
  }

  Widget _navItem({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int badgeCount = 0,
    bool compact = false,
  }) {
    return HoverWidget(
      onTap: onTap,
      builder: (context, isHovered) {
        final bgColor = isSelected
            ? Colors.white
            : (isHovered ? Colors.white.withAlpha(35) : Colors.transparent);
        final textColor = isSelected ? const Color(0xFF00695C) : Colors.white;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 13,
            vertical: 7.5,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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
            duration: const Duration(milliseconds: 160),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color:
                  isHovered ? Colors.white.withAlpha(40) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 21,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF00695C), width: 1.2),
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 15, minHeight: 15),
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
