import 'package:flutter/material.dart';
import '../../../domain/models/app_user.dart';
import '../../../domain/models/room.dart';
import '../../widgets/app_image.dart';
import 'room_owner_card.dart';

/// Thẻ thông tin người đăng & hành động liên hệ đặt ở cột bên phải trang Chi tiết tin đăng
/// (thiết kế theo bố cục chuyên nghiệp của Ảnh 4: Avatar, Tên, Trạng thái hoạt động,
/// Số tin đăng, Số điện thoại, Nút Chat lớn, Đặt lịch xem phòng và các gợi ý "Chat nhanh").
class RoomSellerSidebarCard extends StatefulWidget {
  final Room room;
  final AppUser? ownerUser;
  final Map<String, dynamic>? ownerOverview;
  final bool isLoadingOwner;
  final bool isOpeningChat;
  final VoidCallback onChatTap;
  final ValueChanged<String> onQuickChatTap;
  final VoidCallback onBookTap;
  final ValueChanged<String> onCopyPhone;

  const RoomSellerSidebarCard({
    super.key,
    required this.room,
    required this.ownerUser,
    required this.ownerOverview,
    required this.isLoadingOwner,
    required this.isOpeningChat,
    required this.onChatTap,
    required this.onQuickChatTap,
    required this.onBookTap,
    required this.onCopyPhone,
  });

  @override
  State<RoomSellerSidebarCard> createState() => _RoomSellerSidebarCardState();
}

class _RoomSellerSidebarCardState extends State<RoomSellerSidebarCard> {
  final ScrollController _quickChatScrollCtrl = ScrollController();
  bool _phoneRevealed = false;

  static const List<String> _quickQuestions = [
    'Phòng này hiện còn trống không ạ?',
    'Mình hẹn lịch qua xem phòng được không ạ?',
    'Giá điện nước và phí dịch vụ tính thế nào ạ?',
    'Phòng có giới hạn giờ giấc không ạ?',
  ];

  @override
  void dispose() {
    _quickChatScrollCtrl.dispose();
    super.dispose();
  }

  String _formatJoinDuration(DateTime? createdAt) {
    if (createdAt == null) return 'Thành viên xác thực';
    final days = DateTime.now().difference(createdAt).inDays;
    if (days < 30) return 'Mới tham gia Trọ Tốt';
    final months = (days / 30).floor();
    if (months < 12) return '$months tháng trên Trọ Tốt';
    final years = (months / 12).floor();
    return '$years năm trên Trọ Tốt';
  }

  String _maskPhone(String phone) {
    if (phone.length < 7) return phone;
    return '${phone.substring(0, 4)} *** ${phone.substring(phone.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final ownerName = widget.ownerUser?.fullName.trim().isNotEmpty == true
        ? widget.ownerUser!.fullName.trim()
        : 'Chủ phòng Trọ Tốt';
    final rawPhone = widget.ownerUser?.phoneNumber.trim() ?? '';
    final hasPhone = rawPhone.isNotEmpty;
    final roomCount = widget.ownerOverview?['roomCount'] ?? 1;
    final avgRating =
        (widget.ownerOverview?['averageRating'] as num?)?.toDouble() ??
            widget.room.averageRating;
    final joinText = _formatJoinDuration(widget.ownerUser?.createdAt);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: widget.isLoadingOwner
          ? const SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF00897B),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ─── 1. AVATAR + TÊN NGƯỜI ĐĂNG + LOẠI TÀI KHOẢN ───
                InkWell(
                  onTap: () => RoomOwnerCard.showProfileSheet(
                    context,
                    room: widget.room,
                    ownerUser: widget.ownerUser,
                    ownerOverview: widget.ownerOverview,
                    onCopyPhone: widget.onCopyPhone,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF00897B).withAlpha(90),
                                width: 1.5,
                              ),
                            ),
                            child: ClipOval(
                              child: widget.ownerUser?.avatarUrl
                                          .trim()
                                          .isNotEmpty ==
                                      true
                                  ? AppImage(
                                      imageUrl: widget.ownerUser!.avatarUrl,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: const Color(0xFFE0F2F1),
                                      alignment: Alignment.center,
                                      child: Text(
                                        ownerName[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF00796B),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(1.5),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: Color(0xFF00897B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ownerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A2E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Chủ phòng cá nhân',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade500,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ─── 2. TRẠNG THÁI HOẠT ĐỘNG & PHẢN HỒI ───
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Đang hoạt động',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Phản hồi: ',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const Text(
                          '92%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // ─── 3. THỐNG KÊ TIN ĐĂNG & THỜI GIAN THAM GIA ───
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.format_list_bulleted_rounded,
                          size: 15,
                          color: Colors.grey.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$roomCount tin đăng',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      joinText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    if (avgRating > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            avgRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // ─── 4. SỐ ĐIỆN THOẠI LIÊN HỆ ───
                if (!hasPhone)
                  Text(
                    'Người đăng ưu tiên trao đổi qua Chat trực tuyến',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade600,
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (!_phoneRevealed) {
                          setState(() => _phoneRevealed = true);
                        }
                        widget.onCopyPhone(rawPhone);
                      },
                      icon: const Icon(Icons.phone_in_talk_rounded, size: 17),
                      label: Text(
                        _phoneRevealed
                            ? '$rawPhone (Sao chép)'
                            : '${_maskPhone(rawPhone)} • Hiện số',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF00796B),
                        side: const BorderSide(
                          color: Color(0xFF00897B),
                          width: 1.3,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                // ─── 5. NÚT CHAT CHÍNH NỔI BẬT (GIỐNG ẢNH 4) ───
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: widget.isOpeningChat ? null : widget.onChatTap,
                    icon: widget.isOpeningChat
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                    label: const Text(
                      'Chat với chủ phòng',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00897B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // ─── 6. NÚT ĐẶT LỊCH XEM PHÒNG ───
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: widget.onBookTap,
                    icon: const Icon(Icons.calendar_month_rounded, size: 17),
                    label: const Text(
                      'Đặt lịch xem phòng',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1A1A2E),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ─── 7. HÀNG GỢI Ý "CHAT NHANH:" (GIỐNG ẢNH 4) ───
                Row(
                  children: [
                    const Text(
                      'Chat nhanh:',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 32,
                        child: ListView.separated(
                          controller: _quickChatScrollCtrl,
                          scrollDirection: Axis.horizontal,
                          itemCount: _quickQuestions.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (context, index) {
                            final q = _quickQuestions[index];
                            return InkWell(
                              onTap: widget.isOpeningChat
                                  ? null
                                  : () => widget.onQuickChatTap(q),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  q,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () {
                        if (!_quickChatScrollCtrl.hasClients) return;
                        final next = (_quickChatScrollCtrl.offset + 160).clamp(
                          0.0,
                          _quickChatScrollCtrl.position.maxScrollExtent,
                        );
                        _quickChatScrollCtrl.animateTo(
                          next,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
