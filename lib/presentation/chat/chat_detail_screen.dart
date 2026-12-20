import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../data/direct_chat_service.dart';
import '../../data/room_service.dart';
import '../../domain/models/direct_chat.dart';
import '../widgets/app_image.dart';

/// Khung chi tiết hội thoại 1-1 có thể nhúng trực tiếp (Desktop split-pane)
/// hoặc bọc trong [ChatDetailScreen] (Mobile / điều hướng trực tiếp).
class ChatDetailPane extends StatefulWidget {
  final DirectChatConversation conversation;
  final String? currentUserId;
  final DirectChatService? chatService;
  final RoomService? roomService;
  final bool showBackButton;
  final VoidCallback? onConversationDeleted;

  const ChatDetailPane({
    super.key,
    required this.conversation,
    this.currentUserId,
    this.chatService,
    this.roomService,
    this.showBackButton = false,
    this.onConversationDeleted,
  });

  @override
  State<ChatDetailPane> createState() => _ChatDetailPaneState();
}

class _ChatDetailPaneState extends State<ChatDetailPane> {
  late final DirectChatService _chatService;
  late final RoomService _roomService;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isSending = false;
  bool _isPickingImage = false;
  bool _isOpeningRoom = false;
  bool _isDeletingConversation = false;
  bool _showEmojiPicker = false;
  int _selectedEmojiCategory = 0;
  String? _pendingImageDataUri;
  int _lastMessageCount = 0;
  final Set<String> _deletingMessageIds = {};

  static const int _maxEncodedImageChars = 650000;

  static const List<({String label, List<String> emojis})> _emojiCategories = [
    (
      label: 'Cảm xúc',
      emojis: [
        '😊', '😄', '😁', '😂', '🤣', '🥰', '😍', '🤩',
        '😘', '😉', '😌', '🙂', '🤗', '🤔', '😅', '😬',
        '😢', '😭', '😮', '😱', '😤', '🙏', '❤️', '🧡',
      ],
    ),
    (
      label: 'Cử chỉ',
      emojis: [
        '👍', '👎', '👌', '✌️', '🤞', '🤝', '👏', '🙌',
        '💪', '👋', '🤙', '☝️', '👉', '👇', '🫶', '🫡',
        '🎉', '✨', '🔥', '💯', '⭐', '✅', '❌', '❗',
      ],
    ),
    (
      label: 'Phòng trọ',
      emojis: [
        '🏠', '🏢', '🛏️', '🛋️', '🚿', '🚽', '🪟', '🚪',
        '🔑', '❄️', '💡', '⚡', '💧', '📶', '🧺', '🧊',
        '🏍️', '🚗', '📍', '🗺️', '📅', '⏰', '💰', '📝',
      ],
    ),
  ];

  static const List<String> _quickInquiries = [
    'Phòng này còn trống không ạ?',
    'Giá điện, nước tính thế nào ạ?',
    'Em muốn hẹn lịch xem phòng hôm nay được không ạ?',
    'Phòng có giờ giấc tự do không ạ?',
  ];

  @override
  void initState() {
    super.initState();
    _chatService = widget.chatService ?? DirectChatService();
    _roomService = widget.roomService ?? RoomService();
    _markConversationAsRead();
  }

  @override
  void didUpdateWidget(covariant ChatDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversation.chatId != widget.conversation.chatId) {
      _lastMessageCount = 0;
      _markConversationAsRead();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String get _uid =>
      widget.currentUserId ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _markConversationAsRead() async {
    final uid = _uid;
    if (uid.isEmpty) return;
    await _chatService.markAsRead(
      chatId: widget.conversation.chatId,
      userId: uid,
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String rawText) async {
    final cleanText = rawText.trim();
    final pendingImage = _pendingImageDataUri;
    if ((cleanText.isEmpty && (pendingImage == null || pendingImage.isEmpty)) ||
        _isSending) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    final uid = widget.currentUserId ?? user?.uid ?? '';
    if (uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để gửi tin nhắn.')),
      );
      return;
    }

    final senderName = widget.conversation.isTenant(uid)
        ? widget.conversation.tenantName
        : widget.conversation.ownerName;

    _textController.clear();
    setState(() {
      _isSending = true;
      _pendingImageDataUri = null;
      _showEmojiPicker = false;
    });

    try {
      await _chatService.sendMessage(
        conversation: widget.conversation,
        senderId: uid,
        senderName: user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!
            : senderName,
        text: cleanText,
        imageUrl: pendingImage,
      );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        if (pendingImage != null) {
          setState(() => _pendingImageDataUri = pendingImage);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể gửi tin nhắn: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _pickImageToSend() async {
    if (_isPickingImage || _isSending) return;
    setState(() => _isPickingImage = true);

    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final rawBytes = await picked.readAsBytes();
      if (rawBytes.isEmpty) return;

      String? dataUri;
      for (final width in const [640, 480, 360]) {
        final compressed = await AppImage.compressImage(
          rawBytes,
          targetWidth: width,
        );
        final encoded = base64Encode(compressed);
        final candidate = 'data:image/png;base64,$encoded';
        if (candidate.length <= _maxEncodedImageChars) {
          dataUri = candidate;
          break;
        }
      }

      if (dataUri == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ảnh quá lớn, vui lòng chọn ảnh có dung lượng nhỏ hơn.'),
          ),
        );
        return;
      }

      if (mounted) {
        setState(() {
          _pendingImageDataUri = dataUri;
          _showEmojiPicker = false;
        });
        _inputFocusNode.requestFocus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể chọn ảnh: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _insertEmoji(String emoji) {
    final text = _textController.text;
    final selection = _textController.selection;
    final start = selection.isValid && selection.start >= 0
        ? selection.start
        : text.length;
    final end = selection.isValid && selection.end >= 0
        ? selection.end
        : text.length;
    final updated = text.replaceRange(start, end, emoji);
    _textController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
  }

  void _showFullScreenImage(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRoomDetail() async {
    if (_isOpeningRoom || widget.conversation.roomId.isEmpty) return;
    setState(() => _isOpeningRoom = true);
    try {
      final room = await _roomService.getRoomById(widget.conversation.roomId);
      if (!mounted) return;
      if (room == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bài đăng này hiện không còn khả dụng.')),
        );
        return;
      }
      Navigator.pushNamed(context, '/room-detail', arguments: room);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở chi tiết phòng: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningRoom = false);
    }
  }

  Future<void> _confirmAndDeleteConversation() async {
    final uid = _uid;
    if (uid.isEmpty || _isDeletingConversation) return;
    final partnerName = widget.conversation.otherUserName(uid);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xóa cuộc trò chuyện?',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Toàn bộ lịch sử trò chuyện với $partnerName về phòng này sẽ bị xóa khỏi danh sách của bạn. Nếu nhắn tin lại sau này, hội thoại sẽ bắt đầu mới.',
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

    setState(() => _isDeletingConversation = true);
    try {
      await _chatService.deleteConversationForMe(
        chatId: widget.conversation.chatId,
        userId: uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa cuộc trò chuyện.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      if (widget.onConversationDeleted != null) {
        widget.onConversationDeleted!();
      } else if (widget.showBackButton && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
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
      if (mounted) setState(() => _isDeletingConversation = false);
    }
  }

  Future<void> _deleteMessageForEveryone(DirectChatMessage msg) async {
    final uid = _uid;
    if (uid.isEmpty || _deletingMessageIds.contains(msg.messageId)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Xóa tin nhắn với mọi người?',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Tin nhắn này sẽ bị xóa vĩnh viễn khỏi cuộc trò chuyện ở cả hai phía và không thể khôi phục.',
          style: TextStyle(fontSize: 13.5, height: 1.45),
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
            child: const Text('Xóa vĩnh viễn'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingMessageIds.add(msg.messageId));
    try {
      await _chatService.deleteMessageForEveryone(
        conversation: widget.conversation,
        message: msg,
        requesterId: uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa tin nhắn khỏi cuộc trò chuyện.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể xóa tin nhắn: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingMessageIds.remove(msg.messageId));
      }
    }
  }

  Future<void> _deleteMessageForMe(DirectChatMessage msg) async {
    final uid = _uid;
    if (uid.isEmpty || _deletingMessageIds.contains(msg.messageId)) return;

    setState(() => _deletingMessageIds.add(msg.messageId));
    try {
      await _chatService.deleteMessageForMe(
        chatId: widget.conversation.chatId,
        messageId: msg.messageId,
        userId: uid,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa tin nhắn ở phía bạn.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể ẩn tin nhắn: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingMessageIds.remove(msg.messageId));
      }
    }
  }

  void _showMessageActions(DirectChatMessage msg, {required bool isMe}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (msg.text.trim().isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.copy_rounded,
                    color: Color(0xFF00897B),
                  ),
                  title: const Text(
                    'Sao chép nội dung',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Clipboard.setData(ClipboardData(text: msg.text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã sao chép nội dung tin nhắn.'),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              if (isMe)
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_rounded,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Xóa với mọi người',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.redAccent,
                    ),
                  ),
                  subtitle: const Text(
                    'Xóa vĩnh viễn tin nhắn ở cả hai phía',
                    style: TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _deleteMessageForEveryone(msg);
                  },
                ),
              ListTile(
                leading: Icon(
                  Icons.visibility_off_outlined,
                  color: Colors.grey.shade700,
                ),
                title: const Text(
                  'Xóa ở phía tôi',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: const Text(
                  'Chỉ ẩn tin nhắn trên thiết bị/tài khoản của bạn',
                  style: TextStyle(fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteMessageForMe(msg);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateHeader(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(msgDay).inDays;
    if (diff == 0) return 'Hôm nay';
    if (diff == 1) return 'Hôm qua';
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  String _formatPriceText(double price) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    return '${formatter.format(price)}/tháng';
  }

  @override
  Widget build(BuildContext context) {
    final conv = widget.conversation;
    final uid = _uid;
    final partnerName = conv.otherUserName(uid);
    final partnerAvatar = conv.otherUserAvatar(uid);
    final roleLabel = conv.otherUserRoleLabel(uid);

    return Column(
      children: [
        // 1. Partner header bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              if (widget.showBackButton)
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF00897B).withAlpha(25),
                child: ClipOval(
                  child: partnerAvatar.isNotEmpty
                      ? AppImage(
                          imageUrl: partnerAvatar,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorWidget: Center(
                            child: Text(
                              partnerName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF00897B),
                                fontWeight: FontWeight.bold,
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
                        Flexible(
                          child: Text(
                            partnerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: conv.isTenant(uid)
                                ? const Color(0xFFE0F2F1)
                                : const Color(0xFFE3F2FD),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            roleLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: conv.isTenant(uid)
                                  ? const Color(0xFF00796B)
                                  : const Color(0xFF1565C0),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Trao đổi trực tiếp về tin đăng phòng trọ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Xóa cuộc trò chuyện',
                onPressed: _isDeletingConversation
                    ? null
                    : _confirmAndDeleteConversation,
                icon: _isDeletingConversation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.redAccent,
                        ),
                      )
                    : Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.grey.shade600,
                        size: 21,
                      ),
              ),
            ],
          ),
        ),

        // 2. Pinned room context bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFB),
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: AppImage(
                    imageUrl: conv.roomImage,
                    fit: BoxFit.cover,
                    errorWidget: Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.home_work_outlined,
                        size: 20,
                        color: Colors.grey,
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
                    Text(
                      conv.roomTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      conv.roomDistrict.isNotEmpty
                          ? '${_formatPriceText(conv.roomPrice)} • ${conv.roomDistrict}'
                          : _formatPriceText(conv.roomPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00897B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _isOpeningRoom ? null : _openRoomDetail,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF00897B),
                  side: const BorderSide(color: Color(0xFF00897B)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isOpeningRoom
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Xem phòng'),
              ),
            ],
          ),
        ),

        // 3. Messages stream
        Expanded(
          child: Container(
            color: const Color(0xFFF5F7FA),
            child: StreamBuilder<List<DirectChatMessage>>(
              stream: _chatService.getMessagesStream(conv.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00897B)),
                  );
                }

                final rawMessages = snapshot.data ?? [];
                final clearedAt = conv.clearedAtFor(uid);
                final messages = rawMessages.where((m) {
                  if (m.isDeletedFor(uid)) return false;
                  if (clearedAt != null &&
                      m.createdAt != null &&
                      !m.createdAt!.isAfter(clearedAt)) {
                    return false;
                  }
                  return true;
                }).toList();
                if (messages.length != _lastMessageCount) {
                  final grew = messages.length > _lastMessageCount;
                  _lastMessageCount = messages.length;
                  if (grew) {
                    _scrollToBottom();
                    _markConversationAsRead();
                  }
                }

                if (messages.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00897B).withAlpha(20),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.forum_outlined,
                              color: Color(0xFF00897B),
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Bắt đầu trò chuyện với $partnerName',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Chọn câu hỏi nhanh bên dưới hoặc nhập tin nhắn của bạn:',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: _quickInquiries.map((q) {
                              return ActionChip(
                                backgroundColor: Colors.white,
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                label: Text(
                                  q,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                                onPressed: () => _sendMessage(q),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == uid;
                    final msgTime = msg.createdAt ?? DateTime.now();
                    final showDateDivider = index == 0 ||
                        _formatDateHeader(
                              messages[index - 1].createdAt ?? msgTime,
                            ) !=
                            _formatDateHeader(msgTime);

                    return Column(
                      children: [
                        if (showDateDivider)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _formatDateHeader(msgTime),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        _DirectChatMessageBubble(
                          message: msg,
                          isMe: isMe,
                          msgTime: msgTime,
                          isDeleting:
                              _deletingMessageIds.contains(msg.messageId),
                          onImageTap: msg.hasImage
                              ? () => _showFullScreenImage(msg.imageUrl)
                              : null,
                          onOpenActions: () =>
                              _showMessageActions(msg, isMe: isMe),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),

        // 4. Message composer (+ pending image preview + emoji picker)
        SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_pendingImageDataUri != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    color: const Color(0xFFF8FAFB),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: AppImage(
                                imageUrl: _pendingImageDataUri!,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: -6,
                              right: -6,
                              child: GestureDetector(
                                onTap: () => setState(
                                  () => _pendingImageDataUri = null,
                                ),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1A1A2E),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ảnh đã sẵn sàng gửi (có thể nhập thêm chú thích)',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Gửi ảnh',
                        onPressed:
                            (_isPickingImage || _isSending) ? null : _pickImageToSend,
                        icon: _isPickingImage
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF00897B),
                                ),
                              )
                            : const Icon(
                                Icons.image_outlined,
                                color: Color(0xFF00897B),
                                size: 23,
                              ),
                      ),
                      IconButton(
                        tooltip: 'Chèn biểu tượng cảm xúc',
                        onPressed: () {
                          setState(() => _showEmojiPicker = !_showEmojiPicker);
                        },
                        icon: Icon(
                          _showEmojiPicker
                              ? Icons.keyboard_outlined
                              : Icons.sentiment_satisfied_alt_outlined,
                          color: _showEmojiPicker
                              ? const Color(0xFF00695C)
                              : const Color(0xFF00897B),
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          focusNode: _inputFocusNode,
                          textInputAction: TextInputAction.send,
                          minLines: 1,
                          maxLines: 4,
                          onTap: () {
                            if (_showEmojiPicker) {
                              setState(() => _showEmojiPicker = false);
                            }
                          },
                          onSubmitted: _sendMessage,
                          decoration: InputDecoration(
                            hintText: _pendingImageDataUri != null
                                ? 'Thêm chú thích cho ảnh...'
                                : 'Nhập tin nhắn cho $partnerName...',
                            hintStyle: TextStyle(
                              fontSize: 13.5,
                              color: Colors.grey.shade500,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF5F7FA),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: const Color(0xFF00897B),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _isSending
                              ? null
                              : () => _sendMessage(_textController.text),
                          child: Padding(
                            padding: const EdgeInsets.all(11),
                            child: _isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showEmojiPicker)
                  Container(
                    height: 210,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFB),
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            children: List.generate(_emojiCategories.length, (i) {
                              final selected = _selectedEmojiCategory == i;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(_emojiCategories[i].label),
                                  selected: selected,
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  selectedColor:
                                      const Color(0xFF00897B).withAlpha(28),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: selected
                                        ? const Color(0xFF00796B)
                                        : Colors.grey.shade700,
                                  ),
                                  onSelected: (_) => setState(
                                    () => _selectedEmojiCategory = i,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 46,
                              mainAxisSpacing: 4,
                              crossAxisSpacing: 4,
                            ),
                            itemCount: _emojiCategories[_selectedEmojiCategory]
                                .emojis
                                .length,
                            itemBuilder: (_, idx) {
                              final emoji =
                                  _emojiCategories[_selectedEmojiCategory]
                                      .emojis[idx];
                              return InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => _insertEmoji(emoji),
                                child: Center(
                                  child: Text(
                                    emoji,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bong bóng tin nhắn 1-1 hỗ trợ nhấn giữ (Mobile) hoặc nút xóa/tùy chọn khi di chuột (Desktop).
class _DirectChatMessageBubble extends StatefulWidget {
  final DirectChatMessage message;
  final bool isMe;
  final DateTime msgTime;
  final bool isDeleting;
  final VoidCallback? onImageTap;
  final VoidCallback onOpenActions;

  const _DirectChatMessageBubble({
    required this.message,
    required this.isMe,
    required this.msgTime,
    required this.isDeleting,
    required this.onImageTap,
    required this.onOpenActions,
  });

  @override
  State<_DirectChatMessageBubble> createState() =>
      _DirectChatMessageBubbleState();
}

class _DirectChatMessageBubbleState extends State<_DirectChatMessageBubble> {
  bool _hovered = false;

  Widget _buildActionButton() {
    if (widget.isDeleting) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6),
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.8,
            color: Color(0xFF00897B),
          ),
        ),
      );
    }
    return AnimatedOpacity(
      opacity: _hovered ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 140),
      child: IgnorePointer(
        ignoring: !_hovered,
        child: Tooltip(
          message: 'Tùy chọn / Xóa tin nhắn',
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onOpenActions,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    final isMe = widget.isMe;

    final bubble = GestureDetector(
      onLongPress: widget.isDeleting ? null : widget.onOpenActions,
      child: Opacity(
        opacity: widget.isDeleting ? 0.5 : 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFF00897B) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              border: isMe ? null : Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (msg.hasImage) ...[
                  GestureDetector(
                    onTap: widget.onImageTap,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 260,
                          maxHeight: 260,
                        ),
                        child: AppImage(
                          imageUrl: msg.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  if (msg.text.isNotEmpty) const SizedBox(height: 8),
                ],
                if (msg.text.isNotEmpty)
                  Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: isMe ? Colors.white : const Color(0xFF1A1A2E),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('HH:mm').format(widget.msgTime),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isMe
                        ? Colors.white.withAlpha(200)
                        : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: 8,
          left: isMe ? 16 : 0,
          right: isMe ? 0 : 16,
        ),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: isMe
              ? [
                  _buildActionButton(),
                  const SizedBox(width: 4),
                  Flexible(child: bubble),
                ]
              : [
                  Flexible(child: bubble),
                  const SizedBox(width: 4),
                  _buildActionButton(),
                ],
        ),
      ),
    );
  }
}

/// Màn hình chi tiết cuộc trò chuyện 1-1 trên Mobile / khi điều hướng bằng route.
class ChatDetailScreen extends StatelessWidget {
  final DirectChatConversation conversation;

  const ChatDetailScreen({
    super.key,
    required this.conversation,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ChatDetailPane(
              conversation: conversation,
              showBackButton: true,
            ),
          ),
        ),
      ),
    );
  }
}
