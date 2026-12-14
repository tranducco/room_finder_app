import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/models/app_notification.dart';

class NotificationService {
  FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;

  NotificationService({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  // 1. Gửi thông báo toàn sàn (Broadcast)
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
    String type = 'system',
  }) async {
    await _firestore.collection('notifications').add({
      'recipientId': 'all',
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. Gửi thông báo đến 1 người dùng cụ thể (hỗ trợ cả UID và Email)
  Future<void> sendUserNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'system',
    String? senderId,
    String? bookingId,
    String? reviewId,
  }) async {
    String targetUid = userId.trim();

    // Nếu quản trị viên nhập email, tự động tìm UID tương ứng trong Firestore
    if (targetUid.contains('@')) {
      try {
        final queryEmail = await _firestore
            .collection('users')
            .where('email', isEqualTo: targetUid)
            .limit(1)
            .get();
        if (queryEmail.docs.isNotEmpty) {
          targetUid = queryEmail.docs.first.id;
        }
      } catch (_) {}
    }

    final effectiveSenderId =
        (senderId != null && senderId.trim().isNotEmpty)
            ? senderId.trim()
            : (FirebaseAuth.instance.currentUser?.uid ?? '');

    final payload = <String, dynamic>{
      'recipientId': targetUid,
      'senderId': effectiveSenderId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (bookingId != null && bookingId.trim().isNotEmpty) {
      payload['bookingId'] = bookingId.trim();
    }
    if (reviewId != null && reviewId.trim().isNotEmpty) {
      payload['reviewId'] = reviewId.trim();
    }

    await _firestore.collection('notifications').add(payload);
  }

  // 3. Lấy toàn bộ thông báo cho Admin
  Future<List<AppNotification>> getAllNotificationsAdmin() async {
    final snap = await _firestore.collection('notifications').get();
    final list = snap.docs
        .map((d) => AppNotification.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) {
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return list;
  }

  // 4. Lấy danh sách thông báo cho người dùng hiện tại (hỗ trợ cả UID và email)
  Stream<List<AppNotification>> getUserNotificationsStream(String userId, [String? userEmail]) {
    final List<String> targets = [userId, 'all'];
    if (userEmail != null && userEmail.trim().isNotEmpty && !targets.contains(userEmail.trim())) {
      targets.add(userEmail.trim());
    }

    return _firestore
        .collection('notifications')
        .where('recipientId', whereIn: targets)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => AppNotification.fromMap(
                    d.data(),
                    d.id,
                    currentUserId: userId,
                  ))
              .toList();
          list.sort((a, b) {
            if (a.createdAt == null) return 1;
            if (b.createdAt == null) return -1;
            return b.createdAt!.compareTo(a.createdAt!);
          });
          return list;
        });
  }

  String _safeCurrentUid([String? overrideUid]) {
    if (overrideUid != null && overrideUid.trim().isNotEmpty) {
      return overrideUid.trim();
    }
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  // 5. Đánh dấu đã đọc (hỗ trợ riêng từng user cho thông báo broadcast 'all')
  Future<void> markAsRead(
    String notificationId, {
    String? recipientId,
    String? userId,
  }) async {
    final uid = _safeCurrentUid(userId);
    final ref = _firestore.collection('notifications').doc(notificationId);
    try {
      if (recipientId == 'all') {
        if (uid.isEmpty) return;
        await ref.update({
          'readBy': FieldValue.arrayUnion([uid]),
        });
        return;
      }
      await ref.update({'isRead': true});
    } catch (_) {
      if (uid.isNotEmpty) {
        try {
          await ref.update({
            'readBy': FieldValue.arrayUnion([uid]),
          });
        } catch (_) {}
      }
    }
  }

  // 5b. Đánh dấu tất cả thông báo chưa đọc là đã đọc
  Future<int> markAllAsRead(
    List<AppNotification> notifications, {
    String? userId,
  }) async {
    final unread = notifications.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return 0;

    final uid = _safeCurrentUid(userId);
    int updated = 0;
    const chunkSize = 400;
    for (int i = 0; i < unread.length; i += chunkSize) {
      final chunk = unread.sublist(
        i,
        (i + chunkSize < unread.length) ? i + chunkSize : unread.length,
      );
      final batch = _firestore.batch();
      int queuedInBatch = 0;
      for (final n in chunk) {
        final ref = _firestore.collection('notifications').doc(n.id);
        if (n.recipientId == 'all') {
          if (uid.isNotEmpty) {
            batch.update(ref, {
              'readBy': FieldValue.arrayUnion([uid]),
            });
            queuedInBatch++;
          }
        } else {
          batch.update(ref, {'isRead': true});
          queuedInBatch++;
        }
      }
      if (queuedInBatch == 0) continue;
      try {
        await batch.commit();
        updated += queuedInBatch;
      } catch (_) {
        for (final n in chunk) {
          try {
            await markAsRead(n.id, recipientId: n.recipientId, userId: uid);
            updated++;
          } catch (_) {}
        }
      }
    }
    return updated;
  }

  // 6. Xóa thông báo (chủ sở hữu thông báo cá nhân hoặc Admin)
  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  // 7. Khởi tạo dữ liệu thông báo mẫu nếu hệ thống chưa có
  Future<void> ensureInitialData() async {
    try {
      final snap = await _firestore.collection('notifications').limit(1).get();
      if (snap.docs.isEmpty) {
        await sendBroadcastNotification(
          title: 'Chào mừng bạn đến với Trọ Tốt! 🎉',
          body: 'Ứng dụng tìm kiếm và cho thuê phòng trọ thông minh tại Hà Nội. Chúc bạn tìm được căn phòng ưng ý!',
          type: 'system',
        );
        await sendBroadcastNotification(
          title: 'Khuyến cáo an toàn khi thuê phòng 🛡️',
          body: 'Tuyệt đối không chuyển tiền cọc khi chưa đến xem phòng trực tiếp và chưa ký hợp đồng thuê trọ.',
          type: 'system',
        );
      }
    } catch (_) {}
  }
}

