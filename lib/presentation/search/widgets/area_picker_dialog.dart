import 'package:flutter/material.dart';
import '../../../domain/models/room.dart';
import '../../../domain/models/room_search_criteria.dart';

/// Kết quả trả về từ hộp thoại chọn khu vực (Tỉnh thành -> Quận/Huyện -> Phường/Xã + Tìm gần tôi).
class AreaPickerResult {
  final String province;
  final String district;
  final String ward;
  final String nearbyQuery;

  const AreaPickerResult({
    this.province = 'Tất cả',
    required this.district,
    required this.ward,
    required this.nearbyQuery,
  });
}

/// Hộp thoại "Tìm theo khu vực" cho toàn Việt Nam:
/// Chọn Tỉnh/Thành phố -> Chọn Quận/Huyện -> Chọn Phường/Xã + Ô "Tìm kiếm gần tôi".
class AreaPickerDialog extends StatefulWidget {
  final String initialProvince;
  final String initialDistrict;
  final String initialWard;
  final String initialNearbyQuery;
  final List<Room> availableRooms;

  const AreaPickerDialog({
    super.key,
    this.initialProvince = 'Tất cả',
    required this.initialDistrict,
    required this.initialWard,
    this.initialNearbyQuery = '',
    this.availableRooms = const [],
  });

  static Future<AreaPickerResult?> show(
    BuildContext context, {
    String initialProvince = 'Tất cả',
    required String initialDistrict,
    required String initialWard,
    String initialNearbyQuery = '',
    List<Room> availableRooms = const [],
  }) {
    return showDialog<AreaPickerResult>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: AreaPickerDialog(
            initialProvince: initialProvince,
            initialDistrict: initialDistrict,
            initialWard: initialWard,
            initialNearbyQuery: initialNearbyQuery,
            availableRooms: availableRooms,
          ),
        ),
      ),
    );
  }

  @override
  State<AreaPickerDialog> createState() => _AreaPickerDialogState();
}

enum _AreaStep { main, selectProvince, selectDistrict, selectWard }

class _AreaPickerDialogState extends State<AreaPickerDialog> {
  late String _province;
  late String _district;
  late String _ward;
  late final TextEditingController _nearbyCtrl;
  final TextEditingController _subSearchCtrl = TextEditingController();
  _AreaStep _step = _AreaStep.main;

  @override
  void initState() {
    super.initState();
    _province = widget.initialProvince.isEmpty ? 'Tất cả' : widget.initialProvince;
    _district = widget.initialDistrict.isEmpty ? 'Tất cả' : widget.initialDistrict;
    _ward = widget.initialWard.isEmpty ? 'Tất cả' : widget.initialWard;
    _nearbyCtrl = TextEditingController(text: widget.initialNearbyQuery);
  }

  @override
  void dispose() {
    _nearbyCtrl.dispose();
    _subSearchCtrl.dispose();
    super.dispose();
  }

  List<String> get _provinces =>
      VietnamAreaCatalog.provincesWithRooms(widget.availableRooms);

  List<String> get _districts =>
      VietnamAreaCatalog.districtsForProvince(_province, widget.availableRooms);

  List<String> get _wards =>
      VietnamAreaCatalog.wardsForDistrict(_district, widget.availableRooms, _province);

  void _reset() {
    setState(() {
      _province = 'Tất cả';
      _district = 'Tất cả';
      _ward = 'Tất cả';
      _nearbyCtrl.clear();
    });
  }

  void _apply() {
    Navigator.pop(
      context,
      AreaPickerResult(
        province: _province,
        district: _district,
        ward: _ward,
        nearbyQuery: _nearbyCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: switch (_step) {
        _AreaStep.main => _buildMainStep(),
        _AreaStep.selectProvince => _buildProvinceStep(),
        _AreaStep.selectDistrict => _buildDistrictStep(),
        _AreaStep.selectWard => _buildWardStep(),
      },
    );
  }

  Widget _buildMainStep() {
    final hasProvince = _province != 'Tất cả';
    final hasDistrict = _district != 'Tất cả';
    final hasWard = _ward != 'Tất cả';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tìm theo khu vực',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. Tỉnh / Thành phố
          _selectorTile(
            label: 'Chọn tỉnh / thành phố',
            value: hasProvince ? _province : 'Toàn quốc (Tất cả tỉnh thành)',
            isActive: hasProvince,
            onTap: () {
              _subSearchCtrl.clear();
              setState(() => _step = _AreaStep.selectProvince);
            },
          ),
          const SizedBox(height: 10),

          // 2. Quận / Huyện
          _selectorTile(
            label: 'Chọn quận huyện',
            value: hasDistrict
                ? VietnamAreaCatalog.formatDistrictTitle(_district)
                : 'Tất cả quận huyện',
            isActive: hasDistrict,
            onTap: () {
              _subSearchCtrl.clear();
              setState(() => _step = _AreaStep.selectDistrict);
            },
          ),
          const SizedBox(height: 10),

          // 3. Phường / Xã
          _selectorTile(
            label: 'Chọn phường xã',
            value: !hasDistrict
                ? 'Vui lòng chọn quận huyện trước'
                : (hasWard
                    ? 'Phường ${VietnamAreaCatalog.cleanWardLabel(_ward)}'
                    : 'Tất cả phường xã'),
            isActive: hasWard,
            enabled: hasDistrict,
            onTap: hasDistrict
                ? () {
                    _subSearchCtrl.clear();
                    setState(() => _step = _AreaStep.selectWard);
                  }
                : null,
          ),
          const SizedBox(height: 16),

          const Text(
            'Tìm kiếm gần tôi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nearbyCtrl,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF1A1A2E)),
            decoration: InputDecoration(
              hintText: 'Nhập vị trí, tên đường, trường ĐH...',
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              prefixIcon: const Icon(
                Icons.my_location_rounded,
                size: 18,
                color: Color(0xFF00897B),
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _nearbyCtrl,
                builder: (_, val, _) => val.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 17),
                        onPressed: _nearbyCtrl.clear,
                      ),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            onSubmitted: (_) => _apply(),
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _reset,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1A1A2E),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Đặt lại',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00897B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Áp dụng',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProvinceStep() {
    final filter = _subSearchCtrl.text.trim().toLowerCase();
    final items = ['Tất cả', ..._provinces].where((p) {
      if (filter.isEmpty) return true;
      return p.toLowerCase().contains(filter);
    }).toList();

    return _buildListSelectionStep(
      title: 'Chọn Tỉnh / Thành phố',
      searchHint: 'Tìm nhanh tỉnh thành (VD: Hồ Chí Minh, Huế, Đà Nẵng...)',
      items: items,
      selectedValue: _province,
      labelBuilder: (p) =>
          p == 'Tất cả' ? 'Toàn quốc (Tất cả tỉnh thành)' : p,
      onSelect: (p) {
        setState(() {
          if (_province != p) {
            _province = p;
            _district = 'Tất cả';
            _ward = 'Tất cả';
          }
          _step = _AreaStep.main;
        });
      },
    );
  }

  Widget _buildDistrictStep() {
    final filter = _subSearchCtrl.text.trim().toLowerCase();
    final items = ['Tất cả', ..._districts].where((d) {
      if (filter.isEmpty) return true;
      return d.toLowerCase().contains(filter);
    }).toList();

    return _buildListSelectionStep(
      title: _province == 'Tất cả'
          ? 'Chọn Quận / Huyện'
          : 'Quận / Huyện ($_province)',
      searchHint: 'Tìm nhanh quận huyện...',
      items: items,
      selectedValue: _district,
      labelBuilder: (d) => d == 'Tất cả'
          ? (_province == 'Tất cả'
              ? 'Tất cả quận huyện toàn quốc'
              : 'Tất cả quận huyện tại $_province')
          : VietnamAreaCatalog.formatDistrictTitle(d),
      onSelect: (d) {
        setState(() {
          if (_district != d) {
            _district = d;
            _ward = 'Tất cả';
          }
          _step = _AreaStep.main;
        });
      },
    );
  }

  Widget _buildWardStep() {
    final filter = _subSearchCtrl.text.trim().toLowerCase();
    final items = ['Tất cả', ..._wards].where((w) {
      if (filter.isEmpty) return true;
      return w.toLowerCase().contains(filter);
    }).toList();

    return _buildListSelectionStep(
      title: 'Chọn Phường / Xã ($_district)',
      searchHint: 'Tìm nhanh phường xã...',
      items: items,
      selectedValue: _ward,
      labelBuilder: (w) => w == 'Tất cả'
          ? 'Tất cả phường xã'
          : 'Phường ${VietnamAreaCatalog.cleanWardLabel(w)}',
      onSelect: (w) {
        setState(() {
          _ward = w;
          _step = _AreaStep.main;
        });
      },
    );
  }

  Widget _buildListSelectionStep({
    required String title,
    required String searchHint,
    required List<String> items,
    required String selectedValue,
    required String Function(String) labelBuilder,
    required ValueChanged<String> onSelect,
  }) {
    return SizedBox(
      height: 460,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 12, 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  onPressed: () => setState(() => _step = _AreaStep.main),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _subSearchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: searchHint,
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final val = items[index];
                final isSelected = HanoiAreaCatalog.normalizeAreaName(val) ==
                    HanoiAreaCatalog.normalizeAreaName(selectedValue);
                return ListTile(
                  dense: true,
                  title: Text(
                    labelBuilder(val),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF00897B)
                          : const Color(0xFF1A1A2E),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF00897B),
                          size: 19,
                        )
                      : null,
                  onTap: () => onSelect(val),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectorTile({
    required String label,
    required String value,
    required bool isActive,
    bool enabled = true,
    bool showTrailing = true,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? const Color(0xFF00897B).withAlpha(110)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: !enabled
                          ? Colors.grey.shade400
                          : (isActive
                              ? const Color(0xFF00897B)
                              : const Color(0xFF1A1A2E)),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (showTrailing)
              Icon(
                Icons.chevron_right_rounded,
                color: enabled ? Colors.grey.shade600 : Colors.grey.shade300,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
