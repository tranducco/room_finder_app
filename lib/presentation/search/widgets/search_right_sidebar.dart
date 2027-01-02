import 'package:flutter/material.dart';
import '../../../domain/models/room_search_criteria.dart';
import '../../home/widgets/ai_chat_sheet.dart';

/// Cột phải gợi ý lọc nhanh trên trang Kết quả tìm kiếm (giống Ảnh 1 & Ảnh 3):
/// - Thuê phòng trọ theo giá
/// - Thuê phòng theo diện tích
/// - Khu vực nổi bật tại Hà Nội
/// - Tiện ích & Kinh nghiệm thuê trọ
class SearchRightSidebar extends StatelessWidget {
  final RangeValues currentPriceRange;
  final RangeValues currentAreaRange;
  final String currentProvince;
  final String currentDistrict;
  final ValueChanged<RangeValues> onSelectPriceRange;
  final ValueChanged<RangeValues> onSelectAreaRange;
  final ValueChanged<String>? onSelectProvince;
  final ValueChanged<String> onSelectDistrict;

  const SearchRightSidebar({
    super.key,
    required this.currentPriceRange,
    required this.currentAreaRange,
    this.currentProvince = 'Tất cả',
    required this.currentDistrict,
    required this.onSelectPriceRange,
    required this.onSelectAreaRange,
    this.onSelectProvince,
    required this.onSelectDistrict,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SidebarCard(
          title: 'Thuê phòng trọ theo giá',
          children: [
            _SidebarLinkRow(
              label: 'Phòng trọ giá dưới 2,5 triệu',
              isSelected: currentPriceRange.start <= 1 &&
                  currentPriceRange.end == 2.5,
              onTap: () => onSelectPriceRange(const RangeValues(1, 2.5)),
            ),
            _SidebarLinkRow(
              label: 'Phòng trọ giá 2,5 - 4 triệu',
              isSelected: currentPriceRange.start == 2.5 &&
                  currentPriceRange.end == 4.0,
              onTap: () => onSelectPriceRange(const RangeValues(2.5, 4.0)),
            ),
            _SidebarLinkRow(
              label: 'Phòng trọ giá 4 - 6 triệu',
              isSelected: currentPriceRange.start == 4.0 &&
                  currentPriceRange.end == 6.0,
              onTap: () => onSelectPriceRange(const RangeValues(4.0, 6.0)),
            ),
            _SidebarLinkRow(
              label: 'Phòng trọ giá 6 - 10 triệu',
              isSelected: currentPriceRange.start == 6.0 &&
                  currentPriceRange.end == 10.0,
              onTap: () => onSelectPriceRange(const RangeValues(6.0, 10.0)),
            ),
            _SidebarLinkRow(
              label: 'Căn hộ dịch vụ trên 6 triệu',
              isSelected: currentPriceRange.start == 6.0 &&
                  currentPriceRange.end >= 15.0,
              onTap: () => onSelectPriceRange(const RangeValues(6.0, 15.0)),
              showDivider: false,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: 'Lọc theo diện tích',
          children: [
            _SidebarLinkRow(
              label: 'Phòng nhỏ gọn dưới 20 m²',
              isSelected: currentAreaRange.start <= 15 &&
                  currentAreaRange.end == 20,
              onTap: () => onSelectAreaRange(const RangeValues(15, 20)),
            ),
            _SidebarLinkRow(
              label: 'Phòng tiêu chuẩn 20 - 30 m²',
              isSelected: currentAreaRange.start == 20 &&
                  currentAreaRange.end == 30,
              onTap: () => onSelectAreaRange(const RangeValues(20, 30)),
            ),
            _SidebarLinkRow(
              label: 'Studio / CCMN 30 - 45 m²',
              isSelected: currentAreaRange.start == 30 &&
                  currentAreaRange.end == 45,
              onTap: () => onSelectAreaRange(const RangeValues(30, 45)),
            ),
            _SidebarLinkRow(
              label: 'Rộng rãi trên 45 m²',
              isSelected: currentAreaRange.start == 45 &&
                  currentAreaRange.end >= 80,
              onTap: () => onSelectAreaRange(const RangeValues(45, 80)),
              showDivider: false,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (onSelectProvince != null) ...[
          _SidebarCard(
            title: 'Tỉnh / Thành phố nổi bật',
            children: [
              for (final prov in const [
                'Tất cả',
                'TP. Hồ Chí Minh',
                'Hà Nội',
                'Đà Nẵng',
                'Thừa Thiên Huế',
                'Nghệ An',
                'Hải Phòng',
                'Cần Thơ',
                'Bình Dương',
              ])
                _SidebarLinkRow(
                  label: prov == 'Tất cả'
                      ? 'Toàn quốc (Tất cả tỉnh thành)'
                      : 'Phòng trọ $prov',
                  isSelected: currentProvince.toLowerCase() == prov.toLowerCase(),
                  onTap: () => onSelectProvince!(prov),
                  showDivider: prov != 'Bình Dương',
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        _SidebarCard(
          title: 'Khu vực tìm nhiều tại Hà Nội',
          children: [
            for (final item in const [
              'Cầu Giấy',
              'Đống Đa',
              'Thanh Xuân',
              'Hà Đông',
              'Nam Từ Liêm',
              'Hai Bà Trưng',
              'Ba Đình',
            ])
              _SidebarLinkRow(
                label: 'Thuê phòng trọ ${VietnamAreaCatalog.formatDistrictTitle(item)}',
                isSelected: currentDistrict.toLowerCase() == item.toLowerCase(),
                onTap: () => onSelectDistrict(item),
                showDivider: item != 'Ba Đình',
              ),
          ],
        ),
        const SizedBox(height: 14),
        _SidebarCard(
          title: 'Tiện ích hỗ trợ',
          children: [
            _SidebarLinkRow(
              label: 'Trợ lý AI tư vấn chọn phòng',
              onTap: () => AiChatSheet.show(context),
            ),
            _SidebarLinkRow(
              label: 'Quy chế hoạt động & an toàn',
              onTap: () => Navigator.pushNamed(context, '/info/regulations'),
            ),
            _SidebarLinkRow(
              label: 'Kinh nghiệm & giải quyết tranh chấp',
              onTap: () => Navigator.pushNamed(context, '/info/dispute'),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }
}

class _SidebarCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SidebarCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade100),
          ...children,
        ],
      ),
    );
  }
}

class _SidebarLinkRow extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showDivider;

  const _SidebarLinkRow({
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.showDivider = true,
  });

  @override
  State<_SidebarLinkRow> createState() => _SidebarLinkRowState();
}

class _SidebarLinkRowState extends State<_SidebarLinkRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? const Color(0xFFE0F2F1).withAlpha(140)
                : (_hovered ? const Color(0xFFF9FAFB) : Colors.transparent),
            border: widget.showDivider
                ? Border(bottom: BorderSide(color: Colors.grey.shade100))
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: widget.isSelected || _hovered
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: widget.isSelected || _hovered
                        ? const Color(0xFF00796B)
                        : const Color(0xFF374151),
                  ),
                ),
              ),
              if (widget.isSelected)
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Color(0xFF00897B),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
