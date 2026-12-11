import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/guards/auth_guard.dart';
import '../../core/navigation/app_route_codec.dart';
import '../../core/navigation/web_session_storage.dart';
import 'home_tab.dart';
import 'favorites_tab.dart';
import '../profile/profile_tab.dart';
import '../profile/guest_profile_tab.dart';
import 'widgets/desktop_header.dart';

class HomeScreen extends StatefulWidget {
  final int initialTabIndex;

  const HomeScreen({super.key, this.initialTabIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;
  late final List<int> _tabHistory;
  DateTime? _lastBackPressed;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<HomeTabState> _homeTabKey = GlobalKey<HomeTabState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
    _tabHistory = widget.initialTabIndex == 0 ? [0] : [0, widget.initialTabIndex];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    setState(() {
      if (_tabHistory.isEmpty || _tabHistory.last != index) {
        _tabHistory.add(index);
      }
      _currentIndex = index;
    });
    WebSessionStorage.replaceBrowserUrl(
      AppRouteCodec.encodeHomeUri(tabIndex: index),
    );
  }

  bool _goBackToPreviousTab() {
    while (_tabHistory.length > 1) {
      _tabHistory.removeLast();
      final prev = _tabHistory.last;
      if (prev != _currentIndex) {
        setState(() => _currentIndex = prev);
        WebSessionStorage.replaceBrowserUrl(
          AppRouteCodec.encodeHomeUri(tabIndex: prev),
        );
        return true;
      }
    }
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
        _tabHistory
          ..clear()
          ..add(0);
      });
      WebSessionStorage.replaceBrowserUrl(
        AppRouteCodec.encodeHomeUri(tabIndex: 0),
      );
      return true;
    }
    return false;
  }

  Future<bool> _onWillPop() async {
    if (_goBackToPreviousTab()) {
      return false;
    }
    if (kIsWeb) {
      return true;
    }
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nhấn Back lần nữa để thoát ứng dụng'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
    // Thoát ứng dụng hoàn toàn
    SystemNavigator.pop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 850;

    final isGuest = FirebaseAuth.instance.currentUser == null;

    final tabs = [
      HomeTab(
        key: _homeTabKey,
        searchController: _searchController,
      ),
      // Khách thấy màn hình guest profile thay cho FavoritesTab
      isGuest
          ? const GuestProfileTab()
          : FavoritesTab(onBack: _goBackToPreviousTab),
      // Khách thấy GuestProfileTab, người dùng thấy ProfileTab
      isGuest ? const GuestProfileTab() : const ProfileTab(),
    ];

    final canPopRoute = kIsWeb && _currentIndex == 0 && _tabHistory.length <= 1;

    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _onWillPop();
      },
      child: Scaffold(
        body: isDesktop
            ? Stack(
                children: [
                  // 1. Vùng nội dung cuộn (nằm phía dưới)
                  Positioned.fill(
                    child: Column(
                      children: [
                        // Khoảng trống bằng chiều cao của DesktopHeader để nội dung bắt đầu dưới header
                        const SizedBox(height: 68),
                        Expanded(
                          child: IndexedStack(
                            index: _currentIndex,
                            children: tabs,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. DesktopHeader nổi lên trên cùng (Z-Index cao nhất, luôn ghim ở đầu trang)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: DesktopHeader(
                      currentIndex: _currentIndex,
                      onTabSelected: _selectTab,
                      searchController: _searchController,
                      onRefresh: () {
                        _homeTabKey.currentState?.loadData(forceRefresh: true);
                      },
                      onOpenFilter: () {
                        _homeTabKey.currentState?.openFilterSheet();
                      },
                      onSubmitSearch: () {
                        _homeTabKey.currentState?.submitSearchFromHeader();
                      },
                      onOpenAreaPicker: () {
                        _homeTabKey.currentState?.openAreaPickerFromHeader();
                      },
                      activeFilterCount:
                          _homeTabKey.currentState?.activeFilterCount ?? 0,
                    ),
                  ),
                ],
              )
            : IndexedStack(
                index: _currentIndex,
                children: tabs,
              ),
        // Desktop web loại bỏ thanh ngang dưới đáy, chuyển toàn bộ lên Header
        bottomNavigationBar: isDesktop
            ? null
            : NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) {
                  // Tab 1 (Đã lưu) yêu cầu đăng nhập
                  if (index == 1 && FirebaseAuth.instance.currentUser == null) {
                    AuthGuard.requireLogin(context, featureName: 'Danh sách phòng đã lưu');
                    return;
                  }
                  _selectTab(index);
                },
                backgroundColor: Colors.white,
                elevation: 2,
                indicatorColor: const Color(0xFF00897B).withAlpha(30),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home, color: Color(0xFF00897B)),
                    label: 'Trang chủ',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.favorite_outline),
                    selectedIcon: Icon(Icons.favorite, color: Color(0xFF00897B)),
                    label: 'Đã lưu',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person, color: Color(0xFF00897B)),
                    label: 'Cá nhân',
                  ),
                ],
              ),
      ),
    );
  }
}
