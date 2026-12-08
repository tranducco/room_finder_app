import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/admin_service.dart';
import '../../../data/ai_rate_limit_service.dart';
import '../../../data/ai_service.dart';
import '../../../data/room_service.dart';
import '../../../domain/models/chat_message.dart';
import '../../../domain/models/chat_session.dart';
import '../../../domain/models/room.dart';
import '../../widgets/app_button_style.dart';
import '../../widgets/app_image.dart';
import 'chat_markdown_content.dart';

class AiChatSheet extends StatefulWidget {
  const AiChatSheet({
    super.key,
    this.onClose,
    this.isFloatingPanel = false,
  });

  final VoidCallback? onClose;
  final bool isFloatingPanel;

  static OverlayEntry? _activeOverlayEntry;

  static void close() {
    _activeOverlayEntry?.remove();
    _activeOverlayEntry = null;
  }

  static Future<void> show(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (screenWidth >= 700) {
      if (_activeOverlayEntry != null) {
        close();
        return Future.value();
      }
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay != null) {
        late final OverlayEntry entry;
        entry = OverlayEntry(
          builder: (overlayContext) {
            final size = MediaQuery.sizeOf(overlayContext);
            final viewInsets = MediaQuery.viewInsetsOf(overlayContext);
            final panelWidth = (size.width - 32).clamp(320.0, 390.0);
            final panelHeight =
                (size.height - 40 - viewInsets.bottom).clamp(360.0, 520.0);

            return Positioned(
              right: 16,
              bottom: 16 + viewInsets.bottom,
              width: panelWidth,
              height: panelHeight,
              child: Material(
                color: Colors.transparent,
                elevation: 16,
                shadowColor: Colors.black38,
                borderRadius: BorderRadius.circular(16),
                child: AiChatSheet(
                  isFloatingPanel: true,
                  onClose: () {
                    if (_activeOverlayEntry == entry) {
                      close();
                    } else {
                      entry.remove();
                    }
                  },
                ),
              ),
            );
          },
        );
        _activeOverlayEntry = entry;
        overlay.insert(entry);
        return Future.value();
      }
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AiChatSheet(),
    );
  }

  @override
  State<AiChatSheet> createState() => _AiChatSheetState();
}

class _AiChatSheetState extends State<AiChatSheet> {
  AiService? _aiServiceInstance;
  AiService get _aiService => _aiServiceInstance ??= AiService();
  RoomService? _roomServiceInstance;
  RoomService get _roomService => _roomServiceInstance ??= RoomService();
  AdminService? _adminServiceInstance;
  AdminService get _adminService => _adminServiceInstance ??= AdminService();

  User? _safeCurrentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _welcomeScrollController = ScrollController();
  final ScrollController _historyScrollController = ScrollController();

  String? _currentSessionId;
  static const String _botName = 'Trợ lý Trọ Tốt';
  List<Map<String, dynamic>> _faqs = [];

  bool _isSending = false;
  bool _showSessionHistory = false;
  final Map<String, Room?> _roomCache = {};

  Stream<List<ChatMessage>>? _messagesStream;
  String? _messagesStreamSessionId;
  Stream<List<ChatSession>>? _sessionsStream;
  String? _sessionsStreamUserId;

  @override
  void initState() {
    super.initState();
    _loadBotConfig();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _welcomeScrollController.dispose();
    _historyScrollController.dispose();
    super.dispose();
  }

  void _closeSheet() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.maybePop(context);
    }
  }

  Widget _wrapWithScrollbar({
    required ScrollController controller,
    required Widget child,
  }) {
    return Scrollbar(
      controller: controller,
      thumbVisibility: true,
      trackVisibility: true,
      interactive: true,
      thickness: 8,
      radius: const Radius.circular(4),
      child: child,
    );
  }

  Future<void> _loadBotConfig() async {
    try {
      final config = await _adminService.getAiKnowledge();
      if (mounted) {
        setState(() {
          _faqs = List<Map<String, dynamic>>.from(
            (config['faqs'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
          );
        });
      }
    } catch (_) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Stream<List<ChatSession>> _getSessionsStream(String userId) {
    if (_sessionsStream == null || _sessionsStreamUserId != userId) {
      _sessionsStreamUserId = userId;
      _sessionsStream = _aiService.getUserSessionsStream(userId);
    }
    return _sessionsStream!;
  }

  Stream<List<ChatMessage>> _getMessagesStream(String sessionId) {
    if (_messagesStream == null || _messagesStreamSessionId != sessionId) {
      _messagesStreamSessionId = sessionId;
      _messagesStream = _aiService.getMessagesStream(sessionId);
    }
    return _messagesStream!;
  }

  void _selectSession(String? sessionId) {
    setState(() {
      _currentSessionId = sessionId;
      _showSessionHistory = false;
      if (sessionId == null) {
        _messagesStream = null;
        _messagesStreamSessionId = null;
      } else if (_messagesStreamSessionId != sessionId) {
        _messagesStreamSessionId = sessionId;
        _messagesStream = _aiService.getMessagesStream(sessionId);
      }
    });
    if (sessionId != null) {
      _scrollToBottom();
    }
  }

  void _retryMessagesStream() {
    final sessionId = _currentSessionId;
    if (sessionId == null) return;
    setState(() {
      _messagesStreamSessionId = sessionId;
      _messagesStream = _aiService.getMessagesStream(sessionId);
    });
  }

  void _retrySessionsStream(String userId) {
    setState(() {
      _sessionsStreamUserId = userId;
      _sessionsStream = _aiService.getUserSessionsStream(userId);
    });
  }

  Future<void> _sendMessage(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty || _isSending) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để sử dụng Chatbot AI!')),
      );
      return;
    }

    final hadExistingSession = (_currentSessionId ?? '').isNotEmpty;
    var sessionCreatedDuringSend = false;

    _textController.clear();
    setState(() {
      _showSessionHistory = false;
      _isSending = true;
    });
    _scrollToBottom();

    try {
      await _aiService.sendMessageWithSession(
        sessionId: _currentSessionId,
        userId: user.uid,
        userMessage: cleanText,
        onSessionCreated: (newSessionId) {
          sessionCreatedDuringSend = true;
          if (mounted) {
            _selectSession(newSessionId);
          }
        },
      );

      _scrollToBottom();
    } on RateLimitExceededException catch (e) {
      if (!hadExistingSession && !sessionCreatedDuringSend && _textController.text.isEmpty) {
        _textController.text = cleanText;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFD97706),
            content: Row(
              children: [
                const Icon(Icons.speed_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text(e.message)),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (!hadExistingSession && !sessionCreatedDuringSend && _textController.text.isEmpty) {
        _textController.text = cleanText;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể gửi tin nhắn: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
        _scrollToBottom();
      }
    }
  }

  Future<Room?> _getRoomCached(String roomId) async {
    if (_roomCache.containsKey(roomId)) {
      return _roomCache[roomId];
    }
    final room = await _roomService.getRoomById(roomId);
    _roomCache[roomId] = room;
    return room;
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final user = _safeCurrentUser();
    final isFloating = widget.isFloatingPanel;

    final content = Column(
      children: [
        // 1. Header
        _buildHeader(user),

        // 2. Body (Sessions History OR Active Chat Messages)
        Expanded(
          child: _showSessionHistory
              ? _buildSessionHistoryList(user)
              : _buildChatBody(user),
        ),

        // 3. Typing indicator
        if (_isSending)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isFloating ? 14 : 20,
              vertical: 6,
            ),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF00897B),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$_botName đang suy nghĩ và tìm kiếm...',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

        // 4. Input Bar
        _buildInputBar(),
      ],
    );

    if (isFloating) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    return Container(
      height: mediaQuery.size.height * 0.88,
      margin: EdgeInsets.only(
        top: mediaQuery.padding.top + 20,
        bottom: mediaQuery.viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: content,
        ),
      ),
    );
  }

  Widget _buildHeader(User? user) {
    final isFloating = widget.isFloatingPanel;
    final avatarSize = isFloating ? 36.0 : 44.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isFloating ? 12 : 16,
        vertical: isFloating ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isFloating ? 16 : 24),
          topRight: Radius.circular(isFloating ? 16 : 24),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF00897B).withAlpha(40), width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: ClipOval(
              child: Image.asset(
                'assets/images/ai_bot.png',
                width: avatarSize,
                height: avatarSize,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.smart_toy_rounded,
                  color: Color(0xFF00897B),
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(width: isFloating ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _botName,
                  style: TextStyle(
                    fontSize: isFloating ? 15 : 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_showSessionHistory)
                  Text(
                    'Lịch sử các phiên hội thoại',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
          if (user != null)
            IconButton(
              icon: Icon(
                _showSessionHistory ? Icons.chat_bubble_outline : Icons.history_rounded,
                color: const Color(0xFF00897B),
                size: isFloating ? 20 : 24,
              ),
              tooltip: _showSessionHistory ? 'Vào đoạn chat' : 'Lịch sử trò chuyện',
              visualDensity: isFloating ? VisualDensity.compact : VisualDensity.standard,
              onPressed: () {
                setState(() => _showSessionHistory = !_showSessionHistory);
              },
            ),
          IconButton(
            icon: Icon(
              Icons.add_comment_outlined,
              color: const Color(0xFF00897B),
              size: isFloating ? 20 : 24,
            ),
            tooltip: 'Hội thoại mới',
            visualDensity: isFloating ? VisualDensity.compact : VisualDensity.standard,
            onPressed: () => _selectSession(null),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              color: const Color(0xFF6B7280),
              size: isFloating ? 20 : 24,
            ),
            tooltip: 'Đóng chat',
            visualDensity: isFloating ? VisualDensity.compact : VisualDensity.standard,
            onPressed: _closeSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildChatBody(User? user) {
    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: Color(0xFF00897B)),
              const SizedBox(height: 12),
              const Text(
                'Vui lòng đăng nhập để trò chuyện cùng AI',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _closeSheet();
                  Navigator.pushNamed(context, '/login');
                },
                style: AppButtonStyle.primary(),
                child: const Text('Đăng nhập ngay'),
              ),
            ],
          ),
        ),
      );
    }

    if (_currentSessionId == null) {
      return _buildWelcomeAndPrompts();
    }

    final activeSessionId = _currentSessionId!;

    return StreamBuilder<List<ChatMessage>>(
      key: ValueKey(activeSessionId),
      stream: _getMessagesStream(activeSessionId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFDC2626)),
                  const SizedBox(height: 12),
                  const Text(
                    'Không thể tải tin nhắn của phiên hội thoại này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _retryMessagesStream,
                        style: AppButtonStyle.primary(),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Thử lại'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _showSessionHistory = true),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('Quay lại lịch sử'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF00897B)),
          );
        }

        final messages = snapshot.data ?? [];
        if (messages.isEmpty) {
          if (_isSending) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF00897B)),
                  SizedBox(height: 12),
                  Text(
                    'Đang gửi tin nhắn...',
                    style: TextStyle(fontSize: 14, color: Color(0xFF4B5563)),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    'Phiên hội thoại này chưa có tin nhắn nào',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lần gửi trước có thể đã bị gián đoạn. Bạn có thể gửi câu hỏi mới ở bên dưới hoặc xóa phiên trống này.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _showSessionHistory = true),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('Quay lại lịch sử'),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await _aiService.deleteSession(activeSessionId);
                            if (mounted) _selectSession(null);
                          } catch (e) {
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(content: Text('Không thể xóa phiên trống: $e')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                        label: const Text(
                          'Xóa phiên trống này',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return _wrapWithScrollbar(
          controller: _scrollController,
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isFloatingPanel ? 12 : 16,
              vertical: widget.isFloatingPanel ? 12 : 16,
            ),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              return _buildMessageItem(msg);
            },
          ),
        );
      },
    );
  }

  String _normalizePromptText(String raw) {
    return raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  List<String> _buildSuggestedPrompts() {
    final prompts = <String>[
      '🔍 Tìm phòng Cầu Giấy dưới 3.5 triệu',
      '❄️ Tìm phòng có điều hòa, khép kín',
    ];
    final seen = prompts.map(_normalizePromptText).toSet();

    final faqCandidates = _faqs
        .map((f) => (f['question'] as String? ?? '').trim())
        .where((q) => q.isNotEmpty);

    var addedFromFaq = 0;
    for (final q in faqCandidates) {
      if (addedFromFaq >= 2) break;
      final norm = _normalizePromptText(q);
      if (norm.isNotEmpty && seen.add(norm)) {
        prompts.add(q);
        addedFromFaq++;
      }
    }

    if (addedFromFaq == 0) {
      for (final fallback in const [
        '📝 Lưu ý cọc phòng và ký hợp đồng thuê',
        '📅 Làm sao để đặt lịch xem phòng trên app?',
      ]) {
        if (prompts.length >= 4) break;
        final norm = _normalizePromptText(fallback);
        if (seen.add(norm)) {
          prompts.add(fallback);
        }
      }
    }

    return prompts.take(4).toList();
  }

  Widget _buildWelcomeAndPrompts() {
    final suggestedPrompts = _buildSuggestedPrompts();
    final isFloating = widget.isFloatingPanel;

    return _wrapWithScrollbar(
      controller: _welcomeScrollController,
      child: SingleChildScrollView(
        controller: _welcomeScrollController,
        padding: EdgeInsets.all(isFloating ? 14 : 20),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF00897B).withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF00897B).withAlpha(40)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Xin chào! Tôi có thể giúp gì cho bạn? 👋',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tìm phòng theo quận, mức giá, tiện ích hoặc hỏi về cọc và hợp đồng.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Gợi ý nhanh:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestedPrompts.map((prompt) {
              return ActionChip(
                backgroundColor: Colors.white,
                side: BorderSide(color: Colors.grey.shade300),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                label: Text(
                  prompt,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                ),
                onPressed: () => _sendMessage(prompt),
              );
            }).toList(),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage msg) {
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF00897B),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            msg.text,
            style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.4),
          ),
        ),
      );
    }

    // Model / Bot bubble
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF00897B).withAlpha(30), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/ai_bot.png',
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.smart_toy_rounded,
                        color: Color(0xFF00897B),
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                        bottomRight: Radius.circular(18),
                      ),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ChatMarkdownContent(text: msg.text),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await Clipboard.setData(
                                ClipboardData(
                                  text: ChatMarkdownContent.toPlainText(msg.text),
                                ),
                              );
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã sao chép câu trả lời'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.content_copy_rounded,
                                    size: 13,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Sao chép',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Embedded Recommended Room Cards (RAG Interactive Cards)
            if (msg.suggestedRoomIds.isNotEmpty) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🏠 Phòng trọ được AI đề xuất cho bạn:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00897B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...msg.suggestedRoomIds.map((roomId) {
                      return FutureBuilder<Room?>(
                        future: _getRoomCached(roomId),
                        builder: (context, roomSnap) {
                          if (!roomSnap.hasData || roomSnap.data == null) {
                            return const SizedBox.shrink();
                          }
                          final room = roomSnap.data!;
                          return _buildEmbeddedRoomCard(room);
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmbeddedRoomCard(Room room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00897B).withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.pushNamed(context, '/room-detail', arguments: room);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AppImage(
                    imageUrl: room.images.isNotEmpty ? room.images.first : '',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              '${room.district} • ${room.area}m²',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              room.price >= 100000
                                  ? '${(room.price / 1000000).toStringAsFixed(1).replaceAll('.0', '')} triệu/tháng'
                                  : '${room.price} triệu/tháng',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00897B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00897B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Xem chi tiết',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSessionHistoryList(User? user) {
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<List<ChatSession>>(
      stream: _getSessionsStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFDC2626)),
                  const SizedBox(height: 12),
                  const Text(
                    'Không thể tải lịch sử trò chuyện.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _retrySessionsStream(user.uid),
                    style: AppButtonStyle.primary(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00897B)));
        }

        final sessions = snapshot.data ?? [];
        if (sessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history_toggle_off_rounded, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  'Bạn chưa có cuộc trò chuyện nào trước đó.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return _wrapWithScrollbar(
          controller: _historyScrollController,
          child: ListView.separated(
            controller: _historyScrollController,
            padding: EdgeInsets.all(widget.isFloatingPanel ? 10 : 16),
            itemCount: sessions.length,
          separatorBuilder: (ctx, i) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final session = sessions[index];
            final isSelected = session.id == _currentSessionId;

            return ListTile(
              selected: isSelected,
              selectedTileColor: const Color(0xFF00897B).withAlpha(15),
              leading: CircleAvatar(
                backgroundColor: isSelected
                    ? const Color(0xFF00897B)
                    : Colors.grey.shade200,
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 18,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
              title: Text(
                session.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                session.lastMessage.isNotEmpty
                    ? ChatMarkdownContent.toPlainText(session.lastMessage)
                    : 'Cuộc trò chuyện',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                tooltip: 'Xóa phiên này',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await _aiService.deleteSession(session.id);
                    if (_currentSessionId == session.id && mounted) {
                      _selectSession(null);
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text('Không thể xóa phiên hội thoại: $e')),
                      );
                    }
                  }
                },
              ),
              onTap: () => _selectSession(session.id),
            );
          },
          ),
        );
      },
    );
  }

  Widget _buildInputBar() {
    final isFloating = widget.isFloatingPanel;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isFloating ? 12 : 16,
        vertical: isFloating ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        borderRadius: isFloating
            ? const BorderRadius.vertical(bottom: Radius.circular(16))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              textInputAction: TextInputAction.send,
              onSubmitted: (val) => _sendMessage(val),
              decoration: InputDecoration(
                hintText: 'Hỏi $_botName về phòng, giá thuê, hợp đồng...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Color(0xFF00897B), width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF00897B),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: _isSending ? null : () => _sendMessage(_textController.text),
            ),
          ),
        ],
      ),
    );
  }
}
