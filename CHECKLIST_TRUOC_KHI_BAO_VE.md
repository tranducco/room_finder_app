# CHECKLIST CHUẨN BỊ TRƯỚC KHI BẢO VỆ ĐỒ ÁN TROTOT

> Hãy rà soát toàn bộ danh sách này **tối thiểu 1 ngày trước buổi bảo vệ** và kiểm tra lại **30 phút trước khi vào phòng thi**.

---

## 1. Kiểm tra Hạ tầng & Dịch vụ Live (1 ngày trước)
- [ ] Truy cập `https://phongtro-ai.web.app` kiểm tra trang Web tải nhanh, hiển thị đủ ảnh phòng và khối **Phòng trọ theo địa điểm** (Hà Nội, TP.HCM, Đà Nẵng, Bình Dương, Đồng Nai...).
- [ ] Đánh thức Server Backend Render: mở `https://room-finder-app-o3aq.onrender.com/health` kiểm tra trả về `{"status":"ok"}`.
- [ ] Kiểm tra trạng thái Gemini API Key trong **Admin Dashboard → Tab Cấu hình AI**: bấm nút **Test kết nối Gemini** đảm bảo trả về thành công.
- [ ] Cài sẵn file `app-release.apk` (hoặc build mới từ `flutter build apk --release`) lên điện thoại Android phòng trường hợp hội đồng muốn xem bản Mobile trực tiếp.

## 2. Chuẩn bị Tài khoản Demo (Viết sẵn ra giấy / Note mở nhanh)
- [ ] **Tài khoản Admin:** Ghi sẵn Email + Mật khẩu tài khoản có `role: 'admin'` trong `users`.
- [ ] **Tài khoản Chủ trọ (User A):** Dùng 1 tài khoản trong danh sách CSV (`scripts/seeded_users_200_vietnam.csv`, ví dụ `minhanh@gmail.com` / `Minhanh123@`) có sẵn phòng đã duyệt để demo sửa phòng, nhận lịch hẹn, mua gói VIP.
- [ ] **Tài khoản Người thuê (User B):** Dùng 1 tài khoản khác để demo Lưu tin, Đặt lịch xem phòng, Chat 1-1 hai chiều và Hỏi Chatbot AI.
- [ ] Kiểm tra lại cả 2 tài khoản đều đang ở `status: 'active'` (không bị `blocked`), và `api_limits/{uid}` chưa chạm mốc 50 câu/ngày.

## 3. Kiểm tra Source Code & Terminal tại máy Demo
- [ ] Mở sẵn thư mục `e:\DATN\room_finder_app` trong VS Code / IDE.
- [ ] Mở sẵn 5 tab file cốt lõi để giảng viên hỏi là bật ngay:
  1. `lib/main.dart` (Routing + F5 restoration)
  2. `firestore.rules` (Phân quyền 16 collection + `system_secrets`)
  3. `lib/data/rag_chat_service.dart` (RAG 3 bước + Anti-hallucination)
  4. `backend-shared/momo_crypto.ts` & `firestore_ops.ts` (HMAC-SHA256 + VIP)
  5. `functions/src/index.ts` (Auto-moderation + Cleanup triggers)
- [ ] Chạy kiểm tra trước ở nhà:
  - `flutter analyze` → `No issues found!`
  - `flutter test` → `100/100` Pass.
- [ ] Chuẩn bị sẵn bản ảnh chụp màn hình / video quay dự phòng luồng demo phòng trường hợp mạng Wifi phòng bảo vệ bị chập chờn.

## 4. Kiểm tra 30 phút trước khi trình bày
- [ ] Tắt thông báo Zalo/Messenger/Facebook trên máy tính chiếu slide.
- [ ] Mở sẵn 3 cửa sổ trình duyệt sạch (hoặc 1 Chrome thường + 1 Chrome Ẩn danh để demo Chat 1-1 hai người cùng lúc):
  - Tab 1: `https://phongtro-ai.web.app` (đã vào sẵn trang chủ, đánh thức Render).
  - Tab 2: Slide thuyết trình (chứa 2 sơ đồ PlantUML kiến trúc & CSDL 16 collection).
  - Cửa sổ ẩn danh: Đăng nhập sẵn tài khoản User thứ 2 để demo Chat realtime & Đặt lịch.
- [ ] Cắm sạc laptop, kiểm tra kết nối HDMI/máy chiếu, để điện thoại chế độ im lặng.
- [ ] Đọc lại **Bài giới thiệu 2–3 phút** (Chương 1) và **`30_CAU_HOI_PHAN_BIEN_QUAN_TRONG.md`**.
