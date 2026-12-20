import 'package:flutter/material.dart';

import '../../../domain/models/room.dart';

class RoomPostMetadataCard extends StatelessWidget {
  final Room room;

  const RoomPostMetadataCard({
    super.key,
    required this.room,
  });

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Chưa rõ';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y lúc $hh:$mm';
  }

  String _formatDateOnly(DateTime? dt) {
    if (dt == null) return 'Chưa rõ';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    return '$d/$m/$y';
  }

  String _formatRoomCode(String roomId) {
    final trimmed = roomId.trim();
    if (trimmed.isEmpty) return '#N/A';
    if (trimmed.length <= 16) {
      return '#${trimmed.toUpperCase()}';
    }
    return '#${trimmed.substring(trimmed.length - 8).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final createdStr = _formatDateTime(room.createdAt);
    final useVipExpiry =
        room.isPromotedActive && room.packageExpiresAt != null;
    final displayExpiryDate =
        useVipExpiry ? room.packageExpiresAt : room.expiredAt;
    final expiredStr = _formatDateOnly(displayExpiryDate);
    final remaining =
        useVipExpiry ? room.packageRemainingDays : room.remainingDays;
    final isExpired = useVipExpiry ? false : room.isExpired;
    final expiryLabel = useVipExpiry
        ? 'Hạn ${room.packageDisplayName}:'
        : 'Hạn hiển thị:';

    final vipConfig = switch (room.effectivePackageType) {
      'gold' => (
          label: 'TIN VIP VÀNG',
          icon: Icons.workspace_premium_rounded,
          gradient: const LinearGradient(colors: [Color(0xFFFFB300), Color(0xFFFF8F00)]),
          borderColor: const Color(0xFFFFA000),
        ),
      'silver' => (
          label: 'TIN VIP BẠC',
          icon: Icons.shield_rounded,
          gradient: const LinearGradient(colors: [Color(0xFF90A4AE), Color(0xFF607D8B)]),
          borderColor: const Color(0xFF78909C),
        ),
      'bronze' => (
          label: 'TIN VIP ĐỒNG',
          icon: Icons.military_tech_rounded,
          gradient: const LinearGradient(colors: [Color(0xFFBC8A5F), Color(0xFF8D5524)]),
          borderColor: const Color(0xFFA16207),
        ),
      _ => (
          label: 'Tin Tiêu Chuẩn',
          icon: Icons.check_circle_outline_rounded,
          gradient: const LinearGradient(colors: [Color(0xFF00897B), Color(0xFF00695C)]),
          borderColor: const Color(0xFF80CBC4),
        ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF00897B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'THÔNG TIN BÀI ĐĂNG',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: vipConfig.gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: room.isPromotedActive
                      ? [
                          BoxShadow(
                            color: vipConfig.borderColor.withAlpha(80),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(vipConfig.icon, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      vipConfig.label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildMetaRow(
            icon: Icons.tag_rounded,
            label: 'Mã tin:',
            value: _formatRoomCode(room.roomId),
          ),
          const SizedBox(height: 8),
          _buildMetaRow(
            icon: Icons.access_time_rounded,
            label: 'Ngày đăng tin:',
            value: createdStr,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.hourglass_bottom_rounded, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  expiryLabel,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      expiredStr,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isExpired
                            ? Colors.red.shade50
                            : (remaining <= 3 ? Colors.amber.shade50 : Colors.teal.shade50),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isExpired
                              ? Colors.red.shade300
                              : (remaining <= 3 ? Colors.amber.shade400 : Colors.teal.shade300),
                        ),
                      ),
                      child: Text(
                        isExpired ? 'Đã hết hạn' : 'Còn $remaining ngày',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isExpired
                              ? Colors.red.shade700
                              : (remaining <= 3 ? Colors.amber.shade900 : Colors.teal.shade800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
        ),
      ],
    );
  }
}
