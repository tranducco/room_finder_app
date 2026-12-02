import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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

  const ChatDetailPane({
    super.key,
    required this.conversation,
    this.currentUserId,
    this.chatService,
    this.roomService,
    this.showBackButton = false,
  });

  @override
  State<ChatDetailPane> createState() => _ChatDetailPaneState();
}

class _ChatDetailPaneState extends State<ChatDetailPane> {
  late final DirectChatService _chatService;
  late final RoomService _roomService;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSending = false;
  bool _isOpeningRoom = false;
  int _lastMessageCount = 0;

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
    if (cleanText.isEmpty || _isSending) return;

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
    setState(() => _isSending = true);

    try {
      await _chatService.sendMessage(
        conversation: widget.conversation,
        senderId: uid,
        senderName: user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!
            : senderName,
        text: cleanText,
      );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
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

                final messages = snapshot.data ?? [];
                if (messages.length != _lastMessageCount) {
                  _lastMessageCount = messages.length;
                  _scrollToBottom();
                  _markConversationAsRead();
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
                        Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Container(
                              margin: EdgeInsets.only(
                                bottom: 8,
                                left: isMe ? 48 : 0,
                                right: isMe ? 0 : 48,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? const Color(0xFF00897B)
                                    : Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                                  bottomRight: Radius.circular(isMe ? 4 : 16),
                                ),
                                border: isMe
                                    ? null
                                    : Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(10),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: isMe
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.text,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: isMe
                                          ? Colors.white
                                          : const Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('HH:mm').format(msgTime),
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
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),

        // 4. Message composer
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    minLines: 1,
                    maxLines: 4,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Nhập tin nhắn cho $partnerName...',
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
        ),
      ],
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
