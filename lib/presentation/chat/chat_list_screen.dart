import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/direct_chat_service.dart';
import '../../domain/models/direct_chat.dart';
import '../home/widgets/desktop_header.dart';
import '../widgets/app_back_button.dart';
import '../widgets/app_button_style.dart';
import '../widgets/app_image.dart';
import 'chat_detail_screen.dart';

enum _ChatFilter { all, unread, renting, owning }

/// Màn hình danh sách tin nhắn 1-1 giữa Người thuê và Chủ trọ.
/// Trên Web/Desktop (>= 900px) hiển thị 2 cột Split View; trên Mobile hiển thị danh sách.
class ChatListScreen extends StatefulWidget {
  final String? currentUserId;
  final DirectChatService? chatService;
  final String? initialSelectedChatId;

  const ChatListScreen({
    super.key,
    this.currentUserId,
    this.chatService,
    this.initialSelectedChatId,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final DirectChatService? _lazyService;

  _ChatFilter _selectedFilter = _ChatFilter.all;
  String? _selectedChatId;
  final Set<String> _deletingChatIds = {};

  @override
  void initState() {
    super.initState();
    _lazyService = widget.chatService;
    _selectedChatId = widget.initialSelectedChatId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? get _uid {
    if (widget.currentUserId != null) {
      return widget.currentUserId!.isEmpty ? null : widget.currentUserId;
    }
    return FirebaseAuth.instance.currentUser?.uid;
  }

  DirectChatService get _service => _lazyService ?? DirectChatService();

  List<DirectChatConversation> _filterConversations(
    List<DirectChatConversation> all,
    String uid,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    return all.where((c) {
      switch (_selectedFilter) {
        case _ChatFilter.unread:
          if (c.unreadCountFor(uid) <= 0) return false;
          break;
        case _ChatFilter.renting:
          if (!c.isTenant(uid)) return false;
          break;
        case _ChatFilter.owning:
          if (c.isTenant(uid)) return false;
          break;
        case _ChatFilter.all:
          break;
      }

      if (query.isEmpty) return true;
      return c.otherUserName(uid).toLowerCase().contains(query) ||
          c.roomTitle.toLowerCase().contains(query) ||
          c.roomDistrict.toLowerCase().contains(query) ||
          c.lastMessage.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _confirmAndDeleteConversation(
    DirectChatConversation conv,
    String uid,
  ) async {
    if (_deletingChatIds.contains(conv.chatId)) return;
    final partnerName = conv.otherUserName(uid);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xóa cuộc trò chuyện?',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Cuộc trò chuyện với $partnerName về "${conv.roomTitle}" sẽ bị xóa khỏi danh sách của bạn. Nếu sau này nhắn tin lại, lịch sử cũ sẽ không hiển thị lại.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa hội thoại'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingChatIds.add(conv.chatId));
    try {
      await _service.deleteConversationForMe(
        chatId: conv.chatId,
        userId: uid,
      );
      if (!mounted) return;
      if (_selectedChatId == conv.chatId) {
        setState(() => _selectedChatId = null);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa cuộc trò chuyện.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể xóa cuộc trò chuyện: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingChatIds.remove(conv.chatId));
      }
    }
  }

  String _formatRelativeTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút';
    if (now.year == dt.year && now.month == dt.month && now.day == dt.day) {
      return DateFormat('HH:mm').format(dt);
    }
    return DateFormat('dd/MM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSplitView = screenWidth >= 900;
    final isDesktopHeader = screenWidth >= 850;

    final bodyContent = uid == null
        ? _buildGuestView(context)
        : StreamBuilder<List<DirectChatConversation>>(
            stream: _service.getUserConversationsStream(uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00897B)),
                );
              }

              final all = snapshot.data ?? [];
              final filtered = _filterConversations(all, uid);

              DirectChatConversation? selectedConv;
              if (isSplitView && filtered.isNotEmpty) {
                selectedConv = filtered.firstWhere(
                  (c) => c.chatId == _selectedChatId,
                  orElse: () => filtered.first,
                );
              }

              if (!isSplitView) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _buildListPane(
                      all: all,
                      filtered: filtered,
                      uid: uid,
                      isSplitView: false,
                      selectedChatId: null,
                    ),
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 370,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: Colors.grey.shade200),
                              ),
                            ),
                            child: _buildListPane(
                              all: all,
                              filtered: filtered,
                              uid: uid,
                              isSplitView: true,
                              selectedChatId: selectedConv?.chatId,
                            ),
                          ),
                        ),
                        Expanded(
                          child: selectedConv != null
                              ? ChatDetailPane(
                                  key: ValueKey(selectedConv.chatId),
                                  conversation: selectedConv,
                                  currentUserId: uid,
                                  chatService: _service,
                                  onConversationDeleted: () {
                                    if (mounted) {
                                      setState(() => _selectedChatId = null);
                                    }
                                  },
                                )
                              : _buildEmptyDetailPlaceholder(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: isDesktopHeader
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1A1A2E),
              elevation: 0.5,
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      size: 20, color: Color(0xFF00897B)),
                  SizedBox(width: 8),
                  Text(
                    'Tin nhắn trực tiếp',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
      body: isDesktopHeader
          ? Column(
              children: [
                const DesktopHeader(),
                Container(
                  color: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: const Row(
                    children: [
                      AppBackButton(),
                      SizedBox(width: 4),
                      Icon(Icons.chat_bubble_outline_rounded,
                          size: 19, color: Color(0xFF00897B)),
                      SizedBox(width: 8),
                      Text(
                        'Tin nhắn trực tiếp',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(28),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_rounded,
                size: 30,
                color: Color(0xFF00897B),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Đăng nhập để nhắn tin với Chủ trọ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hỏi thêm chi tiết phòng, thương lượng giá thuê và trao đổi lịch hẹn trực tiếp theo thời gian thực.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade600,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/login'),
                style: AppButtonStyle.primary(),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Đăng nhập ngay'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListPane({
    required List<DirectChatConversation> all,
    required List<DirectChatConversation> filtered,
    required String uid,
    required bool isSplitView,
    required String? selectedChatId,
  }) {
    final unreadTotal = all.fold<int>(0, (sum, c) => sum + c.unreadCountFor(uid));

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên người dùng, tên phòng...',
                    hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade500),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16),
                            onPressed: () => setState(() => _searchController.clear()),
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF5F7FA),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip(_ChatFilter.all, 'Tất cả (${all.length})'),
                    const SizedBox(width: 6),
                    _filterChip(_ChatFilter.unread, 'Chưa đọc ($unreadTotal)'),
                    const SizedBox(width: 6),
                    _filterChip(_ChatFilter.renting, 'Đi thuê'),
                    const SizedBox(width: 6),
                    _filterChip(_ChatFilter.owning, 'Cho thuê'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: all.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mark_chat_unread_outlined,
                          size: 46,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Chưa có cuộc trò chuyện nào',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mở bất kỳ phòng trọ nào và nhấn "Nhắn tin" để trao đổi trực tiếp với chủ trọ.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Không tìm thấy cuộc trò chuyện phù hợp.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, indent: 74),
                      itemBuilder: (context, index) {
                        final conv = filtered[index];
                        final isSelected =
                            isSplitView && conv.chatId == selectedChatId;
                        return _buildConversationTile(
                          conv: conv,
                          uid: uid,
                          isSelected: isSelected,
                          onTap: () {
                            if (isSplitView) {
                              setState(() => _selectedChatId = conv.chatId);
                            } else {
                              Navigator.pushNamed(
                                context,
                                '/chat-detail',
                                arguments: conv,
                              );
                            }
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _filterChip(_ChatFilter filter, String label) {
    final selected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: (_) => setState(() => _selectedFilter = filter),
      selectedColor: const Color(0xFF00897B).withAlpha(28),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        color: selected ? const Color(0xFF00897B) : Colors.grey.shade700,
      ),
      side: BorderSide(
        color: selected ? const Color(0xFF00897B) : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildConversationTile({
    required DirectChatConversation conv,
    required String uid,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final partnerName = conv.otherUserName(uid);
    final partnerAvatar = conv.otherUserAvatar(uid);
    final roleLabel = conv.otherUserRoleLabel(uid);
    final unread = conv.unreadCountFor(uid);
    final timeStr = _formatRelativeTime(conv.sortTimestamp);
    final isDeleting = _deletingChatIds.contains(conv.chatId);

    return Material(
      color: isSelected
          ? const Color(0xFF00897B).withAlpha(18)
          : Colors.white,
      child: InkWell(
        onTap: isDeleting ? null : onTap,
        onLongPress: isDeleting
            ? null
            : () => _confirmAndDeleteConversation(conv, uid),
        child: Opacity(
          opacity: isDeleting ? 0.5 : 1.0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF00897B).withAlpha(25),
                child: ClipOval(
                  child: partnerAvatar.isNotEmpty
                      ? AppImage(
                          imageUrl: partnerAvatar,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorWidget: Center(
                            child: Text(
                              partnerName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF00897B),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            partnerName[0].toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF00897B),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  partnerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: unread > 0
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: const Color(0xFF1A1A2E),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: conv.isTenant(uid)
                                      ? const Color(0xFFE0F2F1)
                                      : const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  roleLabel,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: conv.isTenant(uid)
                                        ? const Color(0xFF00796B)
                                        : const Color(0xFF1565C0),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          timeStr,
                          style: TextStyle(
                            fontSize: 11,
                            color: unread > 0
                                ? const Color(0xFF00897B)
                                : Colors.grey.shade500,
                            fontWeight: unread > 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      conv.roomTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF00897B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conv.lastMessage.isNotEmpty
                                ? (conv.lastSenderId == uid
                                    ? 'Bạn: ${conv.lastMessage}'
                                    : conv.lastMessage)
                                : 'Bắt đầu trao đổi về phòng trọ...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: unread > 0
                                  ? const Color(0xFF1A1A2E)
                                  : Colors.grey.shade600,
                              fontWeight: unread > 0
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00897B),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              isDeleting
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.redAccent,
                        ),
                      ),
                    )
                  : PopupMenuButton<String>(
                      tooltip: 'Tùy chọn hội thoại',
                      padding: EdgeInsets.zero,
                      iconSize: 19,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: Colors.grey.shade500,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (value) {
                        if (value == 'delete') {
                          _confirmAndDeleteConversation(conv, uid);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Xóa cuộc trò chuyện',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildEmptyDetailPlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.forum_outlined, size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Chọn một cuộc trò chuyện để bắt đầu nhắn tin',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
