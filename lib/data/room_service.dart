import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/navigation/web_session_storage.dart';
import '../domain/models/app_user.dart';
import '../domain/models/room.dart';
import 'notification_service.dart';

class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Duration _cacheTtl = Duration(minutes: 5);
  static const String _persistentCacheTsKey = 'trotot_rooms_cache_ts_v1';
  static List<Room>? _cachedRooms;
  static DateTime? _cacheTimestamp;
  static Future<List<Room>>? _inFlightRoomsFuture;

  /// Xóa bộ nhớ đệm danh sách phòng dùng chung (sau khi tạo/sửa/duyệt/ẩn/xóa).
  static void invalidateCache() {
    _cachedRooms = null;
    _cacheTimestamp = null;
    _inFlightRoomsFuture = null;
    WebSessionStorage.removeItem(_persistentCacheTsKey);
  }

  static bool _isPersistentCacheFresh() {
    final raw = WebSessionStorage.getItem(_persistentCacheTsKey);
    if (raw == null || raw.isEmpty) return false;
    final ms = int.tryParse(raw);
    if (ms == null) return false;
    final age = DateTime.now().millisecondsSinceEpoch - ms;
    return age >= 0 && age < _cacheTtl.inMilliseconds;
  }

  // Lấy danh sách phòng trọ (TTL 5 phút trong RAM + tái sử dụng IndexedDB cache qua F5 để tiết kiệm Firestore reads)
  Future<List<Room>> getRooms({bool forceRefresh = false}) async {
    final now = DateTime.now();
    if (!forceRefresh &&
        _cachedRooms != null &&
        _cacheTimestamp != null &&
        now.difference(_cacheTimestamp!) < _cacheTtl) {
      return List<Room>.from(_cachedRooms!);
    }

    if (!forceRefresh && _inFlightRoomsFuture != null) {
      final shared = await _inFlightRoomsFuture!;
      return List<Room>.from(shared);
    }

    final future = _fetchRoomsWithCacheFallback(forceRefresh: forceRefresh);

    _inFlightRoomsFuture = future;
    try {
      final result = await future;
      return List<Room>.from(result);
    } finally {
      if (identical(_inFlightRoomsFuture, future)) {
        _inFlightRoomsFuture = null;
      }
    }
  }

  Future<List<Room>> _fetchRoomsWithCacheFallback({
    required bool forceRefresh,
  }) async {
    // 1. Sau khi F5 trong vòng 5 phút: ưu tiên đọc từ Firestore local cache (0 lượt đọc server!)
    if (!forceRefresh && _isPersistentCacheFresh()) {
      try {
        final cachedSnap = await _firestore
            .collection('rooms')
            .get(const GetOptions(source: Source.cache));
        if (cachedSnap.docs.isNotEmpty) {
          final rooms = cachedSnap.docs
              .map((doc) => Room.fromMap(doc.data(), doc.id))
              .toList();
          _cachedRooms = rooms;
          _cacheTimestamp = DateTime.now();
          return rooms;
        }
      } catch (_) {}
    }

    // 2. Đọc từ server (có fallback sang local cache nếu mất mạng hoặc chạm quota)
    try {
      final snapshot = await _firestore.collection('rooms').get();
      final rooms = snapshot.docs
          .map((doc) => Room.fromMap(doc.data(), doc.id))
          .toList();
      _cachedRooms = rooms;
      _cacheTimestamp = DateTime.now();
      WebSessionStorage.setItem(
        _persistentCacheTsKey,
        DateTime.now().millisecondsSinceEpoch.toString(),
      );
      return rooms;
    } catch (e) {
      try {
        final fallbackSnap = await _firestore
            .collection('rooms')
            .get(const GetOptions(source: Source.cache));
        if (fallbackSnap.docs.isNotEmpty) {
          final rooms = fallbackSnap.docs
              .map((doc) => Room.fromMap(doc.data(), doc.id))
              .toList();
          _cachedRooms = rooms;
          _cacheTimestamp = DateTime.now();
          return rooms;
        }
      } catch (_) {}
      rethrow;
    }
  }

  /// Lấy ứng viên phòng tương tự cho trang chi tiết phòng mà KHÔNG tải toàn bộ 1.500 phòng khi mở link trực tiếp.
  Future<List<Room>> getSimilarRoomsCandidates(String district) async {
    if (_cachedRooms != null && _cachedRooms!.isNotEmpty) {
      return List<Room>.from(_cachedRooms!);
    }
    final cleanDistrict = district.trim();
    if (cleanDistrict.isEmpty) return const [];
    try {
      final snap = await _firestore
          .collection('rooms')
          .where('district', isEqualTo: cleanDistrict)
          .limit(30)
          .get();
      return snap.docs.map((doc) => Room.fromMap(doc.data(), doc.id)).toList();
    } catch (_) {
      return const [];
    }
  }

  // Lấy chi tiết một phòng theo ID
  Future<Room?> getRoomById(String roomId) async {
    try {
      final doc = await _firestore.collection('rooms').doc(roomId).get();
      if (doc.exists && doc.data() != null) {
        return Room.fromMap(doc.data()!, doc.id);
      }
    } catch (_) {}
    return null;
  }

  // Lấy danh sách phòng của một User cụ thể
  Future<List<Room>> getMyRooms(String userId) async {
    final snapshot = await _firestore
        .collection('rooms')
        .where('ownerId', isEqualTo: userId)
        .get();
    return snapshot.docs
        .map((doc) => Room.fromMap(doc.data(), doc.id))
        .toList();
  }

  // Thêm phòng mới vào Firestore (có kiểm tra ownerId & trạng thái user hợp lệ)
  Future<String> createRoom(Room room) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('Vui lòng đăng nhập trước khi đăng tin phòng trọ.');
    }

    final effectiveOwnerId =
        room.ownerId.trim().isNotEmpty ? room.ownerId.trim() : currentUser.uid;
    final ownerDoc =
        await _firestore.collection('users').doc(effectiveOwnerId).get();
    if (!ownerDoc.exists || ownerDoc.data() == null) {
      throw Exception('Tài khoản chủ phòng không tồn tại trong hệ thống.');
    }

    final ownerData = ownerDoc.data()!;
    if (ownerData['status'] == 'blocked') {
      throw Exception('Tài khoản đang bị khóa, không thể đăng tin mới.');
    }

    final isAdminCaller = currentUser.uid != effectiveOwnerId
        ? ((await _firestore.collection('users').doc(currentUser.uid).get())
                .data()?['role'] ==
            'admin')
        : false;
    if (effectiveOwnerId != currentUser.uid && !isAdminCaller) {
      throw Exception('Không thể đăng tin thay cho tài khoản khác.');
    }

    final payload = room.toMap();
    payload['ownerId'] = effectiveOwnerId;
    final docRef = await _firestore.collection('rooms').add(payload);
    invalidateCache();
    return docRef.id;
  }

  // Xóa phòng khỏi Firestore kèm dọn dẹp dữ liệu liên quan (favorites, bookings mở, room_promotions)
  // Lưu ý: Không xóa lịch sử package_orders, payment_transactions, reports để phục vụ đối soát.
  Future<void> deleteRoom(String roomId) async {
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isEmpty) return;

    final batch = _firestore.batch();
    int opCount = 0;

    // 1. Xóa toàn bộ favorites trỏ tới phòng này
    try {
      final favSnap = await _firestore
          .collection('favorites')
          .where('roomId', isEqualTo: cleanRoomId)
          .get();
      for (final doc in favSnap.docs) {
        if (opCount < 450) {
          batch.delete(doc.reference);
          opCount++;
        }
      }
    } catch (_) {}

    // 2. Hủy các lịch hẹn đang chờ / đã xác nhận (giữ lại lịch sử completed/cancelled)
    try {
      final bookingSnap = await _firestore
          .collection('bookings')
          .where('roomId', isEqualTo: cleanRoomId)
          .get();
      for (final doc in bookingSnap.docs) {
        final st = doc.data()['status'] as String? ?? '';
        if ((st == 'pending' || st == 'confirmed') && opCount < 450) {
          batch.update(doc.reference, {
            'status': 'cancelled',
            'note': 'Phòng trọ đã bị gỡ bỏ hoặc ngừng cho thuê.',
          });
          opCount++;
        }
      }
    } catch (_) {}

    // 3. Đánh dấu cancelled cho gói VIP đang active trên room_promotions (nếu có)
    try {
      final promoRef = _firestore.collection('room_promotions').doc(cleanRoomId);
      final promoSnap = await promoRef.get();
      if (promoSnap.exists &&
          promoSnap.data()?['status'] == 'active' &&
          opCount < 450) {
        batch.update(promoRef, {
          'status': 'cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        opCount++;
      }
    } catch (_) {}

    // 4. Xóa document phòng
    batch.delete(_firestore.collection('rooms').doc(cleanRoomId));
    await batch.commit();
    invalidateCache();
  }

  // Cập nhật thông tin phòng (do chủ phòng thực hiện).
  //
  // Luồng bảo mật:
  //   1. Đọc trạng thái hiện tại từ Firestore để không phụ thuộc vào client truyền lên.
  //   2. Nếu Admin vừa từ chối (status == 'rejected') và chủ phòng đã sửa lại
  //      => tự động reset về 'pending_approval' + xoá rejectionReason.
  //   3. Nếu status không phải 'rejected' nhưng client vô tình truyền 'available'
  //      => ép về 'pending_approval' để chờ Admin duyệt (chỉ Admin mới set 'available').
  //   4. Payload cuối cùng được sanitize trước khi ghi lên Firestore.
  Future<void> updateRoom(Room room) async {
    final docRef = _firestore.collection('rooms').doc(room.roomId);

    // Đọc document hiện tại để lấy trạng thái thật trên server (1 read thêm, nhưng bảo mật tuyệt đối)
    final currentDoc = await docRef.get();
    if (!currentDoc.exists) {
      throw Exception('Phòng không tồn tại hoặc đã bị xoá.');
    }

    final currentStatus = currentDoc.data()?['status'] as String? ?? '';

    // Chuẩn bị payload từ model và loại bỏ các trường nhạy cảm do Backend/Admin quản lý
    final payload = room.toMap();
    payload.remove('averageRating');
    payload.remove('totalReviews');
    payload.remove('priority');
    payload.remove('packageType');
    payload.remove('packageStartAt');
    payload.remove('packageExpiresAt');
    payload.remove('vipType');
    payload.remove('createdAt');
    payload.remove('moderatedBy');
    payload.remove('moderatedAt');

    if (currentStatus == 'rejected') {
      // Chủ phòng sửa lại bản tin bị từ chối → chuyển về chờ duyệt lại
      payload['status'] = 'pending_approval';
      payload['rejectionReason'] = null; // xoá lý do từ chối cũ
    } else {
      // Ngăn chặn client tự set 'available' (chỉ Admin mới có quyền này)
      // Các status hợp lệ mà user được phép gán: 'pending_approval', 'hidden'
      const allowedUserStatuses = ['pending_approval', 'hidden'];
      if (!allowedUserStatuses.contains(payload['status'])) {
        // Giữ nguyên status hiện tại, không cho client can thiệp
        payload['status'] = currentStatus;
      }
    }

    await docRef.update(payload);
    invalidateCache();
  }

  // Chuyển đổi trạng thái phòng (available / rented / hidden)
  Future<void> updateRoomStatus(String roomId, String status) async {
    await _firestore.collection('rooms').doc(roomId).update({'status': status});
    invalidateCache();
  }

  // Duyệt tin đăng (Admin)
  Future<void> approveRoom(String roomId, String adminUid) async {
    final doc = await _firestore.collection('rooms').doc(roomId).get();
    final data = doc.data();
    final ownerId = data?['ownerId'] as String? ?? '';
    final title = data?['title'] as String? ?? 'Phòng trọ';

    await _firestore.collection('rooms').doc(roomId).update({
      'status': 'available',
      'moderatedBy': adminUid,
      'moderatedAt': FieldValue.serverTimestamp(),
      'rejectionReason': null,
    });
    invalidateCache();

    // Tự động gửi thông báo thật cho chủ phòng
    if (ownerId.isNotEmpty) {
      await NotificationService().sendUserNotification(
        userId: ownerId,
        title: 'Tin đăng đã được phê duyệt! 🎉',
        body: 'Tin đăng "$title" của bạn đã được Admin duyệt và hiển thị công khai trên Trọ Tốt.',
        type: 'room_approved',
      );
    }
  }

  // Từ chối duyệt tin (Admin)
  Future<void> rejectRoom(String roomId, String adminUid, String reason) async {
    final doc = await _firestore.collection('rooms').doc(roomId).get();
    final data = doc.data();
    final ownerId = data?['ownerId'] as String? ?? '';
    final title = data?['title'] as String? ?? 'Phòng trọ';

    await _firestore.collection('rooms').doc(roomId).update({
      'status': 'rejected',
      'moderatedBy': adminUid,
      'moderatedAt': FieldValue.serverTimestamp(),
      'rejectionReason': reason,
    });
    invalidateCache();

    // Tự động gửi thông báo thật cho chủ phòng kèm lý do
    if (ownerId.isNotEmpty) {
      await NotificationService().sendUserNotification(
        userId: ownerId,
        title: 'Tin đăng chưa được duyệt ⚠️',
        body: 'Tin đăng "$title" bị từ chối duyệt. Lý do: $reason. Vui lòng chỉnh sửa lại thông tin.',
        type: 'room_rejected',
      );
    }
  }

  // Ẩn phòng vi phạm (Admin)
  Future<void> hideRoom(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'status': 'hidden',
    });
    invalidateCache();
  }

  // Khôi phục phòng (Admin)
  Future<void> restoreRoom(String roomId) async {
    await _firestore.collection('rooms').doc(roomId).update({
      'status': 'available',
      'rejectionReason': null,
    });
    invalidateCache();
  }

  // Lấy danh sách ID các phòng yêu thích của user
  Future<List<String>> getFavoriteRoomIds(String userId) async {
    final snapshot = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs
        .map((doc) => doc.data()['roomId'])
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
  }

  // Stream danh sách ID các phòng yêu thích realtime
  Stream<List<String>> getFavoriteRoomIdsStream(String userId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => doc.data()['roomId'])
            .whereType<String>()
            .where((id) => id.isNotEmpty)
            .toSet()
            .toList());
  }

  // Kiểm tra phòng có được yêu thích hay không
  Future<bool> isFavorite(String userId, String roomId) async {
    final deterministicDoc =
        await _firestore.collection('favorites').doc('${userId}_$roomId').get();
    if (deterministicDoc.exists) return true;

    final snapshot = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('roomId', isEqualTo: roomId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  // Thêm hoặc xóa yêu thích (Toggle) dùng ID xác định `${userId}_${roomId}` chống trùng lặp
  Future<bool> toggleFavorite(String userId, String roomId) async {
    final cleanUserId = userId.trim();
    final cleanRoomId = roomId.trim();
    if (cleanUserId.isEmpty || cleanRoomId.isEmpty) {
      throw Exception('Thiếu thông tin người dùng hoặc phòng trọ.');
    }

    final detRef =
        _firestore.collection('favorites').doc('${cleanUserId}_$cleanRoomId');
    final detSnap = await detRef.get();
    final legacySnap = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: cleanUserId)
        .where('roomId', isEqualTo: cleanRoomId)
        .get();

    if (detSnap.exists || legacySnap.docs.isNotEmpty) {
      final batch = _firestore.batch();
      if (detSnap.exists) batch.delete(detRef);
      for (final d in legacySnap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
      return false;
    }

    // Kiểm tra phòng có tồn tại trước khi lưu yêu thích
    final roomSnap =
        await _firestore.collection('rooms').doc(cleanRoomId).get();
    if (!roomSnap.exists || roomSnap.data() == null) {
      throw Exception('Phòng trọ không tồn tại hoặc đã bị gỡ bỏ.');
    }

    await detRef.set({
      'userId': cleanUserId,
      'roomId': cleanRoomId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  // Lấy toàn bộ danh sách phòng yêu thích của user
  Future<List<Room>> getFavoriteRooms(String userId) async {
    final favIds = await getFavoriteRoomIds(userId);
    if (favIds.isEmpty) return [];

    final List<Room> favoriteRooms = [];
    // Firestore whereIn giới hạn 10 items, lặp qua theo từng batch nhỏ nếu cần
    for (int i = 0; i < favIds.length; i += 10) {
      final end = (i + 10 < favIds.length) ? i + 10 : favIds.length;
      final subList = favIds.sublist(i, end);
      final snapshot = await _firestore
          .collection('rooms')
          .where(FieldPath.documentId, whereIn: subList)
          .get();

      favoriteRooms.addAll(
        snapshot.docs.map((doc) => Room.fromMap(doc.data(), doc.id)),
      );
    }
    return favoriteRooms;
  }

  // Tạo lịch hẹn xem phòng với thông tin phòng & khách đầy đủ
  Future<void> createBooking({
    required String roomId,
    required String userId,
    required String ownerId,
    required DateTime appointmentDate,
    required String phone,
    required String note,
    String? roomTitle,
    String? roomAddress,
    double? roomPrice,
    String? roomImage,
    String? userName,
    String? userEmail,
  }) async {
    // Kiểm tra phòng tồn tại, còn khả dụng và đồng bộ thông tin thật từ server
    final roomDoc = await _firestore.collection('rooms').doc(roomId).get();
    if (!roomDoc.exists || roomDoc.data() == null) {
      throw Exception('Phòng trọ không tồn tại hoặc đã bị xóa.');
    }
    final roomData = roomDoc.data()!;
    final roomStatus = roomData['status'] as String? ?? '';
    if (roomStatus != 'available') {
      throw Exception('Phòng trọ hiện không khả dụng để đặt lịch.');
    }

    final realOwnerId = (roomData['ownerId'] as String? ?? ownerId).trim();
    if (realOwnerId.isEmpty) {
      throw Exception('Không xác định được chủ phòng.');
    }
    if (userId == realOwnerId) {
      throw Exception('Bạn không thể đặt lịch xem phòng của chính mình.');
    }

    String effectiveTitle = roomTitle ?? '';
    String effectiveAddress = roomAddress ?? '';
    double effectivePrice = roomPrice ?? 0.0;
    String effectiveImage = roomImage ?? '';

    if (effectiveTitle.isEmpty) {
      effectiveTitle = roomData['title'] as String? ?? 'Phòng trọ';
      effectiveAddress = roomData['address'] as String? ?? '';
      effectivePrice = (roomData['price'] ?? 0).toDouble();
      final imgs = List<String>.from(roomData['images'] ?? []);
      if (imgs.isNotEmpty) effectiveImage = imgs.first;
    }

    final bookingRef = await _firestore.collection('bookings').add({
      'roomId': roomId,
      'roomTitle': effectiveTitle,
      'roomAddress': effectiveAddress,
      'roomPrice': effectivePrice,
      'roomImage': effectiveImage,
      'userId': userId,
      'userName': userName ?? 'Khách thuê',
      'userPhone': phone,
      'userEmail': userEmail ?? '',
      'ownerId': realOwnerId,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'phone': phone,
      'note': note,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Thông báo cho chủ phòng (kèm senderId & bookingId để vượt qua Firestore Rules)
    if (realOwnerId != userId) {
      try {
        await NotificationService().sendUserNotification(
          userId: realOwnerId,
          title: 'Có khách đặt lịch xem phòng! 📅',
          body: 'Khách hẹn xem phòng "$effectiveTitle" với SĐT $phone vào ${appointmentDate.day}/${appointmentDate.month}/${appointmentDate.year}.',
          type: 'booking',
          senderId: userId,
          bookingId: bookingRef.id,
        );
      } catch (_) {}
    }
  }

  // Lấy danh sách lịch hẹn của người dùng (đã đặt)
  Future<List<Map<String, dynamic>>> getMyBookings(String userId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .get();

    final list = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();

    // Sắp xếp lịch hẹn mới nhất lên đầu
    list.sort((a, b) {
      final dateA = (a['appointmentDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      final dateB = (b['appointmentDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      return dateB.compareTo(dateA);
    });

    // Bù đắp dữ liệu phòng cho các booking cũ nếu thiếu
    for (var b in list) {
      if ((b['roomTitle'] as String? ?? '').isEmpty) {
        final rId = b['roomId'] as String? ?? '';
        if (rId.isNotEmpty) {
          final r = await getRoomById(rId);
          if (r != null) {
            b['roomTitle'] = r.title;
            b['roomAddress'] = r.address;
            b['roomPrice'] = r.price;
            b['roomImage'] = r.images.isNotEmpty ? r.images.first : '';
          }
        }
      }
    }

    return list;
  }

  // Lấy danh sách lịch hẹn khách gửi đến phòng của mình (owner)
  Future<List<Map<String, dynamic>>> getBookingsForOwner(String ownerId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('ownerId', isEqualTo: ownerId)
        .get();

    final list = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();

    list.sort((a, b) {
      final dateA = (a['appointmentDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      final dateB = (b['appointmentDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      return dateB.compareTo(dateA);
    });

    for (var b in list) {
      if ((b['roomTitle'] as String? ?? '').isEmpty) {
        final rId = b['roomId'] as String? ?? '';
        if (rId.isNotEmpty) {
          final r = await getRoomById(rId);
          if (r != null) {
            b['roomTitle'] = r.title;
            b['roomAddress'] = r.address;
            b['roomPrice'] = r.price;
            b['roomImage'] = r.images.isNotEmpty ? r.images.first : '';
          }
        }
      }
    }

    return list;
  }

  // Cập nhật trạng thái lịch hẹn.
  // Các trạng thái hợp lệ: 'pending' | 'confirmed' | 'cancelled' | 'completed'
  Future<void> updateBookingStatus(String bookingId, String status) async {
    assert(
      ['pending', 'confirmed', 'cancelled', 'completed'].contains(status),
      'status không hợp lệ: $status',
    );

    final doc = await _firestore.collection('bookings').doc(bookingId).get();
    final data = doc.data();
    final guestUserId = data?['userId'] as String? ?? '';
    final ownerId = data?['ownerId'] as String? ?? '';
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    await _firestore.collection('bookings').doc(bookingId).update({
      'status': status,
    });

    // Xác định người nhận thông báo (tránh tự gửi cho chính mình khi tự hủy lịch)
    final isGuestCancelling = currentUid.isNotEmpty && currentUid == guestUserId;
    final recipientId = isGuestCancelling ? ownerId : guestUserId;

    if (recipientId.isNotEmpty && recipientId != currentUid) {
      String title;
      String body;

      switch (status) {
        case 'confirmed':
          title = 'Lịch hẹn đã được xác nhận! ✅';
          body = 'Chủ trọ đã đồng ý lịch hẹn xem phòng của bạn. Vui lòng đến đúng giờ đã hẹn!';
          break;
        case 'cancelled':
          if (isGuestCancelling) {
            title = 'Khách đã hủy lịch hẹn ❌';
            body = 'Người thuê đã hủy lịch hẹn xem phòng của bạn.';
          } else {
            title = 'Lịch hẹn bị từ chối ❌';
            body = 'Rất tiếc, chủ trọ hiện không thể tiếp bạn vào khung giờ đã chọn.';
          }
          break;
        case 'completed':
          title = 'Lịch hẹn đã hoàn thành 🎉';
          body = 'Lịch xem phòng của bạn đã được đánh dấu hoàn thành. Hãy chia sẻ đánh giá về phòng nhé!';
          break;
        default:
          return; // Không gửi thông báo cho trạng thái 'pending'
      }

      try {
        await NotificationService().sendUserNotification(
          userId: recipientId,
          title: title,
          body: body,
          type: 'booking',
          senderId: currentUid,
          bookingId: bookingId,
        );
      } catch (_) {}
    }
  }

  // Lấy thông tin người đăng phòng (AppUser)
  Future<AppUser?> getOwnerProfile(String ownerId) async {
    try {
      final doc = await _firestore.collection('users').doc(ownerId).get();
      if (!doc.exists || doc.data() == null) return null;
      return AppUser.fromMap(doc.data()!, doc.id);
    } catch (_) {
      return null;
    }
  }

  // Lấy thống kê của chủ phòng (số tin đăng, số sao trung bình, danh sách phòng)
  Future<Map<String, dynamic>> getOwnerOverview(String ownerId) async {
    try {
      final rooms = await getMyRooms(ownerId);
      int totalReviews = 0;
      double sumScore = 0.0;
      for (final r in rooms) {
        if (r.totalReviews > 0) {
          totalReviews += r.totalReviews;
          sumScore += (r.averageRating * r.totalReviews);
        }
      }
      final double avgRating =
          totalReviews > 0 ? (sumScore / totalReviews) : 0.0;
      return {
        'roomCount': rooms.length,
        'averageRating': avgRating,
        'totalReviews': totalReviews,
        'rooms': rooms,
      };
    } catch (_) {
      return {
        'roomCount': 0,
        'averageRating': 0.0,
        'totalReviews': 0,
        'rooms': <Room>[],
      };
    }
  }
}
