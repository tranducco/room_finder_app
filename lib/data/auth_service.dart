import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Đăng ký tài khoản
  Future<UserCredential> register(
    String email,
    String password, {
    String fullName = '',
    String phoneNumber = '',
  }) async {
    try {
      // Gọi Firebase Auth tạo tài khoản
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Cập nhật displayName trên Firebase Auth
      if (fullName.isNotEmpty) {
        await userCredential.user?.updateDisplayName(fullName);
      }

      // Khởi tạo Document tương ứng bên collection `users` trong Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'avatarUrl': '',
        'role': 'user',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return userCredential;
    } catch (e) {
      rethrow; // Bắn lỗi ra ngoài UI để xử lý (hiển thị thông báo)
    }
  }

  // 2. Đăng nhập
  Future<UserCredential> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Kiểm tra trạng thái tài khoản (nếu bị khóa thì từ chối và logout)
      final profile = await getUserProfile(userCredential.user!.uid);
      if (profile != null && profile['status'] == 'blocked') {
        await _auth.signOut();
        throw Exception('Tài khoản của bạn đã bị khóa bởi Quản trị viên!');
      }

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // 3. Đăng xuất
  Future<void> logout() async {
    await _auth.signOut();
  }

  // 4. Quên mật khẩu (gửi email thật qua Firebase Auth tiếng Việt + hỗ trợ xác nhận oobCode trong app)
  static const String _defaultContinueLoginUrl =
      'https://phongtro-ai.web.app/#/login';

  Future<void> resetPassword(String email) async {
    final cleanEmail = email.trim();
    try {
      await _auth.setLanguageCode('vi');
    } catch (_) {
      // Bỏ qua nếu nền tảng test/mock không hỗ trợ setLanguageCode
    }
    try {
      await _auth.sendPasswordResetEmail(
        email: cleanEmail,
        actionCodeSettings: ActionCodeSettings(
          url: _defaultContinueLoginUrl,
          handleCodeInApp: false,
        ),
      );
    } on FirebaseAuthException catch (e) {
      // Fallback nếu môi trường triển khai chưa whitelist continueUrl
      if (e.code == 'unauthorized-continue-uri' ||
          e.code == 'invalid-continue-uri' ||
          e.code == 'missing-continue-uri') {
        await _auth.sendPasswordResetEmail(email: cleanEmail);
        return;
      }
      rethrow;
    }
  }

  /// Trích xuất mã `oobCode` từ toàn bộ đường dẫn khôi phục Firebase Auth hoặc từ mã người dùng dán vào.
  static String extractOobCode(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return '';

    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      final fromQuery = uri.queryParameters['oobCode']?.trim();
      if (fromQuery != null && fromQuery.isNotEmpty) return fromQuery;

      if (uri.fragment.isNotEmpty) {
        final fragUri = Uri.tryParse(uri.fragment);
        final fromFrag = fragUri?.queryParameters['oobCode']?.trim();
        if (fromFrag != null && fromFrag.isNotEmpty) return fromFrag;
      }
    }

    final regexMatch = RegExp(r'oobCode=([^&\s#]+)').firstMatch(trimmed);
    if (regexMatch != null) {
      final captured = regexMatch.group(1);
      if (captured != null && captured.isNotEmpty) {
        try {
          return Uri.decodeQueryComponent(captured).trim();
        } catch (_) {
          return captured.trim();
        }
      }
    }

    return trimmed;
  }

  /// Xác minh mã khôi phục (`oobCode`) thật trên Firebase Auth và trả về email của tài khoản.
  Future<String> verifyPasswordResetCode(String codeOrUrl) async {
    final code = extractOobCode(codeOrUrl);
    if (code.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-action-code',
        message: 'Vui lòng nhập mã hoặc liên kết khôi phục từ email.',
      );
    }
    return _auth.verifyPasswordResetCode(code);
  }

  /// Xác nhận đổi mật khẩu mới trực tiếp trên Firebase Auth bằng `oobCode` hợp lệ.
  Future<void> confirmPasswordReset({
    required String codeOrUrl,
    required String newPassword,
  }) async {
    final code = extractOobCode(codeOrUrl);
    if (code.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-action-code',
        message: 'Vui lòng nhập mã hoặc liên kết khôi phục từ email.',
      );
    }
    await _auth.confirmPasswordReset(code: code, newPassword: newPassword);
  }

  /// Chuyển đổi mã lỗi Firebase Auth sang thông báo tiếng Việt dễ hiểu.
  static String mapPasswordResetError(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'Địa chỉ email không đúng định dạng.',
        'user-not-found' =>
          'Không tìm thấy tài khoản nào được đăng ký bằng email này.',
        'too-many-requests' =>
          'Bạn đã thao tác quá nhiều lần. Vui lòng đợi ít phút rồi thử lại.',
        'expired-action-code' =>
          'Liên kết hoặc mã khôi phục đã hết hạn. Vui lòng yêu cầu gửi lại email mới.',
        'invalid-action-code' =>
          'Liên kết hoặc mã khôi phục không hợp lệ hoặc đã được sử dụng.',
        'weak-password' =>
          'Mật khẩu mới quá yếu. Vui lòng chọn mật khẩu mạnh hơn.',
        'user-disabled' => 'Tài khoản này hiện đã bị vô hiệu hóa.',
        'operation-not-allowed' =>
          'Tính năng đặt lại mật khẩu bằng email chưa được kích hoạt trên Firebase.',
        'network-request-failed' =>
          'Lỗi kết nối mạng. Vui lòng kiểm tra Internet và thử lại.',
        _ => error.message?.isNotEmpty == true
            ? error.message!
            : 'Không thể xử lý yêu cầu (${error.code}). Vui lòng thử lại.',
      };
    }
    return 'Đã xảy ra lỗi: ${error.toString()}';
  }

  // 5. Lấy thông tin User Profile từ Firestore
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (_) {
      return null;
    }
  }

  // 6. Cập nhật hồ sơ cá nhân (Firestore + Firebase Auth)
  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
    required String phoneNumber,
    String? avatarUrl,
  }) async {
    final Map<String, dynamic> updates = {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (avatarUrl != null) {
      updates['avatarUrl'] = avatarUrl;
    }

    await _firestore.collection('users').doc(uid).set(
      updates,
      SetOptions(merge: true),
    );

    // Cập nhật Firebase Auth currentUser an toàn
    try {
      final current = _auth.currentUser;
      if (current != null) {
        if (fullName.isNotEmpty) {
          await current.updateDisplayName(fullName);
        }
        // Firebase Auth updatePhotoURL chỉ chấp nhận HTTP/HTTPS URL hợp lệ (< 2048 ký tự)
        if (avatarUrl != null &&
            avatarUrl.isNotEmpty &&
            (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) &&
            avatarUrl.length < 2048) {
          await current.updatePhotoURL(avatarUrl);
        }
        await current.reload();
      }
    } catch (_) {
      // Bỏ qua lỗi cập nhật photoURL phía Auth nếu URL không được Auth provider hỗ trợ
    }
  }

  // 7. Kiểm tra người dùng hiện tại có phải Admin không
  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final profile = await getUserProfile(user.uid);
    return profile != null && profile['role'] == 'admin';
  }

  // 8. Lấy role hiện tại
  Future<String> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return 'user';
    final profile = await getUserProfile(user.uid);
    return (profile?['role'] as String?) ?? 'user';
  }

  // 9. Stream profile người dùng hiện tại
  Stream<DocumentSnapshot<Map<String, dynamic>>>? getCurrentUserProfileStream() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).snapshots();
  }
}

