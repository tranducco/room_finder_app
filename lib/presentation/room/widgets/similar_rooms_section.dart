import 'package:flutter/material.dart';
import '../../../domain/models/room.dart';
import '../../../domain/models/room_search_criteria.dart';
import '../../widgets/app_image.dart';

/// Khối "Tin đăng tương tự" đặt ở cuối trang Chi tiết tin đăng (thiết kế giống Ảnh 5):
/// Hiển thị hàng thẻ ngang có nút điều hướng mũi tên và nút "Xem thêm" mở trang tìm kiếm.
class SimilarRoomsSection extends StatefulWidget {
  final Room currentRoom;
  final List<Room> similarRooms;
  final Set<String> favoriteIds;
  final ValueChanged<Room> onRoomTap;
  final ValueChanged<Room> onToggleFavorite;
  final VoidCallback onSeeMore;

  const SimilarRoomsSection({
    super.key,
    required this.currentRoom,
    required this.similarRooms,
    required this.favoriteIds,
    required this.onRoomTap,
    required this.onToggleFavorite,
    required this.onSeeMore,
  });

  @override
  State<SimilarRoomsSection> createState() => _SimilarRoomsSectionState();
}

class _SimilarRoomsSectionState extends State<SimilarRoomsSection> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final target = (_scrollController.offset + delta).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  String _formatShortMillion(double price) {
    if (price >= 1000000) {
      final tr = price / 1000000;
      final str = tr == tr.roundToDouble()
          ? tr.toStringAsFixed(0)
          : tr.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      return '${str.replaceAll('.', ',')} tr/tháng';
    }
    return '${price.toStringAsFixed(0)} đ';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.similarRooms.isEmpty) return const SizedBox.shrink();

    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 22 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Tin đăng tương tự',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                if (widget.currentRoom.district.trim().isNotEmpty)
                  Text(
                    'Khu vực ${HanoiAreaCatalog.formatDistrictTitle(widget.currentRoom.district)} & lân cận',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Hàng thẻ ngang + nút mũi tên điều hướng (giống Ảnh 5)
          SizedBox(
            height: 298,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ListView.separated(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.similarRooms.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final item = widget.similarRooms[index];
                    final isFav = widget.favoriteIds.contains(item.roomId);
                    return _SimilarRoomCardItem(
                      room: item,
                      isFavorite: isFav,
                      priceLabel: _formatShortMillion(item.price),
                      onTap: () => widget.onRoomTap(item),
                      onFavoriteTap: () => widget.onToggleFavorite(item),
                    );
                  },
                ),

                if (isDesktop && widget.similarRooms.length > 4) ...[
                  Positioned(
                    left: -10,
                    top: 66,
                    child: _CarouselArrow(
                      icon: Icons.chevron_left_rounded,
                      onTap: () => _scrollBy(-440),
                    ),
                  ),
                  Positioned(
                    right: -10,
                    top: 66,
                    child: _CarouselArrow(
                      icon: Icons.chevron_right_rounded,
                      onTap: () => _scrollBy(440),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Nút "Xem thêm" căn giữa ở đáy (giống Ảnh 5)
          Center(
            child: SizedBox(
              width: 240,
              height: 40,
              child: OutlinedButton(
                onPressed: widget.onSeeMore,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1A1A2E),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'Xem thêm',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimilarRoomCardItem extends StatefulWidget {
  final Room room;
  final bool isFavorite;
  final String priceLabel;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _SimilarRoomCardItem({
    required this.room,
    required this.isFavorite,
    required this.priceLabel,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  State<_SimilarRoomCardItem> createState() => _SimilarRoomCardItemState();
}

class _SimilarRoomCardItemState extends State<_SimilarRoomCardItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final wardLine = room.ward.trim().isNotEmpty
        ? 'Phường ${HanoiAreaCatalog.cleanWardLabel(room.ward)}'
        : room.address;
    final districtLine = HanoiAreaCatalog.formatDistrictTitle(room.district);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: 206,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ảnh vuông bo góc giống Ảnh 5
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 206,
                  height: 164,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      room.images.isNotEmpty
                          ? AppImage(
                              imageUrl: room.images.first,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: Colors.grey.shade200,
                              child: Icon(
                                Icons.home_work_outlined,
                                color: Colors.grey.shade400,
                              ),
                            ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 44,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withAlpha(170),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Nút tim góc phải trên
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: widget.onFavoriteTap,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(80),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 17,
                              color: widget.isFavorite
                                  ? Colors.redAccent
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // Nhãn góc trái dưới ("Tin nổi bật" hoặc thời gian đăng)
                      Positioned(
                        left: 8,
                        bottom: 7,
                        child: Text(
                          room.isPromotedActive
                              ? 'Tin nổi bật'
                              : room.postedTimeAgo,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      // Số lượng ảnh góc phải dưới
                      if (room.images.isNotEmpty)
                        Positioned(
                          right: 8,
                          bottom: 7,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${room.images.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.photo_outlined,
                                size: 13,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Tiêu đề 2 dòng
              Text(
                room.title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: _hovered
                      ? const Color(0xFF00695C)
                      : const Color(0xFF1A1A2E),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Loại phòng
              Text(
                room.roomType,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Giá + Diện tích
              Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.priceLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFE11D48),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${room.area.toStringAsFixed(0)} m²',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Địa chỉ Phường + Quận
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '$wardLine • $districtLine',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

class _CarouselArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CarouselArrow({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 22,
            color: const Color(0xFF1A1A2E),
          ),
        ),
      ),
    );
  }
}
