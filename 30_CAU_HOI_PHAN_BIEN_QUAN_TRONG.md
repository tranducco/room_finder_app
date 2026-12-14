# 30 CÂU HỎI PHẢN BIỆN QUAN TRỌNG NHẤT (ÔN CẤP TỐC)

> Bộ 30 câu hỏi có xác suất bị hội đồng hỏi cao nhất, kèm câu trả lời ngắn gọn, chính xác theo source code thực tế của **TroTot**.

---

**1. Tại sao em chọn Firebase (NoSQL) thay vì MySQL (SQL)?**
→ Vì Firestore hỗ trợ đồng bộ realtime (`.snapshots()`) cực tốt cho Chat 1-1, Thông báo và cập nhật thanh toán; tích hợp sẵn Firebase Auth và `firestore.rules`; giúp một sinh viên hoàn thiện hệ thống đa nền tảng nhanh và ổn định. *(Đánh đổi: không có `JOIN` và `CASCADE DELETE`, phải xử lý bằng phi chuẩn hóa và `WriteBatch`/Cloud Function).*

**2. Firestore không có Khóa ngoại (Foreign Key), làm sao đảm bảo toàn vẹn dữ liệu?**
→ Kiểm tra ở 3 lớp: (1) Service kiểm tra trước khi ghi, (2) `firestore.rules` dùng `exists(...)` và `get(...)` xác minh document cha tồn tại (như `rooms/{roomId}` khi tạo `bookings`/`favorites`/`reviews`), và (3) Backend Admin SDK.

**3. Nếu xóa một User hoặc một Phòng thì các dữ liệu liên quan xử lý thế nào để không thành dữ liệu mồ côi?**
→ Khi xóa phòng: `RoomService.deleteRoom` chạy `WriteBatch` và Cloud Function `onRoomDeletedCleanup` tự xóa `favorites`, hủy `bookings` mở và hủy `room_promotions`, nhưng giữ lại `package_orders`/`payment_transactions` để kiểm toán. Khi xóa User qua `/deleteUserAccount`, hệ thống dọn `favorites`, `api_limits`, `notifications`, `chat_histories`, `rooms`, hủy `bookings` mở và xóa Auth (chặn xóa Admin cuối cùng).

**4. Tại sao phải tách `system_secrets` khỏi `system_settings`?**
→ `system_settings/ai_knowledge` cần cho Client đọc (tên bot, model, FAQ), còn `system_secrets/ai_config` chứa `GEMINI_API_KEY`. Tách riêng để `firestore.rules` khóa đọc hoàn toàn từ Client (`allow read: if false`), chỉ Backend Admin SDK đọc được.

**5. `GEMINI_API_KEY` được bảo vệ thế nào để không lộ khi dịch ngược APK hoặc Inspect Web?**
→ Client không chứa API Key nào. Toàn bộ request AI đi qua Backend Proxy `/aiChatProxy` kèm Firebase ID Token; Backend mới lấy key từ biến môi trường hoặc `system_secrets/ai_config` để gọi Gemini.

**6. Chatbot của em có thực sự dùng RAG không? AI có tự truy cập Firestore không?**
→ Có theo mô hình **Hybrid Structured RAG 3 bước** (Intent Extraction → Truy xuất & chấm điểm Top 5 phòng Firestore → Prompt Injection). AI **không** tự truy cập Firestore; code Dart `RagChatService` truy xuất và chọn Top 5 phòng rồi mới nhồi vào System Instruction gửi cho Gemini. *(Chưa dùng Vector Embedding Search).*

**7. Nếu Gemini bịa mã phòng hoặc trả lời sai giá thì sao?**
→ Hệ thống ép AI chọn trong Top 5 phòng có sẵn `[MÃ: roomId]`, Client chỉ dựng thẻ `RoomCard` từ ID có thật trong Firestore và xóa tag thô. Nếu không có phòng phù hợp, `Eval 6` đảm bảo AI không bịa phòng.

**8. Làm sao Chatbot không nhầm *"100k tiền nước"* thành ngân sách tìm phòng 100.000đ?**
→ Bộ trích xuất cục bộ `_extractIntentFallback` nhận diện từ khóa chi phí/thủ tục (`tiền nước`, `tiền điện`, `hợp đồng`, `cọc`) để đặt `isRoomSearchQuery = false` và bỏ qua mức giá `< 500.000đ`.

**9. Nếu hết quota Gemini hoặc server Render mất kết nối thì Chatbot có chết không?**
→ Không. Backend có vòng fallback qua nhiều model Gemini Flash; nếu vẫn lỗi, Client kích hoạt `_generateSmartOfflineResponse` trả lời từ FAQ và Top 3 phòng cục bộ.

**10. Cơ chế giới hạn 50 câu hỏi AI/ngày hoạt động thế nào và chống race condition ra sao?**
→ `AiRateLimitService.checkAndIncrement` dùng `Firestore.runTransaction` (atomic) đọc và tăng `requestCount` trên `api_limits/{uid}`, hết ngày tự reset về `1`.

**11. Tại sao dùng MoMo Sandbox? Nếu thanh toán thành công nhưng mất mạng không nhận được IPN Webhook thì sao?**
→ Sandbox dùng để mô phỏng đầy đủ quy trình kỹ thuật vì Production đòi hỏi giấy phép doanh nghiệp. Nếu mất IPN, user bấm nút *"Kiểm tra kết quả ngay"* trên `PaymentProcessingScreen` để gọi `/checkPaymentStatus` đối soát trực tiếp qua MoMo Query API.

**12. Làm sao chống hacker sửa giá gói VIP từ 69k xuống 1k hoặc sửa thẳng `status = 'completed'` ở Client?**
→ Client chỉ gửi `packageId` (`gold`), Server tự đọc giá chuẩn từ `package_plans`; `firestore.rules` cấm Client thường ghi `package_orders`, `payment_transactions`, `room_promotions`; còn IPN Webhook được xác minh bằng chữ ký **HMAC-SHA256** (`crypto.timingSafeEqual`) và kiểm tra khớp `amount`.

**13. Nếu IPN Webhook gửi lặp 2 lần cho cùng một đơn hàng thì gói VIP có bị cộng gấp đôi ngày không?**
→ Không, nhờ kiểm tra **Idempotency** trên backend: nếu `orderData.status === 'completed'` thì trả ngay HTTP 204 và bỏ qua.

**14. Gói VIP hết hạn thì xử lý thế nào?**
→ Ở Client/Model, `Room.isPromotedActive` kiểm tra `packageExpiresAt` so với hiện tại và lập tức trả `effectivePriority = 0`. Ở Backend, Cloud Function `checkExpiredPromotions` chạy mỗi 6 giờ để reset DB và gửi thông báo hết hạn.

**15. Tại sao hệ thống cho một User vừa đi thuê vừa đăng tin? Làm sao tránh tự đặt lịch/tự đánh giá mình?**
→ Thiết kế 1 tài khoản đa vai trò giống Chợ Tốt giúp tiện lợi; `MyBookingsScreen` và `ChatListScreen` tách tab 2 chiều rõ ràng. Cả Service và `firestore.rules` đều chặn `ownerId != request.auth.uid` khi tạo Booking, Review và DirectChat.

**16. Nếu hai người cùng đặt lịch xem một phòng thì xử lý thế nào?**
→ Đặt lịch xem phòng không khóa phòng (nhiều khách có thể hẹn xem), chủ phòng xem danh sách ở `MyBookingsScreen` và chủ động Xác nhận hoặc Từ chối từng lịch.

**17. Làm sao biết người dùng có quyền sửa hoặc xóa một phòng?**
→ Kiểm tra `resource.data.ownerId == request.auth.uid` (hoặc `isAdmin()`) trong `firestore.rules`, đồng thời cấm user tự đổi `status` thành `'available'` hoặc sửa `priority`/`averageRating`.

**18. Làm sao tránh trùng lặp trong `favorites` và `direct_chats`?**
→ Dùng Document ID ghép xác định: `favorites` dùng `${userId}_${roomId}`, `direct_chats` dùng `${roomId}_${tenantId}_${ownerId}`.

**19. Em quản lý State Management bằng gì? Có dùng Bloc hay Provider không?**
→ Không dùng thư viện ngoài; dùng `StatefulWidget` + `setState`, `StreamBuilder`/`StreamSubscription` lắng nghe Firestore realtime, và Static In-Memory Cache (TTL 30s/2 phút) ở tầng Service.

**20. Tại sao `RoomService.getRooms()` tải phòng về lọc ở Client mà không lọc 100% bằng `.where()` trên Firestore?**
→ Vì Firestore không hỗ trợ tìm chuỗi con (`contains`) tiếng Việt và giới hạn bất đẳng thức nhiều trường cùng lúc. Với quy mô đồ án (~1.500 phòng), tải kèm cache 30s rồi lọc trong Dart (`filterAndSort`) cho phép kết hợp 8 bộ lọc mượt mà. *(Nếu lên hàng trăm nghìn phòng sẽ chuyển sang Algolia/Typesense).*

**21. Khi số lượng phòng tăng lên hàng trăm nghìn thì hệ thống cần nâng cấp gì?**
→ Tách lọc thô + phân trang `limit/startAfterDocument` hoặc đồng bộ sang Algolia/Typesense; chuyển ảnh Base64 sang Firebase Cloud Storage URL.

**22. Tại sao ảnh tải lên lại lưu Base64 trong Firestore? Nhược điểm là gì?**
→ Do dùng gói Firebase Spark miễn phí chưa bật Cloud Storage (Blaze). Nhược điểm là nặng document (trần 1 MiB); em đã khắc phục tạm bằng nén ảnh + LRU Cache 100 ảnh (`_Base64MemoryCache`) + giới hạn ảnh chat ≤ 750KB trong Rules.

**23. Làm sao ứng dụng Web giữ nguyên trang tìm kiếm, bộ lọc và vị trí cuộn khi nhấn F5 hoặc Back?**
→ Lưu toàn bộ bộ lọc & số trang lên URL (`/search?...`) qua `AppRouteCodec` + `window.history.replaceState`, và lưu `scrollOffset`/snapshot vào `window.sessionStorage` theo từng URL; `onGenerateInitialRoutes` dựng lại đúng màn hình khi F5.

**24. Nếu mở trực tiếp URL `/#/room-detail/room_1` ở tab mới hoặc phòng đã bị xóa thì xử lý sao?**
→ `RoomDetailScreen` đọc `roomId` từ URL và tự gọi `getRoomById(roomId)` từ Firestore (không phụ thuộc arguments). Nếu không tồn tại hoặc bị ẩn/từ chối, màn hình hiện thông báo rõ ràng và nút về Trang chủ.

**25. Tại sao mở URL con trên Firebase Hosting rồi nhấn F5 lại không bị lỗi 404?**
→ Nhờ `firebase.json` cấu hình `rewrites` chuyển mọi route `**` về `/index.html` để Flutter Web Router xử lý.

**26. Tại sao lại có thêm `payment-server` trên Render bên cạnh `functions`?**
→ Cả hai dùng chung logic `backend-shared/`. Render chạy miễn phí Express phục vụ `/aiChatProxy` và `/createMoMoPayment` gọi ra ngoài (Gemini/MoMo) không vướng giới hạn outbound gói Spark, còn Cloud Functions lo Triggers và Cron 6h. *(Dùng `BackendWarmupService` ping `/health` mỗi 12 phút giảm cold start).*

**27. Phân biệt `Transaction` và `Batch Write` trong code của em?**
→ `Transaction` (`AiRateLimitService`) đọc rồi mới ghi theo khóa lạc quan để đếm quota chính xác khi gửi đồng thời; `Batch Write` (`DirectChatService.sendMessage`, `activatePromotionForOrder`) ghi/xóa nhiều document cùng lúc một cách nguyên tử.

**28. Trong `AdminReportsTab`, Admin xử lý được những gì khi có tin bị tố cáo?**
→ Xem chi tiết cả Người gửi báo cáo và Chủ phòng, Xem phòng, Bác bỏ, Gỡ tin vi phạm, hoặc bấm gửi thông báo riêng cho từng người. Ngoài ra đủ 5 báo cáo sẽ tự động ẩn phòng qua `onReportCreatedAutoModerate`.

**29. Bộ kiểm thử tự động của em đạt kết quả thế nào và có giới hạn gì?**
→ `flutter analyze` đạt 0 lỗi; `flutter test` đạt **100/100 Pass** trên 17 file test (gồm unit, widget, RAG evaluation, navigation restoration). Giới hạn: chạy với dữ liệu giả lập/`MockClient`, chưa có Firebase Emulator test tự động cho `firestore.rules`.

**30. Nếu có thêm 1 tháng phát triển, em sẽ cải thiện những gì đầu tiên?**
→ (1) Chuyển ảnh sang Firebase Storage, (2) Gắn Algolia/Typesense + FCM Push Notification, (3) Bổ sung khóa chống trùng báo cáo `{reporterId}_{roomId}`, test Emulator cho Security Rules và kết nối MoMo Production.
