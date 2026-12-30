import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/guards/auth_guard.dart';
import '../../core/search/search_history_service.dart';
import 'search_suggestions_overlay.dart';
import 'app_back_button.dart';
import 'app_logo.dart';

/// Thanh header tìm kiếm ghim trên cùng dùng chung cho trang Tìm kiếm và Chi tiết phòng.
class TopSearchHeader extends StatelessWidget {
  final String locationLabel;
  final TextEditingController searchController;
  final VoidCallback onOpenAreaPicker;
  final ValueChanged<String>? onQueryChanged;
  final ValueChanged<String> onSubmitSearch;
  final VoidCallback? onClearSearch;
  final VoidCallback? onLogoTap;
  final String? returnTo;

  const TopSearchHeader({
    super.key,
    required this.locationLabel,
    required this.searchController,
    required this.onOpenAreaPicker,
    this.onQueryChanged,
    required this.onSubmitSearch,
    this.onClearSearch,
    this.onLogoTap,
    this.returnTo,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 960;
    final isMedium = screenWidth >= 680;

    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF00695C),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/header_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF004D40).withAlpha(115),
                      const Color(0xFF00695C).withAlpha(70),
                      const Color(0xFF004D40).withAlpha(95),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMedium ? 16 : 6,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      AppBackButton(
                        tooltip: 'Quay lại',
                        color: Colors.white,
                        returnTo: returnTo,
                      ),
                      if (isMedium) ...[
                        InkWell(
                          onTap: onLogoTap ??
                              () => Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    '/home',
                                    (route) => false,
                                  ),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppLogo(size: 28),
                                SizedBox(width: 8),
                                Text(
                                  'Trọ Tốt',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],

                      // Nút chọn khu vực
                      InkWell(
                        onTap: onOpenAreaPicker,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 16,
                                color: Color(0xFF00796B),
                              ),
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: isMedium ? 140 : 84,
                                ),
                                child: Text(
                                  locationLabel,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF004D40),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 17,
                                color: Color(0xFF004D40),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Ô nhập từ khoá tìm kiếm
                      Expanded(
                        child: SearchSuggestionsAnchor(
                          controller: searchController,
                          minOverlayWidth: 260,
                          onSuggestionSelected: (selected) {
                            final t = selected.trim();
                            if (t.isNotEmpty) {
                              SearchHistoryService.addQuery(t);
                            }
                            onSubmitSearch(t);
                          },
                          child: Container(
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: searchController,
                              textInputAction: TextInputAction.search,
                              onChanged: onQueryChanged,
                              onSubmitted: (v) {
                                FocusScope.of(context).unfocus();
                                final t = v.trim();
                                if (t.isNotEmpty) {
                                  SearchHistoryService.addQuery(t);
                                }
                                onSubmitSearch(t);
                              },
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF1A1A2E),
                            ),
                            decoration: InputDecoration(
                              hintText: isMedium
                                  ? 'Tìm phòng trọ, tên đường, trường ĐH...'
                                  : 'Tìm phòng, đường...',
                              hintStyle: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade500,
                              ),
                              prefixIcon: IconButton(
                                tooltip: 'Tìm kiếm',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  final t = searchController.text.trim();
                                  if (t.isNotEmpty) {
                                    SearchHistoryService.addQuery(t);
                                  }
                                  onSubmitSearch(t);
                                },
                                icon: const Icon(
                                  Icons.search_rounded,
                                  size: 19,
                                  color: Color(0xFFFF6F00),
                                ),
                              ),
                              suffixIcon:
                                  ValueListenableBuilder<TextEditingValue>(
                                valueListenable: searchController,
                                builder: (_, val, _) => val.text.isEmpty
                                    ? const SizedBox.shrink()
                                    : IconButton(
                                        icon: const Icon(
                                          Icons.cancel_rounded,
                                          size: 17,
                                          color: Color(0xFF4B5563),
                                        ),
                                        onPressed: () {
                                          searchController.clear();
                                          if (onClearSearch != null) {
                                            onClearSearch!();
                                          } else {
                                            onQueryChanged?.call('');
                                          }
                                        },
                                      ),
                              ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 9),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Các nút tiện ích trên Desktop
                      if (isDesktop) ...[
                        const SizedBox(width: 12),
                        IconButton(
                          tooltip: 'Tin nhắn',
                          onPressed: () {
                            if (!AuthGuard.requireLogin(
                              context,
                              featureName: 'Tin nhắn với chủ trọ',
                            )) {
                              return;
                            }
                            Navigator.pushNamed(context, '/chats');
                          },
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Lịch hẹn xem phòng',
                          onPressed: () {
                            if (!AuthGuard.requireLogin(
                              context,
                              featureName: 'Lịch hẹn xem phòng',
                            )) {
                              return;
                            }
                            Navigator.pushNamed(context, '/my-bookings');
                          },
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (user == null)
                          OutlinedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/login'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                  color: Colors.white.withAlpha(180)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                            ),
                            child: const Text(
                              'Đăng nhập',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (!AuthGuard.requireLogin(
                              context,
                              featureName: 'Đăng tin phòng trọ',
                            )) {
                              return;
                            }
                            Navigator.pushNamed(context, '/create-room');
                          },
                          icon: const Icon(Icons.post_add_rounded, size: 17),
                          label: const Text(
                            'Đăng tin',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6F00),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ],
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
