import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/room.dart';
import '../../widgets/app_image.dart';

/// Builds a compact status pill for admin room management cards/rows.
Widget buildAdminRoomStatusBadge(String status) {
  Color bg;
  Color text;
  String label;

  switch (status) {
    case 'available':
      bg = const Color(0xFFE8F5E9);
      text = const Color(0xFF2E7D32);
      label = 'Còn trống';
      break;
    case 'pending_approval':
      bg = const Color(0xFFFFF8E1);
      text = const Color(0xFFF57F17);
      label = 'Chờ duyệt';
      break;
    case 'rented':
      bg = const Color(0xFFE3F2FD);
      text = const Color(0xFF1565C0);
      label = 'Đã thuê';
      break;
    case 'rejected':
      bg = const Color(0xFFFFEBEE);
      text = const Color(0xFFC62828);
      label = 'Bị từ chối';
      break;
    case 'hidden':
    default:
      bg = const Color(0xFFF5F5F5);
      text = const Color(0xFF616161);
      label = 'Tạm ẩn';
      break;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );
}

/// Grid card item for [AdminRoomsTab] on Web / Desktop.
class AdminRoomGridCard extends StatelessWidget {
  final Room room;
  final NumberFormat currencyFormatter;
  final VoidCallback onApprove;
  final VoidCallback onHide;
  final VoidCallback onRestore;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;

  const AdminRoomGridCard({
    super.key,
    required this.room,
    required this.currencyFormatter,
    required this.onApprove,
    required this.onHide,
    required this.onRestore,
    required this.onOpenDetail,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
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
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onOpenDetail,
              child: SizedBox(
                height: 132,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(
                      imageUrl: room.images.isNotEmpty ? room.images.first : '',
                      fit: BoxFit.cover,
                      cacheWidth: 440,
                      errorWidget: Container(
                      color: Colors.grey.shade100,
                      child: Center(
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 22,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: buildAdminRoomStatusBadge(room.status),
                  ),
                  if (room.isPromotedActive)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: switch (room.effectivePackageType) {
                            'gold' => const Color(0xFFFFA000),
                            'silver' => const Color(0xFF607D8B),
                            _ => const Color(0xFFA16207),
                          },
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          room.packageShortLabel,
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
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
                  const SizedBox(height: 4),
                  Text(
                    '${currencyFormatter.format(room.price)}/tháng',
                    style: const TextStyle(
                      color: Color(0xFF00897B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${room.area.toStringAsFixed(0)}m² • ${room.district}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 3),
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
                  const Spacer(),
                  Text(
                    'ID: ${room.roomId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.grey.shade500,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (room.status == 'pending_approval' || room.status == 'rejected')
                  TextButton.icon(
                    onPressed: onApprove,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF00897B)),
                    label: const Text(
                      'Duyệt',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF00897B)),
                    ),
                  ),
                if (room.status == 'available')
                  IconButton(
                    icon: Icon(Icons.visibility_off_outlined, color: Colors.orange.shade800, size: 18),
                    tooltip: 'Ẩn tin',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                    onPressed: onHide,
                  ),
                if (room.status == 'hidden')
                  IconButton(
                    icon: const Icon(Icons.restore_rounded, color: Color(0xFF00897B), size: 18),
                    tooltip: 'Khôi phục',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                    onPressed: onRestore,
                  ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove_red_eye_outlined, color: Color(0xFF2C3E50), size: 18),
                  tooltip: 'Xem chi tiết & thao tác',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                  onPressed: onOpenDetail,
                ),
                const SizedBox(width: 2),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 18),
                  tooltip: 'Xóa bài đăng',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Compact list row item for [AdminRoomsTab].
class AdminRoomListTile extends StatelessWidget {
  final Room room;
  final bool isSmall;
  final NumberFormat currencyFormatter;
  final VoidCallback onApprove;
  final VoidCallback onHide;
  final VoidCallback onRestore;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;

  const AdminRoomListTile({
    super.key,
    required this.room,
    required this.isSmall,
    required this.currencyFormatter,
    required this.onApprove,
    required this.onHide,
    required this.onRestore,
    required this.onOpenDetail,
    required this.onDelete,
  });

  Widget _thumbnail(double size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: size,
        height: size,
        child: AppImage(
          imageUrl: room.images.isNotEmpty ? room.images.first : '',
          fit: BoxFit.cover,
          cacheWidth: 160,
          errorWidget: Container(
            color: Colors.grey.shade100,
            child: Icon(Icons.home_work_outlined, size: 20, color: Colors.grey.shade400),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isSmall) {
      return RepaintBoundary(
        child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _thumbnail(56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          buildAdminRoomStatusBadge(room.status),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'ID: ${room.roomId}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                                fontFamily: 'monospace',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        room.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${currencyFormatter.format(room.price)}/tháng • ${room.area.toStringAsFixed(0)}m² • ${room.district}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              room.createdAt == null
                  ? 'Mới đăng'
                  : 'Đăng ${room.postedTimeAgo} (${room.postedDateFormatted})',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: _buildActions(),
            ),
          ],
        ),
        ),
      );
    }

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _thumbnail(64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      buildAdminRoomStatusBadge(room.status),
                      const SizedBox(width: 8),
                      Text(
                        'Mã tin: ${room.roomId}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    room.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${currencyFormatter.format(room.price)}/tháng • ${room.area.toStringAsFixed(0)}m² • ${room.address} (${room.district})',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    room.createdAt == null
                        ? 'Mới đăng'
                        : 'Đăng ${room.postedTimeAgo} (${room.postedDateFormatted})',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Row(mainAxisSize: MainAxisSize.min, children: _buildActions()),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions() {
    return [
      if (room.status == 'pending_approval' || room.status == 'rejected')
        IconButton(
          icon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF00897B), size: 20),
          tooltip: 'Duyệt bài đăng',
          onPressed: onApprove,
        ),
      if (room.status == 'available')
        IconButton(
          icon: Icon(Icons.visibility_off_outlined, color: Colors.orange.shade800, size: 20),
          tooltip: 'Ẩn tin',
          onPressed: onHide,
        ),
      if (room.status == 'hidden')
        IconButton(
          icon: const Icon(Icons.restore_rounded, color: Color(0xFF00897B), size: 20),
          tooltip: 'Khôi phục',
          onPressed: onRestore,
        ),
      IconButton(
        icon: const Icon(Icons.remove_red_eye_outlined, color: Color(0xFF2C3E50), size: 20),
        tooltip: 'Xem chi tiết & thao tác',
        onPressed: onOpenDetail,
      ),
      IconButton(
        icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 20),
        tooltip: 'Xóa bài đăng vĩnh viễn',
        onPressed: onDelete,
      ),
    ];
  }
}
