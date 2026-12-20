import 'package:flutter/material.dart';
import '../../../domain/models/room.dart';
import '../../../domain/models/room_search_criteria.dart';
import '../../widgets/app_image.dart';

/// Thẻ hiển thị phòng trọ theo chiều ngang (List View) trên trang Kết quả tìm kiếm,
/// thiết kế chuyên nghiệp dựa theo bố cục ảnh mẫu Nhà Tốt (Ảnh 1 & Ảnh 3).
class SearchRoomListItem extends StatefulWidget {
  final Room room;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const SearchRoomListItem({
    super.key,
    required this.room,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  State<SearchRoomListItem> createState() => _SearchRoomListItemState();
}

class _SearchRoomListItemState extends State<SearchRoomListItem> {
  bool _isHovered = false;

  String _formatPriceMillion(double price) {
    if (price >= 1000000) {
      final tr = price / 1000000;
      final formatted = tr == tr.roundToDouble()
          ? tr.toStringAsFixed(0)
          : tr.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      return '${formatted.replaceAll('.', ',')} triệu/tháng';
    }
    return '${price.toStringAsFixed(0)} đ/tháng';
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 600;
    final thumbWidth = isCompact ? 132.0 : 206.0;
    final thumbHeight = isCompact ? 128.0 : 152.0;

    final metaParts = <String>[
      'Phòng trọ ${VietnamAreaCatalog.formatDistrictTitle(room.district)}',
      if (room.street.trim().isNotEmpty) 'Đường ${room.street.trim()}',
      room.formattedArea,
      room.roomType,
    ];

    final wardText = room.ward.trim().isNotEmpty
        ? 'Phường ${VietnamAreaCatalog.cleanWardLabel(room.ward)} (${VietnamAreaCatalog.formatDistrictTitle(room.district)})'
        : (room.address.trim().isNotEmpty ? room.address : room.district);

    final topAmenities = room.amenities.take(3).join(' • ');

    return Semantics(
      button: true,
      label: '${room.title}, ${room.district}, ${room.formattedArea}',
      child: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.all(isCompact ? 12 : 16),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFFFAFFFE) : Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dòng ngữ cảnh nhỏ phía trên ảnh (giống Ảnh 1 & 3)
              if (!isCompact) ...[
                Text(
                  metaParts.join(' - '),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
              ],

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── ẢNH ĐẠI DIỆN PHÒNG ───
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: thumbWidth,
                      height: thumbHeight,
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
                                    size: 36,
                                  ),
                                ),

                          // Gradient mờ cạnh dưới để đọc thời gian & số lượng ảnh
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 40,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withAlpha(165),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Thời gian đăng (trái dưới)
                          Positioned(
                            left: 8,
                            bottom: 6,
                            child: Text(
                              room.postedTimeAgo,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          // Số lượng ảnh (phải dưới)
                          if (room.images.isNotEmpty)
                            Positioned(
                              right: 8,
                              bottom: 6,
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
                                    Icons.photo_library_outlined,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ],
                              ),
                            ),

                          // Huy hiệu gói VIP (trái trên)
                          if (room.isPromotedActive)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: switch (room.effectivePackageType) {
                                    'gold' => const Color(0xFFFF8F00),
                                    'silver' => const Color(0xFF546E7A),
                                    _ => const Color(0xFF8D5524),
                                  },
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  'VIP ${room.packageShortLabel}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: isCompact ? 12 : 16),

                  // ─── THÔNG TIN CHI TIẾT BÊN PHẢI ───
                  Expanded(
                    child: SizedBox(
                      height: isCompact ? null : thumbHeight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hàng tiêu đề + Nút Lưu (phải trên)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      room.title,
                                      style: TextStyle(
                                        fontSize: isCompact ? 14.5 : 16,
                                        fontWeight: FontWeight.w700,
                                        height: 1.32,
                                        color: _isHovered
                                            ? const Color(0xFF00695C)
                                            : const Color(0xFF1A1A2E),
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildSavePill(compact: isCompact),
                                ],
                              ),
                              const SizedBox(height: 6),

                              // Đặc điểm phòng & tiện ích nổi bật
                              Text(
                                topAmenities.isNotEmpty
                                    ? '${room.roomType}  •  $topAmenities'
                                    : room.roomType,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),

                              // Mức giá nổi bật + Diện tích + Tiền cọc
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    _formatPriceMillion(room.price),
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFE11D48),
                                    ),
                                  ),
                                  Text(
                                    room.formattedArea,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  if (!isCompact && room.deposit > 0)
                                    Text(
                                      'Cọc ${(room.deposit / 1000000).toStringAsFixed(1).replaceAll('.0', '')} tr',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),

                              // Địa chỉ Phường / Quận
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 15,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      wardText,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          if (isCompact) const SizedBox(height: 8),

                          // Chân thẻ: Người đăng / Trạng thái xác thực
                          Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE0F2F1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  size: 11.5,
                                  color: Color(0xFF00897B),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  isCompact
                                      ? 'Chủ xác thực'
                                      : 'Chủ phòng xác thực',
                                  style: TextStyle(
                                    fontSize: isCompact ? 11.5 : 12,
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (room.averageRating > 0) ...[
                                SizedBox(width: isCompact ? 5 : 8),
                                const Icon(
                                  Icons.star_rounded,
                                  size: 13.5,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  room.averageRating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: isCompact ? 11.5 : 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              const SizedBox(width: 4),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompact ? 7 : 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: room.status == 'available'
                                      ? const Color(0xFFE0F2F1)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  room.status == 'available'
                                      ? 'Còn trống'
                                      : 'Đã thuê',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: room.status == 'available'
                                        ? const Color(0xFF00796B)
                                        : Colors.grey.shade600,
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
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildSavePill({bool compact = false}) {
    return Semantics(
      button: true,
      label: widget.isFavorite ? 'Bỏ lưu phòng' : 'Lưu phòng',
      child: InkWell(
        onTap: widget.onFavoriteToggle,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: compact
              ? const EdgeInsets.all(6)
              : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: widget.isFavorite ? Colors.red.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isFavorite
                  ? Colors.red.shade200
                  : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: 15,
                color: widget.isFavorite ? Colors.red : const Color(0xFF374151),
              ),
              if (!compact) ...[
                const SizedBox(width: 4),
                Text(
                  widget.isFavorite ? 'Đã lưu' : 'Lưu',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.isFavorite
                        ? Colors.red
                        : const Color(0xFF374151),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
