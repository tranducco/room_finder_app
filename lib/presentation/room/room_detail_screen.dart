import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/guards/auth_guard.dart';
import '../../core/navigation/app_route_codec.dart';
import '../../core/search/search_history_service.dart';
import '../../core/search/smart_search_utils.dart';
import '../../data/direct_chat_service.dart';
import '../../data/review_service.dart';
import '../../data/room_service.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';
import '../home/widgets/desktop_header.dart';
import '../home/widgets/home_app_footer.dart';
import '../search/widgets/area_picker_dialog.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_button_style.dart';
import '../widgets/room_google_map_card.dart';
import '../widgets/top_search_header.dart';
import 'widgets/room_detail_sheets.dart';
import 'widgets/room_gallery_widget.dart';
import 'widgets/room_image_viewer_dialog.dart';
import 'widgets/room_owner_card.dart';
import 'widgets/room_post_metadata_card.dart';
import 'widgets/room_reviews_section.dart';
import 'widgets/room_seller_sidebar_card.dart';
import 'widgets/room_utility_costs_card.dart';
import 'widgets/similar_rooms_section.dart';

class RoomDetailScreen extends StatefulWidget {
  final Room? roomArgument;
  final String? roomId;
  final String? returnTo;
  final List<Room>? preloadedSimilarRooms;

  const RoomDetailScreen({
    super.key,
    this.roomArgument,
    this.roomId,
    this.returnTo,
    this.preloadedSimilarRooms,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  late final RoomService _roomService = RoomService();
  late final ReviewService _reviewService = ReviewService();
  late final DirectChatService _directChatService = DirectChatService();
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _detailScrollController = ScrollController();
  final ValueNotifier<double> _sellerStickyOffset = ValueNotifier<double>(0.0);
  final GlobalKey _leftColumnKey = GlobalKey();
  final GlobalKey _sellerCardKey = GlobalKey();
  String _selectedProvince = 'Tất cả';
  String _selectedDistrict = 'Tất cả';
  String _selectedWard = 'Tất cả';

  bool _isOpeningChat = false;
  Room? _latestRoom;
  bool _isLoadingRoom = false;
  bool _roomNotFound = false;
  bool _isFavorite = false;
  Set<String> _favoriteRoomIds = {};
  bool _hasInitialized = false;
  AppUser? _ownerUser;
  Map<String, dynamic>? _ownerOverview;
  bool _isLoadingOwner = true;
  List<Room> _similarRooms = [];
  StreamSubscription<User?>? _authSub;

  Room? _resolveInitialRoom(BuildContext context) {
    if (widget.roomArgument != null) return widget.roomArgument;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Room) return args;
    return null;
  }

  String? _resolveRoomId(BuildContext context) {
    if (widget.roomId != null && widget.roomId!.trim().isNotEmpty) {
      return widget.roomId!.trim();
    }
    final routeName = ModalRoute.of(context)?.settings.name;
    if (routeName != null) {
      final parsed = Uri.tryParse(routeName);
      if (parsed != null) {
        final decoded = AppRouteCodec.decodeRoomDetailUri(parsed);
        if (decoded.roomId != null) return decoded.roomId;
      }
    }
    return null;
  }

  String? _resolveReturnTo(BuildContext context) {
    if (widget.returnTo != null) {
      return AppRouteCodec.sanitizeReturnTo(widget.returnTo);
    }
    final routeName = ModalRoute.of(context)?.settings.name;
    if (routeName != null) {
      final parsed = Uri.tryParse(routeName);
      if (parsed != null) {
        return AppRouteCodec.decodeRoomDetailUri(parsed).returnTo;
      }
    }
    return null;
  }

  User? get _safeCurrentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _detailScrollController.addListener(_updateSellerStickyOffset);
    try {
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        final room = _latestRoom;
        if (mounted && room != null && user != null) {
          _checkFavorite(room);
        }
      });
    } catch (_) {}
  }

  void _updateSellerStickyOffset() {
    if (!mounted || !_detailScrollController.hasClients) return;
    final leftBox =
        _leftColumnKey.currentContext?.findRenderObject() as RenderBox?;
    final sellerBox =
        _sellerCardKey.currentContext?.findRenderObject() as RenderBox?;
    if (leftBox == null || sellerBox == null || !leftBox.hasSize || !sellerBox.hasSize) {
      return;
    }
    final maxOffset = (leftBox.size.height - sellerBox.size.height)
        .clamp(0.0, double.infinity);
    // Bắt đầu trượt theo sau khi vượt qua breadcrumb (~38px)
    final desired = (_detailScrollController.offset - 38.0).clamp(0.0, maxOffset);
    if ((desired - _sellerStickyOffset.value).abs() > 0.5) {
      _sellerStickyOffset.value = desired;
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _detailScrollController.removeListener(_updateSellerStickyOffset);
    _detailScrollController.dispose();
    _sellerStickyOffset.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      final initialRoom = _resolveInitialRoom(context);
      if (initialRoom != null) {
        _latestRoom = initialRoom;
        _checkFavorite(initialRoom);
        _loadOwnerInfo(initialRoom.ownerId);
        _loadSimilarRooms(initialRoom);
      } else {
        final targetId = _resolveRoomId(context);
        if (targetId == null || targetId.isEmpty) {
          _roomNotFound = true;
        } else {
          _fetchRoomById(targetId);
        }
      }
    }
  }

  Future<void> _fetchRoomById(String roomId) async {
    setState(() {
      _isLoadingRoom = true;
      _roomNotFound = false;
    });
    try {
      final room = await _roomService.getRoomById(roomId);
      if (!mounted) return;
      if (room == null) {
        setState(() {
          _isLoadingRoom = false;
          _roomNotFound = true;
        });
        return;
      }
      setState(() {
        _latestRoom = room;
        _isLoadingRoom = false;
      });
      _checkFavorite(room);
      _loadOwnerInfo(room.ownerId);
      _loadSimilarRooms(room);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingRoom = false;
          _roomNotFound = true;
        });
      }
    }
  }

  Future<void> _loadOwnerInfo(String ownerId) async {
    if (widget.preloadedSimilarRooms != null) {
      if (mounted) setState(() => _isLoadingOwner = false);
      return;
    }
    if (ownerId.isEmpty) {
      if (mounted) setState(() => _isLoadingOwner = false);
      return;
    }
    try {
      final results = await Future.wait([
        _roomService.getOwnerProfile(ownerId),
        _roomService.getOwnerOverview(ownerId),
      ]);
      if (mounted) {
        setState(() {
          _ownerUser = results[0] as AppUser?;
          _ownerOverview = results[1] as Map<String, dynamic>?;
          _isLoadingOwner = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingOwner = false);
    }
  }

  Future<void> _loadSimilarRooms(Room currentRoom) async {
    if (widget.preloadedSimilarRooms != null) {
      if (mounted) {
        setState(() {
          _similarRooms = RoomSearchCriteria.findSimilarRooms(
            currentRoom,
            widget.preloadedSimilarRooms!,
            limit: 10,
          );
        });
      }
      return;
    }
    try {
      final candidateRooms =
          await _roomService.getSimilarRoomsCandidates(currentRoom.district);
      if (!mounted) return;
      setState(() {
        _similarRooms = RoomSearchCriteria.findSimilarRooms(
          currentRoom,
          candidateRooms,
          limit: 10,
        );
      });
    } catch (_) {}
  }

  Future<void> _checkFavorite(Room room) async {
    final user = _safeCurrentUser;
    if (user == null) return;
    try {
      final favIds = await _roomService.getFavoriteRoomIds(user.uid);
      if (mounted) {
        setState(() {
          _favoriteRoomIds = favIds.toSet();
          _isFavorite = _favoriteRoomIds.contains(room.roomId);
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleFavorite(Room targetRoom, {bool isMainRoom = true}) async {
    final user = _safeCurrentUser;
    if (user == null) {
      AuthGuard.requireLogin(context, featureName: 'Lưu phòng yêu thích');
      return;
    }

    final wasFav = _favoriteRoomIds.contains(targetRoom.roomId);
    setState(() {
      if (wasFav) {
        _favoriteRoomIds.remove(targetRoom.roomId);
        if (isMainRoom) _isFavorite = false;
      } else {
        _favoriteRoomIds.add(targetRoom.roomId);
        if (isMainRoom) _isFavorite = true;
      }
    });

    try {
      final status =
          await _roomService.toggleFavorite(user.uid, targetRoom.roomId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status ? 'Đã lưu vào yêu thích' : 'Đã bỏ lưu yêu thích',
          ),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (wasFav) {
          _favoriteRoomIds.add(targetRoom.roomId);
          if (isMainRoom) _isFavorite = true;
        } else {
          _favoriteRoomIds.remove(targetRoom.roomId);
          if (isMainRoom) _isFavorite = false;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể cập nhật yêu thích: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openImageViewer(List<String> images, int startIndex) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(230),
      builder: (ctx) => RoomImageViewerDialog(
        images: images,
        initialIndex: startIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 900;
    final isDesktopHeader = screenWidth >= 850;
    final effectiveReturnTo = _resolveReturnTo(context);

    Widget buildHeader() {
      if (isDesktopHeader) {
        return DesktopHeader(
          searchController: _searchCtrl,
          onSubmitSearch: () {
            final raw = _searchCtrl.text.trim();
            if (raw.isNotEmpty) {
              SearchHistoryService.addQuery(raw);
            }
            final baseCriteria = RoomSearchCriteria(
              province: _selectedProvince,
              district: _selectedDistrict,
              ward: _selectedWard,
            );
            Navigator.pushNamed(
              context,
              AppRouteCodec.encodeSearchUri(
                SmartSearchUtils.buildCriteriaFromNaturalQuery(
                  raw,
                  base: baseCriteria,
                ),
              ),
            );
          },
        );
      }
      return TopSearchHeader(
        returnTo: effectiveReturnTo,
        locationLabel: _selectedWard != 'Tất cả'
            ? _selectedWard
            : (_selectedDistrict != 'Tất cả'
                ? _selectedDistrict
                : (_selectedProvince != 'Tất cả'
                    ? _selectedProvince
                    : 'Toàn quốc')),
        searchController: _searchCtrl,
        onOpenAreaPicker: () async {
          final picked = await AreaPickerDialog.show(
            context,
            initialProvince: _selectedProvince,
            initialDistrict: _selectedDistrict,
            initialWard: _selectedWard,
          );
          if (picked != null && context.mounted) {
            setState(() {
              _selectedProvince = picked.province;
              _selectedDistrict = picked.district;
              _selectedWard = picked.ward;
            });
            Navigator.pushNamed(
              context,
              AppRouteCodec.encodeSearchUri(
                RoomSearchCriteria(
                  query: _searchCtrl.text.trim(),
                  province: picked.province,
                  district: picked.district,
                  ward: picked.ward,
                ),
              ),
            );
          }
        },
        onSubmitSearch: (v) {
          final raw = v.trim();
          if (raw.isNotEmpty) {
            SearchHistoryService.addQuery(raw);
          }
          final baseCriteria = RoomSearchCriteria(
            province: _selectedProvince,
            district: _selectedDistrict,
            ward: _selectedWard,
          );
          Navigator.pushNamed(
            context,
            AppRouteCodec.encodeSearchUri(
              SmartSearchUtils.buildCriteriaFromNaturalQuery(
                raw,
                base: baseCriteria,
              ),
            ),
          );
        },
      );
    }

    if (_isLoadingRoom) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            buildHeader(),
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF00897B)),
              ),
            ),
          ],
        ),
      );
    }

    if (_roomNotFound || _latestRoom == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Column(
          children: [
            buildHeader(),
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 440),
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.home_work_outlined,
                          size: 54, color: Colors.grey.shade400),
                      const SizedBox(height: 14),
                      const Text(
                        'Phòng trọ không tồn tại hoặc đã bị gỡ bỏ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tin đăng này có thể đã được chủ trọ xóa hoặc hết hạn hiển thị.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13.5, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => AppNavigation.goBack(
                          context,
                          returnTo: effectiveReturnTo,
                        ),
                        style: AppButtonStyle.primary(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(
                          effectiveReturnTo != null
                              ? 'Quay lại trang trước'
                              : 'Về Trang chủ',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final Room room = _latestRoom!;
    final currencyFormatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          buildHeader(),
          if (room.status == 'hidden' || room.status == 'rejected')
            Container(
              width: double.infinity,
              color: Colors.amber.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 18, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      room.status == 'hidden'
                          ? 'Tin đăng này hiện đang bị ẩn bởi chủ phòng.'
                          : 'Tin đăng này hiện không còn hiển thị công khai.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              controller: _detailScrollController,
              child: Column(
                children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 16 : 0,
                    vertical: isDesktop ? 14 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── 1. BREADCRUMB ĐIỀU HƯỚNG (GIỐNG ẢNH 4) ───
                      if (isDesktop) ...[
                        _buildBreadcrumb(context, room),
                        const SizedBox(height: 12),
                      ],

                      // ─── 2. BỐ CỤC 2 CỘT TRÊN DESKTOP / 1 CỘT TRÊN MOBILE ───
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CỘT TRÁI (~68%): Ảnh phòng + Nội dung chi tiết
                            Expanded(
                              child: KeyedSubtree(
                                key: _leftColumnKey,
                                child: _buildMainLeftColumn(
                                  context,
                                  room: room,
                                  currencyFormatter: currencyFormatter,
                                  isDesktop: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),

                            // CỘT PHẢI (356px): Thông tin người đăng bám theo mượt khi cuộn
                            SizedBox(
                              width: 356,
                              child: ValueListenableBuilder<double>(
                                valueListenable: _sellerStickyOffset,
                                builder: (context, topOffset, child) {
                                  return Padding(
                                    padding: EdgeInsets.only(top: topOffset),
                                    child: child,
                                  );
                                },
                                child: KeyedSubtree(
                                  key: _sellerCardKey,
                                  child: RoomSellerSidebarCard(
                                    room: room,
                                    ownerUser: _ownerUser,
                                    ownerOverview: _ownerOverview,
                                    isLoadingOwner: _isLoadingOwner,
                                    isOpeningChat: _isOpeningChat,
                                    onChatTap: () => _openChatWithOwner(room),
                                    onQuickChatTap: (msg) => _openChatWithOwner(
                                      room,
                                      quickMessage: msg,
                                    ),
                                    onBookTap: () => showRoomBookingBottomSheet(
                                      context,
                                      room: room,
                                      roomService: _roomService,
                                    ),
                                    onCopyPhone: _copyPhone,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        _buildMainLeftColumn(
                          context,
                          room: room,
                          currencyFormatter: currencyFormatter,
                          isDesktop: false,
                        ),

                      // ─── 3. PHẦN "TIN ĐĂNG TƯƠNG TỰ" CUỐI TRANG (GIỐNG ẢNH 5) ───
                      if (_similarRooms.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 0 : 12,
                          ),
                          child: SimilarRoomsSection(
                            currentRoom: room,
                            similarRooms: _similarRooms,
                            favoriteIds: _favoriteRoomIds,
                            onRoomTap: (selected) {
                              Navigator.pushNamed(
                                context,
                                AppRouteCodec.encodeRoomDetailUri(
                                  selected.roomId,
                                  returnTo: effectiveReturnTo,
                                ),
                                arguments: selected,
                              );
                            },
                            onToggleFavorite: (target) =>
                                _toggleFavorite(target, isMainRoom: false),
                            onSeeMore: () {
                              final criteria = RoomSearchCriteria(
                                district: room.district,
                              );
                              Navigator.pushNamed(
                                context,
                                AppRouteCodec.encodeSearchUri(criteria),
                                arguments: criteria,
                              );
                            },
                          ),
                        ),
                      ],

                      SizedBox(height: isDesktop ? 28 : 96),
                    ],
                  ),
                ),
              ),
            ),
                  if (isDesktop) const HomeAppFooter(),
                ],
              ),
            ),
          ),
        ],
      ),

      // Trên Mobile giữ thanh hành động ghim đáy; trên Desktop đã có Cột phải chuyên biệt
      bottomNavigationBar: isDesktop
          ? null
          : Container(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Container(
                  height: 72,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(15),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _isOpeningChat
                                ? null
                                : () => _openChatWithOwner(room),
                            icon: _isOpeningChat
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF00897B),
                                    ),
                                  )
                                : const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 17,
                                  ),
                            label: const Text(
                              'Nhắn tin',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF00897B),
                              side: const BorderSide(
                                color: Color(0xFF00897B),
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final phone =
                                  _ownerUser?.phoneNumber.isNotEmpty == true
                                      ? _ownerUser!.phoneNumber
                                      : '';
                              if (phone.isNotEmpty) {
                                _copyPhone(phone);
                              } else {
                                RoomOwnerCard.showProfileSheet(
                                  context,
                                  room: room,
                                  ownerUser: _ownerUser,
                                  ownerOverview: _ownerOverview,
                                  onCopyPhone: _copyPhone,
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.phone_in_talk_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Gọi điện',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF00897B),
                              side: const BorderSide(
                                color: Color(0xFF00897B),
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () => showRoomBookingBottomSheet(
                              context,
                              room: room,
                              roomService: _roomService,
                            ),
                            icon: const Icon(
                              Icons.calendar_today_rounded,
                              size: 17,
                            ),
                            label: Text(
                              screenWidth < 420
                                  ? 'ĐẶT LỊCH'
                                  : 'ĐẶT LỊCH XEM PHÒNG',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: AppButtonStyle.primary(hoverElevation: 4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildBreadcrumb(BuildContext context, Room room) {
    final segments = <({String label, VoidCallback? onTap})>[
      (
        label: 'Trọ Tốt',
        onTap: () => Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
          (route) => false,
        ),
      ),
      (
        label: 'Cho thuê ${room.roomType.toLowerCase()}',
        onTap: () => Navigator.pushNamed(
          context,
          '/search',
          arguments: RoomSearchCriteria(roomType: room.roomType),
        ),
      ),
      (
        label: room.province.trim().isNotEmpty ? room.province.trim() : 'Hà Nội',
        onTap: () => Navigator.pushNamed(
          context,
          '/search',
          arguments: RoomSearchCriteria(
            province: room.province.trim().isNotEmpty ? room.province.trim() : 'Hà Nội',
          ),
        ),
      ),
      if (room.district.trim().isNotEmpty)
        (
          label: VietnamAreaCatalog.formatDistrictTitle(room.district),
          onTap: () => Navigator.pushNamed(
            context,
            '/search',
            arguments: RoomSearchCriteria(
              province: room.province.trim().isNotEmpty ? room.province.trim() : 'Tất cả',
              district: room.district,
            ),
          ),
        ),
      if (room.ward.trim().isNotEmpty)
        (
          label: 'P. ${VietnamAreaCatalog.cleanWardLabel(room.ward)}',
          onTap: () => Navigator.pushNamed(
            context,
            '/search',
            arguments: RoomSearchCriteria(
              province: room.province.trim().isNotEmpty ? room.province.trim() : 'Tất cả',
              district: room.district,
              ward: room.ward,
            ),
          ),
        ),
      (label: room.title, onTap: null),
    ];

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      runSpacing: 3,
      children: [
        for (int i = 0; i < segments.length; i++) ...[
          if (i > 0)
            Text(
              '/',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          InkWell(
            onTap: segments[i].onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: i == segments.length - 1 ? 420 : 220,
              ),
              child: Text(
                segments[i].label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: i == segments.length - 1
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: i == segments.length - 1
                      ? const Color(0xFF1A1A2E)
                      : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMainLeftColumn(
    BuildContext context, {
    required Room room,
    required NumberFormat currencyFormatter,
    required bool isDesktop,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isDesktop ? BorderRadius.circular(16) : BorderRadius.zero,
        border: isDesktop ? Border.all(color: Colors.grey.shade200) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoomGalleryWidget(
            room: room,
            images: room.images,
            onOpenImageViewer: _openImageViewer,
          ),
          Padding(
            padding: EdgeInsets.all(isDesktop ? 22 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges + Nút Lưu tin / Chia sẻ / Báo cáo (tự xuống dòng trên Mobile)
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00897B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              room.roomType,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: room.status == 'available'
                                  ? Colors.teal.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              room.status == 'available'
                                  ? 'Còn trống'
                                  : 'Đã cho thuê',
                              style: TextStyle(
                                color: room.status == 'available'
                                    ? Colors.teal.shade700
                                    : Colors.red.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (room.isPromotedActive)
                            Builder(
                              builder: (context) {
                                final pkg = room.effectivePackageType;
                                final colors = switch (pkg) {
                                  'gold' => [
                                      const Color(0xFFFFB300),
                                      const Color(0xFFFF8F00),
                                    ],
                                  'silver' => [
                                      const Color(0xFF90A4AE),
                                      const Color(0xFF607D8B),
                                    ],
                                  _ => [
                                      const Color(0xFFBC8A5F),
                                      const Color(0xFF8D5524),
                                    ],
                                };
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: colors),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'GÓI ${room.packageShortLabel} • CÒN ${room.packageRemainingDays} NGÀY',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (room.averageRating > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: Colors.amber.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${room.averageRating.toStringAsFixed(1)} (${room.totalReviews})',
                                    style: TextStyle(
                                      color: Colors.amber.shade900,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _toggleFavorite(room),
                          icon: Icon(
                            _isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: _isFavorite
                                ? Colors.red
                                : const Color(0xFF374151),
                          ),
                          label: Text(
                            _isFavorite ? 'Đã lưu' : 'Lưu tin',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _isFavorite
                                  ? Colors.red
                                  : const Color(0xFF374151),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            side: BorderSide(
                              color: _isFavorite
                                  ? Colors.red.shade200
                                  : Colors.grey.shade300,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã sao chép liên kết phòng!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.share_outlined,
                            size: 16,
                            color: Color(0xFF374151),
                          ),
                          label: const Text(
                            'Chia sẻ',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              showRoomReportDialog(context, room: room),
                          icon: Icon(
                            Icons.outlined_flag_rounded,
                            size: 16,
                            color: Colors.red.shade500,
                          ),
                          label: Text(
                            'Báo cáo',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.red.shade500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            side: BorderSide(color: Colors.red.shade200),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  ),
                ),
                const SizedBox(height: 12),

                // Tiêu đề bài đăng
                Text(
                  room.title,
                  style: TextStyle(
                    fontSize: isDesktop ? 21 : 19,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1A2E),
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 12),

                // Mức giá nổi bật + diện tích nhanh
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${currencyFormatter.format(room.price)}/tháng',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFE11D48),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        room.formattedArea,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        room.createdAt != null
                            ? 'Đăng ${room.postedTimeAgo} (${room.postedDateFormatted})'
                            : 'Mới đăng',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Thông số tóm tắt
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: _infoChip(
                          Icons.square_foot_rounded,
                          room.formattedArea,
                          'Diện tích',
                        ),
                      ),
                      _verticalDivider(),
                      Expanded(
                        child: _infoChip(
                          Icons.meeting_room_outlined,
                          room.roomType,
                          'Loại phòng',
                        ),
                      ),
                      _verticalDivider(),
                      Expanded(
                        child: _infoChip(
                          Icons.location_city_rounded,
                          room.district,
                          'Khu vực',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Địa chỉ + Bản đồ
                _sectionTitle('📍 Địa chỉ'),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: Colors.red.shade400,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        room.address,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade800,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (room.address.trim().isNotEmpty ||
                    room.district.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  RoomGoogleMapCard(
                    address: room.address,
                    ward: room.ward,
                    district: room.district,
                    province: room.province,
                  ),
                ],

                // Chi phí sinh hoạt (Tiền cọc, điện, nước)
                RoomUtilityCostsCard(
                  room: room,
                  currencyFormatter: currencyFormatter,
                ),
                const SizedBox(height: 16),

                // Trên Mobile: Hiển thị thẻ Người đăng ngay trong luồng cuộn
                if (!isDesktop) ...[
                  RoomSellerSidebarCard(
                    room: room,
                    ownerUser: _ownerUser,
                    ownerOverview: _ownerOverview,
                    isLoadingOwner: _isLoadingOwner,
                    isOpeningChat: _isOpeningChat,
                    onChatTap: () => _openChatWithOwner(room),
                    onQuickChatTap: (msg) =>
                        _openChatWithOwner(room, quickMessage: msg),
                    onBookTap: () => showRoomBookingBottomSheet(
                      context,
                      room: room,
                      roomService: _roomService,
                    ),
                    onCopyPhone: _copyPhone,
                  ),
                  const SizedBox(height: 16),
                ],

                // Tiện ích phòng
                _sectionTitle('✨ Đặc điểm & Tiện ích phòng'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: room.amenities
                      .map(
                        (a) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00897B).withAlpha(15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF00897B).withAlpha(60),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: Color(0xFF00897B),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                a,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF00897B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),
                const Divider(),

                // Mô tả chi tiết
                _sectionTitle('📝 Mô tả chi tiết'),
                const SizedBox(height: 8),
                Text(
                  room.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.7,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 20),

                // Thông tin bài đăng & Hạn tin
                RoomPostMetadataCard(room: room),
                const SizedBox(height: 22),
                const Divider(),
                const SizedBox(height: 16),

                // Đánh giá thực tế từ khách thuê
                if (widget.preloadedSimilarRooms == null)
                  RoomReviewsSection(
                    room: room,
                    reviewService: _reviewService,
                    onWriteReview: () => showRoomReviewBottomSheet(
                      context,
                      room: room,
                      roomService: _roomService,
                      reviewService: _reviewService,
                      onRoomUpdated: (updated) {
                        if (mounted) setState(() => _latestRoom = updated);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openChatWithOwner(Room room, {String? quickMessage}) async {
    final user = _safeCurrentUser;
    if (user == null) {
      AuthGuard.requireLogin(context, featureName: 'Nhắn tin với chủ trọ');
      return;
    }

    if (user.uid == room.ownerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Đây là bài đăng của bạn. Mở mục Tin nhắn để trả lời khách thuê.',
          ),
          action: SnackBarAction(
            label: 'Mở Tin nhắn',
            textColor: Colors.white,
            onPressed: () => Navigator.pushNamed(context, '/chats'),
          ),
          backgroundColor: const Color(0xFF00897B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isOpeningChat = true);
    try {
      final conversation = await _directChatService.getOrCreateConversation(
        room: room,
        currentUser: user,
        ownerUser: _ownerUser,
      );
      if (quickMessage != null && quickMessage.trim().isNotEmpty) {
        final senderName = user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : (user.email ?? 'Khách thuê').split('@').first;
        await _directChatService.sendMessage(
          conversation: conversation,
          senderId: user.uid,
          senderName: senderName,
          text: quickMessage,
        );
      }
      if (!mounted) return;
      Navigator.pushNamed(context, '/chat-detail', arguments: conversation);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể mở cuộc trò chuyện: $e')),
      );
    } finally {
      if (mounted) setState(() => _isOpeningChat = false);
    }
  }

  Future<void> _copyPhone(String phone) async {
    if (phone.isEmpty || phone == 'Đang cập nhật') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chủ phòng chưa cập nhật số điện thoại.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đã sao chép SĐT: $phone vào bộ nhớ tạm!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF00897B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A1A2E),
      ),
    );
  }

  Widget _infoChip(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00897B), size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 40, color: Colors.grey.shade200);
  }
}
