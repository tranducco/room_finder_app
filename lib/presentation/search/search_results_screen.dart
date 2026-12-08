import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/guards/auth_guard.dart';
import '../../data/room_service.dart';
import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';
import '../home/widgets/ai_chat_sheet.dart';
import '../home/widgets/animated_ai_chat_fab.dart';
import '../home/widgets/home_app_footer.dart';
import '../home/widgets/home_pagination_bar.dart';
import '../home/widgets/room_filter_sheet.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_logo.dart';
import '../widgets/room_card.dart';
import 'widgets/area_picker_dialog.dart';
import 'widgets/search_right_sidebar.dart';
import 'widgets/search_room_list_item.dart';

/// Trang Kết Quả Tìm Kiếm chuyên biệt (`/search`), hiển thị danh sách phòng trọ
/// theo từ khoá, khu vực (Quận/Huyện, Phường/Xã), bộ lọc giá/diện tích/loại phòng
/// và sắp xếp (Liên quan trước / Tin mới nhất / Giá thấp trước / Giá cao trước).
class SearchResultsScreen extends StatefulWidget {
  final RoomSearchCriteria initialCriteria;
  final List<Room>? preloadedRooms;

  const SearchResultsScreen({
    super.key,
    this.initialCriteria = const RoomSearchCriteria(),
    this.preloadedRooms,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final RoomService _roomService = RoomService();
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _searchCtrl;
  Timer? _debounce;

  late RoomSearchCriteria _criteria;
  List<Room> _allRooms = [];
  List<Room> _results = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = true;
  bool _isGridView = false;
  bool _onlyVipTab = false;
  bool _savedSearch = false;
  bool _showScrollTop = false;

  int _currentPage = 0;
  static const int _pageSize = 20;

  List<Room> get _displayedResults =>
      _onlyVipTab ? _results.where((r) => r.isPromotedActive).toList() : _results;

  int get _totalPages => (_displayedResults.length / _pageSize).ceil();

  List<Room> get _paginatedResults {
    final list = _displayedResults;
    final start = _currentPage * _pageSize;
    final end = (start + _pageSize).clamp(0, list.length);
    if (start >= list.length) return const [];
    return list.sublist(start, end);
  }

  @override
  void initState() {
    super.initState();
    _criteria = widget.initialCriteria;
    _searchCtrl = TextEditingController(text: _criteria.query);
    _scrollController.addListener(_onScroll);
    _loadRooms();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 360;
    if (shouldShow != _showScrollTop && mounted) {
      setState(() => _showScrollTop = shouldShow);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRooms({bool forceRefresh = false}) async {
    if (widget.preloadedRooms != null && !forceRefresh) {
      _allRooms = widget.preloadedRooms!;
      _recomputeResults();
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      User? user;
      try {
        user = FirebaseAuth.instance.currentUser;
      } catch (_) {}

      final roomsFuture = _roomService.getRooms(forceRefresh: forceRefresh);
      final favFuture = user != null
          ? _roomService.getFavoriteRoomIds(user.uid)
          : Future.value(<String>[]);

      final res = await Future.wait([roomsFuture, favFuture]);
      if (!mounted) return;
      _allRooms = res[0] as List<Room>;
      _favoriteIds = (res[1] as List<String>).toSet();
      _recomputeResults();
      setState(() => _isLoading = false);
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _recomputeResults() {
    _currentPage = 0;
    _results = _criteria.filterAndSort(_allRooms);
  }

  void _updateCriteria(RoomSearchCriteria next) {
    setState(() {
      _criteria = next;
      _savedSearch = false;
      _recomputeResults();
    });
  }

  void _onQueryChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      _updateCriteria(_criteria.copyWith(query: val));
    });
  }

  Future<void> _openAreaPicker() async {
    final result = await AreaPickerDialog.show(
      context,
      initialDistrict: _criteria.district,
      initialWard: _criteria.ward,
      initialNearbyQuery: _criteria.nearbyQuery,
      availableRooms: _allRooms,
    );
    if (result == null || !mounted) return;
    _updateCriteria(
      _criteria.copyWith(
        district: result.district,
        ward: result.ward,
        nearbyQuery: result.nearbyQuery,
      ),
    );
  }

  void _openAdvancedFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RoomFilterSheet(
        initialPriceRange: _criteria.priceRange,
        initialAreaRange: _criteria.areaRange,
        initialRoomType: _criteria.roomType,
        initialAmenities: _criteria.requiredAmenities,
        onApply: (price, area, roomType, amenities) {
          _updateCriteria(
            _criteria.copyWith(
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

  Future<void> _toggleFavorite(String roomId) async {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    if (user == null) {
      if (mounted) {
        AuthGuard.requireLogin(context, featureName: 'Lưu phòng yêu thích');
      }
      return;
    }

    final wasFav = _favoriteIds.contains(roomId);
    setState(() {
      if (wasFav) {
        _favoriteIds.remove(roomId);
      } else {
        _favoriteIds.add(roomId);
      }
    });

    try {
      final added = await _roomService.toggleFavorite(user.uid, roomId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Đã lưu vào danh sách yêu thích' : 'Đã bỏ lưu tin đăng',
          ),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (wasFav) {
          _favoriteIds.add(roomId);
        } else {
          _favoriteIds.remove(roomId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật yêu thích: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openRoomDetail(Room room) async {
    await Navigator.pushNamed(context, '/room-detail', arguments: room);
    if (!mounted) return;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final favs = await _roomService.getFavoriteRoomIds(user.uid);
        if (mounted) setState(() => _favoriteIds = favs.toSet());
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 960;
    final isMedium = screenWidth >= 680;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          // ─── 1. THANH HEADER TÌM KIẾM GHIM TRÊN CÙNG (GIỐNG ẢNH 1-3) ───
          _buildTopSearchHeader(context, isDesktop: isDesktop, isMedium: isMedium),

          // ─── 2. NỘI DUNG CUỘN (BỘ LỌC + DANH SÁCH 2 CỘT + FOOTER) ───
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              scrollCacheExtent: const ScrollCacheExtent.pixels(600),
              slivers: [
                // Khối Breadcrumb + Tiêu đề động + Hàng nút lọc + Icon loại phòng
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isMedium ? 16 : 10,
                          12,
                          isMedium ? 16 : 10,
                          12,
                        ),
                        child: _buildFilterBannerCard(isMedium: isMedium),
                      ),
                    ),
                  ),
                ),

                // Khối nội dung 2 cột: Trái (Danh sách tin + Phân trang) | Phải (Sidebar gợi ý)
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMedium ? 16 : 10,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildLeftResultsColumn(
                                screenWidth: screenWidth,
                              ),
                            ),
                            if (isDesktop) ...[
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 285,
                                child: SearchRightSidebar(
                                  currentPriceRange: _criteria.priceRange,
                                  currentAreaRange: _criteria.areaRange,
                                  currentDistrict: _criteria.district,
                                  onSelectPriceRange: (range) => _updateCriteria(
                                    _criteria.copyWith(priceRange: range),
                                  ),
                                  onSelectAreaRange: (range) => _updateCriteria(
                                    _criteria.copyWith(areaRange: range),
                                  ),
                                  onSelectDistrict: (dist) => _updateCriteria(
                                    _criteria.copyWith(
                                      district: dist,
                                      ward: 'Tất cả',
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

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                const SliverToBoxAdapter(child: HomeAppFooter()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_showScrollTop) ...[
            FloatingActionButton.small(
              heroTag: 'search_scroll_top_fab',
              tooltip: 'Lên đầu trang',
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1A1A2E),
              elevation: 3,
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                );
              },
              child: const Icon(Icons.keyboard_arrow_up_rounded),
            ),
            const SizedBox(height: 10),
          ],
          AnimatedAiChatFab(
            onPressed: () => AiChatSheet.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSearchHeader(
    BuildContext context, {
    required bool isDesktop,
    required bool isMedium,
  }) {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMedium ? 16 : 8,
                vertical: 10,
              ),
              child: Row(
                children: [
                  // Nút quay lại & Logo thương hiệu Trọ Tốt
                  const AppBackButton(tooltip: 'Quay lại'),
                  if (isMedium) ...[
                    InkWell(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacementNamed(context, '/home');
                        }
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppLogo(size: 28),
                            SizedBox(width: 8),
                            Text(
                              'Trọ Tốt',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF00695C),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  // Nút chọn khu vực (mở hộp thoại giống Ảnh 2)
                  InkWell(
                    onTap: _openAreaPicker,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF00897B).withAlpha(80),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 17,
                            color: Color(0xFF00796B),
                          ),
                          const SizedBox(width: 5),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isMedium ? 150 : 96,
                            ),
                            child: Text(
                              _criteria.locationChipLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF004D40),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: Color(0xFF004D40),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Ô nhập từ khoá tìm kiếm
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: _onQueryChanged,
                        onSubmitted: (v) =>
                            _updateCriteria(_criteria.copyWith(query: v)),
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF1A1A2E),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tìm phòng trọ, tên đường, trường ĐH...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 19,
                            color: Color(0xFF4B5563),
                          ),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _searchCtrl,
                            builder: (_, val, _) => val.text.isEmpty
                                ? const SizedBox.shrink()
                                : IconButton(
                                    icon: const Icon(
                                      Icons.cancel_rounded,
                                      size: 18,
                                      color: Color(0xFF4B5563),
                                    ),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      _updateCriteria(
                                        _criteria.copyWith(query: ''),
                                      );
                                    },
                                  ),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),

                  // Các nút tiện ích trên Desktop
                  if (isDesktop) ...[
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: 'Tin nhắn',
                      onPressed: () {
                        if (!AuthGuard.requireLogin(
                          context,
                          featureName: 'Tin nhắn với chủ trọ',
                        )) {
                          return;
                        }
                        Navigator.pushNamed(context, '/chats');
                      },
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Color(0xFF1A1A2E),
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Lịch hẹn xem phòng',
                      onPressed: () {
                        if (!AuthGuard.requireLogin(
                          context,
                          featureName: 'Lịch hẹn xem phòng',
                        )) {
                          return;
                        }
                        Navigator.pushNamed(context, '/my-bookings');
                      },
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        color: Color(0xFF1A1A2E),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (user == null)
                      OutlinedButton(
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1A1A2E),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                        ),
                        child: const Text(
                          'Đăng nhập',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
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
                      icon: const Icon(Icons.post_add_rounded, size: 17),
                      label: const Text(
                        'Đăng tin',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00897B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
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
    );
  }

  Widget _buildFilterBannerCard({required bool isMedium}) {
    final areaBreadcrumbs = <({String label, VoidCallback? onTap})>[
      (
        label: 'Trọ Tốt',
        onTap: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacementNamed(context, '/home');
          }
        },
      ),
      (
        label: 'Thuê phòng trọ Hà Nội',
        onTap: _criteria.hasDistrictFilter
            ? () => _updateCriteria(
                  _criteria.copyWith(district: 'Tất cả', ward: 'Tất cả'),
                )
            : null,
      ),
      if (_criteria.hasDistrictFilter)
        (
          label:
              'Thuê phòng trọ ${HanoiAreaCatalog.formatDistrictTitle(_criteria.district)}',
          onTap: _criteria.hasWardFilter
              ? () => _updateCriteria(_criteria.copyWith(ward: 'Tất cả'))
              : null,
        ),
      if (_criteria.hasWardFilter)
        (
          label: 'Phường ${HanoiAreaCatalog.cleanWardLabel(_criteria.ward)}',
          onTap: null,
        ),
    ];

    return Container(
      padding: EdgeInsets.all(isMedium ? 20 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Breadcrumb
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 2,
            children: [
              for (int i = 0; i < areaBreadcrumbs.length; i++) ...[
                if (i > 0)
                  Text(
                    '/',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                InkWell(
                  onTap: areaBreadcrumbs[i].onTap,
                  child: Text(
                    areaBreadcrumbs[i].label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: i == areaBreadcrumbs.length - 1
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: i == areaBreadcrumbs.length - 1
                          ? const Color(0xFF1A1A2E)
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // 2. Tiêu đề động + Nút "Lưu tìm kiếm"
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _criteria.pageHeadingTitle,
                style: TextStyle(
                  fontSize: isMedium ? 19 : 16.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() => _savedSearch = !_savedSearch);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _savedSearch
                            ? 'Đã lưu bộ tiêu chí tìm kiếm hiện tại!'
                            : 'Đã bỏ lưu bộ tìm kiếm',
                      ),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _savedSearch
                        ? const Color(0xFFE0F2F1)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _savedSearch
                          ? const Color(0xFF00897B)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _savedSearch
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 15,
                        color: _savedSearch
                            ? const Color(0xFF00796B)
                            : const Color(0xFF1A1A2E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _savedSearch ? 'Đã lưu tìm kiếm' : 'Lưu tìm kiếm',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _savedSearch
                              ? const Color(0xFF00796B)
                              : const Color(0xFF1A1A2E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 3. Mô tả tóm tắt
          Text(
            'Hiện có ${_displayedResults.length} tin đăng cho thuê phòng trọ, chung cư mini, studio chính chủ cập nhật mới nhất trên Trọ Tốt.',
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 14),

          // 4. Hàng Filter Pills ngang + nút "Xoá lọc" (giống Ảnh 1 & Ảnh 3)
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Nút Lọc tổng hợp
                      _filterPillButton(
                        icon: Icons.tune_rounded,
                        label: _criteria.activeFilterCount > 0
                            ? 'Lọc (${_criteria.activeFilterCount})'
                            : 'Lọc',
                        isDarkActive: true,
                        onTap: _openAdvancedFilterSheet,
                      ),
                      const SizedBox(width: 8),

                      // Pill trạng thái Cho thuê
                      _filterPillButton(
                        label: 'Cho thuê',
                        isDarkActive: true,
                        trailingIcon: Icons.check_rounded,
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),

                      // Khu vực nhanh
                      _filterPillButton(
                        label: _criteria.hasDistrictFilter
                            ? _criteria.locationChipLabel
                            : 'Khu vực',
                        isHighlighted: _criteria.hasDistrictFilter,
                        trailingIcon: Icons.keyboard_arrow_down_rounded,
                        onTap: _openAreaPicker,
                      ),
                      const SizedBox(width: 8),

                      // Dropdown Loại phòng
                      _buildRoomTypePopupPill(),
                      const SizedBox(width: 8),

                      // Dropdown Khoảng giá
                      _buildPricePopupPill(),
                      const SizedBox(width: 8),

                      // Dropdown Diện tích
                      _buildAreaPopupPill(),
                      const SizedBox(width: 8),

                      // Tiện ích nâng cao
                      _filterPillButton(
                        label: _criteria.requiredAmenities.isEmpty
                            ? 'Tiện ích'
                            : 'Tiện ích (${_criteria.requiredAmenities.length})',
                        isHighlighted: _criteria.requiredAmenities.isNotEmpty,
                        trailingIcon: Icons.keyboard_arrow_down_rounded,
                        onTap: _openAdvancedFilterSheet,
                      ),
                    ],
                  ),
                ),
              ),
              if (_criteria.activeFilterCount > 0 ||
                  _criteria.query.trim().isNotEmpty) ...[
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    _updateCriteria(
                      RoomSearchCriteria(sortBy: _criteria.sortBy),
                    );
                  },
                  child: const Text(
                    'Xoá lọc',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey.shade100),
          const SizedBox(height: 14),

          // 5. Hàng Icon Loại Hình Phòng Trọ chọn nhanh (giống Ảnh 1)
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: RoomCategoryOption.items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final cat = RoomCategoryOption.items[index];
                final isSelected =
                    _criteria.roomType.toLowerCase() == cat.label.toLowerCase();
                return InkWell(
                  onTap: () {
                    _updateCriteria(
                      _criteria.copyWith(
                        roomType: isSelected ? 'Tất cả' : cat.label,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 104,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFE0F2F1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF00897B)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.icon,
                          size: 25,
                          color: isSelected
                              ? const Color(0xFF00796B)
                              : const Color(0xFF374151),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: Text(
                            cat.shortLabel,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.2,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? const Color(0xFF00796B)
                                  : const Color(0xFF374151),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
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
    );
  }

  Widget _buildLeftResultsColumn({required double screenWidth}) {
    final vipCount = _results.where((r) => r.isPromotedActive).length;
    final gridAspectRatio =
        screenWidth < 420 ? 0.58 : (screenWidth < 600 ? 0.62 : 0.69);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── THANH TAB + DROPDOWN SẮP XẾP + ĐỔI CHẾ ĐỘ XEM ───
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8,
              children: [
                // Tabs: Tất cả | Tin ưu tiên
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _resultTabButton(
                      label: 'Tất cả (${_results.length})',
                      selected: !_onlyVipTab,
                      onTap: () => setState(() {
                        _onlyVipTab = false;
                        _currentPage = 0;
                      }),
                    ),
                    const SizedBox(width: 16),
                    _resultTabButton(
                      label: 'Tin ưu tiên ($vipCount)',
                      selected: _onlyVipTab,
                      onTap: () => setState(() {
                        _onlyVipTab = true;
                        _currentPage = 0;
                      }),
                    ),
                  ],
                ),

                // Sắp xếp + Chuyển đổi List / Grid (giống Ảnh 1)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSortDropdown(),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _viewModeIcon(
                            icon: Icons.view_list_rounded,
                            tooltip: 'Xem dạng danh sách',
                            active: !_isGridView,
                            onTap: () => setState(() => _isGridView = false),
                          ),
                          _viewModeIcon(
                            icon: Icons.grid_view_rounded,
                            tooltip: 'Xem dạng lưới',
                            active: _isGridView,
                            onTap: () => setState(() => _isGridView = true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ─── DANH SÁCH KẾT QUẢ ───
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF00897B)),
              ),
            )
          else if (_displayedResults.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 36,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Không tìm thấy phòng trọ phù hợp tiêu chí',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hãy thử mở rộng khoảng giá, chọn khu vực khác hoặc xoá bộ lọc.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _onlyVipTab = false);
                      _updateCriteria(const RoomSearchCriteria());
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Xem tất cả phòng tại Hà Nội'),
                  ),
                ],
              ),
            )
          else if (_isGridView)
            Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _paginatedResults.length,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: gridAspectRatio,
                ),
                itemBuilder: (context, index) {
                  final room = _paginatedResults[index];
                  return RoomCard(
                    room: room,
                    isFavorite: _favoriteIds.contains(room.roomId),
                    onFavoriteToggle: () => _toggleFavorite(room.roomId),
                    onTap: () => _openRoomDetail(room),
                  );
                },
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _paginatedResults.length,
              itemBuilder: (context, index) {
                final room = _paginatedResults[index];
                return SearchRoomListItem(
                  room: room,
                  isFavorite: _favoriteIds.contains(room.roomId),
                  onFavoriteToggle: () => _toggleFavorite(room.roomId),
                  onTap: () => _openRoomDetail(room),
                );
              },
            ),

          // ─── THANH PHÂN TRANG ───
          if (!_isLoading && _totalPages > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: HomePaginationBar(
                currentPage: _currentPage,
                totalPages: _totalPages,
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSortDropdown() {
    return PopupMenuButton<RoomSortOption>(
      tooltip: 'Sắp xếp theo',
      offset: const Offset(0, 42),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (opt) => _updateCriteria(_criteria.copyWith(sortBy: opt)),
      itemBuilder: (_) => [
        const PopupMenuItem<RoomSortOption>(
          enabled: false,
          height: 34,
          child: Text(
            'Sắp xếp theo',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
          ),
        ),
        for (final opt in RoomSortOption.values)
          PopupMenuItem<RoomSortOption>(
            value: opt,
            child: SizedBox(
              width: 185,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      opt.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: _criteria.sortBy == opt
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  Icon(
                    _criteria.sortBy == opt
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 19,
                    color: _criteria.sortBy == opt
                        ? const Color(0xFF00897B)
                        : Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _criteria.sortBy.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Color(0xFF1A1A2E),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomTypePopupPill() {
    final options = [
      'Tất cả',
      ...RoomCategoryOption.items.map((e) => e.label),
    ];
    return PopupMenuButton<String>(
      offset: const Offset(0, 40),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (type) => _updateCriteria(_criteria.copyWith(roomType: type)),
      itemBuilder: (_) => options
          .map(
            (t) => PopupMenuItem<String>(
              value: t,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t == 'Tất cả' ? 'Tất cả loại phòng' : t,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: _criteria.roomType == t
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_criteria.roomType == t)
                    const Icon(
                      Icons.check_rounded,
                      size: 17,
                      color: Color(0xFF00897B),
                    ),
                ],
              ),
            ),
          )
          .toList(),
      child: _filterPillVisual(
        label: _criteria.hasRoomTypeFilter ? _criteria.roomType : 'Loại phòng',
        isHighlighted: _criteria.hasRoomTypeFilter,
        trailingIcon: Icons.keyboard_arrow_down_rounded,
      ),
    );
  }

  Widget _buildPricePopupPill() {
    final presets = <({String label, RangeValues range})>[
      (label: 'Tất cả mức giá', range: const RangeValues(1, 15)),
      (label: 'Dưới 2,5 triệu', range: const RangeValues(1, 2.5)),
      (label: 'Từ 2,5 - 4 triệu', range: const RangeValues(2.5, 4)),
      (label: 'Từ 4 - 6 triệu', range: const RangeValues(4, 6)),
      (label: 'Từ 6 - 10 triệu', range: const RangeValues(6, 10)),
      (label: 'Trên 6 triệu', range: const RangeValues(6, 15)),
    ];
    return PopupMenuButton<RangeValues>(
      offset: const Offset(0, 40),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (r) => _updateCriteria(_criteria.copyWith(priceRange: r)),
      itemBuilder: (_) => presets
          .map(
            (p) => PopupMenuItem<RangeValues>(
              value: p.range,
              child: Text(p.label, style: const TextStyle(fontSize: 13.5)),
            ),
          )
          .toList(),
      child: _filterPillVisual(
        label: _criteria.priceChipLabel,
        isHighlighted: _criteria.hasPriceFilter,
        trailingIcon: Icons.keyboard_arrow_down_rounded,
      ),
    );
  }

  Widget _buildAreaPopupPill() {
    final presets = <({String label, RangeValues range})>[
      (label: 'Tất cả diện tích', range: const RangeValues(15, 80)),
      (label: 'Dưới 20 m²', range: const RangeValues(15, 20)),
      (label: '20 - 30 m²', range: const RangeValues(20, 30)),
      (label: '30 - 45 m²', range: const RangeValues(30, 45)),
      (label: 'Trên 45 m²', range: const RangeValues(45, 80)),
    ];
    return PopupMenuButton<RangeValues>(
      offset: const Offset(0, 40),
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (r) => _updateCriteria(_criteria.copyWith(areaRange: r)),
      itemBuilder: (_) => presets
          .map(
            (p) => PopupMenuItem<RangeValues>(
              value: p.range,
              child: Text(p.label, style: const TextStyle(fontSize: 13.5)),
            ),
          )
          .toList(),
      child: _filterPillVisual(
        label: _criteria.areaChipLabel,
        isHighlighted: _criteria.hasAreaFilter,
        trailingIcon: Icons.keyboard_arrow_down_rounded,
      ),
    );
  }

  Widget _filterPillButton({
    IconData? icon,
    required String label,
    IconData? trailingIcon,
    bool isDarkActive = false,
    bool isHighlighted = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: _filterPillVisual(
        icon: icon,
        label: label,
        trailingIcon: trailingIcon,
        isDarkActive: isDarkActive,
        isHighlighted: isHighlighted,
      ),
    );
  }

  Widget _filterPillVisual({
    IconData? icon,
    required String label,
    IconData? trailingIcon,
    bool isDarkActive = false,
    bool isHighlighted = false,
  }) {
    final bgColor = isDarkActive
        ? const Color(0xFF1F2937)
        : (isHighlighted ? const Color(0xFFE0F2F1) : const Color(0xFFF3F4F6));
    final fgColor = isDarkActive
        ? Colors.white
        : (isHighlighted ? const Color(0xFF00695C) : const Color(0xFF1F2937));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: isHighlighted
            ? Border.all(color: const Color(0xFF00897B))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: fgColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12.8,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 3),
            Icon(trailingIcon, size: 16, color: fgColor),
          ],
        ],
      ),
    );
  }

  Widget _resultTabButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? const Color(0xFF00897B) : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? const Color(0xFF1A1A2E) : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _viewModeIcon({
    required IconData icon,
    required String tooltip,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(18),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? const Color(0xFF00897B) : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}
