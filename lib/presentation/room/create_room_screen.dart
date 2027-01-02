import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/guards/auth_guard.dart';
import '../../data/room_service.dart';
import '../../data/notification_service.dart';
import '../../domain/models/room.dart';
import '../../domain/models/room_search_criteria.dart';
import '../home/widgets/desktop_header.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_button_style.dart';
import 'widgets/create_room_images_section.dart';
import 'widgets/create_room_preview_card.dart';

class CreateRoomScreen extends StatefulWidget {
  final Room? roomToEdit;
  final String? roomId;
  const CreateRoomScreen({super.key, this.roomToEdit, this.roomId});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  late final RoomService _roomService = RoomService();

  bool _initialized = false;
  bool _isLoadingRoom = false;
  Room? _roomToEdit;

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _areaController = TextEditingController();
  final _depositController = TextEditingController();
  final _electricityController = TextEditingController();
  final _waterController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedProvince = 'Hà Nội';
  String _selectedDistrict = 'Cầu Giấy';
  late String _selectedWard =
      VietnamAreaCatalog.wardsForDistrict('Cầu Giấy', const [], 'Hà Nội').first;
  String _selectedRoomType = 'Phòng trọ khép kín';
  bool _isSubmitting = false;

  // Mỗi ảnh có thể là: URL string hoặc base64 data URI
  final List<String> _images = [];

  List<String> get _provinces => VietnamAreaCatalog.provinces;

  List<String> get _districts =>
      VietnamAreaCatalog.districtsForProvince(_selectedProvince);

  List<String> get _wardsForSelectedDistrict =>
      VietnamAreaCatalog.wardsForDistrict(
        _selectedDistrict,
        const [],
        _selectedProvince,
      );

  final List<String> _roomTypes = [
    'Phòng trọ khép kín',
    'Chung cư mini',
    'Ở ghép',
    'Nhà nguyên căn',
  ];

  final List<String> _availableAmenities = [
    'Điều hòa',
    'Nóng lạnh',
    'Wifi',
    'Máy giặt',
    'Tủ lạnh',
    'Chỗ để xe',
    'Ban công',
    'Thang máy',
    'Giờ giấc tự do',
    'Camera an ninh',
  ];

  final Set<String> _selectedAmenities = {'Điều hòa', 'Nóng lạnh', 'Wifi'};

  void _populateFromRoom(Room r) {
    _roomToEdit = r;
    _titleController.text = r.title;
    _priceController.text = r.price.toStringAsFixed(0);
    _areaController.text = r.area.toStringAsFixed(0);
    if (r.deposit > 0) _depositController.text = r.deposit.toStringAsFixed(0);
    if (r.electricityPrice > 0) _electricityController.text = r.electricityPrice.toStringAsFixed(0);
    if (r.waterPrice > 0) _waterController.text = r.waterPrice.toStringAsFixed(0);
    if (_provinces.contains(r.province)) {
      _selectedProvince = r.province;
    }
    if (_districts.contains(r.district)) {
      _selectedDistrict = r.district;
    } else if (_districts.isNotEmpty) {
      _selectedDistrict = _districts.first;
    }
    final wards = _wardsForSelectedDistrict;
    final cleanedWard = HanoiAreaCatalog.cleanWardLabel(r.ward);
    if (cleanedWard.isNotEmpty && wards.contains(cleanedWard)) {
      _selectedWard = cleanedWard;
    } else if (wards.isNotEmpty) {
      _selectedWard = wards.first;
    } else {
      _selectedWard = '';
    }
    _addressController.text = r.street.trim().isNotEmpty
        ? r.street.trim()
        : r.address
            .replaceAll(', Phường $cleanedWard', '')
            .replaceAll(', $cleanedWard', '')
            .replaceAll(', ${r.district}, Hà Nội', '')
            .replaceAll(', Hà Nội', '');
    _descriptionController.text = r.description;
  }

  Future<void> _fetchRoomToEdit(String id) async {
    setState(() => _isLoadingRoom = true);
    try {
      final fetched = await _roomService.getRoomById(id);
      if (mounted && fetched != null) {
        setState(() {
          _populateFromRoom(fetched);
          _isLoadingRoom = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingRoom = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingRoom = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final initial = widget.roomToEdit ??
          (ModalRoute.of(context)?.settings.arguments is Room
              ? ModalRoute.of(context)!.settings.arguments as Room
              : null);
      if (initial != null) {
        _populateFromRoom(initial);
      } else if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        _fetchRoomToEdit(widget.roomId!);
      }
      if (_roomToEdit != null) {
        final r = _roomToEdit!;
        if (_roomTypes.contains(r.roomType)) {
          _selectedRoomType = r.roomType;
        }
        _selectedAmenities
          ..clear()
          ..addAll(r.amenities);
        _images
          ..clear()
          ..addAll(r.images);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _depositController.dispose();
    _electricityController.dispose();
    _waterController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để đăng tin phòng trọ!'),
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng thêm ít nhất 1 ảnh phòng trọ!'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    try {
      final double price = double.tryParse(_priceController.text.trim()) ?? 0;
      final double area = double.tryParse(_areaController.text.trim()) ?? 0;
      final double deposit = double.tryParse(_depositController.text.trim()) ?? 0;
      final double electricityPrice = double.tryParse(_electricityController.text.trim()) ?? 0;
      final double waterPrice = double.tryParse(_waterController.text.trim()) ?? 0;

      final streetText = _addressController.text.trim();
      final wardPart = VietnamAreaCatalog.cleanWardLabel(_selectedWard.trim());
      final districtDisplay =
          VietnamAreaCatalog.formatDistrictTitle(_selectedDistrict);
      final fullAddress = Room.sanitizeAddress(
        wardPart.isNotEmpty
            ? '$streetText, Phường $wardPart, $districtDisplay, $_selectedProvince'
            : '$streetText, $districtDisplay, $_selectedProvince',
      );

      if (_roomToEdit != null) {
        final updatedRoom = Room(
          roomId: _roomToEdit!.roomId,
          ownerId: _roomToEdit!.ownerId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          area: area,
          deposit: deposit,
          electricityPrice: electricityPrice,
          waterPrice: waterPrice,
          averageRating: _roomToEdit!.averageRating,
          totalReviews: _roomToEdit!.totalReviews,
          ward: wardPart,
          street: streetText,
          province: _selectedProvince,
          district: _selectedDistrict,
          address: fullAddress,
          images: _images,
          amenities: _selectedAmenities.toList(),
          roomType: _selectedRoomType,
          status: _roomToEdit!.status == 'rejected'
              ? 'pending_approval'
              : _roomToEdit!.status,
          rejectionReason: _roomToEdit!.status == 'rejected'
              ? null
              : _roomToEdit!.rejectionReason,
          createdAt: _roomToEdit!.createdAt,
          expiredAt: _roomToEdit!.expiredAt,
          vipType: _roomToEdit!.vipType,
        );

        await _roomService.updateRoom(updatedRoom);

        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('🎉 Cập nhật phòng thành công!'),
            backgroundColor: Color(0xFF00897B),
            behavior: SnackBarBehavior.floating,
          ),
        );
        nav.pop(true);
      } else {
        final newRoom = Room(
          roomId: '',
          ownerId: user.uid,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          area: area,
          deposit: deposit,
          electricityPrice: electricityPrice,
          waterPrice: waterPrice,
          averageRating: 0.0,
          totalReviews: 0,
          ward: wardPart,
          street: streetText,
          province: _selectedProvince,
          district: _selectedDistrict,
          address: fullAddress,
          images: _images,
          amenities: _selectedAmenities.toList(),
          roomType: _selectedRoomType,
          status: 'pending_approval',
          createdAt: DateTime.now(),
          expiredAt: DateTime.now().add(const Duration(days: 10)),
          vipType: 'normal',
        );

        await _roomService.createRoom(newRoom);

        await NotificationService().sendUserNotification(
          userId: user.uid,
          title: 'Tin đăng đang chờ phê duyệt ⏳',
          body:
              'Tin đăng "${newRoom.title}" của bạn đã được gửi thành công và đang chờ Ban quản trị kiểm duyệt.',
          type: 'system',
        );

        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              '🎉 Đăng tin thành công! Tin đăng đang chờ Ban quản trị duyệt trước khi hiển thị công khai.',
            ),
            backgroundColor: Color(0xFF00897B),
            behavior: SnackBarBehavior.floating,
          ),
        );
        nav.pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktopHeader = screenWidth >= 850;

    if (!AuthGuard.isLoggedIn()) {
      final loginPromptBody = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(20),
            color: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2F1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 34,
                      color: Color(0xFF00897B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Yêu cầu đăng nhập',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chức năng đăng tin phòng trọ chỉ dành cho thành viên. Vui lòng đăng nhập để tiếp tục.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/login'),
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: const Text(
                        'ĐĂNG NHẬP NGAY',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: AppButtonStyle.primary(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.maybePop(context),
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: isDesktopHeader
            ? null
            : AppBar(
                title: const Text('Đăng phòng cho thuê'),
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1A1A2E),
                elevation: 0,
              ),
        body: isDesktopHeader
            ? Column(
                children: [
                  const DesktopHeader(),
                  Expanded(child: loginPromptBody),
                ],
              )
            : loginPromptBody,
      );
    }

    if (_isLoadingRoom) {
      const loadingBody = Center(
        child: CircularProgressIndicator(color: Color(0xFF00897B)),
      );
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: isDesktopHeader
            ? const Column(
                children: [
                  DesktopHeader(),
                  Expanded(child: loadingBody),
                ],
              )
            : loadingBody,
      );
    }

    final isEditing = _roomToEdit != null;
    final isDesktop = screenWidth >= 960;
    final pageTitle = isEditing ? 'Chỉnh sửa phòng trọ' : 'Đăng phòng cho thuê';

    final formBody = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Form(
          key: _formKey,
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 12, 32),
                        child: _buildFormSections(
                          isWideForm: true,
                          includeMobilePreview: false,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 376,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 16, 20, 24),
                        child: _buildLivePreviewCard(isEditing: isEditing),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildFormSections(
                    isWideForm: screenWidth >= 600,
                    includeMobilePreview: true,
                  ),
                ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: isDesktopHeader
          ? null
          : AppBar(
              title: Text(pageTitle),
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1A1A2E),
              elevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: const Color(0xFFEAEFF2)),
              ),
            ),
      body: isDesktopHeader
          ? Column(
              children: [
                const DesktopHeader(),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      const AppBackButton(color: Color(0xFF1A1A2E)),
                      const SizedBox(width: 4),
                      Icon(
                        isEditing ? Icons.edit_note_rounded : Icons.post_add_rounded,
                        size: 19,
                        color: const Color(0xFF00897B),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        pageTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEAEFF2)),
                Expanded(child: formBody),
              ],
            )
          : formBody,
    );
  }

  Widget _buildLivePreviewCard({required bool isEditing}) {
    String pkgLabel = 'TIN THƯỜNG';
    String pkgSummary = 'Miễn phí (10 ngày)';
    final editRoom = _roomToEdit;
    if (editRoom != null && editRoom.isPromotedActive) {
      switch (editRoom.effectivePackageType) {
        case 'gold':
          pkgLabel = 'VÀNG';
          pkgSummary = 'Gói Vàng (Đang áp dụng)';
          break;
        case 'silver':
          pkgLabel = 'BẠC';
          pkgSummary = 'Gói Bạc (Đang áp dụng)';
          break;
        case 'bronze':
          pkgLabel = 'ĐỒNG';
          pkgSummary = 'Gói Đồng (Đang áp dụng)';
          break;
      }
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        _titleController,
        _priceController,
        _areaController,
      ]),
      builder: (context, _) {
        return CreateRoomPreviewCard(
          title: _titleController.text,
          priceText: _priceController.text,
          areaText: _areaController.text,
          district: _selectedDistrict,
          ward: _selectedWard,
          roomType: _selectedRoomType,
          images: _images,
          packageLabel: pkgLabel,
          packageSummaryText: pkgSummary,
          isEditing: isEditing,
          isSubmitting: _isSubmitting,
          onSubmit: _submitForm,
        );
      },
    );
  }

  Widget _buildFormSections({
    required bool isWideForm,
    required bool includeMobilePreview,
  }) {
    if (_isLoadingRoom) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F7FA),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00897B)),
        ),
      );
    }

    final isEditing = _roomToEdit != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ======= THÔNG TIN CƠ BẢN =======
        CreateRoomSectionCard(
          title: '📋 Thông tin cơ bản',
          children: [
            TextFormField(
              controller: _titleController,
              decoration: _inputDecoration(
                label: 'Tiêu đề bài đăng *',
                hint: 'VD: Phòng trọ khép kín full đồ gần ĐH Thủy Lợi',
                icon: Icons.title_rounded,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Vui lòng nhập tiêu đề';
                }
                if (val.trim().length < 10) {
                  return 'Tiêu đề tối thiểu 10 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            if (!isWideForm) ...[
              TextFormField(
                controller: _priceController,
                decoration: _inputDecoration(
                  label: 'Giá thuê (VNĐ) *',
                  hint: '3500000',
                  icon: Icons.payments_outlined,
                  suffix: 'đ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nhập giá thuê'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _areaController,
                decoration: _inputDecoration(
                  label: 'Diện tích (m²) *',
                  hint: '25',
                  icon: Icons.square_foot_rounded,
                  suffix: 'm²',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nhập diện tích'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRoomType,
                isExpanded: true,
                decoration: _inputDecoration(
                  label: 'Loại phòng *',
                  icon: Icons.meeting_room_outlined,
                ),
                items: _roomTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRoomType = val);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _depositController,
                decoration: _inputDecoration(
                  label: 'Tiền cọc (VNĐ)',
                  hint: 'VD: 3500000',
                  icon: Icons.security_rounded,
                  suffix: 'đ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _electricityController,
                decoration: _inputDecoration(
                  label: 'Giá điện (VNĐ/kWh)',
                  hint: 'VD: 3800',
                  icon: Icons.electric_bolt_rounded,
                  suffix: 'đ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _waterController,
                decoration: _inputDecoration(
                  label: 'Giá nước (VNĐ/m³ hoặc người)',
                  hint: 'VD: 30000 hoặc 100000',
                  icon: Icons.water_drop_rounded,
                  suffix: 'đ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ] else ...[
              // Hàng 2 (3 cột gọn gàng): Giá thuê | Diện tích | Loại phòng
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: TextFormField(
                      controller: _priceController,
                      decoration: _inputDecoration(
                        label: 'Giá thuê (VNĐ) *',
                        hint: '3500000',
                        icon: Icons.payments_outlined,
                        suffix: 'đ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Nhập giá thuê'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _areaController,
                      decoration: _inputDecoration(
                        label: 'Diện tích *',
                        hint: '25',
                        icon: Icons.square_foot_rounded,
                        suffix: 'm²',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Nhập diện tích'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedRoomType,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Loại phòng *',
                        icon: Icons.meeting_room_outlined,
                      ),
                      items: _roomTypes
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedRoomType = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Hàng 3 (3 cột gọn gàng): Tiền cọc | Giá điện | Giá nước
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _depositController,
                      decoration: _inputDecoration(
                        label: 'Tiền cọc (VNĐ)',
                        hint: '3500000',
                        icon: Icons.security_rounded,
                        suffix: 'đ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _electricityController,
                      decoration: _inputDecoration(
                        label: 'Giá điện (VNĐ/kWh)',
                        hint: '3800',
                        icon: Icons.electric_bolt_rounded,
                        suffix: 'đ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _waterController,
                      decoration: _inputDecoration(
                        label: 'Giá nước (m³ / người)',
                        hint: '25000 hoặc 100000',
                        icon: Icons.water_drop_rounded,
                        suffix: 'đ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),

        // ======= ĐỊA CHỈ =======
        CreateRoomSectionCard(
          title: '📍 Địa chỉ phòng',
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedProvince,
              isExpanded: true,
              decoration: _inputDecoration(
                label: 'Tỉnh / Thành phố *',
                icon: Icons.public_rounded,
              ),
              items: _provinces
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null && val != _selectedProvince) {
                  setState(() {
                    _selectedProvince = val;
                    final dists = _districts;
                    _selectedDistrict = dists.isNotEmpty ? dists.first : '';
                    final wards = _wardsForSelectedDistrict;
                    _selectedWard = wards.isNotEmpty ? wards.first : '';
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            if (isWideForm) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('dist_$_selectedProvince'),
                      initialValue: _districts.contains(_selectedDistrict)
                          ? _selectedDistrict
                          : (_districts.isNotEmpty ? _districts.first : null),
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Quận/Huyện *',
                        icon: Icons.location_city_rounded,
                      ),
                      items: _districts
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null && val != _selectedDistrict) {
                          setState(() {
                            _selectedDistrict = val;
                            final wards = _wardsForSelectedDistrict;
                            _selectedWard = wards.isNotEmpty ? wards.first : '';
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('ward_$_selectedDistrict'),
                      initialValue: _wardsForSelectedDistrict.contains(_selectedWard)
                          ? _selectedWard
                          : (_wardsForSelectedDistrict.isNotEmpty
                              ? _wardsForSelectedDistrict.first
                              : null),
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Phường/Xã *',
                        icon: Icons.map_outlined,
                      ),
                      items: _wardsForSelectedDistrict
                          .map((w) => DropdownMenuItem(
                                value: w,
                                child: Text(w, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedWard = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration(
                  label: 'Số nhà, ngõ, tên đường *',
                  hint: 'Số 15 ngõ 122 Trần Duy Hưng',
                  icon: Icons.signpost_outlined,
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Vui lòng nhập địa chỉ chi tiết'
                    : null,
              ),
            ] else ...[
              DropdownButtonFormField<String>(
                key: ValueKey('dist_mobile_$_selectedProvince'),
                initialValue: _districts.contains(_selectedDistrict)
                    ? _selectedDistrict
                    : (_districts.isNotEmpty ? _districts.first : null),
                isExpanded: true,
                decoration: _inputDecoration(
                  label: 'Quận/Huyện *',
                  icon: Icons.location_city_rounded,
                ),
                items: _districts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (val) {
                  if (val != null && val != _selectedDistrict) {
                    setState(() {
                      _selectedDistrict = val;
                      final wards = _wardsForSelectedDistrict;
                      _selectedWard = wards.isNotEmpty ? wards.first : '';
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('ward_mobile_$_selectedDistrict'),
                initialValue: _wardsForSelectedDistrict.contains(_selectedWard)
                    ? _selectedWard
                    : (_wardsForSelectedDistrict.isNotEmpty
                        ? _wardsForSelectedDistrict.first
                        : null),
                isExpanded: true,
                decoration: _inputDecoration(
                  label: 'Phường/Xã *',
                  icon: Icons.map_outlined,
                ),
                items: _wardsForSelectedDistrict
                    .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedWard = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration(
                  label: 'Số nhà, ngõ, tên đường *',
                  hint: 'Số 15 ngõ 122 Trần Duy Hưng',
                  icon: Icons.signpost_outlined,
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Vui lòng nhập địa chỉ chi tiết'
                    : null,
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),

        // ======= TIỆN ÍCH =======
        CreateRoomSectionCard(
          title: '✨ Tiện ích có sẵn',
          children: [
            Wrap(
              spacing: 8.0,
              runSpacing: 6.0,
              children: _availableAmenities.map((amenity) {
                final isSelected = _selectedAmenities.contains(amenity);
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedAmenities.add(amenity);
                      } else {
                        _selectedAmenities.remove(amenity);
                      }
                    });
                  },
                  selectedColor: const Color(0xFF00897B).withAlpha(40),
                  checkmarkColor: const Color(0xFF00897B),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? const Color(0xFF00897B)
                        : Colors.grey.shade700,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF00897B)
                        : Colors.grey.shade300,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ======= MÔ TẢ =======
        CreateRoomSectionCard(
          title: '📝 Mô tả chi tiết',
          children: [
            TextFormField(
              controller: _descriptionController,
              decoration: _inputDecoration(
                label: 'Mô tả thêm về phòng trọ',
                hint: 'Giờ giấc tự do, không chung chủ, điện nước giá dân...',
                icon: Icons.description_outlined,
              ),
              maxLines: 3,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ======= HÌNH ẢNH =======
        CreateRoomImagesSection(
          images: _images,
          onAddImage: (img) => setState(() => _images.add(img)),
          onRemoveImage: (index) => setState(() => _images.removeAt(index)),
          onPickingStateChanged: (loading) =>
              setState(() => _isSubmitting = loading),
        ),

        if (includeMobilePreview) ...[
          const SizedBox(height: 16),
          _buildLivePreviewCard(isEditing: isEditing),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    required IconData icon,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 19),
      suffixText: suffix,
      filled: true,
      fillColor: const Color(0xFFF5F7FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF00897B), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
