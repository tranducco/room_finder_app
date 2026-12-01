import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/room_service.dart';
import '../../../domain/models/room.dart';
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
  final RoomService _roomService = RoomService();
  final TextEditingController _searchController = TextEditingController();

  List<Room> _allRooms = [];
  List<Room> _filteredRooms = [];
  bool _isLoading = true;
  bool _isGridView = true;

  String _selectedStatus = 'all';
  String _selectedDistrict = 'Tất cả';

  final List<String> _districts = [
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

  @override
  void initState() {
    super.initState();
    if (widget.initialStatusFilter != null) {
      _selectedStatus = widget.initialStatusFilter!;
    }
    _loadRooms();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRooms() async {
    setState(() => _isLoading = true);
    try {
      final rooms = await _roomService.getRooms();
      if (mounted) {
        setState(() {
          _allRooms = rooms;
          _isLoading = false;
        });
        _applyFilters();
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredRooms = _allRooms.where((room) {
        final matchStatus =
            _selectedStatus == 'all' || room.status == _selectedStatus;

        final matchDistrict = _selectedDistrict == 'Tất cả' ||
            room.district
                .toLowerCase()
                .contains(_selectedDistrict.toLowerCase()) ||
            room.address
                .toLowerCase()
                .contains(_selectedDistrict.toLowerCase());

        final matchSearch = query.isEmpty ||
            room.title.toLowerCase().contains(query) ||
            room.address.toLowerCase().contains(query) ||
            room.roomId.toLowerCase().contains(query) ||
            room.ownerId.toLowerCase().contains(query);

        return matchStatus && matchDistrict && matchSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
    );
    final isSmall = MediaQuery.of(context).size.width < 720;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmall ? 12 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top title & refresh
            Row(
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
                        onPressed: _loadRooms,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF00897B),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: _loadRooms,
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
            ),

            SizedBox(height: isSmall ? 12 : 16),

            // Filter & Search Card
            Container(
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
                  if (isSmall) ...[
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _searchController,
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Tìm phòng, mã tin...',
                                hintStyle: const TextStyle(fontSize: 12),
                                prefixIcon: const Icon(Icons.search, size: 18),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 16),
                                        onPressed: () =>
                                            _searchController.clear(),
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
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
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
                                    setState(() => _selectedDistrict = val);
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
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 42,
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText:
                                    'Tìm kiếm theo tên phòng, địa chỉ, mã tin, Owner ID...',
                                prefixIcon: const Icon(Icons.search, size: 20),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 18),
                                        onPressed: () =>
                                            _searchController.clear(),
                                      )
                                    : null,
                                filled: true,
                                fillColor: const Color(0xFFF9FAFB),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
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
                                return DropdownMenuItem(
                                  value: d,
                                  child: Text(d),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedDistrict = val);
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
                  ],

                  SizedBox(height: isSmall ? 8 : 14),

                  // Status Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _statusFilterChip('all', 'Tất cả (${_allRooms.length})'),
                        const SizedBox(width: 6),
                        _statusFilterChip(
                          'pending_approval',
                          'Chờ duyệt (${_countStatus('pending_approval')})',
                          color: Colors.amber.shade800,
                        ),
                        const SizedBox(width: 6),
                        _statusFilterChip(
                          'available',
                          'Đang hiển thị (${_countStatus('available')})',
                          color: const Color(0xFF00897B),
                        ),
                        const SizedBox(width: 6),
                        _statusFilterChip(
                          'rented',
                          'Đã cho thuê (${_countStatus('rented')})',
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(width: 6),
                        _statusFilterChip(
                          'hidden',
                          'Tạm ẩn (${_countStatus('hidden')})',
                          color: Colors.grey.shade700,
                        ),
                        const SizedBox(width: 6),
                        _statusFilterChip(
                          'rejected',
                          'Bị từ chối (${_countStatus('rejected')})',
                          color: Colors.red.shade700,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: isSmall ? 12 : 20),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: Color(0xFF00897B)),
                ),
              )
            else if (_filteredRooms.isEmpty)
              Container(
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
              )
            else if (_isGridView)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _filteredRooms.length,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: isSmall ? 520 : 310,
                  mainAxisExtent: 298,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (ctx, index) {
                  final room = _filteredRooms[index];
                  return AdminRoomGridCard(
                    room: room,
                    currencyFormatter: currencyFormatter,
                    onApprove: () => _approve(room),
                    onHide: () => _hide(room),
                    onRestore: () => _restore(room),
                    onOpenDetail: () => _openDetailDialog(room),
                    onDelete: () => _confirmDelete(room),
                  );
                },
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(6),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredRooms.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, index) {
                    final room = _filteredRooms[index];
                    return AdminRoomListTile(
                      room: room,
                      isSmall: isSmall,
                      currencyFormatter: currencyFormatter,
                      onApprove: () => _approve(room),
                      onHide: () => _hide(room),
                      onRestore: () => _restore(room),
                      onOpenDetail: () => _openDetailDialog(room),
                      onDelete: () => _confirmDelete(room),
                    );
                  },
                ),
              ),
          ],
        ),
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

  int _countStatus(String status) {
    return _allRooms.where((r) => r.status == status).length;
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
          setState(() => _selectedStatus = statusKey);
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
    _loadRooms();
  }

  Future<void> _hide(Room room) async {
    await _roomService.hideRoom(room.roomId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('⚠️ Đã ẩn tin đăng khỏi danh sách công khai'),
      ),
    );
    _loadRooms();
  }

  Future<void> _restore(Room room) async {
    await _roomService.restoreRoom(room.roomId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Đã khôi phục tin đăng')),
    );
    _loadRooms();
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
      _loadRooms();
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
          _loadRooms();
        },
        onReject: (reason) async {
          final admin = FirebaseAuth.instance.currentUser;
          await _roomService.rejectRoom(
            room.roomId,
            admin?.uid ?? 'admin',
            reason,
          );
          _loadRooms();
        },
        onHide: () async {
          await _roomService.hideRoom(room.roomId);
          _loadRooms();
        },
        onRestore: () async {
          await _roomService.restoreRoom(room.roomId);
          _loadRooms();
        },
        onDelete: () async {
          await _roomService.deleteRoom(room.roomId);
          _loadRooms();
        },
      ),
    );
  }
}
