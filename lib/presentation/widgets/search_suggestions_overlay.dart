import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/search/search_history_service.dart';
import '../../core/search/smart_search_utils.dart';

/// Bọc thanh tìm kiếm để hiển thị danh sách gợi ý thông minh (lịch sử, địa điểm,
/// tiện ích, nhận diện câu tự nhiên, sửa lỗi chính tả) với debounce 200ms.
/// Hoàn toàn cục bộ — không gọi Firestore hay Gemini API khi đang gõ.
class SearchSuggestionsAnchor extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onSuggestionSelected;
  final Widget child;
  final double minOverlayWidth;

  const SearchSuggestionsAnchor({
    super.key,
    required this.controller,
    this.focusNode,
    required this.onSuggestionSelected,
    required this.child,
    this.minOverlayWidth = 320,
  });

  @override
  State<SearchSuggestionsAnchor> createState() =>
      _SearchSuggestionsAnchorState();
}

class _SearchSuggestionsAnchorState extends State<SearchSuggestionsAnchor> {
  final LayerLink _layerLink = LayerLink();
  late final FocusNode _focusNode;
  late final bool _ownsFocusNode;
  OverlayEntry? _overlayEntry;
  Timer? _debounce;
  List<SearchSuggestionItem> _items = const [];

  bool _hasFocus = false;
  bool _interactingWithOverlay = false;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    widget.controller.removeListener(_onTextChanged);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocusChanged(bool focused) {
    _hasFocus = focused;
    if (focused) {
      _refreshSuggestionsImmediate();
      _showOverlay();
    } else {
      // Trì hoãn nhẹ để sự kiện onTap trên mục gợi ý kịp chạy trước khi đóng overlay
      Future.delayed(const Duration(milliseconds: 220), () {
        if (mounted && !_hasFocus && !_interactingWithOverlay) {
          _removeOverlay();
        }
      });
    }
  }

  void _onTextChanged() {
    if (!_hasFocus) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (!mounted || !_hasFocus) return;
      _refreshSuggestionsImmediate();
    });
  }

  void _refreshSuggestionsImmediate() {
    final history = SearchHistoryService.getHistory();
    final next = SmartSearchUtils.buildSuggestions(
      widget.controller.text,
      recentHistory: history,
      maxItems: 7,
    );
    _items = next;
    _overlayEntry?.markNeedsBuild();
  }

  void _showOverlay() {
    if (_overlayEntry != null || !mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    _overlayEntry = OverlayEntry(
      builder: (ctx) {
        final box = context.findRenderObject() as RenderBox?;
        final width = box != null && box.hasSize
            ? box.size.width.clamp(widget.minOverlayWidth, 620.0)
            : widget.minOverlayWidth;

        return Positioned(
          width: width,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0, (box?.hasSize ?? false) ? box!.size.height + 6 : 46),
            child: Listener(
              onPointerDown: (_) => _interactingWithOverlay = true,
              onPointerUp: (_) => _interactingWithOverlay = false,
              onPointerCancel: (_) => _interactingWithOverlay = false,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(14),
                color: Colors.white,
                shadowColor: Colors.black.withAlpha(40),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 330),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: _buildPanelBody(),
                ),
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildPanelBody() {
    final queryText = widget.controller.text.trim();
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(Icons.search_off_rounded, size: 18, color: Colors.grey.shade500),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                queryText.isEmpty
                    ? 'Nhập khu vực, giá thuê (vd: dưới 3tr) hoặc tiện ích để tìm'
                    : 'Không có gợi ý khớp "$queryText" — nhấn Enter để tìm trực tiếp',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: _items.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
      itemBuilder: (context, index) {
        final item = _items[index];
        final (icon, iconColor) = switch (item.kind) {
          SearchSuggestionKind.history => (Icons.history_rounded, const Color(0xFF6B7280)),
          SearchSuggestionKind.intentSummary => (Icons.auto_awesome_rounded, const Color(0xFF00796B)),
          SearchSuggestionKind.didYouMean => (Icons.spellcheck_rounded, const Color(0xFFE65100)),
          SearchSuggestionKind.location => (Icons.location_on_outlined, const Color(0xFF00897B)),
          SearchSuggestionKind.amenity => (Icons.check_circle_outline_rounded, const Color(0xFF0284C7)),
          SearchSuggestionKind.roomType => (Icons.home_work_outlined, const Color(0xFF00897B)),
          SearchSuggestionKind.popular => (Icons.trending_up_rounded, const Color(0xFFFF6F00)),
        };

        return InkWell(
          onTap: () {
            _debounce?.cancel();
            _interactingWithOverlay = false;
            widget.controller.text = item.queryToSubmit;
            widget.controller.selection = TextSelection.collapsed(
              offset: item.queryToSubmit.length,
            );
            _removeOverlay();
            _focusNode.unfocus();
            widget.onSuggestionSelected(item.queryToSubmit);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: item.kind == SearchSuggestionKind.intentSummary ||
                                  item.kind == SearchSuggestionKind.didYouMean
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: const Color(0xFF1A1A2E),
                        ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.kind == SearchSuggestionKind.history)
                  IconButton(
                    tooltip: 'Xóa khỏi lịch sử',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    icon: Icon(Icons.close_rounded, size: 15, color: Colors.grey.shade500),
                    onPressed: () {
                      SearchHistoryService.removeQuery(item.queryToSubmit);
                      _refreshSuggestionsImmediate();
                    },
                  )
                else
                  Icon(Icons.north_west_rounded, size: 14, color: Colors.grey.shade400),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: _onFocusChanged,
      child: CompositedTransformTarget(
        link: _layerLink,
        child: widget.child,
      ),
    );
  }
}
