import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/models/app_user.dart';
import '../domain/models/direct_chat.dart';
import '../domain/models/room.dart';

/// Service quản lý chat 1-1 thời gian thực giữa Người thuê và Chủ trọ.
class DirectChatService {
  final FirebaseFirestore _firestore;

  DirectChatService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static String buildChatId({
    required String roomId,
    required String tenantId,
    required String ownerId,
  }) =>
      '${roomId}_${tenantId}_$ownerId';

  /// Lấy hội thoại 1-1 đã có hoặc tạo mới theo bộ `(roomId, tenantId, ownerId)`.
  Future<DirectChatConversation> getOrCreateConversation({
    required Room room,
    required User currentUser,
    AppUser? ownerUser,
  }) async {
    if (room.roomId.trim().isEmpty) {
      throw Exception('Không xác định được phòng trọ.');
    }
    if (room.ownerId.trim().isEmpty) {
      throw Exception('Không xác định được chủ trọ của bài đăng này.');
    }
    if (currentUser.uid == room.ownerId) {
      throw Exception('Bạn là chủ trọ của phòng này.');
    }

    // Xác minh phòng tồn tại & chủ trọ hợp lệ trên Firestore
    final roomSnap =
        await _firestore.collection('rooms').doc(room.roomId).get();
    if (!roomSnap.exists || roomSnap.data() == null) {
      throw Exception('Phòng trọ không tồn tại hoặc đã bị gỡ bỏ.');
    }
    final roomStatus = roomSnap.data()!['status'] as String? ?? '';
    if (roomStatus == 'hidden' || roomStatus == 'rejected') {
      throw Exception('Tin đăng này hiện không khả dụng để nhắn tin.');
    }

    final chatId = buildChatId(
      roomId: room.roomId,
      tenantId: currentUser.uid,
      ownerId: room.ownerId,
    );

    final docRef = _firestore.collection('direct_chats').doc(chatId);
    final existingSnap = await docRef.get();
    if (existingSnap.exists && existingSnap.data() != null) {
      final conv = DirectChatConversation.fromMap(existingSnap.data()!, chatId);
      // Nếu người dùng từng xóa cuộc hội thoại trước đó thì mở hiển thị lại (giữ nguyên mốc clearedAt)
      if (conv.isHiddenFor(currentUser.uid)) {
        try {
          await docRef.update({
            'hiddenFor': FieldValue.arrayRemove([currentUser.uid]),
          });
          final refreshed = await docRef.get();
          if (refreshed.exists && refreshed.data() != null) {
            return DirectChatConversation.fromMap(refreshed.data()!, chatId);
          }
        } catch (_) {}
      }
      return conv;
    }

    // Lấy thông tin hồ sơ người thuê từ Firestore (fallback FirebaseAuth)
    String tenantName = currentUser.displayName?.trim() ?? '';
    String tenantAvatar = currentUser.photoURL?.trim() ?? '';
    try {
      final tenantDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();
      if (tenantDoc.exists && tenantDoc.data() != null) {
        final data = tenantDoc.data()!;
        final fsName = (data['fullName'] as String? ?? '').trim();
        final fsAvatar = (data['avatarUrl'] as String? ?? '').trim();
        if (fsName.isNotEmpty) tenantName = fsName;
        if (fsAvatar.isNotEmpty) tenantAvatar = fsAvatar;
      }
    } catch (_) {}
    if (tenantName.isEmpty) {
      final emailPrefix = (currentUser.email ?? '').split('@').first.trim();
      tenantName = emailPrefix.isNotEmpty ? emailPrefix : 'Khách thuê';
    }

    // Lấy thông tin chủ trọ nếu chưa truyền vào
    String ownerName = ownerUser?.fullName.trim() ?? '';
    String ownerAvatar = ownerUser?.avatarUrl.trim() ?? '';
    if (ownerUser == null) {
      try {
        final ownerDoc =
            await _firestore.collection('users').doc(room.ownerId).get();
        if (ownerDoc.exists && ownerDoc.data() != null) {
          final data = ownerDoc.data()!;
          ownerName = (data['fullName'] as String? ?? '').trim();
          ownerAvatar = (data['avatarUrl'] as String? ?? '').trim();
        }
      } catch (_) {}
    }
    if (ownerName.isEmpty) {
      ownerName = 'Chủ trọ Trọ Tốt';
    }

    final payload = <String, dynamic>{
      'roomId': room.roomId,
      'roomTitle': room.title,
      'roomPrice': room.price,
      'roomImage': room.images.isNotEmpty ? room.images.first : '',
      'roomAddress': room.address,
      'roomDistrict': room.district,
      'tenantId': currentUser.uid,
      'tenantName': tenantName,
      'tenantAvatar': tenantAvatar,
      'ownerId': room.ownerId,
      'ownerName': ownerName,
      'ownerAvatar': ownerAvatar,
      'participants': [currentUser.uid, room.ownerId],
      'lastMessage': '',
      'lastSenderId': '',
      'lastMessageAt': null,
      'unreadCounts': {
        currentUser.uid: 0,
        room.ownerId: 0,
      },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(payload);

    final createdSnap = await docRef.get();
    if (createdSnap.exists && createdSnap.data() != null) {
      return DirectChatConversation.fromMap(createdSnap.data()!, chatId);
    }

    final now = DateTime.now();
    return DirectChatConversation(
      chatId: chatId,
      roomId: room.roomId,
      roomTitle: room.title,
      roomPrice: room.price,
      roomImage: room.images.isNotEmpty ? room.images.first : '',
      roomAddress: room.address,
      roomDistrict: room.district,
      tenantId: currentUser.uid,
      tenantName: tenantName,
      tenantAvatar: tenantAvatar,
      ownerId: room.ownerId,
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      participants: [currentUser.uid, room.ownerId],
      unreadCounts: {currentUser.uid: 0, room.ownerId: 0},
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Danh sách các cuộc hội thoại của người dùng (đã lọc các hội thoại người dùng đã xóa),
  /// sắp xếp mới nhất lên trên.
  Stream<List<DirectChatConversation>> getUserConversationsStream(String uid) {
    return _firestore
        .collection('direct_chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => DirectChatConversation.fromMap(d.data(), d.id))
          .where((c) => !c.isHiddenFor(uid))
          .toList();
      list.sort((a, b) {
        final aTime = a.sortTimestamp;
        final bTime = b.sortTimestamp;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  /// Tổng số tin nhắn chưa đọc trên mọi cuộc hội thoại của [uid].
  Stream<int> getTotalUnreadCountStream(String uid) {
    return getUserConversationsStream(uid).map(
      (conversations) => conversations.fold<int>(
        0,
        (total, c) => total + c.unreadCountFor(uid),
      ),
    );
  }

  /// Stream tin nhắn trong hội thoại [chatId] theo thời gian tăng dần.
  Stream<List<DirectChatMessage>> getMessagesStream(String chatId) {
    return _firestore
        .collection('direct_chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => DirectChatMessage.fromMap(d.data(), d.id))
              .toList(),
        );
  }

  /// Gửi tin nhắn mới (văn bản / emoji hoặc ảnh kèm chú thích) và tăng bộ đếm chưa đọc trong WriteBatch.
  Future<void> sendMessage({
    required DirectChatConversation conversation,
    required String senderId,
    required String senderName,
    required String text,
    String? imageUrl,
  }) async {
    final cleanText = text.trim();
    final cleanImageUrl = (imageUrl ?? '').trim();
    if (cleanText.isEmpty && cleanImageUrl.isEmpty) return;

    final isImage = cleanImageUrl.isNotEmpty;
    final recipientId = conversation.otherUserId(senderId);
    final chatRef =
        _firestore.collection('direct_chats').doc(conversation.chatId);
    final msgRef = chatRef.collection('messages').doc();

    final msgPayload = <String, dynamic>{
      'senderId': senderId,
      'senderName': senderName.trim().isNotEmpty ? senderName.trim() : 'Người dùng',
      'text': cleanText,
      'type': isImage ? 'image' : 'text',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (isImage) {
      msgPayload['imageUrl'] = cleanImageUrl;
    }

    final previewText = isImage
        ? (cleanText.isNotEmpty ? '📷 $cleanText' : '📷 Đã gửi một ảnh')
        : cleanText;

    final batch = _firestore.batch();
    batch.set(msgRef, msgPayload);

    final chatUpdate = <String, dynamic>{
      'lastMessage': previewText,
      'lastSenderId': senderId,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      // Khi có tin nhắn mới, hiển thị lại cuộc hội thoại cho cả 2 phía (vẫn giữ mốc clearedAt cũ)
      'hiddenFor': FieldValue.arrayRemove(
        [senderId, if (recipientId.isNotEmpty) recipientId],
      ),
    };
    if (recipientId.isNotEmpty && recipientId != senderId) {
      chatUpdate['unreadCounts.$recipientId'] = FieldValue.increment(1);
    }

    batch.update(chatRef, chatUpdate);
    await batch.commit();
  }

  /// Tạo chuỗi xem trước ngắn gọn cho 1 tin nhắn để hiển thị ở danh sách hội thoại.
  static String buildMessagePreview(DirectChatMessage msg) {
    final cleanText = msg.text.trim();
    if (msg.isImageMessage) {
      return cleanText.isNotEmpty ? '📷 $cleanText' : '📷 Đã gửi một ảnh';
    }
    return cleanText;
  }

  /// Xóa vĩnh viễn tin nhắn do chính [requesterId] gửi khỏi cuộc trò chuyện 1-1
  /// và đồng bộ lại `lastMessage` trên document hội thoại cha.
  Future<void> deleteMessageForEveryone({
    required DirectChatConversation conversation,
    required DirectChatMessage message,
    required String requesterId,
  }) async {
    if (requesterId.isEmpty || message.senderId != requesterId) {
      throw Exception('Bạn chỉ có thể xóa với mọi người đối với tin nhắn của mình.');
    }

    final chatRef =
        _firestore.collection('direct_chats').doc(conversation.chatId);
    final msgRef = chatRef.collection('messages').doc(message.messageId);

    await msgRef.delete();

    // Cập nhật lại tin nhắn xem trước mới nhất còn lại trong hội thoại
    final latestSnap = await chatRef
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    final updatePayload = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (latestSnap.docs.isEmpty) {
      updatePayload['lastMessage'] = '';
      updatePayload['lastSenderId'] = '';
      updatePayload['lastMessageAt'] = null;
    } else {
      final latestDoc = latestSnap.docs.first;
      final latestMsg = DirectChatMessage.fromMap(
        latestDoc.data(),
        latestDoc.id,
      );
      updatePayload['lastMessage'] = buildMessagePreview(latestMsg);
      updatePayload['lastSenderId'] = latestMsg.senderId;
      updatePayload['lastMessageAt'] = latestDoc.data()['createdAt'] ??
          (latestMsg.createdAt != null
              ? Timestamp.fromDate(latestMsg.createdAt!)
              : FieldValue.serverTimestamp());
    }

    try {
      await chatRef.update(updatePayload);
    } catch (_) {
      // Tin nhắn đã được xóa thành công; bỏ qua lỗi đồng bộ preview tạm thời
    }
  }

  /// Ẩn tin nhắn ở phía [userId] (giữ nguyên lịch sử ở phía đối phương).
  Future<void> deleteMessageForMe({
    required String chatId,
    required String messageId,
    required String userId,
  }) async {
    if (userId.isEmpty) return;
    await _firestore
        .collection('direct_chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
      'deletedFor': FieldValue.arrayUnion([userId]),
    });
  }

  /// Xóa toàn bộ đoạn hội thoại khỏi danh sách của [userId] và đặt mốc thời gian
  /// xóa lịch sử (`clearedAt`) để không hiện lại các tin cũ nếu sau này trò chuyện lại,
  /// đồng thời không làm mất bằng chứng hội thoại ở phía đối phương.
  Future<void> deleteConversationForMe({
    required String chatId,
    required String userId,
  }) async {
    if (chatId.isEmpty || userId.isEmpty) return;
    await _firestore.collection('direct_chats').doc(chatId).update({
      'hiddenFor': FieldValue.arrayUnion([userId]),
      'clearedAt.$userId': FieldValue.serverTimestamp(),
      'unreadCounts.$userId': 0,
    });
  }

  /// Đặt lại số tin nhắn chưa đọc của [userId] về 0.
  Future<void> markAsRead({
    required String chatId,
    required String userId,
  }) async {
    try {
      await _firestore.collection('direct_chats').doc(chatId).update({
        'unreadCounts.$userId': 0,
      });
    } catch (_) {}
  }
}
