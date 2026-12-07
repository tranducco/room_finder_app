import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../widgets/app_image.dart';

/// Thẻ xem trước tin đăng trực tiếp đặt ở cột phải trang Đăng phòng.
class CreateRoomPreviewCard extends StatelessWidget {
  final String title;
  final String priceText;
  final String areaText;
  final String district;
  final String ward;
  final String roomType;
  final List<String> images;
  final String packageLabel;
  final String packageSummaryText;
  final bool isEditing;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const CreateRoomPreviewCard({
    super.key,
    required this.title,
    required this.priceText,
    required this.areaText,
    required this.district,
    this.ward = '',
    required this.roomType,
    required this.images,
    this.packageLabel = 'TIN MỚI',
    this.packageSummaryText = 'Miễn phí (10 ngày)',
    this.isEditing = false,
    required this.isSubmitting,
    required this.onSubmit,
  });

  String _formatPrice(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    final value = int.tryParse(cleaned);
    if (value == null || value <= 0) {
      return '0 đ/tháng';
    }
    final formatted = NumberFormat('#,###', 'vi_VN').format(value);
    return '$formatted đ/tháng';
  }

  String _formatArea(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return '-- m²';
    return '$cleaned m²';
  }

  String _shortRoomType(String type) {
    if (type == 'Phòng trọ khép kín') return 'Phòng khép kín';
    return type;
  }

  @override
  Widget build(BuildContext context) {
    final displayTitle = title.trim().isEmpty
        ? 'Tiêu đề bài đăng của bạn sẽ hiển thị tại đây'
        : title.trim();
    final hasImage = images.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EBE8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withAlpha(12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header: Xem trước thẻ tin | Cập nhật trực tiếp
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Xem trước thẻ tin',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: Color(0xFF0B6B53),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Cập nhật trực tiếp',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0B6B53),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Inner listing card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE8EEF0)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image + overlay badges
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasImage)
                        AppImage(
                          imageUrl: images.first,
                          fit: BoxFit.cover,
                          cacheWidth: 640,
                        )
                      else
                        Container(
                          color: const Color(0xFFF1F5F4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 42,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Ảnh bìa phòng trọ sẽ hiển thị tại đây',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Top-left badges
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDE8B0),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                packageLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF6D4C00),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B6B53),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _shortRoomType(roomType),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (images.length > 1)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(150),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.photo_library_outlined,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${images.length} ảnh',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Content: Title, Price, Divider, Area & District
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: title.trim().isEmpty
                              ? Colors.grey.shade500
                              : const Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatPrice(priceText),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0B6B53),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Color(0xFFEDF2F4)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatArea(areaText),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              ward.trim().isNotEmpty
                                  ? '$ward, $district'
                                  : district,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Gói hiển thị summary
          Row(
            children: [
              Text(
                'Gói hiển thị:',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  packageSummaryText,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // CTA button matching mockup
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: isSubmitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB5410B),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFB5410B).withAlpha(140),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: isSubmitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                  : Icon(
                      isEditing ? Icons.save_outlined : Icons.publish_rounded,
                      size: 19,
                    ),
              label: Text(
                isEditing ? 'Lưu thay đổi' : 'Đăng tin ngay',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
