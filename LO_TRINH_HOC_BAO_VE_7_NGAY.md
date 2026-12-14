# LỘ TRÌNH HỌC VÀ ÔN TẬP BẢO VỆ ĐỒ ÁN TROTOT TRONG 7 NGÀY

> **Mục tiêu:** Sau 7 ngày (mỗi ngày 2–3 tiếng), bạn làm chủ hoàn toàn nghiệp vụ, kiến trúc, CSDL 16 collection, code trọng tâm, demo mượt mà và trả lời tự tin 105 câu hỏi phản biện.

---

### Ngày 1: Nắm chắc Tổng quan, Nghiệp vụ & Bài nói mở đầu
- **Đọc:** Chương 1 và Chương 2 trong `CAM_NANG_BAO_VE_DO_AN_TROTOT.md`.
- **Việc cần làm:**
  - Học thuộc bài giới thiệu 2–3 phút.
  - Phân biệt rõ 4 mức độ (`ĐÃ HOÀN THÀNH`, `ĐANG HOÀN THIỆN`, `MÔ PHỎNG/DEMO`, `CHƯA TRIỂN KHAI`).
  - Trả lời được: User vừa thuê vừa đăng tin ra sao? Guest bị chặn thế nào?

### Ngày 2: Làm chủ Kiến trúc Hệ thống & Routing (F5 / Deep Link)
- **Đọc:** Chương 3 và Mục 5.10 trong Chương 5.
- **Mở code kiểm tra:** `lib/main.dart`, `lib/core/navigation/app_route_codec.dart`, `lib/core/navigation/web_session_storage_web.dart`, `lib/core/guards/admin_guard.dart`.
- **Việc cần làm:** Vẽ lại bằng tay sơ đồ kiến trúc 4 khối (Flutter Client → Firebase Auth/Firestore → Backend Render & Cloud Functions → Gemini/MoMo) và giải thích luồng khôi phục vị trí cuộn khi F5.

### Ngày 3: Làm chủ Cơ sở dữ liệu NoSQL 16 Collection
- **Đọc:** Chương 4 và `DATABASE_RELATIONSHIP.md`.
- **Mở code kiểm tra:** `lib/domain/models/room.dart`, `booking.dart`, `direct_chat.dart`, `package_order.dart`.
- **Việc cần làm:** Thuộc tên và vai trò của **16 collection + 2 subcollection**; giải thích được SQL vs NoSQL, Phi chuẩn hóa (Denormalization), Deterministic ID (`{userId}_{roomId}`, `{roomId}_{tenantId}_{ownerId}`) và cách dọn dữ liệu mồ côi.

### Ngày 4: Làm chủ Bảo mật, Security Rules & Toàn vẹn Dữ liệu
- **Đọc:** Chương 6 và `firestore.rules`.
- **Mở code kiểm tra:** `firestore.rules`, `functions/src/index.ts`, `scripts/firestore_integrity_migration.mjs`.
- **Việc cần làm:** Giải thích được `isAdmin()`, `isNotBlocked()`, cách giấu `GEMINI_API_KEY` trong `system_secrets` (`allow read: if false`), cách chặn client sửa giá/trạng thái `package_orders`, và phân biệt Transaction vs Batch Write.

### Ngày 5: Làm chủ Trọng tâm Kỹ thuật: Chatbot AI RAG & MoMo Sandbox
- **Đọc:** Mục 5.6, 5.7, 5.8 trong Chương 5 và Nhóm 8, 9, 10 trong Chương 9.
- **Mở code kiểm tra:** `lib/data/rag_chat_service.dart`, `ai_service.dart`, `ai_rate_limit_service.dart`, `backend-shared/momo_crypto.ts`, `backend-shared/firestore_ops.ts`, `backend-shared/gemini_proxy.ts`.
- **Việc cần làm:** Nắm chắc luồng 3 bước RAG + chống ảo giác `[ROOM_ID: ...]`, offline fallback, và luồng tạo đơn → HMAC-SHA256 → IPN Webhook → Idempotency → kích hoạt VIP.

### Ngày 6: Thực hành Chạy Demo + Luyện 30 Câu Phản biện Khó
- **Đọc:** Chương 10, Chương 13 và `30_CAU_HOI_PHAN_BIEN_QUAN_TRONG.md`.
- **Việc cần làm:**
  - Chạy `flutter analyze` và `flutter test` kiểm tra máy sẵn sàng.
  - Bấm giờ tập chạy trọn vẹn kịch bản demo + thuyết trình **15–18 phút** (ít nhất 2 lần).
  - Tập trả lời thẳng thắn 8 điểm yếu ở Chương 13 mà không lúng túng.

### Ngày 7: Tổng duyệt & Chạy Checklist
- **Đọc:** Chương 12 (Thuật ngữ) và `CHECKLIST_TRUOC_KHI_BAO_VE.md`.
- **Việc cần làm:**
  - Chạy lại toàn bộ kịch bản demo trên `https://phongtro-ai.web.app` bằng đúng tài khoản Admin + User A + User B sẽ dùng hôm bảo vệ.
  - Ngủ đủ giấc để giữ tinh thần tỉnh táo!
