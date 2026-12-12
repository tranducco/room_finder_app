import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/room_service.dart';
import '../../domain/models/room.dart';
import '../home/widgets/desktop_header.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_button_style.dart';
import '../widgets/app_image.dart';

class MyRoomsScreen extends StatefulWidget {
  const MyRoomsScreen({super.key});

  @override
  State<MyRoomsScreen> createState() => _MyRoomsScreenState();
}

class _MyRoomsScreenState extends State<MyRoomsScreen> {
  final RoomService _roomService = RoomService();
  final TextEditingController _searchController = TextEditingController();

  List<Room> _myRooms = [];
  bool _isLoading = true;
  bool _isGridView = true;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadMyRooms();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMyRooms() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final rooms = await _roomService.getMyRooms(user.uid);
      if (mounted) {
        setState(() {
          _myRooms = rooms;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Room> get _filteredRooms {
    final q = _searchController.text.trim().toLowerCase();
    return _myRooms.where((r) {
      final matchStatus = _selectedStatus == 'all' || r.status == _selectedStatus;
      final matchQuery = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.address.toLowerCase().contains(q) ||
          r.district.toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList();
  }

  int _countStatus(String status) =>
      _myRooms.where((r) => r.status == status).length;

  Future<void> _confirmDelete(Room room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Xác nhận xóa phòng'),
        content: Text(
          'Bạn có chắc chắn muốn xóa bài đăng "${room.title}" không?',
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
      try {
        await _roomService.deleteRoom(room.roomId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa phòng thành công')),
        );
        _loadMyRooms();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi khi xóa phòng: $e')));
      }
    }
  }

  Future<void> _toggleStatus(Room room, String newStatus) async {
    try {
      await _roomService.updateRoomStatus(room.roomId, newStatus);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'available'
                ? 'Đã chuyển trạng thái: Còn trống'
                : newStatus == 'rented'
                    ? 'Đã chuyển trạng thái: Đã cho thuê'
                    : 'Đã chuyển trạng thái: Tạm ẩn',
          ),
          backgroundColor: const Color(0xFF00897B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadMyRooms();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 640;
    final isDesktopHeader = screenWidth >= 850;
    final filtered = _filteredRooms;
    final currencyFormatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
    );

    final mainBody = user == null
        ? const Center(
            child: Text('Vui lòng đăng nhập để xem phòng đã đăng.'),
          )
        : _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00897B)),
              )
            : _myRooms.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _loadMyRooms,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: CustomScrollView(
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  isMobile ? 12 : 20,
                                  16,
                                  isMobile ? 12 : 20,
                                  12,
                                ),
                                child: _buildToolbar(isMobile),
                              ),
                            ),
                            if (filtered.isEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(
                                    child: Text(
                                      'Không có tin đăng nào khớp bộ lọc hiện tại.',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else if (_isGridView)
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(
                                  isMobile ? 12 : 20,
                                  4,
                                  isMobile ? 12 : 20,
                                  88,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: isMobile ? 520 : 320,
                                    mainAxisExtent: 332,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) => _buildGridRoomCard(
                                      filtered[index],
                                      currencyFormatter,
                                    ),
                                    childCount: filtered.length,
                                  ),
                                ),
                              )
                            else
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(
                                  isMobile ? 12 : 20,
                                  4,
                                  isMobile ? 12 : 20,
                                  88,
                                ),
                                sliver: SliverList.separated(
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) =>
                                      _buildListRoomCard(
                                    filtered[index],
                                    currencyFormatter,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: isDesktopHeader
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1A1A2E),
              elevation: 0.5,
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.home_work_outlined, size: 20, color: Color(0xFF00897B)),
                  SizedBox(width: 8),
                  Text(
                    'Quản lý tin đăng',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/packages'),
                  icon: const Icon(Icons.bolt_rounded, size: 17),
                  label: const Text('Bảng giá VIP'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF00695C),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  tooltip: 'Làm mới',
                  onPressed: _loadMyRooms,
                ),
                const SizedBox(width: 4),
              ],
            ),
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.pushNamed(context, '/create-room');
                if (result == true) {
                  _loadMyRooms();
                }
              },
              backgroundColor: const Color(0xFF00897B),
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
              label: const Text(
                'Đăng phòng mới',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
      body: isDesktopHeader
          ? Column(
              children: [
                const DesktopHeader(),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      const AppBackButton(color: Color(0xFF1A1A2E)),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.home_work_outlined,
                        size: 18,
                        color: Color(0xFF00897B),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Quản lý tin đăng',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/packages'),
                        icon: const Icon(Icons.bolt_rounded, size: 17),
                        label: const Text('Bảng giá VIP'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF00695C),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEAEFF2)),
                Expanded(child: mainBody),
              ],
            )
          : mainBody,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.home_work_outlined,
                size: 28,
                color: Color(0xFF00897B),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Bạn chưa đăng phòng trọ nào',
              style: TextStyle(
                color: Color(0xFF1A1A2E),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tạo bài đăng đầu tiên để tiếp cận người thuê nhanh chóng.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.pushNamed(
                  context,
                  '/create-room',
                );
                if (result == true) {
                  _loadMyRooms();
                }
              },
              style: AppButtonStyle.primary(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Đăng tin ngay'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Tìm theo tiêu đề, địa chỉ, quận...',
                      hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () => setState(() => _searchController.clear()),
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _viewModeButton(
                      icon: Icons.grid_view_rounded,
                      tooltip: 'Dạng lưới',
                      selected: _isGridView,
                      onTap: () => setState(() => _isGridView = true),
                    ),
                    _viewModeButton(
                      icon: Icons.view_list_rounded,
                      tooltip: 'Dạng danh sách',
                      selected: !_isGridView,
                      onTap: () => setState(() => _isGridView = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusChip('all', 'Tất cả (${_myRooms.length})'),
                const SizedBox(width: 6),
                _statusChip(
                  'available',
                  'Còn trống (${_countStatus('available')})',
                  color: const Color(0xFF00897B),
                ),
                const SizedBox(width: 6),
                _statusChip(
                  'pending_approval',
                  'Chờ duyệt (${_countStatus('pending_approval')})',
                  color: Colors.amber.shade800,
                ),
                const SizedBox(width: 6),
                _statusChip(
                  'rented',
                  'Đã thuê (${_countStatus('rented')})',
                  color: Colors.blue.shade700,
                ),
                const SizedBox(width: 6),
                _statusChip(
                  'hidden',
                  'Tạm ẩn (${_countStatus('hidden')})',
                  color: Colors.grey.shade700,
                ),
                const SizedBox(width: 6),
                _statusChip(
                  'rejected',
                  'Bị từ chối (${_countStatus('rejected')})',
                  color: Colors.red.shade700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewModeButton({
    required IconData icon,
    required String tooltip,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF00897B) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: selected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String statusKey, String label, {Color? color}) {
    final isSelected = _selectedStatus == statusKey;
    final chipColor = color ?? const Color(0xFF00897B);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: (_) => setState(() => _selectedStatus = statusKey),
      selectedColor: chipColor.withAlpha(30),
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

  Widget _buildGridRoomCard(Room room, NumberFormat currencyFormatter) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: room.isPromotedActive && room.effectivePriority == 3
              ? const Color(0xFFFFA000).withAlpha(140)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Compact 140px thumbnail
          InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              '/room-detail',
              arguments: room,
            ),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(
                    imageUrl: room.images.isNotEmpty ? room.images.first : '',
                    fit: BoxFit.cover,
                    errorWidget: Container(
                      color: Colors.grey.shade100,
                      child: Center(
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 24,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _buildStatusControl(room, compact: true),
                  ),
                  if (room.isPromotedActive)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: switch (room.effectivePackageType) {
                            'gold' => const Color(0xFFFFA000),
                            'silver' => const Color(0xFF607D8B),
                            _ => const Color(0xFFA16207),
                          },
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${room.packageShortLabel} (${room.packageRemainingDays}d)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/room-detail',
                      arguments: room,
                    ),
                    child: Text(
                      room.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currencyFormatter.format(room.price)}/tháng',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF00897B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.square_foot_rounded, size: 13, color: Colors.grey.shade500),
                      const SizedBox(width: 3),
                      Text(
                        '${room.area.toStringAsFixed(0)} m²',
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.location_on_outlined, size: 13, color: Colors.grey.shade500),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          room.district,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          room.createdAt == null ? 'Mới đăng' : 'Đăng ${room.postedTimeAgo}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ),
                    ],
                  ),
                  if (room.status == 'rejected' &&
                      room.rejectionReason != null &&
                      room.rejectionReason!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Tooltip(
                      message: 'Lý do từ chối: ${room.rejectionReason}',
                      child: Text(
                        '⚠️ Từ chối: ${room.rejectionReason}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          // Compact Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/packages',
                      arguments: {'preselectedRoomId': room.roomId},
                    ).then((_) => _loadMyRooms());
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    room.isPromotedActive ? Icons.workspace_premium_rounded : Icons.bolt_rounded,
                    size: 15,
                    color: room.isPromotedActive ? const Color(0xFFE65100) : const Color(0xFF00897B),
                  ),
                  label: Text(
                    room.isPromotedActive ? 'Gia hạn VIP' : 'Đẩy VIP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: room.isPromotedActive ? const Color(0xFFE65100) : const Color(0xFF00897B),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF00897B)),
                      tooltip: 'Chỉnh sửa',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () async {
                        final res = await Navigator.pushNamed(
                          context,
                          '/create-room',
                          arguments: room,
                        );
                        if (res == true) _loadMyRooms();
                      },
                    ),
                    const SizedBox(width: 2),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red.shade600),
                      tooltip: 'Xóa bài đăng',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () => _confirmDelete(room),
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

  Widget _buildListRoomCard(Room room, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/room-detail',
                  arguments: room,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 76,
                    height: 76,
                    child: AppImage(
                      imageUrl: room.images.isNotEmpty ? room.images.first : '',
                      fit: BoxFit.cover,
                      errorWidget: Container(
                        color: Colors.grey.shade100,
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 20,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatusControl(room, compact: false),
                        if (room.isPromotedActive) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: switch (room.effectivePackageType) {
                                'gold' => const Color(0xFFFFA000).withAlpha(28),
                                'silver' => const Color(0xFF607D8B).withAlpha(28),
                                _ => const Color(0xFFA16207).withAlpha(28),
                              },
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${room.packageShortLabel} (${room.packageRemainingDays}d)',
                              style: TextStyle(
                                color: switch (room.effectivePackageType) {
                                  'gold' => const Color(0xFFE65100),
                                  'silver' => const Color(0xFF455A64),
                                  _ => const Color(0xFF78350F),
                                },
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/room-detail',
                        arguments: room,
                      ),
                      child: Text(
                        room.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${currencyFormatter.format(room.price)}/tháng • ${room.area.toStringAsFixed(0)} m² • ${room.district}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      room.createdAt == null
                          ? 'Mới đăng'
                          : 'Đăng ${room.postedTimeAgo} (${room.postedDateFormatted})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/packages',
                        arguments: {'preselectedRoomId': room.roomId},
                      ).then((_) => _loadMyRooms());
                    },
                    icon: const Icon(Icons.bolt_rounded, size: 16, color: Color(0xFF00897B)),
                    label: const Text('VIP', style: TextStyle(color: Color(0xFF00897B))),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 19, color: Color(0xFF00897B)),
                    tooltip: 'Sửa',
                    onPressed: () async {
                      final res = await Navigator.pushNamed(
                        context,
                        '/create-room',
                        arguments: room,
                      );
                      if (res == true) _loadMyRooms();
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, size: 19, color: Colors.red.shade600),
                    tooltip: 'Xóa',
                    onPressed: () => _confirmDelete(room),
                  ),
                ],
              ),
            ],
          ),
          if (room.status == 'rejected' &&
              room.rejectionReason != null &&
              room.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                'Lý do từ chối: ${room.rejectionReason}. Nhấn "Sửa" để cập nhật lại.',
                style: TextStyle(fontSize: 12, color: Colors.red.shade900),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusControl(Room room, {required bool compact}) {
    if (room.status == 'pending_approval') {
      return _staticStatusBadge(
        label: 'Chờ duyệt',
        icon: Icons.hourglass_top_rounded,
        bg: Colors.amber.shade50,
        fg: Colors.amber.shade900,
        border: Colors.amber.shade300,
      );
    }
    if (room.status == 'rejected') {
      return _staticStatusBadge(
        label: 'Bị từ chối',
        icon: Icons.cancel_outlined,
        bg: Colors.red.shade50,
        fg: Colors.red.shade800,
        border: Colors.red.shade300,
      );
    }

    final Color bg = room.status == 'available'
        ? Colors.teal.shade50
        : room.status == 'rented'
            ? Colors.blue.shade50
            : Colors.grey.shade100;
    final Color fg = room.status == 'available'
        ? Colors.teal.shade800
        : room.status == 'rented'
            ? Colors.blue.shade800
            : Colors.grey.shade800;
    final String label = room.status == 'available'
        ? 'Còn trống'
        : room.status == 'rented'
            ? 'Đã thuê'
            : 'Tạm ẩn';

    return PopupMenuButton<String>(
      initialValue: room.status,
      tooltip: 'Đổi trạng thái phòng',
      onSelected: (newStatus) => _toggleStatus(room, newStatus),
      itemBuilder: (ctx) => const [
        PopupMenuItem(value: 'available', child: Text('🟢 Còn trống (Hiển thị)')),
        PopupMenuItem(value: 'rented', child: Text('🔵 Đã cho thuê')),
        PopupMenuItem(value: 'hidden', child: Text('⚪ Tạm ẩn')),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 9, vertical: 4),
        decoration: BoxDecoration(
          color: compact ? Colors.white.withAlpha(242) : bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: fg.withAlpha(90)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              room.status == 'available'
                  ? Icons.check_circle_rounded
                  : room.status == 'rented'
                      ? Icons.key_rounded
                      : Icons.visibility_off_outlined,
              size: 13,
              color: fg,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 15, color: fg),
          ],
        ),
      ),
    );
  }

  Widget _staticStatusBadge({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withAlpha(245),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
