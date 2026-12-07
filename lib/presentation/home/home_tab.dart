import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';

import '../../core/guards/auth_guard.dart';
import '../../data/direct_chat_service.dart';
import '../../data/notification_service.dart';
import '../../data/room_service.dart';
import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';
import '../search/widgets/area_picker_dialog.dart';
import '../widgets/app_button_style.dart';
import '../widgets/app_logo.dart';
import '../widgets/room_card.dart';
import 'widgets/ai_chat_sheet.dart';
import 'widgets/home_app_footer.dart';
import 'widgets/home_banner_carousel.dart';
import 'widgets/home_header_widgets.dart';
import 'widgets/notification_sheet.dart';
import 'widgets/room_filter_sheet.dart';

export 'widgets/notification_sheet.dart' show NotificationSheet;

class HomeTab extends StatefulWidget {
  final TextEditingController? searchController;

  const HomeTab({
    super.key,
    this.searchController,
  });

  @override
  State<HomeTab> createState() => HomeTabState();
}

class HomeTabState extends State<HomeTab> {
  final RoomService _roomService = RoomService();
  late final TextEditingController _searchController;
  final ScrollController _scrollController = ScrollController();

  List<Room> _allRooms = [];
  Set<String> _favoriteRoomIds = {};
  bool _isLoadingRooms = true;
  int _notificationCount = 0;
  StreamSubscription? _notifSubscription;
  final NotificationService _notificationService = NotificationService();
  final DirectChatService _directChatService = DirectChatService();

  // Trạng thái bộ lọc tạm khi người dùng mở Bộ lọc từ Trang chủ
  final RangeValues _priceRange = const RangeValues(1, 15);
  final RangeValues _areaRange = const RangeValues(15, 80);
  final Set<String> _requiredAmenities = {};
  final String _selectedRoomTypeFilter = 'Tất cả';

  static const List<({String district, String subtitle, IconData icon})>
      _featuredDistricts = [
    (
      district: 'Cầu Giấy',
      subtitle: 'Gần ĐH Quốc Gia, ĐH Sư Phạm, Duy Tân',
      icon: Icons.school_outlined,
    ),
    (
      district: 'Đống Đa',
      subtitle: 'Gần ĐH Thủy Lợi, Công Đoàn, Chùa Bộc',
      icon: Icons.location_city_rounded,
    ),
    (
      district: 'Thanh Xuân',
      subtitle: 'Gần Nguyễn Trãi, Royal City, Triều Khúc',
      icon: Icons.apartment_rounded,
    ),
    (
      district: 'Hà Đông',
      subtitle: 'Gần Học viện Bưu Chính, Kiến Trúc, Văn Quán',
      icon: Icons.train_outlined,
    ),
    (
      district: 'Nam Từ Liêm',
      subtitle: 'Gần Mỹ Đình, Mễ Trì, Phùng Khoang',
      icon: Icons.stadium_outlined,
    ),
    (
      district: 'Hai Bà Trưng',
      subtitle: 'Gần Bách Khoa, Kinh Tế Quốc Dân, Xây Dựng',
      icon: Icons.account_balance_outlined,
    ),
    (
      district: 'Ba Đình',
      subtitle: 'Gần Đội Cấn, Kim Mã, Nguyễn Chí Thanh',
      icon: Icons.park_outlined,
    ),
    (
      district: 'Bắc Từ Liêm',
      subtitle: 'Gần Hoàng Quốc Việt, Học viện Tài Chính',
      icon: Icons.explore_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ?? TextEditingController();
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _notifSubscription?.cancel();
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    super.dispose();
  }

  void loadData({bool forceRefresh = false}) =>
      _loadData(forceRefresh: forceRefresh);
  void openFilterSheet() => _openFilterSheet();
  void submitSearchFromHeader() => _navigateToSearch(
        RoomSearchCriteria(query: _searchController.text.trim()),
      );
  void openAreaPickerFromHeader() => _openAreaPicker();
  int get activeFilterCount => 0;

  void _navigateToSearch(RoomSearchCriteria criteria) {
    Navigator.pushNamed(
      context,
      '/search',
      arguments: criteria,
    );
  }

  Future<void> _openAreaPicker() async {
    final res = await AreaPickerDialog.show(
      context,
      initialDistrict: 'Tất cả',
      initialWard: 'Tất cả',
      availableRooms: _allRooms,
    );
    if (res == null || !mounted) return;
    _navigateToSearch(
      RoomSearchCriteria(
        query: _searchController.text.trim(),
        district: res.district,
        ward: res.ward,
        nearbyQuery: res.nearbyQuery,
      ),
    );
  }

  Future<void> seedData() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Đang nạp dữ liệu mẫu (${RoomService.mockRoomCount} phòng)...',
        ),
      ),
    );
    try {
      final count = await _roomService.seedMockData();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Đã nạp thành công $count phòng mẫu lên Firestore!'),
          backgroundColor: const Color(0xFF00897B),
        ),
      );
      _loadData(forceRefresh: true);
    } catch (e) {
      if (!mounted) return;
      final errText = e.toString().contains('permission-denied')
          ? 'Không có quyền ghi dữ liệu mẫu. Vui lòng đăng nhập bằng tài khoản Admin!'
          : 'Không thể đẩy dữ liệu mẫu lên Firestore: $e';
      messenger.showSnackBar(
        SnackBar(
          content: Text(errText),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    if (mounted) setState(() => _isLoadingRooms = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      _notificationService.ensureInitialData();
      if (user != null) {
        _notifSubscription?.cancel();
        _notifSubscription = _notificationService
            .getUserNotificationsStream(user.uid, user.email)
            .listen((notifs) {
          if (mounted) {
            setState(() {
              _notificationCount = notifs.where((n) => !n.isRead).length;
            });
          }
        });
      }

      final roomsFuture = _roomService.getRooms(forceRefresh: forceRefresh);
      final favFuture = user != null
          ? _roomService.getFavoriteRoomIds(user.uid)
          : Future.value(<String>[]);
      final res = await Future.wait([roomsFuture, favFuture]);
      final rooms = res[0] as List<Room>;
      final favIds = (res[1] as List<String>).toSet();

      if (mounted) {
        setState(() {
          _allRooms = rooms
              .where(
                (r) =>
                    r.status != 'hidden' &&
                    r.status != 'rejected' &&
                    r.status != 'pending_approval',
              )
              .toList();
          _favoriteRoomIds = favIds;
          _isLoadingRooms = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingRooms = false);
    }
  }

  List<Room> get _featuredRooms {
    final list = _allRooms.where((r) => r.status == 'available').toList();
    list.sort((a, b) {
      final pCompare = b.effectivePriority.compareTo(a.effectivePriority);
      if (pCompare != 0) return pCompare;
      final tA = a.packageStartAt ?? a.createdAt ?? DateTime(2000);
      final tB = b.packageStartAt ?? b.createdAt ?? DateTime(2000);
      return tB.compareTo(tA);
    });
    return list.take(8).toList();
  }

  Future<void> _toggleFavorite(String roomId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      AuthGuard.requireLogin(context, featureName: 'Lưu phòng yêu thích');
      return;
    }

    final isFav = _favoriteRoomIds.contains(roomId);
    setState(() {
      if (isFav) {
        _favoriteRoomIds.remove(roomId);
      } else {
        _favoriteRoomIds.add(roomId);
      }
    });

    final success = await _roomService.toggleFavorite(user.uid, roomId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Đã thêm vào danh sách yêu thích' : 'Đã xóa khỏi yêu thích',
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openRoomDetail(Room room) async {
    await Navigator.pushNamed(context, '/room-detail', arguments: room);
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final favIds = await _roomService.getFavoriteRoomIds(user.uid);
      if (mounted) setState(() => _favoriteRoomIds = favIds.toSet());
    }
  }

  int _countRoomsInDistrict(String district) {
    final norm = HanoiAreaCatalog.normalizeAreaName(district);
    return _allRooms
        .where((r) => HanoiAreaCatalog.normalizeAreaName(r.district) == norm)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 850;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        controller: _scrollController,
        scrollCacheExtent: const ScrollCacheExtent.pixels(600),
        clipBehavior: Clip.hardEdge,
        slivers: [
          // ======= MOBILE HEADER BANNER =======
          if (!isDesktop)
            SliverAppBar(
              floating: false,
              snap: false,
              pinned: true,
              automaticallyImplyLeading: false,
              titleSpacing: 0,
              elevation: 4,
              backgroundColor: const Color(0xFF00695C),
              systemOverlayStyle: SystemUiOverlayStyle.light,
              toolbarHeight: 196,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00695C),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(22),
                      bottomRight: Radius.circular(22),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/header_bg.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                          errorBuilder: (_, _, _) => const SizedBox(),
                        ),
                      ),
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
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          padding: const EdgeInsets.all(4),
                                          clipBehavior: Clip.antiAlias,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color:
                                                    Colors.black.withAlpha(30),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: const AppLogo(size: 28),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Trọ Tốt',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              Text(
                                                'Tìm phòng nhanh & an toàn',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withAlpha(210),
                                                  fontSize: 11,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Builder(
                                        builder: (ctx) {
                                          final uid = FirebaseAuth
                                              .instance.currentUser?.uid;
                                          if (uid == null) {
                                            return HomeHeaderIconButton(
                                              icon: Icons
                                                  .chat_bubble_outline_rounded,
                                              tooltip: 'Tin nhắn',
                                              onTap: () =>
                                                  AuthGuard.requireLogin(
                                                ctx,
                                                featureName:
                                                    'Nhắn tin với chủ trọ',
                                              ),
                                            );
                                          }
                                          return StreamBuilder<int>(
                                            stream: _directChatService
                                                .getTotalUnreadCountStream(uid),
                                            builder: (context, snap) =>
                                                HomeHeaderIconButton(
                                              icon: Icons
                                                  .chat_bubble_outline_rounded,
                                              tooltip: 'Tin nhắn',
                                              badgeCount: snap.data ?? 0,
                                              onTap: () => Navigator.pushNamed(
                                                context,
                                                '/chats',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      HomeNotificationBellButton(
                                        notificationCount: _notificationCount,
                                        onTap: _openNotificationsSheet,
                                      ),
                                      const SizedBox(width: 6),
                                      HomeHeaderIconButton(
                                        icon: Icons.cloud_upload_outlined,
                                        tooltip: 'Đẩy dữ liệu mẫu',
                                        onTap: seedData,
                                      ),
                                      const SizedBox(width: 6),
                                      HomeHeaderIconButton(
                                        icon: Icons.refresh_rounded,
                                        tooltip: 'Làm mới',
                                        onTap: () =>
                                            loadData(forceRefresh: true),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Nút chọn khu vực trên Mobile (mở AreaPickerDialog)
                              GestureDetector(
                                onTap: _openAreaPicker,
                                child: const HomeStatChip(
                                  Icons.location_on_rounded,
                                  'Hà Nội ▾',
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Thanh tìm kiếm Mobile -> điều hướng sang /search
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withAlpha(32),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _searchController,
                                              textInputAction:
                                                  TextInputAction.search,
                                              onSubmitted: (_) =>
                                                  submitSearchFromHeader(),
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                color: Color(0xFF1A1A2E),
                                              ),
                                              decoration: InputDecoration(
                                                hintText:
                                                    'Tìm khu vực, tên đường...',
                                                hintStyle: const TextStyle(
                                                  color: Color(0xFF6B7280),
                                                  fontSize: 13.5,
                                                ),
                                                prefixIcon: const Icon(
                                                  Icons.search_rounded,
                                                  color: Color(0xFF1A1A2E),
                                                  size: 20,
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
                                          IconButton(
                                            tooltip: 'Tìm kiếm',
                                            onPressed: submitSearchFromHeader,
                                            icon: const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 19,
                                              color: Color(0xFF00897B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  HoverWidget(
                                    onTap: _openFilterSheet,
                                    builder: (context, isHovered) =>
                                        AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      height: 44,
                                      width: 44,
                                      decoration: BoxDecoration(
                                        color: isHovered
                                            ? const Color(0xFFE0F2F1)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: const Icon(
                                        Icons.tune_rounded,
                                        color: Color(0xFF1A1A2E),
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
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

          // ======= 1. HERO AUTO BANNER CAROUSEL =======
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, isDesktop ? 18 : 12, 16, 0),
              child: HomeBannerCarousel(
                onExploreRooms: () =>
                    _navigateToSearch(const RoomSearchCriteria()),
                onViewLatest: () => _navigateToSearch(
                  const RoomSearchCriteria(sortBy: RoomSortOption.newest),
                ),
                onOpenChatbot: () => AiChatSheet.show(context),
                onSearchNearby: _openAreaPicker,
                onCreateRoom: () =>
                    Navigator.pushNamed(context, '/create-room'),
              ),
            ),
          ),

          // ======= 2. KHÁM PHÁ LOẠI HÌNH PHÒNG TRỌ =======
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                  child: Container(
                    padding: EdgeInsets.all(isDesktop ? 22 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Khám phá danh mục cho thuê',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _navigateToSearch(const RoomSearchCriteria()),
                              icon: const Text(
                                'Tất cả tin đăng',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              label: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 98,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: RoomCategoryOption.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final item = RoomCategoryOption.items[index];
                              return HoverWidget(
                                onTap: () => _navigateToSearch(
                                  RoomSearchCriteria(roomType: item.label),
                                ),
                                builder: (context, hovered) =>
                                    AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 132,
                                  padding: const EdgeInsets.all(12),
                                  transform: Matrix4.translationValues(
                                    0,
                                    hovered ? -2 : 0,
                                    0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: hovered
                                        ? const Color(0xFFE0F2F1)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: hovered
                                          ? const Color(0xFF00897B)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: hovered
                                              ? const Color(0xFF00897B)
                                              : Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withAlpha(14),
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          item.icon,
                                          size: 21,
                                          color: hovered
                                              ? Colors.white
                                              : const Color(0xFF00796B),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.shortLabel,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: hovered
                                              ? const Color(0xFF00695C)
                                              : const Color(0xFF1A1A2E),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ======= 3. PHÒNG TRỌ NỔI BẬT =======
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Container(
                    padding: EdgeInsets.all(isDesktop ? 22 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Phòng trọ nổi bật',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Tin đăng ưu tiên & mới nhất đã kiểm duyệt tại Hà Nội',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _navigateToSearch(const RoomSearchCriteria()),
                              icon: const Text(
                                'Xem tất cả',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              label: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_isLoadingRooms)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 36),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF00897B),
                              ),
                            ),
                          )
                        else if (_featuredRooms.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Center(
                              child: Text(
                                'Hiện chưa có phòng nổi bật nào.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _featuredRooms.length,
                            gridDelegate:
                                SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 255,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: screenWidth < 420
                                  ? 0.58
                                  : (screenWidth < 600 ? 0.62 : 0.69),
                            ),
                            itemBuilder: (context, index) {
                              final room = _featuredRooms[index];
                              return RoomCard(
                                room: room,
                                isFavorite:
                                    _favoriteRoomIds.contains(room.roomId),
                                onFavoriteToggle: () =>
                                    _toggleFavorite(room.roomId),
                                onTap: () => _openRoomDetail(room),
                              );
                            },
                          ),
                        if (!_isLoadingRooms && _featuredRooms.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _navigateToSearch(const RoomSearchCriteria()),
                              icon: const Icon(Icons.search_rounded, size: 18),
                              label: const Text(
                                'Khám phá thêm phòng trọ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ======= 4. KHU VỰC SÔI ĐỘNG TẠI HÀ NỘI =======
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Container(
                    padding: EdgeInsets.all(isDesktop ? 22 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tìm phòng trọ theo khu vực Hà Nội',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Chọn quận/huyện để xem danh sách phòng trọ đang cho thuê',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openAreaPicker,
                              icon: const Icon(
                                Icons.map_outlined,
                                size: 16,
                              ),
                              label: const Text(
                                'Chọn Phường/Xã',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _featuredDistricts.length,
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: isDesktop ? 265 : 220,
                            mainAxisExtent: 86,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                          itemBuilder: (context, index) {
                            final item = _featuredDistricts[index];
                            final count = _countRoomsInDistrict(item.district);
                            return HoverWidget(
                              onTap: () => _navigateToSearch(
                                RoomSearchCriteria(district: item.district),
                              ),
                              builder: (context, hovered) => AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: hovered
                                      ? const Color(0xFFF0FDF9)
                                      : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: hovered
                                        ? const Color(0xFF00897B)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F2F1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        size: 20,
                                        color: const Color(0xFF00796B),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  'Quận ${item.district}',
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF1A1A2E),
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (count > 0)
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFE0F2F1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '$count tin',
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Color(0xFF00695C),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            item.subtitle,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ======= 4. TÌM NHANH THEO NGÂN SÁCH & CTA KHÁM PHÁ =======
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Container(
                    padding: EdgeInsets.all(isDesktop ? 22 : 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tìm nhanh theo khoảng giá thuê',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _budgetQuickChip(
                              label: 'Dưới 2,5 triệu / tháng',
                              range: const RangeValues(1, 2.5),
                            ),
                            _budgetQuickChip(
                              label: 'Từ 2,5 - 4 triệu / tháng',
                              range: const RangeValues(2.5, 4.0),
                            ),
                            _budgetQuickChip(
                              label: 'Từ 4 - 6 triệu / tháng',
                              range: const RangeValues(4.0, 6.0),
                            ),
                            _budgetQuickChip(
                              label: 'Trên 6 triệu / tháng',
                              range: const RangeValues(6.0, 15.0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ======= 5. FOOTER =======
          const SliverToBoxAdapter(
            child: HomeAppFooter(),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      floatingActionButton: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00897B).withAlpha(70),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          tooltip: 'Trợ lý ảo TroTot AI',
          onPressed: () => AiChatSheet.show(context),
          backgroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 2,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: ClipOval(
            child: Image.asset(
              'assets/images/ai_bot.png',
              width: 58,
              height: 58,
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
    );
  }

  Widget _budgetQuickChip({
    required String label,
    required RangeValues range,
  }) {
    return HoverWidget(
      onTap: () => _navigateToSearch(RoomSearchCriteria(priceRange: range)),
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: hovered ? const Color(0xFF00897B) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.payments_outlined,
              size: 16,
              color: hovered ? Colors.white : const Color(0xFF00796B),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: hovered ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openNotificationsSheet() {
    setState(() => _notificationCount = 0);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationSheet(
        onNavigateToBookings: () {
          Navigator.pop(ctx);
          Navigator.pushNamed(context, '/my-bookings');
        },
        onNavigateToLogin: () {
          Navigator.pop(ctx);
          Navigator.pushNamed(context, '/login');
        },
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RoomFilterSheet(
        initialPriceRange: _priceRange,
        initialAreaRange: _areaRange,
        initialRoomType: _selectedRoomTypeFilter,
        initialAmenities: _requiredAmenities,
        onApply: (price, area, roomType, amenities) {
          _navigateToSearch(
            RoomSearchCriteria(
              query: _searchController.text.trim(),
              priceRange: price,
              areaRange: area,
              roomType: roomType,
              requiredAmenities: amenities,
            ),
          );
        },
      ),
    );
  }
}
