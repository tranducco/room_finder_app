import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'presentation/auth/splash_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/auth/register_screen.dart';
import 'presentation/auth/forgot_password_screen.dart';
import 'presentation/home/home_screen.dart';
import 'presentation/room/room_detail_screen.dart';
import 'presentation/room/create_room_screen.dart';
import 'presentation/room/my_rooms_screen.dart';
import 'presentation/room/my_bookings_screen.dart';
import 'presentation/widgets/app_button_style.dart';
import 'core/guards/admin_guard.dart';
import 'core/navigation/app_route_codec.dart';
import 'data/backend_warmup_service.dart';
import 'domain/models/package_plan.dart';
import 'domain/models/direct_chat.dart';
import 'domain/models/room.dart';
import 'domain/models/room_search_criteria.dart';
import 'presentation/admin/admin_dashboard_screen.dart';
import 'presentation/search/search_results_screen.dart';
import 'presentation/package/packages_screen.dart';
import 'presentation/package/order_confirmation_screen.dart';
import 'presentation/package/payment_processing_screen.dart';
import 'presentation/package/payment_result_screen.dart';
import 'presentation/package/my_packages_screen.dart';
import 'presentation/chat/chat_list_screen.dart';
import 'presentation/chat/chat_detail_screen.dart';
import 'presentation/info/info_page_data.dart';
import 'presentation/info/info_page_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tối ưu bộ nhớ đệm ảnh GPU/RAM cho lưới nhiều phòng trọ (Web & Mobile)
  PaintingBinding.instance.imageCache.maximumSize = 250;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 120 << 20;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Bật bộ nhớ đệm cục bộ (IndexedDB trên Web / SQLite trên Mobile) giúp giảm mạnh lượt đọc Firestore khi F5
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (_) {}
  await initializeDateFormatting('vi', null);
  BackendWarmupService.instance.start();
  runApp(const RoomFinderApp());
}

class RoomFinderApp extends StatelessWidget {
  const RoomFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trọ Tốt | Hệ thống mua bán, cho thuê phòng trọ toàn quốc',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        final mq = MediaQuery.of(context);
        final width = mq.size.width;
        final double targetScale = width >= 850
            ? 0.92
            : (width < 390 ? 0.84 : 0.87);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(targetScale)),
          child: child,
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00897B),
          primary: const Color(0xFF00897B),
          secondary: const Color(0xFF26A69A),
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1A1A2E),
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1A2E),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppButtonStyle.primary(),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: AppButtonStyle.outlined(),
        ),
        textButtonTheme: TextButtonThemeData(
          style: AppButtonStyle.text(),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF00897B),
          foregroundColor: Colors.white,
          hoverColor: Color(0xFF00695C),
          hoverElevation: 8,
        ),
        iconButtonTheme: IconButtonThemeData(
          style: ButtonStyle(
            mouseCursor: WidgetStateProperty.all(SystemMouseCursors.click),
            overlayColor: WidgetStateProperty.resolveWith<Color>((states) {
              if (states.contains(WidgetState.hovered)) {
                return const Color(0xFF00897B).withAlpha(30);
              }
              return Colors.transparent;
            }),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00897B), width: 1.5),
          ),
        ),
      ),
      initialRoute: '/',
      onGenerateInitialRoutes: _buildInitialRoutes,
      onGenerateRoute: _generateRoute,
    );
  }

  static List<Route<dynamic>> _buildInitialRoutes(String initialRouteName) {
    final uri = Uri.tryParse(initialRouteName) ?? Uri(path: '/');
    final path = uri.path.isEmpty ? '/' : uri.path;
    if (path == '/') {
      if (kIsWeb) {
        // Trên Web đã có màn hình chờ khởi động đồng bộ ngay trong web/index.html,
        // vào thẳng Trang chủ để tránh hiển thị 2 màn hình splash nối tiếp và giảm 2,5s chờ.
        return [
          MaterialPageRoute(
            settings: const RouteSettings(name: '/home'),
            builder: (_) => const HomeScreen(),
          ),
        ];
      }
      return [
        MaterialPageRoute(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const SplashScreen(),
        ),
      ];
    }

    final targetRoute = _generateRoute(RouteSettings(name: initialRouteName));
    if (targetRoute == null) {
      return [
        MaterialPageRoute(
          settings: const RouteSettings(name: '/home'),
          builder: (_) => const HomeScreen(),
        ),
      ];
    }

    // Trang gốc hoặc trang xác thực đứng độc lập không cần route nền phía dưới
    if (path == '/home' ||
        path == '/login' ||
        path == '/register' ||
        path == '/forgot-password') {
      return [targetRoute];
    }

    // Trang chi tiết phòng: dựng lại route nguồn (`returnTo` hoặc `/home`) làm nền
    // để nút Back trên UI và trình duyệt sau F5 không bị thoát ra trang trắng.
    if (path == '/room-detail' ||
        (uri.pathSegments.length >= 2 &&
            uri.pathSegments.first == 'room-detail')) {
      final decoded = AppRouteCodec.decodeRoomDetailUri(uri);
      final backUrl = decoded.returnTo ?? '/home';
      final backRoute = _generateRoute(RouteSettings(name: backUrl)) ??
          MaterialPageRoute(
            settings: const RouteSettings(name: '/home'),
            builder: (_) => const HomeScreen(),
          );
      return [backRoute, targetRoute];
    }

    // Các trang sâu khác (/search, /packages, /info/..., /my-rooms, /chats...)
    // luôn có `/home` ở đáy ngăn xếp để thao tác Back sau F5 luôn mượt mà.
    final homeRoute = MaterialPageRoute(
      settings: const RouteSettings(name: '/home'),
      builder: (_) => const HomeScreen(),
    );
    return [homeRoute, targetRoute];
  }

  static Route<dynamic>? _generateRoute(RouteSettings settings) {
    final rawName = settings.name ?? '/';
    final uri = Uri.tryParse(rawName) ?? Uri(path: '/');
    final path = uri.path.isEmpty ? '/' : uri.path;

    switch (path) {
      case '/':
        if (kIsWeb) {
          return MaterialPageRoute(
            settings: const RouteSettings(name: '/home'),
            builder: (_) => const HomeScreen(),
          );
        }
        return MaterialPageRoute(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const SplashScreen(),
        );
      case '/login':
        final returnTo = AppRouteCodec.extractReturnToFromUri(uri);
        final initialEmail = (settings.arguments is String)
            ? settings.arguments as String
            : uri.queryParameters['email'];
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => LoginScreen(
            returnTo: returnTo,
            initialEmail: initialEmail,
          ),
        );
      case '/register':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case '/forgot-password':
        final initEmail = (settings.arguments is String)
            ? settings.arguments as String
            : uri.queryParameters['email'];
        final initOobCode = uri.queryParameters['oobCode'];
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForgotPasswordScreen(
            initialEmail: initEmail,
            initialOobCode: initOobCode,
          ),
        );
      case '/home':
        final tabIndex = AppRouteCodec.decodeHomeTabIndex(uri);
        return MaterialPageRoute(
          settings: RouteSettings(
            name: AppRouteCodec.encodeHomeUri(tabIndex: tabIndex),
          ),
          builder: (_) => HomeScreen(initialTabIndex: tabIndex),
        );
      case '/create-room':
        final argRoom = settings.arguments is Room ? settings.arguments as Room : null;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CreateRoomScreen(roomToEdit: argRoom),
        );
      case '/my-rooms':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MyRoomsScreen(),
        );
      case '/my-bookings':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MyBookingsScreen(),
        );
      case '/admin':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AdminGuard(child: AdminDashboardScreen()),
        );
      case '/my-packages':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MyPackagesScreen(),
        );
      case '/chats':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ChatListScreen(),
        );
      case '/info/about':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const InfoPageScreen(initialPage: InfoPageType.about),
        );
      case '/info/regulations':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              const InfoPageScreen(initialPage: InfoPageType.regulations),
        );
      case '/info/privacy':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              const InfoPageScreen(initialPage: InfoPageType.privacy),
        );
      case '/info/dispute':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              const InfoPageScreen(initialPage: InfoPageType.dispute),
        );
      case '/info/terms':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const InfoPageScreen(initialPage: InfoPageType.terms),
        );
    }

    if (path == '/search') {
      if (settings.arguments is RoomSearchCriteria &&
          uri.queryParameters.isEmpty) {
        final criteria = settings.arguments as RoomSearchCriteria;
        final canonicalUrl = AppRouteCodec.encodeSearchUri(criteria);
        return MaterialPageRoute(
          settings: RouteSettings(name: canonicalUrl, arguments: criteria),
          builder: (_) => SearchResultsScreen(
            initialCriteria: criteria,
            routeUri: canonicalUrl,
          ),
        );
      }
      final decoded = AppRouteCodec.decodeSearchUri(uri);
      return MaterialPageRoute(
        settings: RouteSettings(name: rawName),
        builder: (_) => SearchResultsScreen(
          initialCriteria: decoded.criteria,
          initialPage: decoded.page - 1,
          initialOnlyVip: decoded.onlyVip,
          initialIsGridView: decoded.isGridView,
          routeUri: rawName,
        ),
      );
    }

    if (path == '/room-detail' ||
        (uri.pathSegments.length >= 2 &&
            uri.pathSegments.first == 'room-detail')) {
      final decoded = AppRouteCodec.decodeRoomDetailUri(uri);
      final argRoom =
          settings.arguments is Room ? settings.arguments as Room : null;
      final effectiveId = decoded.roomId ?? argRoom?.roomId;
      final canonicalUrl = (effectiveId != null && effectiveId.isNotEmpty)
          ? AppRouteCodec.encodeRoomDetailUri(
              effectiveId,
              returnTo: decoded.returnTo,
            )
          : rawName;
      return MaterialPageRoute(
        settings: RouteSettings(name: canonicalUrl, arguments: argRoom),
        builder: (_) => RoomDetailScreen(
          roomArgument: argRoom,
          roomId: effectiveId,
          returnTo: decoded.returnTo,
        ),
      );
    }

    if (uri.pathSegments.length >= 2 &&
        uri.pathSegments.first == 'create-room') {
      final argRoom =
          settings.arguments is Room ? settings.arguments as Room : null;
      final roomId = uri.pathSegments[1].trim();
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => CreateRoomScreen(
          roomToEdit: argRoom,
          roomId: roomId.isEmpty ? null : roomId,
        ),
      );
    }

    if (path == '/packages') {
      final args = settings.arguments is Map<String, dynamic>
          ? settings.arguments as Map<String, dynamic>
          : null;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => PackagesScreen(
          preselectedRoomId: uri.queryParameters['roomId'] ??
              args?['preselectedRoomId'] as String?,
        ),
      );
    }

    if (path == '/order-confirmation' &&
        settings.arguments is Map<String, dynamic>) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => OrderConfirmationScreen(
          package: args['package'] as PackagePlan,
          preselectedRoomId: args['preselectedRoomId'] as String?,
        ),
      );
    }

    if (path == '/payment-processing' &&
        settings.arguments is Map<String, dynamic>) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => PaymentProcessingScreen(
          orderId: args['orderId'] as String,
          package: args['package'] as PackagePlan,
          room: args['room'] as Room,
          payUrl: args['payUrl'] as String?,
          qrCodeUrl: args['qrCodeUrl'] as String?,
          deeplink: args['deeplink'] as String?,
        ),
      );
    }

    if (path == '/payment-result' &&
        settings.arguments is Map<String, dynamic>) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => PaymentResultScreen(
          isSuccess: args['isSuccess'] as bool? ?? false,
          orderId: args['orderId'] as String? ?? '',
          package:
              args['package'] as PackagePlan? ?? PackagePlan.defaultPlans.first,
          room: args['room'] as Room? ??
              Room(
                roomId: '',
                ownerId: '',
                title: 'Phòng trọ',
                description: '',
                price: 0,
                area: 0,
                address: '',
                district: '',
                images: [],
                amenities: [],
                roomType: '',
                status: '',
              ),
          paidAt: args['paidAt'] as DateTime?,
          expiresAt: args['expiresAt'] as DateTime?,
          transId: args['transId'] as String?,
          errorMessage: args['errorMessage'] as String?,
        ),
      );
    }

    if (path == '/chat-detail' ||
        (uri.pathSegments.length >= 2 &&
            uri.pathSegments.first == 'chat-detail')) {
      final args = settings.arguments;
      DirectChatConversation? conv;
      if (args is DirectChatConversation) {
        conv = args;
      } else if (args is Map<String, dynamic> &&
          args['conversation'] is DirectChatConversation) {
        conv = args['conversation'] as DirectChatConversation;
      }
      final chatId = (uri.pathSegments.length >= 2 &&
              uri.pathSegments.first == 'chat-detail')
          ? uri.pathSegments[1].trim()
          : conv?.chatId;
      if (conv != null) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChatDetailScreen(conversation: conv!),
        );
      }
      if (chatId != null && chatId.isNotEmpty) {
        // Fallback nếu F5 trực tiếp trên /chat-detail/:chatId -> mở ChatListScreen với chatId được chọn sẵn
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChatListScreen(initialSelectedChatId: chatId),
        );
      }
    }

    if (path == '/info/download-app') {
      final platform = settings.arguments is String
          ? settings.arguments as String
          : null;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => InfoPageScreen(
          initialPage: InfoPageType.downloadApp,
          highlightedPlatform: platform,
        ),
      );
    }

    return MaterialPageRoute(
      settings: const RouteSettings(name: '/home'),
      builder: (_) => const HomeScreen(),
    );
  }
}
