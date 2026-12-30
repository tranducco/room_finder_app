import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../../core/guards/auth_guard.dart';
import '../../core/navigation/app_route_codec.dart';
import '../../core/navigation/web_session_storage.dart';
import '../../core/search/search_history_service.dart';
import '../../core/search/smart_search_utils.dart';
import '../../data/room_service.dart';
import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';
import '../home/widgets/ai_chat_sheet.dart';
import '../home/widgets/animated_ai_chat_fab.dart';
import '../home/widgets/desktop_header.dart';
import '../home/widgets/home_app_footer.dart';
import '../home/widgets/home_pagination_bar.dart';
import '../home/widgets/room_filter_sheet.dart';
import '../widgets/room_card.dart';
import '../widgets/top_search_header.dart';
import 'widgets/area_picker_dialog.dart';
import 'widgets/search_right_sidebar.dart';
import 'widgets/search_room_list_item.dart';

/// Trang Kết Quả Tìm Kiếm chuyên biệt (`/search`), hiển thị danh sách phòng trọ
/// theo từ khoá, khu vực (Quận/Huyện, Phường/Xã), bộ lọc giá/diện tích/loại phòng
/// và sắp xếp (Liên quan trước / Tin mới nhất / Giá thấp trước / Giá cao trước).
class SearchResultsScreen extends StatefulWidget {
  final RoomSearchCriteria initialCriteria;
  final List<Room>? preloadedRooms;
  final int initialPage; // 0-based
  final bool initialOnlyVip;
  final bool initialIsGridView;
  final String? routeUri;

  const SearchResultsScreen({
    super.key,
    this.initialCriteria = const RoomSearchCriteria(),
    this.preloadedRooms,
    this.initialPage = 0,
    this.initialOnlyVip = false,
    this.initialIsGridView = false,
    this.routeUri,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final RoomService _roomService = RoomService();
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _searchCtrl;
  Timer? _scrollSaveDebounce;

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

  late String _currentRouteUri;
  double? _pendingScrollOffset;
  int _scrollRestoreAttempts = 0;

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
    _currentPage = widget.initialPage.clamp(0, 999);
    _onlyVipTab = widget.initialOnlyVip;
    _isGridView = widget.initialIsGridView;
    _currentRouteUri = widget.routeUri ?? _buildCanonicalRouteUri();

    final snapshot = WebSessionStorage.loadSearchSnapshot(_currentRouteUri);
    if (snapshot != null) {
      if (widget.initialPage == 0 && snapshot.page > 1) {
        _currentPage = (snapshot.page - 1).clamp(0, 999);
      }
      if (!widget.initialOnlyVip && snapshot.onlyVip) {
        _onlyVipTab = true;
      }
      if (!widget.initialIsGridView && snapshot.isGridView) {
        _isGridView = true;
      }
      if (snapshot.scrollOffset > 0) {
        _pendingScrollOffset = snapshot.scrollOffset;
      }
    }

    _searchCtrl = TextEditingController(text: _criteria.searchInputText);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        WebSessionStorage.replaceBrowserUrl(_currentRouteUri);
      }
    });
    _loadRooms();
  }

  String _buildCanonicalRouteUri() {
    return AppRouteCodec.encodeSearchUri(
      _criteria,
      page: _currentPage + 1,
      onlyVip: _onlyVipTab,
      isGridView: _isGridView,
    );
  }

  void _saveCurrentSnapshotNow({double? overrideOffset}) {
    final offset = overrideOffset ??
        (_scrollController.hasClients ? _scrollController.offset : 0.0);
    int? anchorIdx;
    String? anchorRoomId;
    if (_paginatedResults.isNotEmpty && offset > 0) {
      // Ước lượng index phần tử đang xem để hỗ trợ chẩn đoán & khôi phục chính xác
      final estItemHeight = _isGridView ? 280.0 : 190.0;
      final estIndex = ((offset - 220).clamp(0.0, double.infinity) /
              estItemHeight)
          .floor()
          .clamp(0, _paginatedResults.length - 1);
      anchorIdx = estIndex;
      anchorRoomId = _paginatedResults[estIndex].roomId;
    }
    WebSessionStorage.saveSearchSnapshot(
      _currentRouteUri,
      SearchViewSnapshot(
        scrollOffset: offset,
        anchorRoomId: anchorRoomId,
        anchorIndex: anchorIdx,
        page: _currentPage + 1,
        onlyVip: _onlyVipTab,
        isGridView: _isGridView,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void _syncUrlAndSnapshot({bool resetScroll = false}) {
    _currentRouteUri = _buildCanonicalRouteUri();
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      WebSessionStorage.replaceBrowserUrl(_currentRouteUri);
    }
    _saveCurrentSnapshotNow(overrideOffset: resetScroll ? 0.0 : null);
  }

  void _restoreScrollIfNeeded() {
    final target = _pendingScrollOffset;
    if (target == null || target <= 0 || !mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      final clamped = target.clamp(0.0, maxExtent);
      _scrollController.jumpTo(clamped);

      if (maxExtent + 4 < target && _scrollRestoreAttempts < 3) {
        _scrollRestoreAttempts++;
        Future.delayed(const Duration(milliseconds: 120), () {
          _restoreScrollIfNeeded();
        });
      } else {
        _pendingScrollOffset = null;
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 360;
    if (shouldShow != _showScrollTop && mounted) {
      setState(() => _showScrollTop = shouldShow);
    }
    _scrollSaveDebounce?.cancel();
    _scrollSaveDebounce = Timer(const Duration(milliseconds: 120), () {
      if (mounted) _saveCurrentSnapshotNow();
    });
  }

  @override
  void dispose() {
    _scrollSaveDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRooms({bool forceRefresh = false}) async {
    if (widget.preloadedRooms != null && !forceRefresh) {
      _allRooms = widget.preloadedRooms!;
      _recomputeResults(resetPage: false);
      setState(() => _isLoading = false);
      _restoreScrollIfNeeded();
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
      _recomputeResults(resetPage: false);
      setState(() => _isLoading = false);
      _restoreScrollIfNeeded();
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _recomputeResults({bool resetPage = true}) {
    _results = _criteria.filterAndSort(_allRooms);
    if (resetPage) {
      _currentPage = 0;
    } else {
      final total = _totalPages;
      _currentPage = total == 0 ? 0 : _currentPage.clamp(0, total - 1);
    }
  }

  void _updateCriteria(RoomSearchCriteria next) {
    setState(() {
      _criteria = next;
      _savedSearch = false;
      _recomputeResults(resetPage: true);
    });
    _pendingScrollOffset = null;
    _syncUrlAndSnapshot(resetScroll: true);
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _submitNaturalSearch(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isNotEmpty) {
      SearchHistoryService.addQuery(trimmed);
    }
    _updateCriteria(
      SmartSearchUtils.buildCriteriaFromNaturalQuery(
        trimmed,
        base: RoomSearchCriteria(sortBy: _criteria.sortBy),
      ),
    );
  }

  Future<void> _openAreaPicker() async {
    final result = await AreaPickerDialog.show(
      context,
      initialProvince: _criteria.province,
      initialDistrict: _criteria.district,
      initialWard: _criteria.ward,
      initialNearbyQuery: _criteria.nearbyQuery,
      availableRooms: _allRooms,
    );
    if (result == null || !mounted) return;
    _updateCriteria(
      _criteria.copyWith(
        province: result.province,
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
              clearExactPrice: true,
              isStrictMinPrice: false,
              isStrictMaxPrice: false,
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
    _saveCurrentSnapshotNow();
    final detailUrl = AppRouteCodec.encodeRoomDetailUri(
      room.roomId,
      returnTo: _currentRouteUri,
    );
    await Navigator.pushNamed(context, detailUrl, arguments: room);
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
    final isDesktopHeader = screenWidth >= 850;
    final isMedium = screenWidth >= 680;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          // ─── 1. THANH HEADER ĐỒNG BỘ TRÊN DESKTOP / MOBILE ───
          if (isDesktopHeader)
            DesktopHeader(
              isSearchActive: true,
              searchController: _searchCtrl,
              onSubmitSearch: () => _submitNaturalSearch(_searchCtrl.text),
              onClearSearch: () {
                _searchCtrl.clear();
                _updateCriteria(
                  _criteria.copyWith(
                    query: '',
                    displayQuery: '',
                    clearExactPrice: true,
                    isStrictMinPrice: false,
                    isStrictMaxPrice: false,
                  ),
                );
              },
            )
          else
            TopSearchHeader(
              locationLabel: _criteria.locationChipLabel,
              searchController: _searchCtrl,
              onOpenAreaPicker: _openAreaPicker,
              onSubmitSearch: _submitNaturalSearch,
              onClearSearch: () {
                _searchCtrl.clear();
                _updateCriteria(
                  _criteria.copyWith(
                    query: '',
                    displayQuery: '',
                    clearExactPrice: true,
                    isStrictMinPrice: false,
                    isStrictMaxPrice: false,
                  ),
                );
              },
              onLogoTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),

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
                                  currentProvince: _criteria.province,
                                  currentDistrict: _criteria.district,
                                  onSelectPriceRange: (range) => _updateCriteria(
                                    _criteria.copyWith(
                                      priceRange: range,
                                      clearExactPrice: true,
                                      isStrictMinPrice: false,
                                      isStrictMaxPrice: false,
                                    ),
                                  ),
                                  onSelectAreaRange: (range) => _updateCriteria(
                                    _criteria.copyWith(areaRange: range),
                                  ),
                                  onSelectProvince: (prov) => _updateCriteria(
                                    _criteria.copyWith(
                                      province: prov,
                                      district: 'Tất cả',
                                      ward: 'Tất cả',
                                    ),
                                  ),
                                  onSelectDistrict: (dist) => _updateCriteria(
                                    _criteria.copyWith(
                                      province: 'Hà Nội',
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
                // Chừa khoảng trống đáy để nút FAB Chatbot AI không đè lên thanh footer
                const SliverToBoxAdapter(child: SizedBox(height: 84)),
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
        label: 'Thuê phòng trọ toàn quốc',
        onTap: (_criteria.hasProvinceFilter || _criteria.hasDistrictFilter)
            ? () => _updateCriteria(
                  _criteria.copyWith(
                    province: 'Tất cả',
                    district: 'Tất cả',
                    ward: 'Tất cả',
                  ),
                )
            : null,
      ),
      if (_criteria.hasProvinceFilter)
        (
          label: _criteria.province,
          onTap: _criteria.hasDistrictFilter
              ? () => _updateCriteria(
                    _criteria.copyWith(district: 'Tất cả', ward: 'Tất cả'),
                  )
              : null,
        ),
      if (_criteria.hasDistrictFilter)
        (
          label:
              'Thuê phòng trọ ${VietnamAreaCatalog.formatDistrictTitle(_criteria.district)}',
          onTap: _criteria.hasWardFilter
              ? () => _updateCriteria(_criteria.copyWith(ward: 'Tất cả'))
              : null,
        ),
      if (_criteria.hasWardFilter)
        (
          label: 'Phường ${VietnamAreaCatalog.cleanWardLabel(_criteria.ward)}',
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

          // 4. Hàng Filter Pills ngang + hiệu ứng mờ mép phải + ưu tiên chip đang lọc
          Row(
            children: [
              Expanded(
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.black, Colors.black, Colors.transparent],
                      stops: [0.0, 0.90, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 18),
                    child: Builder(
                      builder: (context) {
                        final hasLocation = _criteria.hasProvinceFilter ||
                            _criteria.hasDistrictFilter ||
                            _criteria.hasWardFilter;
                        final dynamicChips = <({bool active, Widget widget})>[
                          (
                            active: hasLocation,
                            widget: _filterPillButton(
                              label: hasLocation
                                  ? _criteria.locationChipLabel
                                  : 'Khu vực',
                              isHighlighted: hasLocation,
                              trailingIcon: Icons.keyboard_arrow_down_rounded,
                              onTap: _openAreaPicker,
                            ),
                          ),
                          (
                            active: _criteria.hasRoomTypeFilter,
                            widget: _buildRoomTypePopupPill(),
                          ),
                          (
                            active: _criteria.hasPriceFilter,
                            widget: _buildPricePopupPill(),
                          ),
                          (
                            active: _criteria.hasAreaFilter,
                            widget: _buildAreaPopupPill(),
                          ),
                          (
                            active: _criteria.requiredAmenities.isNotEmpty,
                            widget: _filterPillButton(
                              label: _criteria.requiredAmenities.isEmpty
                                  ? 'Tiện ích'
                                  : 'Tiện ích (${_criteria.requiredAmenities.length})',
                              isHighlighted:
                                  _criteria.requiredAmenities.isNotEmpty,
                              trailingIcon: Icons.keyboard_arrow_down_rounded,
                              onTap: _openAdvancedFilterSheet,
                            ),
                          ),
                        ];
                        final orderedChips = [
                          ...dynamicChips.where((c) => c.active),
                          ...dynamicChips.where((c) => !c.active),
                        ];

                        return Row(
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
                            for (final chip in orderedChips) ...[
                              const SizedBox(width: 8),
                              chip.widget,
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (_criteria.activeFilterCount > 0 ||
                  _criteria.searchInputText.isNotEmpty) ...[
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
        ],
      ),
    );
  }

  Widget _buildLeftResultsColumn({required double screenWidth}) {
    final vipCount = _results.where((r) => r.isPromotedActive).length;
    final gridAspectRatio =
        screenWidth < 420 ? 0.68 : (screenWidth < 600 ? 0.72 : 0.79);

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
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _resultTabButton(
                      label: 'Tất cả (${_results.length})',
                      selected: !_onlyVipTab,
                      onTap: () {
                        setState(() {
                          _onlyVipTab = false;
                          _currentPage = 0;
                        });
                        _syncUrlAndSnapshot(resetScroll: true);
                      },
                    ),
                    _resultTabButton(
                      label: 'Tin ưu tiên ($vipCount)',
                      selected: _onlyVipTab,
                      onTap: () {
                        setState(() {
                          _onlyVipTab = true;
                          _currentPage = 0;
                        });
                        _syncUrlAndSnapshot(resetScroll: true);
                      },
                    ),
                  ],
                ),

                // Sắp xếp + Chuyển đổi List / Grid
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildSortDropdown(),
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
                            onTap: () {
                              if (!_isGridView) return;
                              setState(() => _isGridView = false);
                              if (_scrollController.hasClients &&
                                  _scrollController.offset > 0) {
                                _scrollController.jumpTo(0);
                              }
                              _syncUrlAndSnapshot(resetScroll: true);
                            },
                          ),
                          _viewModeIcon(
                            icon: Icons.grid_view_rounded,
                            tooltip: 'Xem dạng lưới',
                            active: _isGridView,
                            onTap: () {
                              if (_isGridView) return;
                              setState(() => _isGridView = true);
                              if (_scrollController.hasClients &&
                                  _scrollController.offset > 0) {
                                _scrollController.jumpTo(0);
                              }
                              _syncUrlAndSnapshot(resetScroll: true);
                            },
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
                  if (_searchCtrl.text.trim().isNotEmpty) ...[
                    Builder(
                      builder: (_) {
                        final suggestion = SmartSearchUtils.parse(
                          _searchCtrl.text.trim(),
                        ).didYouMean;
                        if (suggestion == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: ActionChip(
                            avatar: const Icon(
                              Icons.spellcheck_rounded,
                              size: 16,
                              color: Color(0xFFE65100),
                            ),
                            label: Text('Có phải bạn muốn tìm: "$suggestion"?'),
                            onPressed: () {
                              _searchCtrl.text = suggestion;
                              _submitNaturalSearch(suggestion);
                            },
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _onlyVipTab = false);
                      _updateCriteria(const RoomSearchCriteria());
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Xem tất cả phòng trên toàn quốc'),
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
                  _pendingScrollOffset = null;
                  _syncUrlAndSnapshot(resetScroll: true);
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
      onSelected: (r) => _updateCriteria(
        _criteria.copyWith(
          priceRange: r,
          clearExactPrice: true,
          isStrictMinPrice: false,
          isStrictMaxPrice: false,
        ),
      ),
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
