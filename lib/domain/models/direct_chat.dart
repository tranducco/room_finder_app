import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _parseChatTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}

/// Đại diện cho một cuộc hội thoại 1-1 giữa Người thuê và Chủ trọ gắn với 1 phòng trọ.
class DirectChatConversation {
  final String chatId;
  final String roomId;
  final String roomTitle;
  final double roomPrice;
  final String roomImage;
  final String roomAddress;
  final String roomDistrict;
  final String tenantId;
  final String tenantName;
  final String tenantAvatar;
  final String ownerId;
  final String ownerName;
  final String ownerAvatar;
  final List<String> participants;
  final String lastMessage;
  final String lastSenderId;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCounts;
  final List<String> hiddenFor;
  final Map<String, DateTime> clearedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DirectChatConversation({
    required this.chatId,
    required this.roomId,
    required this.roomTitle,
    this.roomPrice = 0,
    this.roomImage = '',
    this.roomAddress = '',
    this.roomDistrict = '',
    required this.tenantId,
    required this.tenantName,
    this.tenantAvatar = '',
    required this.ownerId,
    required this.ownerName,
    this.ownerAvatar = '',
    required this.participants,
    this.lastMessage = '',
    this.lastSenderId = '',
    this.lastMessageAt,
    this.unreadCounts = const {},
    this.hiddenFor = const [],
    this.clearedAt = const {},
    this.createdAt,
    this.updatedAt,
  });

  int unreadCountFor(String uid) => unreadCounts[uid] ?? 0;

  bool isHiddenFor(String uid) => uid.isNotEmpty && hiddenFor.contains(uid);

  DateTime? clearedAtFor(String uid) =>
      uid.isNotEmpty ? clearedAt[uid] : null;

  bool isTenant(String uid) => uid == tenantId;

  String otherUserId(String uid) => uid == tenantId ? ownerId : tenantId;

  String otherUserName(String uid) {
    final name = uid == tenantId ? ownerName : tenantName;
    if (name.trim().isNotEmpty) return name.trim();
    return uid == tenantId ? 'Chủ trọ' : 'Khách thuê';
  }

  String otherUserAvatar(String uid) =>
      uid == tenantId ? ownerAvatar : tenantAvatar;

  String otherUserRoleLabel(String uid) =>
      isTenant(uid) ? 'Chủ trọ' : 'Khách thuê';

  DateTime? get sortTimestamp => lastMessageAt ?? updatedAt ?? createdAt;

  factory DirectChatConversation.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final rawParticipants = map['participants'] as List<dynamic>? ?? [];
    final rawUnread = map['unreadCounts'] as Map<String, dynamic>? ?? {};
    final parsedUnread = <String, int>{};
    rawUnread.forEach((key, value) {
      if (value is num) {
        parsedUnread[key] = value.toInt();
      }
    });
    final rawHiddenFor = map['hiddenFor'] as List<dynamic>? ?? const [];
    final rawClearedAt = map['clearedAt'] as Map<String, dynamic>? ?? const {};
    final parsedClearedAt = <String, DateTime>{};
    rawClearedAt.forEach((key, value) {
      final dt = _parseChatTimestamp(value);
      if (dt != null) {
        parsedClearedAt[key] = dt;
      }
    });

    return DirectChatConversation(
      chatId: documentId,
      roomId: map['roomId'] as String? ?? '',
      roomTitle: map['roomTitle'] as String? ?? 'Phòng trọ',
      roomPrice: (map['roomPrice'] as num?)?.toDouble() ?? 0,
      roomImage: map['roomImage'] as String? ?? '',
      roomAddress: map['roomAddress'] as String? ?? '',
      roomDistrict: map['roomDistrict'] as String? ?? '',
      tenantId: map['tenantId'] as String? ?? '',
      tenantName: map['tenantName'] as String? ?? 'Khách thuê',
      tenantAvatar: map['tenantAvatar'] as String? ?? '',
      ownerId: map['ownerId'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? 'Chủ trọ',
      ownerAvatar: map['ownerAvatar'] as String? ?? '',
      participants: rawParticipants.map((e) => e.toString()).toList(),
      lastMessage: map['lastMessage'] as String? ?? '',
      lastSenderId: map['lastSenderId'] as String? ?? '',
      lastMessageAt: _parseChatTimestamp(map['lastMessageAt']),
      unreadCounts: parsedUnread,
      hiddenFor: rawHiddenFor.map((e) => e.toString()).toList(),
      clearedAt: parsedClearedAt,
      createdAt: _parseChatTimestamp(map['createdAt']),
      updatedAt: _parseChatTimestamp(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'roomTitle': roomTitle,
      'roomPrice': roomPrice,
      'roomImage': roomImage,
      'roomAddress': roomAddress,
      'roomDistrict': roomDistrict,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'tenantAvatar': tenantAvatar,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatar': ownerAvatar,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'lastMessageAt':
          lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
      'unreadCounts': unreadCounts,
      if (hiddenFor.isNotEmpty) 'hiddenFor': hiddenFor,
      if (clearedAt.isNotEmpty)
        'clearedAt': clearedAt.map((k, v) => MapEntry(k, Timestamp.fromDate(v))),
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}

/// Một tin nhắn trong cuộc hội thoại 1-1 [DirectChatConversation].
class DirectChatMessage {
  final String messageId;
  final String senderId;
  final String senderName;
  final String text;
  final String imageUrl;
  final String type;
  final bool isRead;
  final List<String> deletedFor;
  final DateTime? createdAt;

  const DirectChatMessage({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.imageUrl = '',
    this.type = 'text',
    this.isRead = false,
    this.deletedFor = const [],
    this.createdAt,
  });

  bool get hasImage => imageUrl.trim().isNotEmpty;
  bool get isImageMessage => type == 'image' || hasImage;
  bool isDeletedFor(String uid) => uid.isNotEmpty && deletedFor.contains(uid);

  factory DirectChatMessage.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    final rawDeletedFor = map['deletedFor'] as List<dynamic>? ?? const [];
    return DirectChatMessage(
      messageId: documentId,
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      type: map['type'] as String? ?? 'text',
      isRead: map['isRead'] as bool? ?? false,
      deletedFor: rawDeletedFor.map((e) => e.toString()).toList(),
      createdAt: _parseChatTimestamp(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      if (imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      'type': type,
      'isRead': isRead,
      if (deletedFor.isNotEmpty) 'deletedFor': deletedFor,
      'createdAt':
          createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
