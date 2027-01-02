import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_button_style.dart';
import '../widgets/app_logo.dart';
import '../widgets/room_google_map_card.dart';
import 'info_page_data.dart';

/// Cổng thông tin, quy chế hoạt động, bảo mật, giải quyết tranh chấp và hướng dẫn tải app Trọ Tốt.
class InfoPageScreen extends StatefulWidget {
  final InfoPageType initialPage;
  final String? highlightedPlatform;

  const InfoPageScreen({
    super.key,
    required this.initialPage,
    this.highlightedPlatform,
  });

  @override
  State<InfoPageScreen> createState() => _InfoPageScreenState();
}

class _InfoPageScreenState extends State<InfoPageScreen> {
  late InfoPageType _activePage;

  // State cho form hỗ trợ khiếu nại ở trang Giải quyết tranh chấp
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  String _selectedTopic = 'Khiếu nại tin giả / sai giá phòng';
  String? _submittedTicketCode;

  @override
  void initState() {
    super.initState();
    _activePage = widget.initialPage;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _refCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _selectPage(InfoPageType type) {
    if (_activePage == type) return;
    setState(() {
      _activePage = type;
    });
  }

  Future<void> _copyText(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã sao chép $label: $value'),
        backgroundColor: const Color(0xFF00897B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _submitSupportTicket() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final code = 'TT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    setState(() {
      _submittedTicketCode = code;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã ghi nhận yêu cầu #$code. Bộ phận CSKH sẽ phản hồi qua ${_emailCtrl.text.trim()}.'),
        backgroundColor: const Color(0xFF00897B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = getInfoPageContent(_activePage);
    final isDesktop = MediaQuery.of(context).size.width >= 860;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A2E),
        elevation: 0.5,
        centerTitle: false,
        title: Row(
          children: [
            const AppLogo(size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Trọ Tốt • ${content.navTitle}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (route) => false,
            ),
            icon: const Icon(Icons.home_outlined, size: 18),
            label: const Text('Trang chủ'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sidebar điều hướng cố định bên trái
                    SizedBox(
                      width: 268,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 24, 12, 24),
                        child: _buildSidebar(),
                      ),
                    ),
                    // Nội dung chính bên phải
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(12, 24, 20, 40),
                        child: _buildContentColumn(content),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMobileNavStrip(),
                      const SizedBox(height: 16),
                      _buildContentColumn(content),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              'DANH MỤC THÔNG TIN',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: Color(0xFF00897B),
              ),
            ),
          ),
          const SizedBox(height: 6),
          ...kTroTotInfoPages.map((page) {
            final selected = page.type == _activePage;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _selectPage(page.type),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF00897B).withAlpha(22)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        page.icon,
                        size: 18,
                        color: selected
                            ? const Color(0xFF00897B)
                            : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          page.navTitle,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF00897B)
                                : const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Color(0xFF00897B),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Divider(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cần hỗ trợ khẩn cấp?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Email: trotot@gmail.com\nKhoa CNTT – ĐH Thủy lợi',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileNavStrip() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kTroTotInfoPages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final page = kTroTotInfoPages[index];
          final selected = page.type == _activePage;
          return ChoiceChip(
            avatar: Icon(
              page.icon,
              size: 15,
              color: selected ? Colors.white : const Color(0xFF00897B),
            ),
            label: Text(page.navTitle),
            selected: selected,
            selectedColor: const Color(0xFF00897B),
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : const Color(0xFF1A1A2E),
            ),
            side: BorderSide(
              color: selected ? const Color(0xFF00897B) : Colors.grey.shade300,
            ),
            onSelected: (_) => _selectPage(page.type),
          );
        },
      ),
    );
  }

  Widget _buildContentColumn(InfoPageContent content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header banner
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00695C), Color(0xFF00897B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00897B).withAlpha(55),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(content.icon, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      content.effectiveDate,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                content.pageTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content.subtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.white.withAlpha(230),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Main card with sections
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...content.sections.map(_buildSectionBlock),

              if (_activePage == InfoPageType.about) ...[
                const Divider(height: 32),
                _buildAboutHighlightsAndMap(),
              ] else if (_activePage == InfoPageType.regulations) ...[
                const SizedBox(height: 8),
                _buildVipPackageTable(),
              ] else if (_activePage == InfoPageType.dispute) ...[
                const Divider(height: 32),
                _buildDisputeSupportSection(),
              ] else if (_activePage == InfoPageType.downloadApp) ...[
                const SizedBox(height: 8),
                _buildDownloadSection(),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Bottom contact card
        _buildBottomContactCard(),
      ],
    );
  }

  Widget _buildSectionBlock(InfoSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          if (section.body.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              section.body,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
                height: 1.6,
              ),
            ),
          ],
          if (section.bullets.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...section.bullets.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: Color(0xFF00897B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b,
                        style: TextStyle(
                          fontSize: 13.8,
                          color: Colors.grey.shade800,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAboutHighlightsAndMap() {
    const highlights = [
      (Icons.auto_awesome_rounded, 'Trợ lý AI RAG', 'Tìm phòng theo ngôn ngữ tự nhiên từ dữ liệu thật'),
      (Icons.map_outlined, 'Bản đồ Google Maps', 'Xem vị trí & mở chỉ đường trên từng bài đăng'),
      (Icons.chat_outlined, 'Chat 1-1 trực tiếp', 'Nhắn tin ngay với chủ trọ, đếm tin chưa đọc'),
      (Icons.shield_outlined, 'Kiểm duyệt 2 lớp', 'Duyệt tin Admin & tự ẩn sau 5 báo cáo vi phạm'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final itemWidth = constraints.maxWidth >= 520
                ? (constraints.maxWidth - gap) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: highlights.map((item) {
                return Container(
                  width: itemWidth,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$1, color: const Color(0xFF00897B), size: 22),
                      const SizedBox(height: 8),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.4),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        const Text(
          'Vị trí trụ sở phát triển (Đại học Thủy lợi)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 10),
        const RoomGoogleMapCard(
          address: '175 Tây Sơn',
          district: 'Đống Đa',
        ),
      ],
    );
  }

  Widget _buildVipPackageTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFE0F2F1)),
            border: TableBorder.all(color: Colors.grey.shade300),
            columns: const [
              DataColumn(label: Text('Tên gói', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Phí dịch vụ', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Thời hạn', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Mức ưu tiên', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: const [
              DataRow(cells: [
                DataCell(Text('Gói Đồng')),
                DataCell(Text('15.000đ')),
                DataCell(Text('7 ngày')),
                DataCell(Text('Ưu tiên mức 1 + Huy hiệu Đồng')),
              ]),
              DataRow(cells: [
                DataCell(Text('Gói Bạc')),
                DataCell(Text('39.000đ')),
                DataCell(Text('15 ngày')),
                DataCell(Text('Ưu tiên mức 2 + Huy hiệu Bạc')),
              ]),
              DataRow(cells: [
                DataCell(Text('Gói Vàng')),
                DataCell(Text('69.000đ')),
                DataCell(Text('30 ngày')),
                DataCell(Text('Đứng đầu trang chủ + Viền Vàng nổi bật')),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/packages'),
          style: AppButtonStyle.primary(),
          icon: const Icon(Icons.bolt_rounded, size: 18),
          label: const Text('Xem bảng giá & Nâng cấp gói VIP'),
        ),
      ],
    );
  }

  Widget _buildDisputeSupportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cảnh báo chống lừa đảo cọc trọ
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Text(
                    '4 nguyên tắc vàng tránh lừa đảo đặt cọc phòng trọ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                '• Tuyệt đối KHÔNG chuyển tiền giữ chỗ hoặc đặt cọc trước khi xem phòng trực tiếp.\n'
                '• Kiểm tra CCCD của chủ nhà và giấy tờ quyền cho thuê / hợp đồng ủy quyền.\n'
                '• Ghi rõ giá phòng, tiền cọc, chỉ số điện nước ban đầu và điều kiện hoàn cọc vào hợp đồng.\n'
                '• Nếu phát hiện dấu hiệu đòi cọc gấp bất thường, hãy bấm nút "Báo cáo" trên bài đăng ngay.',
                style: TextStyle(fontSize: 13, height: 1.55, color: Color(0xFF3E2723)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text(
          '3. Gửi yêu cầu hỗ trợ / khiếu nại trực tuyến',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 12),

        if (_submittedTicketCode != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF66BB6A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✅ Đã tiếp nhận phản ánh #$_submittedTicketCode',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Email liên hệ: ${_emailCtrl.text.trim()} • Chủ đề: $_selectedTopic\nBộ phận CSKH Trọ Tốt sẽ kiểm tra và phản hồi sớm nhất.',
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _submittedTicketCode = null;
                      _detailsCtrl.clear();
                      _refCtrl.clear();
                    });
                  },
                  child: const Text('Gửi yêu cầu khác'),
                ),
              ],
            ),
          )
        else
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedTopic,
                  decoration: const InputDecoration(
                    labelText: 'Nhóm vấn đề cần hỗ trợ',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Khiếu nại tin giả / sai giá phòng',
                      child: Text('Khiếu nại tin giả / sai giá phòng'),
                    ),
                    DropdownMenuItem(
                      value: 'Đối soát thanh toán gói VIP MoMo',
                      child: Text('Đối soát thanh toán gói VIP MoMo'),
                    ),
                    DropdownMenuItem(
                      value: 'Tranh chấp đặt lịch / cọc phòng',
                      child: Text('Tranh chấp đặt lịch / cọc phòng'),
                    ),
                    DropdownMenuItem(
                      value: 'Khác',
                      child: Text('Khác'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedTopic = val);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email hoặc SĐT của bạn *',
                    hintText: 'VD: nguyenvana@gmail.com hoặc 0912345678',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (val) => (val == null || val.trim().length < 5)
                      ? 'Vui lòng nhập email hoặc SĐT liên hệ hợp lệ'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _refCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Mã tin đăng / Mã đơn hàng MoMo (nếu có)',
                    hintText: 'VD: #10KLU8Z8 hoặc ORD_1732...',
                    prefixIcon: Icon(Icons.tag_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detailsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Nội dung chi tiết *',
                    hintText: 'Mô tả sự việc bạn gặp phải...',
                    alignLabelWithHint: true,
                  ),
                  validator: (val) => (val == null || val.trim().length < 10)
                      ? 'Vui lòng mô tả chi tiết tối thiểu 10 ký tự'
                      : null,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _submitSupportTicket,
                      style: AppButtonStyle.primary(),
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: const Text('Gửi yêu cầu hỗ trợ'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/chats'),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                      label: const Text('Mở hộp thư Chat 1-1'),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDownloadSection() {
    final highlight = widget.highlightedPlatform;

    Widget buildPlatformCard({
      required String id,
      required IconData icon,
      required String title,
      required String badge,
      required String description,
      required String actionLabel,
      required VoidCallback onPressed,
    }) {
      final isHighlighted = highlight == id;
      return Container(
        padding: const EdgeInsets.all(18),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isHighlighted ? const Color(0xFF00897B).withAlpha(12) : const Color(0xFFF8FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isHighlighted ? const Color(0xFF00897B) : Colors.grey.shade200,
            width: isHighlighted ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withAlpha(22),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF00897B), size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00897B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onPressed,
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(actionLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildPlatformCard(
          id: 'android',
          icon: Icons.android_rounded,
          title: 'Android (APK Release qua GitHub Actions)',
          badge: 'Khả dụng',
          description:
              'File cài đặt app-release.apk được build tự động trên mỗi commit từ GitHub Actions CI/CD. Tải gói trotot-release-apk trong mục Actions Artifacts để cài đặt trên Android.',
          actionLabel: 'Mở GitHub Actions tải APK',
          onPressed: () =>
              _launchExternal('https://github.com/tranducco/room_finder_app/actions'),
        ),
        buildPlatformCard(
          id: 'ios',
          icon: Icons.apple_rounded,
          title: 'iOS / iPadOS (Web App PWA trên Safari)',
          badge: 'Cài đặt qua Safari',
          description:
              'Do bản đồ án chưa phát hành lên Apple App Store thương mại, người dùng iPhone/iPad mở phongtro-ai.web.app bằng Safari → nhấn biểu tượng Chia sẻ (Share) → chọn "Thêm vào MH chính" (Add to Home Screen) để dùng toàn màn hình như app gốc.',
          actionLabel: 'Sao chép link Web App (phongtro-ai.web.app)',
          onPressed: () =>
              _copyText('https://phongtro-ai.web.app', 'địa chỉ Web App'),
        ),
        buildPlatformCard(
          id: 'web',
          icon: Icons.language_rounded,
          title: 'Web Desktop & Chrome PWA',
          badge: 'Live Production',
          description:
              'Truy cập trực tiếp không cần cài đặt tại https://phongtro-ai.web.app hoặc bấm nút "Cài đặt Trọ Tốt" trên thanh địa chỉ Chrome để ghim thành ứng dụng Desktop.',
          actionLabel: 'Mở phongtro-ai.web.app',
          onPressed: () => _launchExternal('https://phongtro-ai.web.app'),
        ),
      ],
    );
  }

  Widget _buildBottomContactCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ban quản trị & Chăm sóc khách hàng Trọ Tốt',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Khoa CNTT – Trường Đại học Thủy lợi, 175 Tây Sơn, Đống Đa, Hà Nội',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _copyText('175 Tây Sơn, Đống Đa, Hà Nội', 'địa chỉ'),
                icon: const Icon(Icons.location_on_outlined, size: 16),
                label: const Text('175 Tây Sơn, Hà Nội'),
              ),
              ElevatedButton.icon(
                onPressed: () => _copyText('trotot@gmail.com', 'email hỗ trợ'),
                style: AppButtonStyle.primary(),
                icon: const Icon(Icons.email_outlined, size: 16),
                label: const Text('trotot@gmail.com'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
