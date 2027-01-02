import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/models/app_user.dart';
import '../domain/models/report.dart';
import '../domain/models/room.dart';
import 'rag_chat_service.dart';
import 'room_service.dart';

class AdminDashboardStats {
  final int totalRooms;
  final int availableRooms;
  final int pendingRooms;
  final int rentedRooms;
  final int hiddenRooms;
  final int rejectedRooms;
  final int totalUsers;
  final int blockedUsers;
  final int totalBookings;
  final int totalReports;
  final int pendingReports;
  final int totalAiSessions;

  AdminDashboardStats({
    required this.totalRooms,
    required this.availableRooms,
    required this.pendingRooms,
    required this.rentedRooms,
    required this.hiddenRooms,
    required this.rejectedRooms,
    required this.totalUsers,
    required this.blockedUsers,
    required this.totalBookings,
    required this.totalReports,
    required this.pendingReports,
    this.totalAiSessions = 0,
  });
}

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<int> _safeCollectionCount(String collectionName) async {
    try {
      final agg = await _firestore.collection(collectionName).count().get();
      return agg.count ?? 0;
    } catch (_) {
      try {
        final snap = await _firestore.collection(collectionName).get();
        return snap.docs.length;
      } catch (_) {
        return 0;
      }
    }
  }

  Future<int> _safeBlockedUsersCount() async {
    try {
      final agg = await _firestore
          .collection('users')
          .where('status', isEqualTo: 'blocked')
          .count()
          .get();
      return agg.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  // 1. Thống kê toàn hệ thống (chạy song song & dùng aggregate count phía server tiết kiệm reads)
  Future<AdminDashboardStats> getDashboardStats({
    List<Room>? preloadedRooms,
    List<Report>? preloadedReports,
  }) async {
    final roomsFuture = preloadedRooms != null
        ? Future.value(preloadedRooms)
        : RoomService().getRooms();
    final reportsFuture = preloadedReports != null
        ? Future.value(preloadedReports)
        : getAllReports();
    final totalUsersFuture = _safeCollectionCount('users');
    final blockedUsersFuture = _safeBlockedUsersCount();
    final bookingsCountFuture = _safeCollectionCount('bookings');
    final aiSessionsCountFuture = _safeCollectionCount('chat_histories');

    final results = await Future.wait<dynamic>([
      roomsFuture,
      reportsFuture,
      totalUsersFuture,
      blockedUsersFuture,
      bookingsCountFuture,
      aiSessionsCountFuture,
    ]);

    final rooms = results[0] as List<Room>;
    final reports = results[1] as List<Report>;
    final totalUsers = results[2] as int;
    final blockedUsers = results[3] as int;
    final bookingsCount = results[4] as int;
    final totalAiSessions = results[5] as int;

    int available = 0;
    int pending = 0;
    int rented = 0;
    int hidden = 0;
    int rejected = 0;

    for (final room in rooms) {
      switch (room.status) {
        case 'available':
          available++;
          break;
        case 'pending_approval':
          pending++;
          break;
        case 'rented':
          rented++;
          break;
        case 'hidden':
          hidden++;
          break;
        case 'rejected':
          rejected++;
          break;
        default:
          available++;
      }
    }

    int pendingReports = 0;
    for (final report in reports) {
      if (report.status == 'pending') {
        pendingReports++;
      }
    }

    return AdminDashboardStats(
      totalRooms: rooms.length,
      availableRooms: available,
      pendingRooms: pending,
      rentedRooms: rented,
      hiddenRooms: hidden,
      rejectedRooms: rejected,
      totalUsers: totalUsers,
      blockedUsers: blockedUsers,
      totalBookings: bookingsCount,
      totalReports: reports.length,
      pendingReports: pendingReports,
      totalAiSessions: totalAiSessions,
    );
  }

  // 2. Quản lý người dùng
  Future<List<AppUser>> getAllUsers() async {
    final snap = await _firestore.collection('users').get();
    return snap.docs.map((d) => AppUser.fromMap(d.data(), d.id)).toList();
  }

  Future<void> toggleUserBlock(String uid, bool isBlocked) async {
    final batch = _firestore.batch();
    batch.update(_firestore.collection('users').doc(uid), {
      'status': isBlocked ? 'blocked' : 'active',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Đồng bộ trạng thái hiển thị phòng trọ khi khóa / mở khóa tài khoản
    try {
      final roomsSnap = await _firestore
          .collection('rooms')
          .where('ownerId', isEqualTo: uid)
          .get();
      for (final doc in roomsSnap.docs) {
        final data = doc.data();
        final status = data['status'] as String? ?? '';
        if (isBlocked && status == 'available') {
          batch.update(doc.reference, {
            'status': 'hidden',
            'hiddenByAccountBlock': true,
          });
        } else if (!isBlocked &&
            status == 'hidden' &&
            data['hiddenByAccountBlock'] == true) {
          batch.update(doc.reference, {
            'status': 'available',
            'hiddenByAccountBlock': FieldValue.delete(),
          });
        }
      }
      RoomService.invalidateCache();
    } catch (_) {}

    await batch.commit();
  }

  Future<void> changeUserRole(String uid, String newRole) async {
    await _firestore.collection('users').doc(uid).update({
      'role': newRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Room>> getUserRooms(String userId) async {
    final snap = await _firestore
        .collection('rooms')
        .where('ownerId', isEqualTo: userId)
        .get();
    return snap.docs.map((d) => Room.fromMap(d.data(), d.id)).toList();
  }

  // 3. Quản lý báo cáo vi phạm
  Future<List<Report>> getAllReports() async {
    final snap = await _firestore.collection('reports').get();
    final list = snap.docs.map((d) => Report.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) {
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return list;
  }

  Future<void> createReport(Report report) async {
    final cleanRoomId = report.roomId.trim();
    final cleanReporterId = report.reporterId.trim();
    if (cleanRoomId.isNotEmpty && cleanRoomId != 'general_dispute') {
      final roomSnap =
          await _firestore.collection('rooms').doc(cleanRoomId).get();
      if (!roomSnap.exists) {
        throw Exception('Phòng trọ được báo cáo không tồn tại.');
      }
      final ownerId = (roomSnap.data()?['ownerId'] ?? '').toString().trim();
      if (cleanReporterId.isNotEmpty && ownerId == cleanReporterId) {
        throw Exception('Bạn không thể tự báo cáo tin đăng của chính mình.');
      }
      if (cleanReporterId.isNotEmpty) {
        final myReports = await _firestore
            .collection('reports')
            .where('reporterId', isEqualTo: cleanReporterId)
            .get();
        final hasPendingDuplicate = myReports.docs.any((doc) {
          final d = doc.data();
          final rId = (d['roomId'] ?? '').toString().trim();
          final st = (d['status'] ?? 'pending').toString().trim();
          return rId == cleanRoomId && st == 'pending';
        });
        if (hasPendingDuplicate) {
          throw Exception(
            'Bạn đã gửi báo cáo cho tin đăng này và đang chờ Quản trị viên xử lý.',
          );
        }
      }
    }
    await _firestore.collection('reports').add(report.toMap());
  }

  Future<void> resolveReport({
    required String reportId,
    required String roomId,
    required bool hideRoom,
    required String adminNote,
  }) async {
    final batch = _firestore.batch();

    final reportRef = _firestore.collection('reports').doc(reportId);
    batch.update(reportRef, {
      'status': 'resolved',
      'resolvedAt': FieldValue.serverTimestamp(),
      'adminNote': adminNote,
    });

    if (hideRoom && roomId.isNotEmpty) {
      final roomRef = _firestore.collection('rooms').doc(roomId);
      batch.update(roomRef, {
        'status': 'hidden',
      });
    }

    await batch.commit();
    if (hideRoom && roomId.isNotEmpty) {
      RoomService.invalidateCache();
    }
  }

  Future<void> dismissReport({
    required String reportId,
    required String adminNote,
  }) async {
    await _firestore.collection('reports').doc(reportId).update({
      'status': 'dismissed',
      'resolvedAt': FieldValue.serverTimestamp(),
      'adminNote': adminNote,
    });
  }

  // 4. Quản lý AI Knowledge & System Settings
  static Map<String, dynamic>? _cachedAiKnowledge;
  static DateTime? _lastAiKnowledgeFetch;

  Future<Map<String, dynamic>> getAiKnowledge() async {
    final now = DateTime.now();
    if (_cachedAiKnowledge != null &&
        _lastAiKnowledgeFetch != null &&
        now.difference(_lastAiKnowledgeFetch!) < const Duration(minutes: 2)) {
      return Map<String, dynamic>.from(_cachedAiKnowledge!);
    }

    try {
      final doc = await _firestore
          .collection('system_settings')
          .doc('ai_knowledge')
          .get();
      if (doc.exists && doc.data() != null) {
        final data = Map<String, dynamic>.from(doc.data()!);
        data.remove('apiKey'); // Không trả secret apiKey ra client
        data['modelName'] = RagChatService.normalizeModelName(data['modelName'] as String?);
        _cachedAiKnowledge = data;
        _lastAiKnowledgeFetch = now;
        return Map<String, dynamic>.from(data);
      }
    } catch (_) {}

    // Giá trị cấu hình mặc định chuẩn đồ án (Gemini Flash-Lite siêu tốc & Gemini 3.8 Flash)
    final defaultKnowledge = {
      'botName': 'Trợ lý Trọ Tốt',
      'modelName': 'gemini-flash-lite-latest',
      'temperature': 0.5,
      'systemPrompt':
          'Bạn là Trợ lý ảo AI thông minh của ứng dụng Trọ Tốt, chuyên tư vấn tìm kiếm và thuê phòng trọ tại Việt Nam. '
          'Hãy trả lời lịch sự, thân thiện, súc tích. Chỉ tư vấn nội dung xoay quanh: tìm phòng, giá thuê trung bình, hợp đồng, cọc trọ. '
          'Từ chối các chủ đề ngoài lề một cách nhã nhặn.',
      'faqs': [
        {
          'question': 'Giá phòng trọ trung bình ở Cầu Giấy là bao nhiêu?',
          'answer': 'Khu vực Cầu Giấy phòng khép kín dao động từ 2.5 - 4.5 triệu/tháng tùy diện tích và tiện ích.'
        },
        {
          'question': 'Khi ký hợp đồng thuê trọ cần chú ý những gì?',
          'answer': 'Cần lưu ý: Tiền cọc (thường 1 tháng), cách tính giá điện theo biểu giá bán lẻ điện sinh hoạt EVN, giá nước (theo m³ hoặc khoán người/tháng), ngày thanh toán và thời hạn báo trước khi trả phòng.'
        },
        {
          'question': 'Làm thế nào để đặt lịch xem phòng trên app?',
          'answer': 'Bấm vào chi tiết phòng bạn thích, nhấn nút "Đặt lịch xem phòng", chọn ngày giờ và gửi số điện thoại.'
        }
      ],
      'updatedAt': null,
    };
    _cachedAiKnowledge = defaultKnowledge;
    _lastAiKnowledgeFetch = now;
    return Map<String, dynamic>.from(defaultKnowledge);
  }

  Future<void> saveAiKnowledge(Map<String, dynamic> data) async {
    _cachedAiKnowledge = null; // Invalidate cache để cập nhật ngay
    final sanitized = Map<String, dynamic>.from(data);
    final newApiKey = (sanitized.remove('apiKey') as String? ?? '').trim();

    if (sanitized.containsKey('modelName')) {
      sanitized['modelName'] =
          RagChatService.normalizeModelName(sanitized['modelName'] as String?);
    }

    // Luôn xóa trường apiKey khỏi document công khai system_settings/ai_knowledge
    sanitized['apiKey'] = FieldValue.delete();
    sanitized['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('system_settings').doc('ai_knowledge').set(
          sanitized,
          SetOptions(merge: true),
        );

    if (newApiKey.isNotEmpty) {
      await saveAiApiKeySecret(newApiKey);
    }
  }

  /// Lưu Gemini API Key vào collection bảo mật `system_secrets/ai_config`
  /// (client không có quyền đọc; chỉ Admin ghi & Server Admin SDK đọc).
  Future<void> saveAiApiKeySecret(String apiKey) async {
    final clean = apiKey.trim();
    if (clean.isEmpty) return;
    await _firestore.collection('system_secrets').doc('ai_config').set({
      'apiKey': clean,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

