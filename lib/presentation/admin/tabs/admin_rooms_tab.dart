import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:intl/intl.dart';

import '../../../data/room_service.dart';
import '../../../domain/models/room.dart';
import '../../home/widgets/home_pagination_bar.dart';
import '../../widgets/app_button_style.dart';
import '../widgets/admin_room_card.dart';
import '../widgets/admin_room_detail_dialog.dart';

class AdminRoomsTab extends StatefulWidget {
  final String? initialStatusFilter;

  const AdminRoomsTab({super.key, this.initialStatusFilter});

  @override
  State<AdminRoomsTab> createState() => _AdminRoomsTabState();
}

class _AdminRoomsTabState extends State<AdminRoomsTab> {
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'đ',
  );
  static const int _itemsPerPage = 24;
  static const List<String> _districts = [
    'Tất cả',
    'Cầu Giấy',
    'Đống Đa',
    'Thanh Xuân',
    'Nam Từ Liêm',
    'Bắc Từ Liêm',
    'Ba Đình',
    'Hai Bà Trưng',
    'Hoàng Mai',
    'Hà Đông',
    'Tây Hồ',
  ];

  final RoomService _roomService = RoomService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _searchDebounce;
  List<Room> _allRooms = [];
  List<Room> _filteredRooms = [];
  Map<String, int> _statusCounts = const {};
  bool _isLoading = true;
  bool _isGridView = true;
  int _currentPage = 0;

  String _selectedStatus = 'all';
  String _selectedDistrict = 'Tất cả';

  List<Room> get _paginatedRooms {
    final start = _currentPage * _itemsPerPage;
    if (start >= _filteredRooms.length) return const [];
    final end = (start + _itemsPerPage).clamp(0, _filteredRooms.length);
    return _filteredRooms.sublist(start, end);
  }

  int get _totalPages => (_filteredRooms.length / _itemsPerPage).ceil();

  @override
  void initState() {
    super.initState();
    if (widget.initialStatusFilter != null) {
      _selectedStatus = widget.initialStatusFilter!;
    }
    _loadRooms();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didUpdateWidget(covariant AdminRoomsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialStatusFilter != oldWidget.initialStatusFilter &&
        widget.initialStatusFilter != null &&
        widget.initialStatusFilter != _selectedStatus) {
      _selectedStatus = widget.initialStatusFilter!;
      _applyFilters();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (mounted) _applyFilters();
    });
  }

  Map<String, int> _computeStatusCounts(List<Room> rooms) {
    final counts = <String, int>{
      'pending_approval': 0,
      'available': 0,
      'rented': 0,
      'hidden': 0,
      'rejected': 0,
    };
    for (final r in rooms) {
      counts[r.status] = (counts[r.status] ?? 0) + 1;
    }
    return counts;
  }

  Future<void> _loadRooms({bool forceRefresh = false}) async {
    setState(() => _isLoading = true);
    try {
      final rooms = await _roomService.getRooms(forceRefresh: forceRefresh);
      if (!mounted) return;
      _allRooms = rooms;
      _statusCounts = _computeStatusCounts(rooms);
      _isLoading = false;
      _applyFilters();
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    final districtLower = _selectedDistrict.toLowerCase();

    final filtered = _allRooms.where((room) {
      if (_selectedStatus != 'all' && room.status != _selectedStatus) {
        return false;
      }

      if (_selectedDistrict != 'Tất cả') {
        final matchDistrict = room.district.toLowerCase().contains(districtLower) ||
            room.address.toLowerCase().contains(districtLower);
        if (!matchDistrict) return false;
      }

      if (query.isNotEmpty) {
        final matchSearch = room.title.toLowerCase().contains(query) ||
            room.address.toLowerCase().contains(query) ||
            room.roomId.toLowerCase().contains(query) ||
            room.ownerId.toLowerCase().contains(query);
        if (!matchSearch) return false;
      }

      return true;
    }).toList();

    setState(() {
      _filteredRooms = filtered;
      _currentPage = 0;
    });
  }

  void _updateLocalRoomStatus(String roomId, String newStatus) {
    final idx = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (idx != -1) {
      final old = _allRooms[idx];
      _allRooms[idx] = Room(
        roomId: old.roomId,
        title: old.title,
        description: old.description,
        price: old.price,
        deposit: old.deposit,
        electricityPrice: old.electricityPrice,
        waterPrice: old.waterPrice,
        area: old.area,
        address: old.address,
        district: old.district,
        roomType: old.roomType,
        images: old.images,
        amenities: old.amenities,
        ownerId: old.ownerId,
        status: newStatus,
        createdAt: old.createdAt,
        averageRating: old.averageRating,
        totalReviews: old.totalReviews,
        packageType: old.packageType,
        priority: old.priority,
        packageStartAt: old.packageStartAt,
        packageExpiresAt: old.packageExpiresAt,
      );
      _statusCounts = _computeStatusCounts(_allRooms);
    }
    _applyFilters();
  }

  void _removeLocalRoom(String roomId) {
    _allRooms.removeWhere((r) => r.roomId == roomId);
    _statusCounts = _computeStatusCounts(_allRooms);
    _applyFilters();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.sizeOf(context).width < 720;
    final pageRooms = _paginatedRooms;
    final horizontalPad = isSmall ? 12.0 : 24.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        controller: _scrollController,
        scrollCacheExtent: const ScrollCacheExtent.pixels(500),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              horizontalPad,
              horizontalPad,
              isSmall ? 12 : 20,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(isSmall),
                  SizedBox(height: isSmall ? 12 : 16),
                  _buildFilterCard(isSmall),
                ],
              ),
            ),
          ),

          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF00897B)),
              ),
            )
          else if (_filteredRooms.isEmpty)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              sliver: SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Không tìm thấy tin đăng nào phù hợp',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Thử thay đổi bộ lọc trạng thái hoặc từ khóa tìm kiếm',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_isGridView)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: isSmall ? 520 : 310,
                  mainAxisExtent: 314,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                delegate: SliverChildBuilderDelegate(
                  (ctx, index) {
                    final room = pageRooms[index];
                    return AdminRoomGridCard(
                      key: ValueKey(room.roomId),
                      room: room,
                      currencyFormatter: _currencyFormatter,
                      onApprove: () => _approve(room),
                      onHide: () => _hide(room),
                      onRestore: () => _restore(room),
                      onOpenDetail: () => _openDetailDialog(room),
                      onDelete: () => _confirmDelete(room),
                    );
                  },
                  childCount: pageRooms.length,
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, index) {
                    final room = pageRooms[index];
                    final isFirst = index == 0;
                    final isLast = index == pageRooms.length - 1;
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          left: BorderSide(color: Colors.grey.shade200),
                          right: BorderSide(color: Colors.grey.shade200),
                          top: isFirst
                              ? BorderSide(color: Colors.grey.shade200)
                              : BorderSide.none,
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: isFirst ? const Radius.circular(16) : Radius.zero,
                          bottom:
                              isLast ? const Radius.circular(16) : Radius.zero,
                        ),
                      ),
                      child: AdminRoomListTile(
                        key: ValueKey(room.roomId),
                        room: room,
                        isSmall: isSmall,
                        currencyFormatter: _currencyFormatter,
                        onApprove: () => _approve(room),
                        onHide: () => _hide(room),
                        onRestore: () => _restore(room),
                        onOpenDetail: () => _openDetailDialog(room),
                        onDelete: () => _confirmDelete(room),
                      ),
                    );
                  },
                  childCount: pageRooms.length,
                ),
              ),
            ),

          if (!_isLoading && _filteredRooms.isNotEmpty && _totalPages > 1)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                4,
                horizontalPad,
                horizontalPad,
              ),
              sliver: SliverToBoxAdapter(
                child: HomePaginationBar(
                  currentPage: _currentPage,
                  totalPages: _totalPages,
                  onPageChanged: _onPageChanged,
                ),
              ),
            )
          else
            SliverToBoxAdapter(child: SizedBox(height: horizontalPad)),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isSmall) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quản lý & Kiểm duyệt tin đăng',
                style: TextStyle(
                  fontSize: isSmall ? 18 : 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tìm kiếm, duyệt, từ chối, ẩn hoặc xóa tin đăng toàn sàn',
                style: TextStyle(
                  fontSize: isSmall ? 12 : 13,
                  color: Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        isSmall
            ? IconButton.filled(
                onPressed: () => _loadRooms(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                ),
              )
            : ElevatedButton.icon(
                onPressed: () => _loadRooms(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Làm mới'),
                style: AppButtonStyle.primary(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildFilterCard(bool isSmall) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 10 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSmall)
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 40,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, val, _) => TextField(
                        controller: _searchController,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Tìm phòng, mã tin...',
                          hintStyle: const TextStyle(fontSize: 12),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          suffixIcon: val.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    _applyFilters();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDistrict,
                        isExpanded: true,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1A1A2E),
                        ),
                        items: _districts.map((d) {
                          return DropdownMenuItem(
                            value: d,
                            child: Text(
                              d,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            _selectedDistrict = val;
                            _applyFilters();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildViewToggle(),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, val, _) => TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText:
                              'Tìm kiếm theo tên phòng, địa chỉ, mã tin, Owner ID...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: val.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _applyFilters();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDistrict,
                      items: _districts.map((d) {
                        return DropdownMenuItem(value: d, child: Text(d));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          _selectedDistrict = val;
                          _applyFilters();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _buildViewToggle(),
              ],
            ),
          SizedBox(height: isSmall ? 8 : 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusFilterChip('all', 'Tất cả (${_allRooms.length})'),
                const SizedBox(width: 6),
                _statusFilterChip(
                  'pending_approval',
                  'Chờ duyệt (${_statusCounts['pending_approval'] ?? 0})',
                  color: Colors.amber.shade800,
                ),
                const SizedBox(width: 6),
                _statusFilterChip(
                  'available',
                  'Đang hiển thị (${_statusCounts['available'] ?? 0})',
                  color: const Color(0xFF00897B),
                ),
                const SizedBox(width: 6),
                _statusFilterChip(
                  'rented',
                  'Đã cho thuê (${_statusCounts['rented'] ?? 0})',
                  color: Colors.blue.shade700,
                ),
                const SizedBox(width: 6),
                _statusFilterChip(
                  'hidden',
                  'Tạm ẩn (${_statusCounts['hidden'] ?? 0})',
                  color: Colors.grey.shade700,
                ),
                const SizedBox(width: 6),
                _statusFilterChip(
                  'rejected',
                  'Bị từ chối (${_statusCounts['rejected'] ?? 0})',
                  color: Colors.red.shade700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: 'Dạng lưới',
            child: InkWell(
              onTap: () => setState(() => _isGridView = true),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: _isGridView
                      ? const Color(0xFF00897B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.grid_view_rounded,
                  size: 18,
                  color: _isGridView ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ),
          Tooltip(
            message: 'Dạng danh sách',
            child: InkWell(
              onTap: () => setState(() => _isGridView = false),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: !_isGridView
                      ? const Color(0xFF00897B)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.view_list_rounded,
                  size: 18,
                  color: !_isGridView ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusFilterChip(String statusKey, String label, {Color? color}) {
    final isSelected = _selectedStatus == statusKey;
    final chipColor = color ?? const Color(0xFF00897B);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      onSelected: (selected) {
        if (selected) {
          _selectedStatus = statusKey;
          _applyFilters();
        }
      },
      selectedColor: chipColor.withAlpha(35),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? chipColor : Colors.grey.shade700,
      ),
      side: BorderSide(
        color: isSelected ? chipColor : Colors.grey.shade300,
      ),
    );
  }

  Future<void> _approve(Room room) async {
    final admin = FirebaseAuth.instance.currentUser;
    await _roomService.approveRoom(room.roomId, admin?.uid ?? 'admin');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Đã duyệt tin đăng thành công!')),
    );
    _updateLocalRoomStatus(room.roomId, 'available');
  }

  Future<void> _hide(Room room) async {
    await _roomService.hideRoom(room.roomId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('⚠️ Đã ẩn tin đăng khỏi danh sách công khai'),
      ),
    );
    _updateLocalRoomStatus(room.roomId, 'hidden');
  }

  Future<void> _restore(Room room) async {
    await _roomService.restoreRoom(room.roomId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Đã khôi phục tin đăng')),
    );
    _updateLocalRoomStatus(room.roomId, 'available');
  }

  Future<void> _confirmDelete(Room room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa vĩnh viễn?'),
        content: Text(
          'Bạn có chắc chắn muốn xóa bài đăng "${room.title}" không? Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa ngay'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _roomService.deleteRoom(room.roomId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🗑️ Đã xóa bài đăng thành công')),
      );
      _removeLocalRoom(room.roomId);
    }
  }

  void _openDetailDialog(Room room) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AdminRoomDetailDialog(
        room: room,
        onApprove: () async {
          final admin = FirebaseAuth.instance.currentUser;
          await _roomService.approveRoom(room.roomId, admin?.uid ?? 'admin');
          if (mounted) _updateLocalRoomStatus(room.roomId, 'available');
        },
        onReject: (reason) async {
          final admin = FirebaseAuth.instance.currentUser;
          await _roomService.rejectRoom(
            room.roomId,
            admin?.uid ?? 'admin',
            reason,
          );
          if (mounted) _updateLocalRoomStatus(room.roomId, 'rejected');
        },
        onHide: () async {
          await _roomService.hideRoom(room.roomId);
          if (mounted) _updateLocalRoomStatus(room.roomId, 'hidden');
        },
        onRestore: () async {
          await _roomService.restoreRoom(room.roomId);
          if (mounted) _updateLocalRoomStatus(room.roomId, 'available');
        },
        onDelete: () async {
          await _roomService.deleteRoom(room.roomId);
          if (mounted) _removeLocalRoom(room.roomId);
        },
      ),
    );
  }
}
