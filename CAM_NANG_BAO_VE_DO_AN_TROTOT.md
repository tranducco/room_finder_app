# CẨM NANG HỌC TẬP VÀ ÔN TẬP BẢO VỆ ĐỒ ÁN TỐT NGHIỆP: TROTOT

> **Tên đề tài:** Xây dựng ứng dụng đa nền tảng cho thuê phòng trọ bằng Flutter tích hợp Chatbot AI tư vấn người dùng  
> **Tên ứng dụng:** TroTot (`room_finder_app`)  
> **Ngành:** Hệ thống thông tin  
> **Phạm vi đối chiếu:** Tài liệu được biên soạn trực tiếp từ toàn bộ mã nguồn thực tế trong repository (`lib/`, `functions/`, `payment-server/`, `backend-shared/`, `firestore.rules`, `firestore.indexes.json`, `test/`, `.github/workflows/ci_cd.yml`). Không hư cấu tính năng hay số liệu kiểm thử.

---

## QUY ƯỚC PHÂN LOẠI TRẠNG THÁI TRONG TÀI LIỆU

Để bạn trả lời trung thực, tự tin và không bị giảng viên bắt bẻ khi phản biện, mọi tính năng và thành phần công nghệ trong cẩm nang được gắn nhãn rõ theo 4 mức độ:

| Nhãn trạng thái | Ý nghĩa thực tế trong mã nguồn TroTot |
|---|---|
| **[ĐÃ HOÀN THÀNH]** | Có mã nguồn đầy đủ, có thể chạy/thao tác thực tế và đã kiểm chứng qua code/test. |
| **[ĐANG HOÀN THIỆN]** | Đã triển khai phần lõi nhưng còn giới hạn kỹ thuật hoặc chưa phủ hết mọi kịch bản biên. |
| **[MÔ PHỎNG/DEMO]** | Phục vụ trình diễn quy trình nghiệp vụ, chưa kết nối hạ tầng thanh toán/dữ liệu thương mại thật. |
| **[CHƯA TRIỂN KHAI]** | Mới ở mức ý tưởng, đề xuất mở rộng hoặc chưa có code thực thi. |

---

## MỤC LỤC TỔNG THỂ

- [CHƯƠNG 1. TỔNG QUAN ĐỒ ÁN](#chương-1-tổng-quan-đồ-án)
- [CHƯƠNG 2. PHÂN TÍCH NGHIỆP VỤ](#chương-2-phân-tích-nghiệp-vụ)
- [CHƯƠNG 3. KIẾN TRÚC HỆ THỐNG](#chương-3-kiến-trúc-hệ-thống)
- [CHƯƠNG 4. PHÂN TÍCH VÀ THIẾT KẾ CƠ SỞ DỮ LIỆU](#chương-4-phân-tích-và-thiết-kế-cơ-sở-dữ-liệu)
- [CHƯƠNG 5. GIẢI THÍCH CHI TIẾT CÁC CHỨC NĂNG KỸ THUẬT](#chương-5-giải-thích-chi-tiết-các-chức-năng-kỹ-thuật)
- [CHƯƠNG 6. BẢO MẬT VÀ TÍNH TOÀN VẸN DỮ LIỆU](#chương-6-bảo-mật-và-tính-toán-toàn-vẹn-dữ-liệu)
- [CHƯƠNG 7. TRIỂN KHAI HỆ THỐNG](#chương-7-triển-khai-hệ-thống)
- [CHƯƠNG 8. KIỂM THỬ VÀ ĐÁNH GIÁ](#chương-8-kiểm-thử-và-đánh-giá)
- [CHƯƠNG 9. BỘ CÂU HỎI VÀ TRẢ LỜI BẢO VỆ (105 CÂU)](#chương-9-bộ-câu-hỏi-và-trả-lời-bảo-vệ)
- [CHƯƠNG 10. KỊCH BẢN BẢO VỆ TRỰC TIẾP (15–20 PHÚT)](#chương-10-kịch-bản-bảo-vệ-trực-tiếp)
- [CHƯƠNG 11. DANH SÁCH FILE CODE CẦN THUỘC](#chương-11-danh-sách-file-code-cần-thuộc)
- [CHƯƠNG 12. BẢNG THUẬT NGỮ CHUYÊN NGÀNH](#chương-12-bảng-thuật-ngữ-chuyên-ngành)
- [CHƯƠNG 13. NHỮNG ĐIỂM YẾU CẦN CHUẨN BỊ TRƯỚC KHI BẢO VỆ](#chương-13-những-điểm-yếu-cần-chuẩn-bị-trước-khi-bảo-vệ)

---

# CHƯƠNG 1. TỔNG QUAN ĐỒ ÁN

### 1.1. Tên đề tài
**"Xây dựng ứng dụng đa nền tảng cho thuê phòng trọ bằng Flutter tích hợp Chatbot AI tư vấn người dùng"** — Tên sản phẩm: **TroTot**.

### 1.2. Lý do chọn đề tài
1. **Nhu cầu thực tế lớn:** Sinh viên, người lao động trẻ và người đi làm ở các đô thị (Hà Nội, TP.HCM, Đà Nẵng, Huế, Nghệ An...) có nhu cầu tìm phòng trọ liên tục nhưng thông tin trên mạng xã hội phân tán, thiếu chuẩn hóa và dễ gặp tin ảo.
2. **Bài toán công nghệ ngành Hệ thống thông tin:** Xây dựng một hệ thống khép kín từ giao diện người dùng đa nền tảng (Web + Mobile) đến cơ sở dữ liệu thời gian thực, bảo mật phân quyền nhiều lớp, thanh toán điện tử và tích hợp trí tuệ nhân tạo (AI) có kiểm soát ngữ cảnh dữ liệu thực.
3. **Tính thực tiễn của AI:** Người thuê thường không nhớ hết các tiêu chí lọc phức tạp mà muốn hỏi bằng ngôn ngữ tự nhiên (ví dụ: *"Tìm phòng gần Bách Khoa dưới 3 triệu có điều hòa"*). Việc tích hợp Gemini kết hợp truy xuất dữ liệu từ Firestore giúp giải quyết đúng nhu cầu này.

### 1.3. Bài toán thực tế mà ứng dụng giải quyết
TroTot giải quyết bài toán kết nối hai chiều **Người đi thuê phòng** ↔ **Chủ phòng trọ** dưới sự giám sát của **Quản trị viên (Admin)** trên một nền tảng thống nhất, minh bạch giá thuê, tiền cọc, điện/nước, vị trí địa lý trên bản đồ và hỗ trợ tư vấn nhanh bằng AI.

### 1.4. Những khó khăn của người thuê phòng hiện nay
- Thông tin tin đăng rời rạc trên các hội nhóm Facebook, dễ bị trôi bài, thiếu bộ lọc theo giá/diện tích/tiện ích/tỉnh thành.
- Gặp tin đăng ảo, ảnh không đúng thực tế, giá mập mờ không ghi rõ tiền điện/nước/cọc.
- Tốn thời gian liên hệ nhiều nơi mà không biết phòng còn trống hay đã cho thuê.
- Không có kênh đặt lịch hẹn xem phòng tập trung và thiếu đánh giá từ người thuê trước.

### 1.5. Những khó khăn của người cho thuê phòng (chủ trọ)
- Tin đăng thường nhanh chóng bị đẩy xuống dưới khi có nhiều tin mới.
- Khó quản lý tập trung danh sách phòng còn trống/đã thuê, lịch hẹn khách đến xem và tin nhắn hỏi phòng từ nhiều nền tảng khác nhau.
- Thiếu công cụ quảng bá tin nổi bật (gói VIP) có quy trình thanh toán và tự động hết hạn rõ ràng.

### 1.6. Mục tiêu xây dựng hệ thống
- Xây dựng ứng dụng chạy được trên **Web** (triển khai Firebase Hosting) và **Android APK** từ **một codebase Flutter duy nhất** **[ĐÃ HOÀN THÀNH]**.
- Chuẩn hóa quy trình nghiệp vụ cốt lõi: tìm kiếm/lọc đa tiêu chí toàn quốc, đăng/duyệt tin, yêu thích, đặt lịch xem phòng, đánh giá, chat 1-1, báo cáo vi phạm, mua gói VIP **[ĐÃ HOÀN THÀNH]**.
- Tích hợp **Chatbot AI Gemini** theo mô hình truy xuất dữ liệu thực từ Firestore (RAG 3 bước) qua Backend Proxy để giấu API Key và chống bịa mã phòng **[ĐÃ HOÀN THÀNH]**.
- Đảm bảo phân quyền và toàn vẹn dữ liệu trên Firestore bằng Security Rules, Batch Write, Transaction và Cloud Functions **[ĐÃ HOÀN THÀNH]**.

### 1.7. Đối tượng sử dụng
1. **Khách vãng lai (Guest):** Chưa đăng nhập; được xem trang chủ, tìm kiếm, lọc, xem chi tiết phòng và đánh giá công khai; bị chặn khi thao tác các chức năng cần định danh (`lib/core/guards/auth_guard.dart`).
2. **Người dùng đã đăng nhập (`role == 'user'`):** Trong TroTot, **một tài khoản User vừa có thể tìm/thuê phòng, vừa có thể đăng tin cho thuê phòng** (không tách 2 app hoặc 2 bảng tài khoản riêng).
3. **Quản trị viên (`role == 'admin'`):** Truy cập `/admin` (`AdminDashboardScreen`) để duyệt tin, khóa/mở khóa tài khoản, xử lý báo cáo vi phạm, gửi thông báo, cấu hình Chatbot AI và quản lý gói VIP/doanh thu.

### 1.8. Phạm vi nghiên cứu
- **Nền tảng mục tiêu:** Flutter Web (`https://phongtro-ai.web.app`) và Android (`flutter build apk --release`). Các cấu hình iOS/macOS/Windows có thư mục mặc định của Flutter nhưng chưa là trọng tâm kiểm thử triển khai **[ĐANG HOÀN THIỆN]**.
- **Địa lý dữ liệu:** Đã mở rộng danh mục hành chính (`VietnamAreaCatalog` trong `lib/domain/models/room_search_criteria.dart`) ra **15 tỉnh/thành phố** trên toàn quốc (Hà Nội, TP. Hồ Chí Minh, Đà Nẵng, Thừa Thiên Huế, Nghệ An, Hải Phòng, Cần Thơ, Bình Dương, Đồng Nai, Khánh Hòa, Lâm Đồng, Quảng Ninh, Thanh Hóa, Bắc Ninh, Thái Nguyên). Bộ dữ liệu mẫu unit test (`lib/data/mock_data.dart`) có 41 phòng tại Hà Nội; dữ liệu thực nghiệm trên Firebase gồm 300 user và ~1.500 phòng do script seed tạo **[ĐÃ HOÀN THÀNH]** (dữ liệu seed mang tính thử nghiệm **[MÔ PHỎNG/DEMO]**).

### 1.9. Phạm vi chức năng (Đánh giá trung thực từ source code)
- **Đã hoàn thành [ĐÃ HOÀN THÀNH]:** Đăng ký/đăng nhập Email-Password + quên mật khẩu (`auth_service.dart`), chỉnh sửa hồ sơ + ảnh đại diện Base64/URL (`edit_profile_sheet.dart`), đăng/sửa/xóa/ẩn tin phòng (`create_room_screen.dart`, `my_rooms_screen.dart`), tìm kiếm & lọc 3 cấp Tỉnh/Huyện/Xã + giá/diện tích/loại phòng/tiện ích + URL restoration khi F5 (`search_results_screen.dart`, `app_route_codec.dart`), xem chi tiết 2 cột + Google Maps (`room_detail_screen.dart`, `room_google_map_card.dart`), yêu thích (`favorites`), đặt lịch xem phòng (`bookings`), đánh giá sao (`reviews`), chat 1-1 thời gian thực kèm emoji & ảnh (`direct_chats`), thông báo dropdown + realtime (`notifications`), báo cáo vi phạm + tự động ẩn khi >= 5 báo cáo (`onReportCreatedAutoModerate`), Chatbot AI Gemini qua Proxy + giới hạn 50 câu/ngày (`ai_service.dart`, `rag_chat_service.dart`, `ai_rate_limit_service.dart`), Admin Dashboard 7 tab (`admin_dashboard_screen.dart`), CI/CD GitHub Actions (`.github/workflows/ci_cd.yml`).
- **Mô phỏng / Demo [MÔ PHỎNG/DEMO]:** Thanh toán gói VIP qua **MoMo Sandbox** (`test-payment.momo.vn` + cổng giả lập nội bộ `/momoSandboxCheckout` khi MoMo Sandbox WAF chặn request server); dữ liệu phòng/user seed phục vụ trình diễn.
- **Đang hoàn thiện [ĐANG HOÀN THIỆN]:** Trong `pubspec.yaml` có khai báo `google_sign_in: ^7.2.0`, nhưng màn hình `login_screen.dart` và `auth_service.dart` hiện chỉ dùng Email/Password, chưa bật nút đăng nhập Google; ảnh tải lên lưu dạng Base64 trong Firestore thay vì Firebase Storage để tiết kiệm chi phí gói Spark; tính năng lọc/tìm kiếm thực hiện lọc trên client (`filterAndSort` trong `room_search_criteria.dart`) sau khi lấy danh sách phòng từ Firestore.
- **Chưa triển khai [CHƯA TRIỂN KHAI]:** Thanh toán MoMo Production thật có đăng ký doanh nghiệp, Vector Search / Embedding DB (Pinecone/Qdrant/Vertex AI), thông báo đẩy FCM khi app đóng hoàn toàn (hiện là in-app realtime Firestore stream), đặt cọc/ký hợp đồng thuê nhà online.

### 1.10. Công nghệ sử dụng (Xác minh từ `pubspec.yaml`, `functions/`, `payment-server/`, `.github/`)
- **Frontend:** Flutter `3.47.x`, Dart SDK `^3.13.4`, Material 3, `intl`, `image_picker`, `url_launcher`, `http`, `web`.
- **Firebase:** `firebase_core (^4.15.0)`, `firebase_auth (^6.7.0)`, `cloud_firestore (^6.10.0)`, Firebase Hosting, Firebase Cloud Functions v2 (`asia-southeast1`).
- **Backend Proxy:** Node.js + TypeScript + Express (`payment-server/` triển khai trên Render) dùng chung code nghiệp vụ trong `backend-shared/`.
- **AI:** Google Gemini REST API (`generativelanguage.googleapis.com/v1beta/models/...:generateContent`) gọi gián tiếp qua `/aiChatProxy` *(Lưu ý: `pubspec.yaml` có `google_generative_ai: ^0.4.7` nhưng client đã chuyển sang gọi HTTP proxy để bảo mật API Key)*.
- **Thanh toán thử nghiệm:** MoMo Gateway v2 Sandbox + HMAC-SHA256 (`crypto`).
- **CI/CD:** GitHub Actions (`.github/workflows/ci_cd.yml`).

### 1.11. Điểm nổi bật của TroTot
1. **Kiến trúc bảo mật API Key & Thanh toán:** Client tuyệt đối không giữ `GEMINI_API_KEY` hay `MOMO_SECRET_KEY`; mọi tác vụ nhạy cảm đều đi qua Backend xác minh Firebase ID Token.
2. **Chatbot AI bám sát dữ liệu thật (Anti-Hallucination):** Kết hợp trích xuất ý định 0ms tại local, chấm điểm Top 5 phòng từ Firestore và đối chiếu `[ROOM_ID: ...]`, giảm token và tránh AI bịa phòng.
3. **Trải nghiệm Web mượt như YouTube:** Lưu bộ lọc lên URL (`/search?...`) và lưu trang/vị trí cuộn vào `sessionStorage`, giúp nhấn F5 hoặc Back/Forward vẫn giữ nguyên ngữ cảnh (`app_route_codec.dart`, `web_session_storage_web.dart`).
4. **Hệ sinh thái 16 collection Firestore chuẩn hóa:** Có `firestore.rules` (454 dòng), 10 composite indexes, và Cloud Functions dọn dữ liệu mồ côi + auto-moderation.

### 1.12. Những giới hạn hiện tại
- Lưu ảnh bằng chuỗi Base64 nén trong document Firestore (giới hạn 1 MiB/document) do chưa dùng Firebase Cloud Storage (gói Blaze).
- Tìm kiếm nhiều điều kiện hiện tải tập phòng khả dụng về client rồi lọc trong RAM (`RoomSearchCriteria.filterAndSort`), sẽ cần tối ưu/phân trang server hoặc công cụ tìm kiếm chuyên dụng nếu dữ liệu tăng lên hàng trăm nghìn phòng.
- Server Render Free Tier có hiện tượng ngủ đông (*cold start*), dù đã có `BackendWarmupService` ping `/health` mỗi 12 phút.
- Thanh toán mới dừng ở môi trường MoMo Sandbox.

---

### BÀI GIỚI THIỆU MỞ ĐẦU KHI BẢO VỆ (2–3 PHÚT)

> *"Em xin kính chào quý thầy cô trong Hội đồng chấm đồ án tốt nghiệp. Em tên là Trần Đức Cơ. Hôm nay em xin phép trình bày đề tài đồ án của mình: **'Xây dựng ứng dụng đa nền tảng cho thuê phòng trọ bằng Flutter tích hợp Chatbot AI tư vấn người dùng'** với tên ứng dụng là **TroTot**.*
>
> *Xuất phát từ thực tế việc tìm phòng trọ của sinh viên và người đi làm hiện nay gặp nhiều khó khăn do thông tin phân tán, thiếu minh bạch chi phí điện nước và tốn nhiều thời gian lọc thủ công; đồng thời chủ trọ cũng thiếu công cụ quản lý tin đăng, lịch hẹn xem phòng và tiếp cận khách thuê hiệu quả. Vì vậy, em xây dựng hệ thống TroTot nhằm số hóa toàn bộ quy trình tìm kiếm, kết nối hai chiều và quản trị tin đăng trên một nền tảng thống nhất.*
>
> *Về mặt công nghệ, hệ thống sử dụng **Flutter và Dart** để phát triển đồng thời cho Web và Android từ một mã nguồn; dùng **Firebase Authentication** để xác thực, **Cloud Firestore** làm cơ sở dữ liệu NoSQL thời gian thực với 16 collection và hệ thống phân quyền `firestore.rules`; kết hợp **Firebase Cloud Functions** và một **Backend Proxy Node.js/TypeScript** để xử lý các nghiệp vụ nhạy cảm phía máy chủ.*
>
> *Điểm nhấn của đề tài là hai phân hệ:*
> *Thứ nhất là **Trợ lý AI tư vấn tìm phòng** tích hợp mô hình **Google Gemini** theo quy trình 3 bước: trích xuất ý định người dùng, truy xuất và xếp hạng Top 5 phòng thực tế từ Firestore, rồi mới đưa ngữ cảnh vào prompt để AI tư vấn, nhờ đó giảm kích thước ngữ cảnh và hạn chế tình trạng AI tự bịa mã phòng, đồng thời bảo vệ API Key ở backend và giới hạn 50 lượt hỏi mỗi ngày.*
> *Thứ hai là quy trình **gói đăng tin VIP (Đồng, Bạc, Vàng)** tích hợp mô phỏng thanh toán **MoMo Sandbox** có ký xác thực **HMAC-SHA256**, webhook IPN và tự động thu hồi gói khi hết hạn.*
>
> *Ngoài ra, hệ thống cũng đã được triển khai thực tế bản Web trên Firebase Hosting tại địa chỉ `phongtro-ai.web.app`, thiết lập quy trình CI/CD trên GitHub Actions với 100 ca kiểm thử tự động. Sau đây em xin trình bày chi tiết về nghiệp vụ, kiến trúc, cơ sở dữ liệu và demo trực tiếp hệ thống. Em xin cảm ơn quý thầy cô."*

---

### TÓM TẮT NHANH CHƯƠNG 1
- **Phải nhớ:** Tên đề tài, 3 nhóm đối tượng (`Guest`, `User` kiêm người thuê & chủ trọ, `Admin`), phân biệt rõ phần nào **[ĐÃ HOÀN THÀNH]** và phần nào **[MÔ PHỎNG/DEMO]** (MoMo Sandbox, dữ liệu seed) / **[ĐANG HOÀN THIỆN]** (Google Sign-In chưa bật UI, lưu ảnh Base64).
- **Câu hỏi có thể bị hỏi:** Tại sao một tài khoản User vừa đăng tin vừa thuê phòng được? Tại sao không dùng MySQL? Chatbot có thật sự là RAG không?
- **File code cần mở để kiểm tra:** `pubspec.yaml`, `lib/main.dart`, `lib/core/constants/app_constants.dart`.

---

# CHƯƠNG 2. PHÂN TÍCH NGHIỆP VỤ

### 2.1. Phân tích vai trò trong hệ thống
Kiểm tra trực tiếp từ `lib/core/constants/app_constants.dart`, `lib/domain/models/app_user.dart`, `lib/core/guards/auth_guard.dart`, `lib/core/guards/admin_guard.dart` và `firestore.rules`:

1. **Khách chưa đăng nhập (Guest):**
   - Xem Trang chủ, tìm kiếm phòng, lọc đa tiêu chí, xem chi tiết phòng, xem bản đồ Google Maps, xem đánh giá công khai.
   - Khi bấm Lưu phòng, Đặt lịch, Chat 1-1, Chatbot AI, Đăng tin, Báo cáo vi phạm: `AuthGuard.requireLogin` chặn lại và hiện bottom sheet mời đăng nhập.
2. **Người dùng (`role == 'user'`):**
   - **Xác nhận từ source code:** User trong TroTot **CÓ THỂ vừa tìm/thuê phòng vừa đăng tin cho thuê phòng** trên cùng một tài khoản. Bằng chứng: tại `ProfileTab` (`lib/presentation/profile/profile_tab.dart`) và `DesktopHeader` (`lib/presentation/home/widgets/desktop_header.dart`), mọi User đều có nút **Đăng tin**, **Phòng tôi đã đăng** (`/my-rooms`), **Gói VIP** (`/packages`), đồng thời có **Đã lưu**, **Lịch hẹn xem phòng** (`/my-bookings` có 2 tab: *Lịch tôi đặt* và *Khách đặt phòng tôi*), **Tin nhắn** (`/chats` có bộ lọc *Đang thuê* / *Cho thuê*).
   - **Ràng buộc nghiệp vụ:** Trong `firestore.rules` và `RoomService` / `ReviewService` / `DirectChatService`, hệ thống chặn User **tự đặt lịch, tự đánh giá hoặc tự chat** với chính phòng do mình đăng (`ownerId != request.auth.uid`).
3. **Quản trị viên (`role == 'admin'`):**
   - Được kiểm tra bằng `AdminGuard` (`users/{uid}.role == 'admin'` và `status != 'blocked'`).
   - Có toàn quyền tại `AdminDashboardScreen` 7 tab: thống kê tổng quan, kiểm duyệt phòng, quản lý user (khóa/mở khóa/đổi role/xóa), xử lý báo cáo vi phạm + nhắn thông báo riêng, quản lý gói VIP & doanh thu, gửi thông báo toàn hệ thống, cấu hình Chatbot AI (`system_settings` + `system_secrets`).

---

### 2.2. Đặc tả chi tiết 19 nghiệp vụ hệ thống

#### 1. Đăng ký tài khoản **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Tạo tài khoản mới để sử dụng đầy đủ chức năng thuê/cho thuê phòng.
- **Người thực hiện:** Guest.
- **Điều kiện đầu vào:** Họ tên, Email (`@gmail.com` theo `AppValidator.validateEmail`), SĐT (10 số bắt đầu `0`), Mật khẩu (≥ 8 ký tự, gồm chữ hoa, số, ký tự đặc biệt theo `AppValidator.validatePassword`).
- **Luồng xử lý (`RegisterScreen` → `AuthService.register`):** Validate form → gọi `FirebaseAuth.createUserWithEmailAndPassword` → cập nhật `displayName` → tạo document `users/{uid}` với `role: 'user'`, `status: 'active'`.
- **Dữ liệu tạo/cập nhật:** Tài khoản Firebase Auth + Document `users/{uid}`.
- **Kết quả đầu ra:** Đăng nhập thành công, chuyển về `/home` (hoặc `/admin` nếu admin).
- **Trường hợp lỗi:** Email đã tồn tại (`email-already-in-use`), mật khẩu yếu, lỗi mạng.
- **Quyền truy cập:** Công khai; `firestore.rules` ép `role == 'user'` và `status == 'active'` khi tạo `users/{uid}`.

#### 2. Đăng nhập **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Xác thực danh tính và khôi phục phiên làm việc.
- **Người thực hiện:** Guest.
- **Điều kiện đầu vào:** Email, mật khẩu hợp lệ.
- **Luồng xử lý (`LoginScreen` → `AuthService.login`):** Gọi `signInWithEmailAndPassword` → đọc `users/{uid}` → nếu `status == 'blocked'` thì `signOut()` ngay và báo lỗi → nếu hợp lệ thì kiểm tra `returnTo` (ưu tiên `WebSessionStorage.consumeAuthReturnTo()` hoặc query param `returnTo` đã sanitize) để điều hướng về đúng trang trước đó hoặc `/admin` (nếu là admin).
- **Dữ liệu tạo/cập nhật:** Phiên Firebase Auth trên trình duyệt/thiết bị.
- **Kết quả đầu ra:** Mở khóa các chức năng định danh.
- **Trường hợp lỗi:** Sai mật khẩu/email, tài khoản bị khóa (`blocked`), quá nhiều lần thử.
- **Quyền truy cập:** Công khai.

#### 3. Quản lý tài khoản & Hồ sơ **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Xem thống kê cá nhân, sửa họ tên, SĐT, ảnh đại diện hoặc đổi mật khẩu/đăng xuất.
- **Người thực hiện:** User, Admin.
- **Điều kiện đầu vào:** Đã đăng nhập; tên không rỗng; ảnh đại diện chọn từ thiết bị (nén Base64 qua `AppImage`) hoặc URL.
- **Luồng xử lý (`ProfileTab` → `EditProfileSheet` → `AuthService.updateUserProfile`):** Cập nhật `fullName`, `phoneNumber`, `avatarUrl` vào `users/{uid}` (merge) và đồng bộ `displayName`/`photoURL` (nếu là HTTP URL < 2048 ký tự) lên Firebase Auth. `DesktopHeader` lắng nghe realtime `users/{uid}.snapshots()` nên cập nhật avatar tức thì.
- **Dữ liệu tạo/cập nhật:** Cập nhật `users/{uid}`.
- **Kết quả đầu ra:** Hồ sơ mới hiển thị đồng bộ trên Profile và Header.
- **Trường hợp lỗi:** Dữ liệu không hợp lệ, mất kết nối.
- **Quyền truy cập:** Chỉ chính chủ `isOwner(userId)` và không được sửa `role`, `status`.

#### 4. Đăng tin phòng trọ **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Chủ trọ đăng tin cho thuê phòng mới lên hệ thống.
- **Người thực hiện:** User (không bị `blocked`), Admin.
- **Điều kiện đầu vào:** Đã đăng nhập (`AuthGuard`); tiêu đề, giá thuê, diện tích, địa chỉ (Tỉnh/TP, Quận/Huyện, Phường/Xã, đường), loại phòng, mô tả, ảnh phòng.
- **Luồng xử lý (`CreateRoomScreen` → `RoomService.createRoom`):** Validate form → kiểm tra `users/{uid}` tồn tại và không `blocked` → tạo document mới trong `rooms` với `ownerId = user.uid`, `status = 'pending_approval'`, `packageType = 'normal'`, `priority = 0`, `expiredAt = now + 10 ngày` → xóa cache phòng.
- **Dữ liệu tạo/cập nhật:** Tạo document mới trong `rooms`.
- **Kết quả đầu ra:** Tin đăng vào trạng thái *Chờ duyệt*, hiển thị trong `/my-rooms` và hàng chờ Admin.
- **Trường hợp lỗi:** Chưa đăng nhập, tài khoản bị khóa, ảnh quá lớn (> 1 MiB giới hạn Firestore document).
- **Quyền truy cập:** `firestore.rules` bắt buộc `ownerId == uid`, `status == 'pending_approval'`, `isNotBlocked()`.

#### 5. Chỉnh sửa tin đăng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Chủ trọ cập nhật thông tin, giá hoặc ảnh phòng đã đăng.
- **Người thực hiện:** Chủ phòng (`ownerId`), Admin.
- **Điều kiện đầu vào:** Phòng tồn tại; người sửa là chủ phòng (hoặc Admin).
- **Luồng xử lý (`MyRoomsScreen` → `CreateRoomScreen(roomId: ...)` → `RoomService.updateRoom`):** Đọc trạng thái hiện tại từ Firestore → nếu phòng từng bị `'rejected'`, tự động chuyển lại `'pending_approval'` và xóa `rejectionReason` → loại bỏ các field nhạy cảm (`priority`, `packageType`, `averageRating`, `totalReviews`...) trước khi update để khớp `firestore.rules`.
- **Dữ liệu tạo/cập nhật:** Cập nhật `rooms/{roomId}`.
- **Kết quả đầu ra:** Dữ liệu phòng cập nhật, xóa cache `RoomService`.
- **Trường hợp lỗi:** Sửa phòng người khác (Rules chặn), cố tình sửa field VIP/rating.
- **Quyền truy cập:** Chỉ `ownerId` hoặc `Admin`.

#### 6. Xóa tin đăng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Gỡ bỏ hoàn toàn tin phòng không còn sử dụng.
- **Người thực hiện:** Chủ phòng (`ownerId`), Admin.
- **Điều kiện đầu vào:** Xác nhận hộp thoại xóa trên UI.
- **Luồng xử lý (`RoomService.deleteRoom` + Cloud Function `onRoomDeletedCleanup`):** Client chạy `WriteBatch` xóa các `favorites` của phòng, chuyển `bookings` đang `pending`/`confirmed` sang `cancelled`, đánh dấu `room_promotions/{roomId}` sang `cancelled`, rồi xóa `rooms/{roomId}`. Cloud Function trigger `onDocumentDeleted` đóng vai trò lớp bảo vệ dự phòng dọn dẹp lại nếu xóa trực tiếp trên DB.
- **Dữ liệu tạo/cập nhật:** Xóa `rooms/{roomId}`, `favorites`; cập nhật `bookings`, `room_promotions` (giữ nguyên `package_orders`, `payment_transactions`, `reports` để đối soát).
- **Kết quả đầu ra:** Phòng biến mất khỏi danh sách.
- **Trường hợp lỗi:** Mất mạng giữa chừng, không đủ quyền.
- **Quyền truy cập:** Chỉ `ownerId` hoặc `Admin`.

#### 7. Tìm kiếm phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Tìm phòng theo từ khóa (tên đường, khu vực, trường ĐH, tiêu đề).
- **Người thực hiện:** Guest, User, Admin.
- **Điều kiện đầu vào:** Chuỗi `keyword` (có thể rỗng để xem tất cả).
- **Luồng xử lý (`DesktopHeader`/`HomeTab` → `SearchResultsScreen`):** Điều hướng tới `/search?keyword=...` qua `AppRouteCodec.encodeSearchUri`. `RoomService.getRooms()` tải danh sách phòng khả dụng (có cache 30s) và `RoomSearchCriteria.filterAndSort()` lọc khớp chuỗi trong `title`, `address`, `province`, `district`, `ward`, `street`, `roomType`.
- **Dữ liệu tạo/cập nhật:** Không ghi Firestore; lưu trạng thái xem vào `window.sessionStorage` trên Web.
- **Kết quả đầu ra:** Danh sách phòng phù hợp phân trang (12 hoặc 20 phòng/trang) kèm giữ trạng thái khi F5.
- **Trường hợp lỗi:** Không có phòng khớp -> hiện màn hình gợi ý xóa bộ lọc.
- **Quyền truy cập:** Công khai.

#### 8. Lọc phòng theo điều kiện **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Thu hẹp kết quả theo Tỉnh/Thành phố, Quận/Huyện, Phường/Xã, Giá, Diện tích, Loại phòng, Tiện ích và Sắp xếp.
- **Người thực hiện:** Guest, User, Admin.
- **Điều kiện đầu vào:** Đối tượng `RoomSearchCriteria` (`AreaPickerDialog` 3 cấp hoặc `RoomFilterSheet` hoặc `SearchRightSidebar`).
- **Luồng xử lý:** Cập nhật `_criteria` → đồng bộ tất cả tham số lên URL qua `window.history.replaceState` (`WebSessionStorage`) → gọi `filterAndSort` sắp xếp ưu tiên gói VIP (`effectivePriority` giảm dần) hoặc theo giá/mới nhất.
- **Dữ liệu tạo/cập nhật:** Cập nhật URL và `sessionStorage`.
- **Kết quả đầu ra:** Danh sách phòng đúng bộ lọc, khôi phục y nguyên sau F5.
- **Trường hợp lỗi:** Bộ lọc quá hẹp -> 0 kết quả.
- **Quyền truy cập:** Công khai.

#### 9. Xem chi tiết phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Xem toàn bộ thông tin phòng, bộ ảnh, chi phí điện/nước/cọc, bản đồ Google Maps, chủ trọ và đánh giá.
- **Người thực hiện:** Guest, User, Admin.
- **Điều kiện đầu vào:** `roomId` từ URL `/room-detail/:roomId?returnTo=...` hoặc `Room` argument.
- **Luồng xử lý (`RoomDetailScreen`):** Nếu thiếu `roomArgument` (khi F5 hoặc mở tab mới), gọi `RoomService.getRoomById(roomId)` từ Firestore → kiểm tra trạng thái phòng (nếu bị ẩn/từ chối/không tồn tại thì hiện thông báo rõ ràng) → tải hồ sơ chủ phòng (`getOwnerProfile`), thống kê tin chủ phòng, bản đồ `RoomGoogleMapCard`, đánh giá và `SimilarRoomsSection`.
- **Dữ liệu tạo/cập nhật:** Chỉ đọc.
- **Kết quả đầu ra:** Trang chi tiết 2 cột (Desktop) hoặc 1 cột (Mobile), bấm Back ưu tiên quay về `returnTo`.
- **Trường hợp lỗi:** `roomId` không tồn tại hoặc đã bị xóa.
- **Quyền truy cập:** Công khai.

#### 10. Yêu thích phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Lưu/bỏ lưu phòng quan tâm để xem lại ở tab *Đã lưu*.
- **Người thực hiện:** User, Admin.
- **Điều kiện đầu vào:** Đã đăng nhập (`AuthGuard`); `roomId` tồn tại.
- **Luồng xử lý (`RoomService.toggleFavorite`):** Kiểm tra document `favorites/{userId}_{roomId}` (và legacy doc) → nếu chưa có thì `set()`, nếu có rồi thì `delete()`. UI cập nhật lạc quan (optimistic UI) và hoàn tác nếu lỗi.
- **Dữ liệu tạo/cập nhật:** Tạo/xóa document trong `favorites`.
- **Kết quả đầu ra:** Tim đỏ bật/tắt và badge số tin đã lưu trên `DesktopHeader` cập nhật.
- **Trường hợp lỗi:** Chưa đăng nhập (hiện `AuthGuard`), phòng không tồn tại.
- **Quyền truy cập:** User chỉ đọc/tạo/xóa favorite của chính mình (`userId == uid`).

#### 11. Đặt lịch xem phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Người thuê hẹn ngày giờ đến xem phòng thực tế với chủ trọ.
- **Người thực hiện:** User (người thuê đặt, chủ phòng xác nhận/từ chối/hoàn thành).
- **Điều kiện đầu vào:** Đã đăng nhập; không phải chủ phòng (`ownerId != uid`); phòng ở trạng thái `'available'`; ngày hẹn, SĐT liên hệ.
- **Luồng xử lý (`RoomDetailScreen` → `RoomService.createBooking` & `updateBookingStatus`):** Tạo document `bookings` với `status: 'pending'` → gửi thông báo (`type: 'booking'`, kèm `bookingId`) cho chủ phòng. Chủ phòng vào `/my-bookings` tab *Khách đặt phòng tôi* để đổi sang `'confirmed'` / `'cancelled'` / `'completed'`.
- **Dữ liệu tạo/cập nhật:** Tạo/cập nhật `bookings/{id}`, tạo `notifications`.
- **Kết quả đầu ra:** Cả hai bên theo dõi trạng thái lịch hẹn trên `MyBookingsScreen`.
- **Trường hợp lỗi:** Tự đặt phòng mình (Rules & Service chặn), phòng đã ẩn/cho thuê.
- **Quyền truy cập:** Chỉ `userId` (người đặt) hoặc `ownerId` (chủ phòng) hoặc `Admin` được đọc/cập nhật.

#### 12. Đánh giá phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Người thuê để lại điểm sao (1–5) và nhận xét về phòng trọ.
- **Người thực hiện:** User (không phải chủ phòng).
- **Điều kiện đầu vào:** Đã đăng nhập; chưa từng đánh giá phòng này; `rating` 1–5; `comment` không rỗng.
- **Luồng xử lý (`RoomReviewsSection` → `ReviewService.addReview`):** Kiểm tra không tự đánh giá, kiểm tra trùng review, kiểm tra `bookings` `completed` để gán `isVerifiedRenter` → ghi vào `reviews` → gọi Backend `POST /recalculateRoomRating` (hoặc Trigger `onReviewCreatedRecalculateRating`) tính lại `averageRating` & `totalReviews` trên `rooms/{roomId}` → gửi thông báo cho chủ phòng.
- **Dữ liệu tạo/cập nhật:** Tạo `reviews/{id}`, `notifications`; Server cập nhật `rooms/{roomId}`.
- **Kết quả đầu ra:** Đánh giá hiện ngay qua `StreamBuilder`, điểm trung bình phòng được cập nhật an toàn từ server.
- **Trường hợp lỗi:** Đánh giá lần 2, tự đánh giá phòng mình.
- **Quyền truy cập:** Đọc công khai; tạo bởi User không bị khóa (`ownerId != uid`); không cho sửa (`update: if false`); chỉ Admin được xóa.

#### 13. Nhắn tin trực tiếp 1-1 **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Người thuê và chủ trọ trao đổi trực tiếp theo ngữ cảnh từng phòng.
- **Người thực hiện:** User (tenant và owner).
- **Điều kiện đầu vào:** Đã đăng nhập; `tenantId != ownerId`; phòng tồn tại và không bị ẩn/từ chối.
- **Luồng xử lý (`DirectChatService` + `ChatListScreen` + `ChatDetailScreen`):** Tạo/lấy conversation có ID xác định `${roomId}_${tenantId}_${ownerId}` → gửi text (1–2000 ký tự), emoji hoặc ảnh (nén Base64 ≤ 750KB) qua `WriteBatch`: thêm message vào `direct_chats/{chatId}/messages`, cập nhật `lastMessage` và tăng `unreadCounts[recipientId]` lên 1. Khi mở chat, gọi `markAsRead` reset `unreadCounts` về 0.
- **Dữ liệu tạo/cập nhật:** `direct_chats/{chatId}` và subcollection `messages`.
- **Kết quả đầu ra:** Trò chuyện realtime 2 chiều, badge tin chưa đọc tự động cập nhật.
- **Trường hợp lỗi:** Tự chat với mình, ảnh vượt kích thước cho phép trong Rules.
- **Quyền truy cập:** Chỉ 2 user trong `participants` (và Admin) được đọc/ghi.

#### 14. Chatbot AI tư vấn phòng **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Tư vấn tìm phòng theo ngôn ngữ tự nhiên và giải đáp FAQ thuê trọ.
- **Người thực hiện:** User (đã đăng nhập), Admin.
- **Điều kiện đầu vào:** Đã đăng nhập (`AuthGuard`); chưa vượt hạn mức 50 câu/ngày (`api_limits/{uid}`).
- **Luồng xử lý (`AiChatSheet` → `AiService` → `AiRateLimitService` → `RagChatService` → Backend `/aiChatProxy`):** Kiểm tra & tăng quota bằng Firestore Transaction → lưu tin nhắn user vào `chat_histories/{sessionId}/messages` → trích xuất ý định (`extractIntent`) → lấy Top 5 phòng khả dụng từ Firestore (`rankRoomsForIntent`) → gửi prompt kèm ngữ cảnh 5 phòng + FAQ + 6 tin gần nhất lên `/aiChatProxy` gọi Gemini REST API → bóc tách `[ROOM_ID: ...]` dựng thẻ `RoomCard` gợi ý, xóa tag thô và lưu câu trả lời vào Firestore.
- **Dữ liệu tạo/cập nhật:** `api_limits/{uid}`, `chat_histories/{sessionId}`, `messages`.
- **Kết quả đầu ra:** Câu trả lời định dạng Rich Markdown kèm thẻ phòng thực tế bấm vào xem chi tiết được.
- **Trường hợp lỗi:** Vượt 50 câu/ngày (`RateLimitExceededException`), mất mạng/hết quota Gemini -> chuyển sang `_generateSmartOfflineResponse` trả lời từ dữ liệu cục bộ.
- **Quyền truy cập:** User chỉ thao tác trên session và `api_limits` của chính mình; `GEMINI_API_KEY` khóa chặt ở server/`system_secrets`.

#### 15. Mua gói đăng tin VIP **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Chủ trọ nâng cấp tin đăng lên gói **Đồng** (15.000đ/7 ngày, Priority 1), **Bạc** (39.000đ/15 ngày, Priority 2), hoặc **Vàng** (69.000đ/30 ngày, Priority 3) để ưu tiên hiển thị đầu trang.
- **Người thực hiện:** Chủ phòng (`ownerId`).
- **Điều kiện đầu vào:** Đã đăng nhập; sở hữu ít nhất 1 phòng chưa bị từ chối (`status != 'rejected'`).
- **Luồng xử lý (`PackagesScreen` → `OrderConfirmationScreen` → `PackageService.createMoMoPayment`):** Chọn gói → chọn phòng áp dụng → xem trước thời hạn mới (cộng dồn nếu gia hạn cùng gói, hoặc giữ số ngày còn lại khi nâng hạng) → gọi backend `/createMoMoPayment`.
- **Dữ liệu tạo/cập nhật:** Tạo đơn `package_orders/{orderId}` trạng thái `'pending'` trên server.
- **Kết quả đầu ra:** Nhận `payUrl` / `qrCodeUrl` / `deeplink` chuyển sang màn hình xử lý thanh toán.
- **Trường hợp lỗi:** Không có phòng khả dụng, tạo đơn cho phòng người khác (backend từ chối 403).
- **Quyền truy cập:** Chỉ chủ phòng; client **cấm** tự ghi `package_orders` hoặc `room_promotions` trong `firestore.rules`.

#### 16. Thanh toán MoMo Sandbox **[MÔ PHỎNG/DEMO]**
- **Mục đích:** Mô phỏng quy trình thanh toán trực tuyến, đối soát IPN và tự động kích hoạt gói VIP.
- **Người thực hiện:** Chủ phòng (thao tác thanh toán), MoMo Sandbox / Backend Server (IPN & Query).
- **Điều kiện đầu vào:** Đơn `package_orders/{orderId}` hợp lệ ở trạng thái `'pending'`.
- **Luồng xử lý (`PaymentProcessingScreen` + `payment-server`):** Mở cổng MoMo Sandbox (hoặc trang giả lập nội bộ `/momoSandboxCheckout` có token HMAC-SHA256 nếu WAF Sandbox chặn) trong lúc đếm ngược 15 phút → khi xác nhận thanh toán, server nhận webhook `/momoIpnWebhook` (hoặc `/momoSandboxConfirm` / `/checkPaymentStatus`) → kiểm tra chữ ký HMAC-SHA256 + idempotency + số tiền → ghi `payment_transactions` → gọi `activatePromotionForOrder` cập nhật đồng bộ `rooms`, `room_promotions`, `package_orders`, `notifications` → Client đang lắng nghe realtime `streamOrder(orderId)` tự nhảy sang `PaymentResultScreen`.
- **Dữ liệu tạo/cập nhật:** `payment_transactions`, `package_orders`, `room_promotions`, `rooms`, `notifications`.
- **Kết quả đầu ra:** Phòng được gắn badge VIP và ưu tiên lên đầu trang.
- **Trường hợp lỗi:** Hết 15 phút timeout, người dùng bấm Hủy, sai chữ ký HMAC (HTTP 400).
- **Quyền truy cập:** Chỉ Backend Admin SDK được ghi kết quả thanh toán và kích hoạt VIP.

#### 17. Quản lý thông báo **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Thông báo tức thời kết quả duyệt/từ chối phòng, lịch hẹn xem phòng, đánh giá mới, gói VIP hết hạn/kích hoạt, tin toàn sàn.
- **Người thực hiện:** Hệ thống/Backend/Admin gửi; User/Admin nhận và tương tác.
- **Điều kiện đầu vào:** Đã đăng nhập.
- **Luồng xử lý (`NotificationSheet` dạng dropdown kiểu Facebook + `NotificationService`):** Stream realtime `notifications` có `recipientId` là `[uid, 'all', email]` → hỗ trợ lọc *Tất cả* / *Chưa đọc*, bấm **Đánh dấu đã đọc**, **Đánh dấu tất cả đã đọc**, hoặc **Xóa thông báo** (với thông báo cá nhân).
- **Dữ liệu tạo/cập nhật:** Tạo/cập nhật `isRead`/xóa `notifications/{id}`.
- **Kết quả đầu ra:** Badge chuông thông báo trên `DesktopHeader` đồng bộ theo thời gian thực.
- **Trường hợp lỗi:** User tự xóa thông báo `'all'` (Rules chỉ cho sửa `isRead` hoặc chặn xóa broadcast).
- **Quyền truy cập:** Chỉ người nhận hoặc Admin.

#### 18. Báo cáo vi phạm & Tự động ẩn tin **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Người dùng tố cáo tin ảo, sai giá, lừa đảo hoặc gửi phản ánh tranh chấp; hệ thống tự động ẩn tin khi đủ 5 báo cáo.
- **Người thực hiện:** User gửi; Cloud Function & Admin xử lý.
- **Điều kiện đầu vào:** Đã đăng nhập; không bị `blocked`; chọn lý do & mô tả.
- **Luồng xử lý (`showRoomReportDialog` → `reports` → Cloud Function `onReportCreatedAutoModerate` & `AdminReportsTab`):** User gửi report vào `reports` → Trigger `onDocumentCreated` đếm số report của `roomId`, nếu `>= 5` tự đặt `rooms/{roomId}.status = 'hidden'` (`autoModerated: true`) và báo Admin + Chủ phòng. Tại `AdminReportsTab`, Admin xem đầy đủ hồ sơ **Người gửi báo cáo** và **Chủ phòng**, có thể **Xem phòng**, **Bác bỏ**, **Gỡ tin vi phạm**, hoặc bấm **Nhắn TB người gửi** / **Nhắn TB chủ tin** riêng biệt.
- **Dữ liệu tạo/cập nhật:** Tạo `reports/{id}`, cập nhật `rooms/{roomId}`, tạo `notifications`.
- **Kết quả đầu ra:** Tin vi phạm bị kiểm soát, hai bên nhận phản hồi minh bạch.
- **Trường hợp lỗi:** Tài khoản bị khóa gửi report (Rules chặn).
- **Quyền truy cập:** User tạo & đọc report mình gửi; chỉ Admin xem toàn bộ & xử lý.

#### 19. Quản trị hệ thống (Admin Dashboard) **[ĐÃ HOÀN THÀNH]**
- **Mục đích:** Giám sát và vận hành toàn sàn TroTot qua 7 phân hệ quản trị.
- **Người thực hiện:** Admin (`role == 'admin'`).
- **Điều kiện đầu vào:** Vượt qua `AdminGuard`.
- **Luồng xử lý (`AdminDashboardScreen`):** Gồm 7 tab: (1) Tổng quan KPI, (2) Kiểm duyệt phòng (Duyệt/Từ chối/Ẩn/Khôi phục/Xóa/Đẩy VIP), (3) Quản lý tài khoản (Khóa/Mở khóa tự ẩn/hiện phòng, Đổi quyền, Xem phòng của user, Nhắn thông báo), (4) Xử lý Báo cáo vi phạm, (5) Gửi Thông báo toàn sàn/cá nhân, (6) Cấu hình & Giám sát Chatbot AI (`system_settings` + `system_secrets` + Test kết nối), (7) Quản lý Gói VIP & Doanh thu MoMo.
- **Dữ liệu tạo/cập nhật:** Đọc/ghi hầu hết các collection (trừ đọc `system_secrets` từ client).
- **Kết quả đầu ra:** Dữ liệu toàn hệ thống được kiểm soát tập trung.
- **Trường hợp lỗi:** User thường truy cập `/admin` -> `AdminGuard` chặn bằng màn hình 403.
- **Quyền truy cập:** Bắt buộc `isAdmin()` cả ở UI (`AdminGuard`) lẫn `firestore.rules` và Backend (`isUserAdmin`).

---

### TÓM TẮT NHANH CHƯƠNG 2
- **Phải nhớ:** User trong TroTot vừa thuê phòng vừa đăng tin cho thuê trên 1 tài khoản (không tách bảng); tự đặt lịch/tự đánh giá/tự chat với phòng mình đều bị chặn ở cả Service và `firestore.rules`; có 19 luồng nghiệp vụ khép kín.
- **Câu hỏi có thể bị hỏi:** Nếu User vừa thuê vừa cho thuê thì làm sao phân biệt trên màn hình Lịch hẹn và Chat? (Trả lời: Trong `bookings` và `direct_chats` đều lưu cả `userId`/`tenantId` và `ownerId`, nên UI tách tab *Lịch tôi đặt* vs *Khách đặt phòng tôi* và bộ lọc *Đang thuê* vs *Cho thuê*).
- **File code cần mở để kiểm tra:** `lib/core/guards/auth_guard.dart`, `lib/core/guards/admin_guard.dart`, `lib/data/room_service.dart`, `lib/presentation/admin/tabs/admin_reports_tab.dart`.

---

# CHƯƠNG 3. KIẾN TRÚC HỆ THỐNG

### 3.1. Vai trò từng thành phần công nghệ trong TroTot
- **Flutter:** Framework UI đa nền tảng của Google, dùng để xây dựng toàn bộ giao diện Web Desktop (Responsive ≥ 850px với `DesktopHeader`, lưới 2 cột) và Mobile Android (Bottom Navigation, `AppBar`, thao tác chạm) từ **một codebase duy nhất**.
- **Dart:** Ngôn ngữ lập trình chính (mạnh về kiểu tĩnh, `async/await`, `Stream`, `Future`), chạy biên dịch ra JavaScript/Wasm cho Web và ARM native code cho Android APK.
- **Firebase Authentication:** Dịch vụ quản lý danh tính người dùng (đăng ký, đăng nhập Email/Password, cấp phát **UID** duy nhất và **JWT ID Token**). Mọi request gửi lên Firestore hoặc Backend Proxy đều mang theo ID Token này để xác thực.
- **Cloud Firestore:** Cơ sở dữ liệu NoSQL hướng tài liệu, lưu trữ 16 collection và 2 subcollection, hỗ trợ đồng bộ thời gian thực (`.snapshots()`) cho Chat 1-1, Thông báo, Trạng thái thanh toán và Kiểm duyệt.
- **Firebase Cloud Functions v2 (`functions/src/index.ts`, vùng `asia-southeast1`):** Chạy code Node.js/TypeScript phía máy chủ Google Cloud khi có sự kiện Firestore (*Triggers*: tự ẩn phòng khi đủ 5 báo cáo, tự tính lại điểm đánh giá, tự dọn dữ liệu mồ côi khi xóa phòng), lịch trình định kỳ (*Cron*: thu hồi gói VIP hết hạn mỗi 6 giờ) và các HTTP endpoints (bao gồm xóa tài khoản `/deleteUserAccount`).
- **Backend Proxy Express (`payment-server/src/server.ts` trên Render):** Chạy cùng lõi logic `backend-shared/` với Cloud Functions để cung cấp các endpoint HTTP `/aiChatProxy`, `/createMoMoPayment`, `/momoIpnWebhook`, `/checkPaymentStatus`, `/recalculateRoomRating`, `/testGeminiConnection`, `/admin/aiKeyStatus`, `/momoSandboxCheckout`, giúp linh hoạt vận hành trên gói miễn phí và giữ bí mật khóa API.
- **Gemini API:** Mô hình ngôn ngữ lớn (LLM) của Google, được gọi qua REST API (`v1beta`) từ Backend Proxy (`/aiChatProxy`), không gọi trực tiếp từ Flutter Client.
- **MoMo Sandbox:** Môi trường cổng thanh toán thử nghiệm (`test-payment.momo.vn`) kết hợp trang giả lập nội bộ `/momoSandboxCheckout` dùng chữ ký điện tử **HMAC-SHA256** để mô phỏng đầy đủ luồng tạo đơn, thanh toán, nhận IPN Webhook và đối soát.
- **Firebase Hosting:** Máy chủ phân phối tĩnh toàn cầu (CDN) cho bản build Flutter Web (`build/web`) tại `https://phongtro-ai.web.app`, cấu hình rewrite mọi URL con về `/index.html` (`firebase.json`) để hỗ trợ Deep Link và F5 không lỗi 404.

### 3.2. Luồng giao tiếp tổng thể của hệ thống

1. **Luồng dữ liệu thông thường (Đọc/Ghi trực tiếp với Firestore có Rules kiểm soát):**
   `Flutter Client` → `Firebase Authentication` (lấy UID & ID Token) → `Cloud Firestore` (kiểm tra `firestore.rules`) → trả dữ liệu / Stream realtime về `Flutter Client`.
2. **Luồng nghiệp vụ nhạy cảm (Chatbot AI & Thanh toán MoMo & Tính lại Rating):**
   `Flutter Client` (gửi kèm `Authorization: Bearer <Firebase ID Token>`) → `Backend Proxy (Render) / Cloud Functions` (xác minh Token bằng Firebase Admin SDK) → `Cloud Firestore` (đọc `system_secrets`, `package_plans`, ghi `package_orders`, `room_promotions`) → `Dịch vụ bên ngoài (Gemini REST API / MoMo Sandbox API)`.
3. **Luồng tự động hậu trường (Event-driven & Scheduled):**
   `Cloud Firestore` (có `reports`/`reviews`/`rooms` thay đổi) → kích hoạt `Cloud Functions Triggers` → tự động cập nhật `rooms`, `favorites`, `bookings`, `notifications`.

### 3.3. Sơ đồ kiến trúc tổng thể (PlantUML)

```plantuml
@startuml
title Kiến trúc Tổng thể Hệ thống TroTot (Verified from Source Code)

skinparam componentStyle rectangle
skinparam shadowing false

actor "Người dùng\n(Guest / User / Admin)" as User

package "Tầng Trình diễn & Client (Flutter / Dart)" {
  component "Flutter Web\n(Firebase Hosting: phongtro-ai.web.app)" as WebApp
  component "Flutter Android App\n(Release APK)" as MobileApp
  component "Core & Guards\n(AuthGuard, AdminGuard, AppRouteCodec)" as Core
  component "Presentation Screens (65 files)\n(Home, Search, Detail, Chat, Admin, Package)" as UI
  component "Data Services (12 files)\n(RoomService, AuthService, AiService, PackageService...)" as Services
}

package "Firebase Platform (project: phongtro-ai)" {
  component "Firebase Authentication\n(Email/Password, UID, JWT ID Token)" as Auth
  database "Cloud Firestore (NoSQL)\n16 Collections + 2 Subcollections\n+ firestore.rules + 10 Indexes" as Firestore
  component "Firebase Cloud Functions v2\n(4 Firestore Triggers, 1 Cron 6h,\n7 HTTP Endpoints)" as Functions
}

package "Backend Proxy (Render - Node.js/TypeScript)" {
  component "Express Payment & AI Server\n(payment-server/src/server.ts)" as RenderServer
  component "Shared Logic\n(backend-shared: momo_crypto,\ngemini_proxy, firestore_ops)" as Shared
}

cloud "Dịch vụ bên ngoài" {
  component "Google Gemini REST API\n(generativelanguage.googleapis.com)" as Gemini
  component "MoMo Gateway v2 Sandbox\n(test-payment.momo.vn)" as MoMo
  component "Google Maps Embed / Launch" as GMaps
}

User --> WebApp : Truy cập trình duyệt
User --> MobileApp : Sử dụng ứng dụng Android
WebApp --> UI
MobileApp --> UI
UI --> Core
UI --> Services

Services --> Auth : Đăng ký / Đăng nhập / Lấy ID Token
Services --> Firestore : Đọc/Ghi realtime qua Security Rules
Services --> GMaps : Nhúng iframe / Mở chỉ đường

Services --> RenderServer : HTTPS + Bearer ID Token\n(/aiChatProxy, /createMoMoPayment,\n/checkPaymentStatus, /recalculateRoomRating)
Services --> Functions : Fallback HTTP / /deleteUserAccount

RenderServer --> Shared
Functions --> Shared
RenderServer --> Firestore : Firebase Admin SDK\n(Bypass client rules, đọc system_secrets)
Functions --> Firestore : Triggers & Cron 6h

RenderServer --> Gemini : REST generateContent (kèm API Key)
RenderServer --> MoMo : Tạo giao dịch & Query (HMAC-SHA256)
MoMo --> RenderServer : POST /momoIpnWebhook (IPN Callback)
@enduml
```

### 3.4. Cách tổ chức thư mục và lý do phân tách tầng
Dự án `lib/` tổ chức theo **Layered Architecture (Kiến trúc phân tầng 4 lớp nhẹ)**:
1. `lib/core/` (**Hạ tầng dùng chung & Bảo vệ**): Chứa hằng số (`app_constants.dart`), bộ kiểm tra hợp lệ (`app_validator.dart`), lớp bảo vệ truy cập (`auth_guard.dart`, `admin_guard.dart`), mã hóa URL & lưu phiên Web (`app_route_codec.dart`, `web_session_storage*.dart`). *Lý do:* Tách logic điều hướng, validate và bảo vệ ra khỏi UI để tái sử dụng ở mọi màn hình.
2. `lib/domain/models/` (**Mô hình nghiệp vụ - 14 Models**): Định nghĩa cấu trúc dữ liệu (`Room`, `AppUser`, `Booking`, `Review`, `Report`, `DirectChatConversation`, `PackageOrder`, `PackagePlan`, `RoomSearchCriteria`...) kèm hàm `fromMap()`/`toMap()`. *Lý do:* Chuẩn hóa kiểu dữ liệu giữa Firestore và UI, xử lý tương thích ngược (như `diamond` → `gold`, suy luận `province`).
3. `lib/data/` (**Tầng Dữ liệu & Dịch vụ - 12 Services**): Chịu trách nhiệm giao tiếp trực tiếp với Firebase Auth, Firestore, Backend Proxy (`RoomService`, `AuthService`, `AiService`, `RagChatService`, `PackageService`...) và quản lý bộ nhớ đệm in-memory (TTL 30s / 2 phút). *Lý do:* Màn hình UI không viết thẳng câu truy vấn Firestore dài dòng; dễ viết unit test và bảo trì. *(Lưu ý khi bảo vệ: TroTot **gộp vai trò Repository vào lớp Service** trong `lib/data/`, không tách riêng thư mục `repositories/`, và **không dùng Provider/Bloc/Riverpod** mà quản lý trạng thái bằng `StatefulWidget` + `StreamBuilder`/`StreamSubscription` + Static Cache trong Service).*
4. `lib/presentation/` (**Tầng Giao diện - 65 files**): Chia theo module chức năng (`auth`, `home`, `search`, `room`, `chat`, `package`, `profile`, `info`, `admin`, `widgets`). *Lý do:* Mỗi tính năng gom màn hình và widget con vào cùng một thư mục, dễ tìm và phân chia công việc.

---

### TÓM TẮT NHANH CHƯƠNG 3
- **Phải nhớ:** Kiến trúc Client-Server lai Serverless (Flutter Client ↔ Firebase Auth/Firestore ↔ Backend Proxy Render + Cloud Functions v2 ↔ Gemini API & MoMo Sandbox). State management thực tế là `StatefulWidget` + `StreamBuilder` + Static Cache (không dùng Provider/Bloc).
- **Câu hỏi có thể bị hỏi:** Tại sao đã có Firebase Cloud Functions rồi lại có thêm `payment-server` trên Render? (Trả lời: Giữ `backend-shared/` dùng chung, triển khai trên Render giúp chạy Express miễn phí không phụ thuộc nâng cấp gói Blaze cho mọi outbound request tới Gemini/MoMo, trong khi Cloud Functions vẫn đảm nhận Triggers và Cron).
- **File code cần mở để kiểm tra:** `lib/main.dart`, `backend-shared/gemini_proxy.ts`, `payment-server/src/server.ts`, `functions/src/index.ts`.

---

# CHƯƠNG 4. PHÂN TÍCH VÀ THIẾT KẾ CƠ SỞ DỮ LIỆU

### 4.1. Kiến thức nền tảng SQL vs NoSQL (Bắt buộc nắm vững khi bảo vệ)

| Tiêu chí | SQL (MySQL / PostgreSQL) | NoSQL Document (Cloud Firestore trong TroTot) |
|---|---|---|
| **Mô hình lưu trữ** | Bảng (**Table**), Hàng (**Row**), Cột (**Column**) có schema cứng | **Collection** (tập hợp), **Document** (tài liệu JSON/key-value) linh hoạt schema |
| **Định danh bản ghi** | **Primary Key** (thường auto-increment integer hoặc UUID) | **Document ID** (chuỗi duy nhất trong collection, ví dụ `{uid}`, `{roomId}`, `{userId}_{roomId}`) |
| **Liên kết dữ liệu** | **Foreign Key** (khóa ngoại vật lý), kiểm tra ràng buộc bởi DBMS | **Reference ID** (lưu chuỗi ID như `ownerId`, `roomId` trong field) hoặc `DocumentReference` *(TroTot dùng chuỗi ID)* |
| **Quan hệ 1-N & N-N** | 1-N: Khóa ngoại bảng con; N-N: Bảng trung gian (`favorites`) | 1-N: Lưu `parentId` hoặc dùng **Subcollection** (`direct_chats/{chatId}/messages`); N-N: Collection trung gian (`favorites`) hoặc mảng (`participants`) |
| **Xóa dây chuyền** | Hỗ trợ **`ON DELETE CASCADE`** tự động | **KHÔNG có CASCADE DELETE tự động**; phải tự xóa bằng `WriteBatch` hoặc Cloud Function trigger (`onRoomDeletedCleanup`) |
| **Truy vấn kết hợp** | Dùng `JOIN` mạnh mẽ giữa nhiều bảng | Không hỗ trợ `JOIN`; phải dùng **Phi chuẩn hóa (Denormalization)** hoặc truy vấn nhiều bước |

- **Giải thích Subcollection:** Là một collection nằm lồng bên trong một document cụ thể. Trong TroTot có 2 subcollection: `chat_histories/{sessionId}/messages` và `direct_chats/{chatId}/messages`. Lợi ích: tách tin nhắn (có thể lên tới hàng nghìn dòng) ra khỏi document cha để tải danh sách hội thoại cực nhanh mà không vượt giới hạn 1 MiB của document cha.
- **Giải thích Denormalization (Phi chuẩn hóa):** Là việc cố ý sao chép một phần dữ liệu ít thay đổi từ collection này sang collection khác để đọc 1 lần là hiển thị được ngay. Ví dụ trong TroTot: `bookings` lưu sẵn `roomTitle`, `roomAddress`, `roomPrice`, `roomImage`, `userName`; `direct_chats` lưu sẵn `roomTitle`, `roomPrice`, `roomImage`; `package_orders` lưu `roomTitle`, `userEmail`.
- **Tại sao Firestore không có Foreign Key & CASCADE DELETE?** Vì Firestore là cơ sở dữ liệu phân tán đa vùng (distributed NoSQL) tối ưu cho tốc độ đọc và mở rộng ngang (horizontal scaling); việc khóa bảng kiểm tra toàn vẹn hay cascade qua hàng triệu node sẽ làm giảm hiệu năng, nên trách nhiệm toàn vẹn được giao cho tầng Security Rules (`exists(...)`) và Backend/Triggers.

---

### 4.2. Chi tiết 16 Collection cấp cao nhất + 2 Subcollection (Đối chiếu từ Source Code)

1. **`api_limits`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Kiểm soát hạn mức gọi Chatbot AI (50 lượt/ngày/user).
   - **Document ID:** `{userId}` (= Auth UID).
   - **Fields:** `userId` (`String`, bắt buộc), `requestCount` (`Number int`, bắt buộc), `resetAt` (`Timestamp`, bắt buộc — 23:59:59.999 cuối ngày), `updatedAt` (`Timestamp`).
   - **Tham chiếu:** `userId` → `users/{uid}`.
   - **Ví dụ thực tế:** `api_limits/0P18bDBF...`: `{ userId: "0P18bDBF...", requestCount: 3, resetAt: Timestamp(2026-12-13 23:59:59), updatedAt: ... }`.
   - **Chức năng sử dụng:** `AiRateLimitService` (`lib/data/ai_rate_limit_service.dart`), `deleteUserAccount`.

2. **`users`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu hồ sơ, vai trò phân quyền và trạng thái khóa tài khoản.
   - **Document ID:** `{uid}` (= Firebase Auth UID).
   - **Fields:** `uid` (`String`, bắt buộc), `email` (`String`, bắt buộc), `fullName` (`String`, bắt buộc), `phoneNumber` (`String`), `avatarUrl` (`String` - URL hoặc Base64), `role` (`String`, bắt buộc: `'user'` | `'admin'`), `status` (`String`, bắt buộc: `'active'` | `'blocked'`), `createdAt` (`Timestamp`, bắt buộc), `updatedAt` (`Timestamp`).
   - **Ví dụ thực tế:** `users/0P18bDBF...`: `{ uid: "0P18bDBF...", email: "minhanh@gmail.com", fullName: "Nguyễn Minh Anh", role: "user", status: "active" }`.
   - **Chức năng sử dụng:** `AuthService`, `AdminService`, `AdminGuard`, `DesktopHeader`, `ProfileTab`.

3. **`rooms`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu toàn bộ tin đăng phòng trọ.
   - **Document ID:** Auto-ID (hoặc `room_real_XXX` với mock/seed).
   - **Fields:** `roomId` (`String`), `ownerId` (`String`, bắt buộc → `users/{uid}`), `title` (`String`, bắt buộc), `description` (`String`, bắt buộc), `price` (`Number`, bắt buộc), `area` (`Number`, bắt buộc), `address` (`String`, bắt buộc), `province` (`String`), `district` (`String`, bắt buộc), `ward` (`String`), `street` (`String`), `deposit` (`Number`), `electricityPrice` (`Number`), `waterPrice` (`Number`), `averageRating` (`Number`), `totalReviews` (`Number int`), `images` (`Array<String>`, bắt buộc), `amenities` (`Array<String>`, bắt buộc), `roomType` (`String`, bắt buộc), `status` (`String`, bắt buộc: `'pending_approval'` | `'available'` | `'rented'` | `'hidden'` | `'rejected'`), `rejectionReason` (`String?`), `moderatedBy` (`String?` → `users/{uid}`), `moderatedAt` (`Timestamp?`), `packageType` (`String`: `'normal'` | `'bronze'` | `'silver'` | `'gold'`), `priority` (`Number int`: `0..3`), `packageStartAt` (`Timestamp?`), `packageExpiresAt` (`Timestamp?`), `vipType` (`String`), `autoModerated` (`Boolean?`), `createdAt` (`Timestamp`), `expiredAt` (`Timestamp?`).
   - **Ví dụ thực tế:** `{ ownerId: "0P18bDBF...", title: "Phòng khép kín...", province: "Hà Nội", district: "Cầu Giấy", price: 3200000, area: 25, status: "available", packageType: "normal", priority: 0 }`.
   - **Chức năng sử dụng:** `RoomService`, `SearchResultsScreen`, `RoomDetailScreen`, `CreateRoomScreen`, `AdminRoomsTab`, `RagChatService`.

4. **`favorites`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu danh sách phòng yêu thích của từng user.
   - **Document ID:** `{userId}_{roomId}` (deterministic ID chống trùng lặp trong `RoomService.toggleFavorite`).
   - **Fields:** `userId` (`String`, bắt buộc → `users/{uid}`), `roomId` (`String`, bắt buộc → `rooms/{roomId}`), `createdAt` (`Timestamp`, bắt buộc).
   - **Ví dụ thực tế:** `favorites/uid1_room9`: `{ userId: "uid1", roomId: "room9", createdAt: Timestamp }`.
   - **Chức năng sử dụng:** `RoomService.toggleFavorite`, `FavoritesTab`, `HomeTab`, `RoomDetailScreen`.

5. **`bookings`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Quản lý lịch hẹn xem phòng giữa người thuê và chủ phòng.
   - **Document ID:** Auto-ID.
   - **Fields:** `roomId` (`String`, bắt buộc → `rooms`), `roomTitle` (`String`), `roomAddress` (`String`), `roomPrice` (`Number`), `roomImage` (`String`), `userId` (`String`, bắt buộc → `users`), `userName` (`String`), `userPhone` (`String`), `userEmail` (`String`), `ownerId` (`String`, bắt buộc → `users`), `appointmentDate` (`Timestamp`, bắt buộc), `phone` (`String`, bắt buộc), `note` (`String`), `status` (`String`, bắt buộc: `'pending'` | `'confirmed'` | `'cancelled'` | `'completed'`), `createdAt` (`Timestamp`, bắt buộc).
   - **Ví dụ thực tế:** `{ roomId: "r1", userId: "u_tenant", ownerId: "u_owner", phone: "0912345678", status: "pending", appointmentDate: Timestamp }`.
   - **Chức năng sử dụng:** `RoomService.createBooking` / `updateBookingStatus`, `MyBookingsScreen`, `ReviewService` (kiểm tra `completed` để gắn `isVerifiedRenter`).

6. **`reviews`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu đánh giá sao (1–5) và nhận xét phòng trọ.
   - **Document ID:** Auto-ID.
   - **Fields:** `roomId` (`String`, bắt buộc → `rooms`), `userId` (`String`, bắt buộc → `users`), `userName` (`String`), `userAvatar` (`String`), `ownerId` (`String`, bắt buộc → `users`), `rating` (`Number`, bắt buộc `1.0..5.0`), `comment` (`String`, bắt buộc), `isVerifiedRenter` (`Boolean`), `createdAt` (`Timestamp`, bắt buộc).
   - **Ví dụ thực tế:** `{ roomId: "r1", userId: "u_tenant", ownerId: "u_owner", rating: 5.0, comment: "Phòng sạch, chủ thân thiện", isVerifiedRenter: true }`.
   - **Chức năng sử dụng:** `ReviewService`, `RoomReviewsSection`, Cloud Functions `onReviewCreatedRecalculateRating` / `onReviewDeletedRecalculateRating`.

7. **`reports`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu báo cáo vi phạm tin đăng và phiếu phản ánh tranh chấp.
   - **Document ID:** Auto-ID.
   - **Fields:** `roomId` (`String`, bắt buộc → `rooms`), `roomTitle` (`String`), `reporterId` (`String`, bắt buộc → `users`), `reporterEmail` (`String`), `reason` (`String`, bắt buộc), `description` (`String`), `status` (`String`, bắt buộc: `'pending'` | `'resolved'` | `'dismissed'`), `adminNote` (`String?`), `resolvedAt` (`Timestamp?`), `createdAt` (`Timestamp`, bắt buộc).
   - **Ví dụ thực tế:** `{ roomId: "r1", reporterId: "u1", reporterEmail: "a@gmail.com", reason: "Giá phòng không đúng thực tế", status: "pending" }`.
   - **Chức năng sử dụng:** `showRoomReportDialog`, `AdminReportsTab`, `InfoPageScreen` (phiếu tranh chấp), Cloud Function `onReportCreatedAutoModerate`.

8. **`notifications`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu thông báo cá nhân, thông báo hệ thống (`all`) và cảnh báo Admin (`admin`).
   - **Document ID:** Auto-ID.
   - **Fields:** `recipientId` (`String`, bắt buộc: `{uid}` | `'all'` | `'admin'` | email), `senderId` (`String`), `bookingId` (`String?`), `reviewId` (`String?`), `roomId` (`String?`), `orderId` (`String?`), `title` (`String`, bắt buộc), `body` (`String`, bắt buộc), `type` (`String`: `'system'` | `'booking'` | `'review'` | `'room_approved'` | `'room_rejected'` | `'package_activated'` | `'package_expired'` | `'report_notice'`), `isRead` (`Boolean`, bắt buộc), `createdAt` (`Timestamp`, bắt buộc).
   - **Chức năng sử dụng:** `NotificationService`, `NotificationSheet`, `AdminNotificationsTab`, `AdminReportsTab`.

9. **`chat_histories`** + Subcollection **`messages`** — **[ĐÃ HOÀN THÀNH]**
   - **Chức năng:** Lưu phiên hội thoại Chatbot AI và từng tin nhắn bên trong.
   - **Document ID:** Auto-ID (`sessionId`).
   - **Fields (`chat_histories`):** `userId` (`String`, bắt buộc → `users`), `title` (`String`, bắt buộc), `lastMessage` (`String`), `createdAt` (`Timestamp`), `updatedAt` (`Timestamp`).
   - **Fields (`messages` subcollection):** `sender` (`'user'` | `'bot'`/`'model'`), `text` (`String`), `suggestedRoomIds` (`Array<String>`), `createdAt` (`Timestamp`).
   - **Chức năng sử dụng:** `AiService`, `AiChatSheet`.

10. **`direct_chats`** + Subcollection **`messages`** — **[ĐÃ HOÀN THÀNH]**
    - **Chức năng:** Lưu phòng chat 1-1 giữa Người thuê và Chủ trọ theo từng phòng.
    - **Document ID:** `{roomId}_{tenantId}_{ownerId}` (khóa tổ hợp xác định).
    - **Fields (`direct_chats`):** `roomId` (`String` → `rooms`), `roomTitle` (`String`), `roomPrice` (`Number`), `roomImage` (`String`), `tenantId` (`String` → `users`), `ownerId` (`String` → `users`), `participants` (`Array<String>` gồm `[tenantId, ownerId]`), `lastMessage` (`String`), `lastSenderId` (`String`), `lastMessageAt` (`Timestamp`), `unreadCounts` (`Map<String, int>`), `createdAt` (`Timestamp`), `updatedAt` (`Timestamp`).
    - **Fields (`messages` subcollection):** `senderId` (`String`), `senderName` (`String`), `text` (`String`), `imageUrl` (`String?`), `type` (`'text'` | `'image'`), `isRead` (`Boolean`), `createdAt` (`Timestamp`).
    - **Chức năng sử dụng:** `DirectChatService`, `ChatListScreen`, `ChatDetailScreen`.

11. **`package_plans`** — **[ĐÃ HOÀN THÀNH]**
    - **Chức năng:** Lưu cấu hình bảng giá 3 gói VIP (`bronze`, `silver`, `gold`).
    - **Document ID:** `'bronze'`, `'silver'`, `'gold'`.
    - **Fields:** `id` (`String`), `name` (`String`), `price` (`Number`: 15000 / 39000 / 69000), `durationDays` (`Number int`: 7 / 15 / 30), `priority` (`Number int`: 1 / 2 / 3), `badgeText` (`String`), `colorHex` (`String`), `description` (`String`), `benefits` (`Array<String>`), `isPopular` (`Boolean`).
    - **Chức năng sử dụng:** `PackageService.getPackagePlans`, `PackagesScreen`, backend `createMoMoPayment`.

12. **`package_orders`** — **[ĐÃ HOÀN THÀNH / MÔ PHỎNG THANH TOÁN]**
    - **Chức năng:** Lưu đơn hàng mua gói VIP của chủ trọ.
    - **Document ID:** `TROTOT_{timestamp}_{hex}`.
    - **Fields:** `orderId` (`String`), `userId` (`String` → `users`), `userEmail` (`String`), `roomId` (`String` → `rooms`), `roomTitle` (`String`), `packageId` (`String` → `package_plans`), `packageName` (`String`), `amount` (`Number`), `durationDays` (`Number int`), `priority` (`Number int`), `status` (`'pending'` | `'completed'` | `'failed'` | `'cancelled'`), `paymentMethod` (`'momo'`), `transactionId` (`String?`), `payUrl` (`String?`), `paidAt` (`Timestamp?`), `startAt` (`Timestamp?`), `expiresAt` (`Timestamp?`), `createdAt` (`Timestamp`), `updatedAt` (`Timestamp`).
    - **Chức năng sử dụng:** Backend `/createMoMoPayment`, `/momoIpnWebhook`, `PackageService.streamOrder`, `MyPackagesScreen`, `AdminPackagesTab`.

13. **`payment_transactions`** — **[MÔ PHỎNG/DEMO]**
    - **Chức năng:** Lưu vết giao dịch đối soát từ cổng MoMo Sandbox.
    - **Document ID:** `MOMO_{transId}` hoặc `MOMO_{orderId}`.
    - **Fields:** `orderId` (`String` → `package_orders`), `userId` (`String` → `users`), `roomId` (`String` → `rooms`), `amount` (`Number`), `gateway` (`'momo'` | `'momo_sandbox'`), `transId` (`String`), `resultCode` (`Number int`), `message` (`String`), `payType` (`String`), `rawResponse` (`Map`), `createdAt` (`Timestamp`).
    - **Chức năng sử dụng:** Backend `/momoIpnWebhook`, `/momoSandboxConfirm`, `AdminPackagesTab`.

14. **`room_promotions`** — **[ĐÃ HOÀN THÀNH]**
    - **Chức năng:** Lưu trạng thái gói VIP đang kích hoạt của từng phòng (1 phòng tối đa 1 promotion active).
    - **Document ID:** `{roomId}`.
    - **Fields:** `roomId` (`String` → `rooms`), `ownerId` (`String` → `users`), `packageId` (`String` → `package_plans`), `packageName` (`String`), `priority` (`Number int`), `status` (`'active'` | `'expired'` | `'cancelled'`), `startAt` (`Timestamp`), `expiresAt` (`Timestamp`), `lastOrderId` (`String` → `package_orders`), `updatedAt` (`Timestamp`).
    - **Chức năng sử dụng:** `activatePromotionForOrder`, `sweepExpiredPromotions`, `MyPackagesScreen`, `AdminPackagesTab`.

15. **`system_settings`** — **[ĐÃ HOÀN THÀNH]**
    - **Chức năng:** Lưu cấu hình công khai Chatbot AI (cấm chứa `apiKey` trong `firestore.rules`).
    - **Document ID:** `'ai_knowledge'`.
    - **Fields:** `botName` (`String`), `modelName` (`String`), `temperature` (`Number`), `systemPrompt` (`String`), `faqs` (`Array<Map{question, answer}>`), `updatedAt` (`Timestamp`).
    - **Chức năng sử dụng:** `AdminService.getAiKnowledge`/`saveAiKnowledge`, `AdminAiMonitorTab`, `AiService`.

16. **`system_secrets`** — **[ĐÃ HOÀN THÀNH]**
    - **Chức năng:** Lưu bí mật hệ thống (`apiKey` Gemini). Client bị chặn đọc tuyệt đối (`allow read: if false;` trong `firestore.rules`), chỉ Backend Admin SDK đọc.
    - **Document ID:** `'ai_config'`.
    - **Fields:** `apiKey` (`String`), `updatedAt` (`Timestamp`).
    - **Chức năng sử dụng:** `AdminService.saveAiKnowledge` (ghi từ Admin), `backend-shared/gemini_proxy.ts` (đọc trên server).

---

### 4.3. Sơ đồ quan hệ dữ liệu NoSQL (PlantUML)

```plantuml
@startuml
title Sơ đồ Quan hệ Logic 16 Collection Cloud Firestore - TroTot

hide circle
skinparam linetype ortho

entity "users\n(PK: {uid})" as users {
  * uid : String
  * email : String
  * role : 'user' | 'admin'
  * status : 'active' | 'blocked'
}

entity "rooms\n(PK: {roomId})" as rooms {
  * roomId : String
  * ownerId : String <<FK users.uid>>
  * price : Number
  * province, district : String
  * status : String
  * packageType : String
  * priority : Number
}

entity "favorites\n(PK: {uid}_{roomId})" as favorites {
  * userId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
}

entity "bookings\n(PK: Auto-ID)" as bookings {
  * userId : String <<FK users.uid>>
  * ownerId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
  * status : String
}

entity "reviews\n(PK: Auto-ID)" as reviews {
  * userId : String <<FK users.uid>>
  * ownerId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
  * rating : Number
}

entity "reports\n(PK: Auto-ID)" as reports {
  * reporterId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
  * status : String
}

entity "notifications\n(PK: Auto-ID)" as notifications {
  * recipientId : String
  * senderId : String
  * bookingId, reviewId, roomId : String?
}

entity "chat_histories\n(PK: {sessionId})" as chat_histories {
  * userId : String <<FK users.uid>>
  -- Subcollection: messages --
}

entity "direct_chats\n(PK: {roomId}_{tenant}_{owner})" as direct_chats {
  * roomId : String <<FK rooms.roomId>>
  * tenantId, ownerId : String <<FK users.uid>>
  -- Subcollection: messages --
}

entity "api_limits\n(PK: {userId})" as api_limits {
  * userId : String <<FK users.uid>>
  * requestCount : Number
}

entity "package_plans\n(PK: bronze|silver|gold)" as package_plans {
  * price : Number
  * durationDays : Number
  * priority : Number
}

entity "package_orders\n(PK: TROTOT_...)" as package_orders {
  * userId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
  * packageId : String <<FK package_plans.id>>
  * status : String
}

entity "payment_transactions\n(PK: MOMO_...)" as payment_tx {
  * orderId : String <<FK package_orders.id>>
  * userId : String <<FK users.uid>>
  * roomId : String <<FK rooms.roomId>>
}

entity "room_promotions\n(PK: {roomId})" as room_promotions {
  * roomId : String <<FK rooms.roomId>>
  * lastOrderId : String <<FK package_orders.id>>
  * status : String
}

entity "system_settings\n(PK: ai_knowledge)" as sys_settings {
  * botName, modelName : String
  * faqs : Array
}

entity "system_secrets\n(PK: ai_config)" as sys_secrets {
  * apiKey : String (Client blocked)
}

users ||--o{ rooms : "1-N (ownerId)"
users ||--o{ favorites : "1-N (userId)"
rooms ||--o{ favorites : "1-N (roomId)"
users ||--o{ bookings : "1-N (userId / ownerId)"
rooms ||--o{ bookings : "1-N (roomId)"
users ||--o{ reviews : "1-N (userId / ownerId)"
rooms ||--o{ reviews : "1-N (roomId)"
users ||--o{ reports : "1-N (reporterId)"
rooms ||--o{ reports : "1-N (roomId)"
users ||--o{ notifications : "1-N (recipientId)"
users ||--o{ chat_histories : "1-N (userId)"
users ||--o{ direct_chats : "1-N (participants)"
rooms ||--o{ direct_chats : "1-N (roomId)"
users ||--|| api_limits : "1-1 (userId)"
users ||--o{ package_orders : "1-N (userId)"
rooms ||--o{ package_orders : "1-N (roomId)"
package_plans ||--o{ package_orders : "1-N (packageId)"
package_orders ||--o{ payment_tx : "1-N (orderId)"
rooms ||--o| room_promotions : "1-0..1 (roomId)"
@enduml
```

### 4.4. Xử lý dữ liệu mồ côi & Phân biệt Quan hệ Thực tế vs Đề xuất
- **Tình huống dữ liệu mồ côi khi xóa Phòng (`Room`):** Nếu xóa document `rooms/{roomId}`, các bản ghi `favorites`, `bookings`, `room_promotions` trỏ tới `roomId` sẽ thành mồ côi. TroTot xử lý thực tế bằng **2 lớp**:
  1. `RoomService.deleteRoom` (`lib/data/room_service.dart`) chạy `WriteBatch` xóa `favorites`, chuyển `bookings` đang `pending`/`confirmed` thành `cancelled`, đánh dấu `room_promotions` thành `cancelled`.
  2. Cloud Function `onRoomDeletedCleanup` (`functions/src/index.ts`) tự động kích hoạt khi `rooms/{roomId}` bị xóa để dọn dự phòng.
  3. **Chủ đích bảo toàn:** `package_orders`, `payment_transactions`, `reports`, `reviews` **không bị xóa** khi xóa phòng để giữ dấu vết đối soát tài chính & kiểm toán.
- **Tình huống dữ liệu mồ côi khi xóa User:** Endpoint `POST /deleteUserAccount` (`functions/src/index.ts`) dọn `favorites`, `api_limits`, `notifications`, `chat_histories` (kèm subcollection `messages`), `rooms`, hủy `bookings` mở, xóa `users/{uid}` và xóa Firebase Auth (chặn xóa Admin cuối cùng).
- **Quan hệ thực tế vs Đề xuất (`DATABASE_RELATIONSHIP.md` & `scripts/firestore_integrity_migration.mjs`):**
  - *Đã triển khai thực tế:* `favorites` lưu bằng `{userId}_{roomId}`, `direct_chats` lưu bằng `{roomId}_{tenantId}_{ownerId}`, `system_secrets` tách riêng khỏi `system_settings`, script kiểm tra toàn vẹn `firestore_integrity_migration.mjs` chạy ở chế độ dry-run/backup/execute.
  - *Đề xuất cải tiến thêm:* Nếu dữ liệu cũ trước đây có `favorites` dùng Auto-ID ngẫu nhiên, cần chạy migration script để gộp về `{userId}_{roomId}`.

---

### TÓM TẮT NHANH CHƯƠNG 4
- **Phải nhớ:** Đủ 16 collection + 2 subcollection, các cặp quan hệ chính, ý nghĩa Subcollection & Denormalization, lý do giữ lại `package_orders`/`payment_transactions` khi xóa phòng/user.
- **Câu hỏi có thể bị hỏi:** Tại sao `bookings` lưu dư thừa `roomTitle`, `roomPrice`, `roomImage`? (Trả lời: Phi chuẩn hóa có kiểm soát để mở `MyBookingsScreen` chỉ cần query 1 collection `bookings` mà không phải query N lần vào `rooms`).
- **File code cần mở để kiểm tra:** `DATABASE_RELATIONSHIP.md`, `lib/domain/models/*.dart`, `functions/src/index.ts`, `scripts/firestore_integrity_migration.mjs`.

---

# CHƯƠNG 5. GIẢI THÍCH CHI TIẾT CÁC CHỨC NĂNG KỸ THUẬT

## 5.1. Đăng ký và đăng nhập
- **Firebase Authentication là gì?** Dịch vụ xác thực danh tính của Google giúp quản lý mật khẩu (băm an toàn), phiên đăng nhập và phát hành **UID** (mã định danh duy nhất không đổi) cùng **JWT ID Token**.
- **Phân biệt Firebase Auth và Firestore `users`:** Auth chỉ lưu thông tin đăng nhập cốt lõi (`uid`, `email`, `password hash`, `displayName`). Firestore `users/{uid}` lưu hồ sơ mở rộng (`fullName`, `phoneNumber`, `avatarUrl`, `role`, `status`) để phục vụ phân quyền và truy vấn hiển thị.
- **Quá trình tạo tài khoản (`lib/data/auth_service.dart`):**
  1. `register` gọi `FirebaseAuth.instance.createUserWithEmailAndPassword(...)` nhận `UserCredential`.
  2. Cập nhật `displayName` trên Auth.
  3. Ghi document `users/{uid}` với `role: 'user'`, `status: 'active'`, `createdAt: FieldValue.serverTimestamp()`.
- **Kiểm tra trạng thái & Khóa tài khoản:** Khi `login`, sau khi Auth xác thực đúng mật khẩu, `AuthService.login` đọc `users/{uid}`; nếu `status == 'blocked'` thì lập tức gọi `signOut()` và ném lỗi *"Tài khoản đã bị khóa"*. Ở `SplashScreen` và `AdminGuard` cũng lắng nghe `authStateChanges()` và `users/{uid}.snapshots()`.
- **Phân quyền Admin/User:** Dựa vào `users/{uid}.role == 'admin'` ở cả UI (`AdminGuard`) và tầng DB (`firestore.rules` hàm `isAdmin()`).
- **Đăng xuất:** Gọi `FirebaseAuth.instance.signOut()`, hủy phiên Auth trên client.

## 5.2. Đăng tin phòng trọ
- **File chính:** `lib/presentation/room/create_room_screen.dart`, `lib/data/room_service.dart`.
- **Form & Kiểm tra đầu vào:** Dùng `GlobalKey<FormState>` kiểm tra tiêu đề, giá thuê (`> 0`), diện tích (`> 0`), địa chỉ chi tiết; bắt buộc chọn **Tỉnh/Thành phố**, **Quận/Huyện**, **Phường/Xã** từ `VietnamAreaCatalog` (khi thay đổi Tỉnh thì tự cập nhật danh sách Quận/Huyện và Phường/Xã). Có thẻ **Xem trước (`CreateRoomPreviewCard`)** cập nhật trực tiếp theo form.
- **Xử lý ảnh:** `CreateRoomImagesSection` dùng `image_picker` chọn ảnh từ thiết bị, nén đa mức qua `AppImage.compressImage` và lưu dạng Base64 Data URI (hoặc nhập URL ngoài).
- **Tạo Document & Gán `ownerId`:** `RoomService.createRoom` gán `ownerId = FirebaseAuth.instance.currentUser!.uid`, `status = 'pending_approval'`, `createdAt = DateTime.now()`, `expiredAt = now + 10 ngày`, `packageType = 'normal'`, `priority = 0`.
- **Quy trình duyệt tin:** Tin mới nằm ở `'pending_approval'`, Admin vào `AdminRoomsTab` gọi `approveRoom()` (`status = 'available'`) hoặc `rejectRoom()` (`status = 'rejected'` kèm `rejectionReason`) và hệ thống tự gửi thông báo cho chủ phòng.

## 5.3. Tìm kiếm và lọc phòng
- **File chính:** `lib/presentation/search/search_results_screen.dart`, `lib/domain/models/room_search_criteria.dart`, `lib/data/room_service.dart`.
- **Cách TroTot truy vấn & lọc thực tế (CỰC KỲ QUAN TRỌNG KHI TRẢ LỜI HỘI ĐỒNG):**
  - Firestore có giới hạn không cho phép kết hợp tự do nhiều điều kiện bất đẳng thức (`price >= ... AND area >= ...`) trên nhiều field khác nhau cùng lúc, cũng không hỗ trợ tìm kiếm toàn văn (*full-text search* kiểu `LIKE '%Từ khóa%'`).
  - Do đó, `RoomService.getRooms()` truy vấn danh sách phòng từ Firestore (có **in-memory cache TTL 30 giây** + chống gọi trùng lặp `_inFlightRoomsFuture`), sau đó tầng Dart chạy `RoomSearchCriteria.filterAndSort(allRooms)` trong bộ nhớ để lọc đồng thời: trạng thái hợp lệ (bỏ `hidden`/`rejected`/`pending_approval`), `province` (khớp chuẩn hóa + alias `TP.HCM`/`Huế`), `district`, `ward`, từ khóa `query`/`nearbyQuery`, khoảng giá `priceRange`, khoảng diện tích `areaRange`, `roomType`, tập tiện ích `requiredAmenities`, rồi sắp xếp theo `RoomSortOption` (`relevant` ưu tiên `effectivePriority` gói VIP giảm dần, `newest`, `priceAsc`, `priceDesc`).
  - **Phân trang:** Thực hiện phân trang danh sách đã lọc trên giao diện (`_pageSize`, `_currentPage`) với thanh số trang (`1, 2, 3...`).
- **Duy trì trạng thái sau F5:** Toàn bộ bộ lọc và số trang được mã hóa vào URL (`/search?keyword=...&province=...&district=...&minPrice=...&page=2`) qua `AppRouteCodec`, và vị trí cuộn được lưu vào `sessionStorage` (`WebSessionStorage`).

## 5.4. Đặt lịch xem phòng
- **File chính:** `lib/presentation/room/widgets/room_detail_sheets.dart`, `lib/data/room_service.dart`, `lib/presentation/room/my_bookings_screen.dart`.
- **Tạo Booking:** `RoomService.createBooking` kiểm tra phòng tồn tại, `status == 'available'`, và `ownerId != userId`. Tạo document trong `bookings` chứa `roomId`, `userId` (UID người đặt), `ownerId` (UID chủ trọ), `appointmentDate`, `phone`, `note`, `status: 'pending'`, kèm dữ liệu phi chuẩn hóa của phòng; đồng thời gọi `NotificationService().sendUserNotification` gửi cho `ownerId` kèm `bookingId`.
- **Quy trình trạng thái:** `pending` (Chờ xác nhận) → Chủ phòng **Xác nhận** (`confirmed`) hoặc **Từ chối/Hủy** (`cancelled`) → Sau khi xem phòng, chủ phòng bấm **Hoàn thành** (`completed`). Người đặt cũng có thể hủy lịch khi đang `pending`/`confirmed`.
- **Kiểm soát quyền:** `firestore.rules` dòng 114–140 quy định chỉ `userId`, `ownerId` hoặc `Admin` mới được đọc và cập nhật `bookings`, đồng thời cấm sửa `userId`, `ownerId`, `roomId` sau khi tạo.

## 5.5. Chat trực tiếp 1-1
- **File chính:** `lib/data/direct_chat_service.dart`, `lib/presentation/chat/chat_list_screen.dart`, `lib/presentation/chat/chat_detail_screen.dart`.
- **Tạo & Định danh cuộc trò chuyện:** Dùng Document ID xác định `buildChatId(roomId, tenantId, ownerId) = "${roomId}_${tenantId}_${ownerId}"`. Nhờ đó, dù người thuê bấm "Chat với chủ phòng" nhiều lần ở cùng 1 phòng, hệ thống luôn mở lại đúng 1 cuộc trò chuyện duy nhất, không bị tạo trùng phòng chat.
- **Thành viên:** Lưu mảng `participants: [tenantId, ownerId]`. Firestore Rules dùng `request.auth.uid in resource.data.participants` để chỉ 2 người này xem được tin nhắn.
- **Gửi tin & Cập nhật chưa đọc:** `sendMessage` dùng `WriteBatch` thực hiện nguyên tử 2 việc: (1) thêm document vào `direct_chats/{chatId}/messages` (hỗ trợ text, emoji, ảnh Base64 nén ≤ 750 KB), (2) cập nhật `lastMessage`, `lastMessageAt` và tăng `unreadCounts.$recipientId` bằng `FieldValue.increment(1)`.
- **Cập nhật thời gian thực & Đánh dấu đã đọc:** Dùng `StreamBuilder` gắn vào `.snapshots()` của `direct_chats` và `messages` để tin nhắn nhảy lên tức thì; khi vào màn hình chat gọi `markAsRead(chatId, userId)` đặt `unreadCounts.$userId = 0`.

## 5.6. Chatbot AI Gemini (Phân tích sâu – Trọng tâm bảo vệ)
- **Định nghĩa cơ bản:**
  - **AI / LLM (Large Language Model):** Mô hình trí tuệ nhân tạo huấn luyện trên lượng văn bản khổng lồ để hiểu và sinh ngôn ngữ tự nhiên; **Gemini** là dòng LLM của Google.
  - **API:** Giao diện lập trình ứng dụng cho phép backend gửi yêu cầu HTTPS tới máy chủ Google Gemini và nhận câu trả lời.
  - **Prompt:** Văn bản hướng dẫn + câu hỏi gửi cho LLM; **Token** là đơn vị tách từ của LLM (1 token ~ 3–4 ký tự tiếng Anh, tiếng Việt nhiều token hơn); **Context Window** là độ dài tối đa (tính bằng token) mà LLM đọc được trong 1 lượt.
- **TroTot thuộc loại Chatbot nào?** TroTot triển khai **Chatbot truy xuất dữ liệu Firestore theo kiến trúc RAG 3 bước (Keyword/Rule + LLM Hybrid Retrieval-Augmented Generation)** — **KHÔNG dùng Vector Embedding Database**, mà dùng **truy xuất có cấu trúc & chấm điểm đa tiêu chí trên dữ liệu Firestore thật**. *(Khi hội đồng hỏi, trả lời trung thực đây là **Hybrid RAG truy xuất dữ liệu có cấu trúc từ Firestore**, không dùng Vector Search).*
- **Chi tiết luồng xử lý thực tế (`AiService` + `RagChatService` + `AiRateLimitService` + `/aiChatProxy`):**
  1. **Kiểm tra hạn mức (`AiRateLimitService.checkAndIncrement`):** Dùng `runTransaction` trên `api_limits/{uid}` giới hạn **50 lượt/ngày** (hết ngày tự reset về `1`).
  2. **Lưu tin nhắn User:** Ghi vào `chat_histories/{sessionId}/messages`.
  3. **Bước 1 — Trích xuất ý định (`RagChatService.extractIntent`):** Chạy parser cục bộ 0ms trước để bắt 15 quận Hà Nội, ánh xạ trường ĐH (ví dụ *ĐH Thủy Lợi → Đống Đa*, *Bách Khoa → Hai Bà Trưng*), ngân sách (`3tr5`, `3.5 triệu`), tiện ích, và **phân biệt câu hỏi FAQ** (như *"100k tiền nước đắt không"*, *"hợp đồng đặt cọc"* → đặt `isRoomSearchQuery = false` để không gợi ý nhầm phòng). Nếu câu mơ hồ, mới gọi `/aiChatProxy` (`mode: 'intent'`, `temperature: 0.1`).
  4. **Bước 2 — Truy xuất Top 5 phòng (`retrieveTopRooms`):** Nếu là câu tìm phòng, đọc tối đa 40 phòng `'available'` (cache 2 phút), chấm điểm `rankRoomsForIntent` (Quận +40đ, Giá +30đ, Tiện nghi +20đ, Loại phòng +10đ, Rating +5đ) và lấy **Top 5 phòng**.
  5. **Bước 3 — Nhồi ngữ cảnh & Sinh câu trả lời (`executeRagChat`):** Format Top 5 phòng kèm `[MÃ: roomId]`, giá, địa chỉ, điện/nước, tiện nghi + FAQ từ `system_settings/ai_knowledge` + tối đa 6 tin lịch sử chat, gửi `POST /aiChatProxy` trên Backend Render. Server đọc `GEMINI_API_KEY` (từ env hoặc `system_secrets/ai_config`), gọi REST API Gemini với danh sách model fallback (`gemini-flash-latest` → `gemini-flash-lite-latest` → ...).
  6. **Hậu xử lý & Chống ảo giác:** Client tách `[ROOM_ID: ...]` thành danh sách `suggestedRoomIds` để dựng thẻ `RoomCard` bấm được, sau đó xóa sạch tag `[ROOM_ID: ...]` khỏi văn bản hiển thị. Nếu backend lỗi/mất mạng -> kích hoạt `_generateSmartOfflineResponse` trả lời từ Top 3 phòng/FAQ cục bộ.
- **Ví dụ hội thoại thực tế:**
  - *User hỏi:* `"Tìm phòng gần ĐH Thủy Lợi dưới 3.5tr có điều hòa"`
  - *Bước 1:* `extractIntent` trích xuất `district: "Đống Đa"`, `maxPrice: 3500000`, `amenities: ["Điều hòa"]`, `isRoomSearchQuery: true`.
  - *Bước 2:* `rankRoomsForIntent` lọc phòng `'available'` ở Đống Đa ≤ 3.5tr có điều hòa, chọn Top 5 phòng có `roomId` thật.
  - *Bước 3:* AI viết câu tư vấn kèm `[ROOM_ID: room_12]`, `[ROOM_ID: room_45]`. UI hiển thị câu trả lời Rich Markdown sạch đẹp kèm 2 thẻ `RoomCard` có nút xem chi tiết.

## 5.7. Gói đăng tin VIP
- **Đối chiếu chính xác từ `PackagePlan.defaultPlans` (`lib/domain/models/package_plan.dart`) & `backend-shared/momo_config.ts`:**
  - **Gói Đồng (`bronze`):** **15.000đ / 7 ngày**, `priority = 1`.
  - **Gói Bạc (`silver`):** **39.000đ / 15 ngày**, `priority = 2`.
  - **Gói Vàng (`gold`):** **69.000đ / 30 ngày**, `priority = 3`.
  - *(Tin thường `normal` có `priority = 0`, hạn hiển thị mặc định 10 ngày).*
- **Cách sắp xếp tin đăng:** `RoomSearchCriteria.filterAndSort` và `HomeTab` sắp xếp theo `effectivePriority` giảm dần (`3 > 2 > 1 > 0`), sau đó đến thời gian đăng/kích hoạt mới nhất.
- **Kiểm tra thời hạn & Hết hạn:** Model `Room.isPromotedActive` kiểm tra `priority > 0 && packageExpiresAt != null && packageExpiresAt.isAfter(now)` ngay trên client (nếu đã quá hạn thì `effectivePriority` lập tức trả về `0`). Phía backend, Cloud Function `checkExpiredPromotions` (và cron trong `payment-server`) chạy **mỗi 6 giờ** để quét `room_promotions` hết hạn, reset `rooms/{roomId}` về `'normal'`, `priority: 0` và gửi thông báo.
- **Gia hạn & Nâng cấp (`activatePromotionForOrder` trong `backend-shared/firestore_ops.ts`):**
  - Mua cùng hạng gói khi còn hạn -> **cộng dồn** số ngày mới vào `expiresAt` cũ.
  - Nâng lên gói cao hơn (ví dụ Đồng → Vàng) -> lấy `now + durationDays + số ngày còn dư` để người dùng không bị thiệt thời gian đã mua.

## 5.8. Thanh toán MoMo Sandbox **[MÔ PHỎNG/DEMO]**
- **Sandbox là gì?** Môi trường thử nghiệm do MoMo cung cấp (`test-payment.momo.vn`) mô phỏng API thanh toán giống Production nhưng không trừ tiền thật.
- **Luồng kỹ thuật đầy đủ (`PackageService` + `payment-server/src/server.ts` + `backend-shared/momo_crypto.ts`):**
  1. Client gọi `POST /createMoMoPayment` kèm `roomId`, `packageId`, `returnUrl`, `Bearer ID Token`.
  2. Server xác thực user & chủ phòng, đọc giá chuẩn từ `package_plans` (không tin giá client gửi!), tạo đơn `'pending'` trong `package_orders`, ký chuỗi bằng **HMAC-SHA256** với `MOMO_SECRET_KEY`, gửi sang MoMo Sandbox nhận `payUrl`/`deeplink` (nếu MoMo Sandbox WAF chặn request từ Render, server tự fallback sang cổng Sandbox nội bộ `/momoSandboxCheckout?orderId=...&token=...` có ký HMAC).
  3. Client mở `payUrl` và hiển thị `PaymentProcessingScreen` đếm ngược 15 phút, đồng thời lắng nghe realtime `package_orders/{orderId}`.
  4. Khi người dùng xác nhận thanh toán, MoMo gửi Webhook về `POST /momoIpnWebhook` (hoặc server xử lý qua `/momoSandboxConfirm` / `/checkPaymentStatus`).
  5. Server kiểm tra: chữ ký `verifyMoMoSignature` (bằng `crypto.timingSafeEqual`), đơn tồn tại, **Idempotency** (nếu đã `'completed'` thì trả `204` bỏ qua), số tiền khớp `order.amount`, `resultCode == 0` → ghi `payment_transactions` → gọi `activatePromotionForOrder` cập nhật đồng bộ `rooms`, `room_promotions`, `package_orders`, `notifications`.

## 5.9. Admin Dashboard
- **File chính:** `lib/presentation/admin/admin_dashboard_screen.dart`, 7 tab trong `lib/presentation/admin/tabs/`, `lib/data/admin_service.dart`.
- **Nguồn số liệu:** **100% lấy từ Cloud Firestore thực tế**, không dùng số giả định trong Dashboard.
  - `AdminService.getDashboardStats` tải song song: `RoomService().getRooms()` (đếm tổng phòng, chờ duyệt, đã duyệt/available, từ chối, ẩn), `getAllReports()` (đếm report pending), `users` (đếm tổng user & user active), và gọi `.count().get()` (Firestore Aggregation Query) cho `bookings` và `chat_histories` để tiết kiệm lượt đọc.
  - Badge số lượng tin chờ duyệt & báo cáo chờ xử lý ở sidebar lắng nghe realtime qua `StreamSubscription` trên `rooms` và `reports`.
  - Doanh thu & đơn hàng tại `AdminPackagesTab` đọc realtime từ `package_orders` và `room_promotions`.

## 5.10. Routing và khôi phục trạng thái
- **File chính:** `lib/main.dart`, `lib/core/navigation/app_route_codec.dart`, `lib/core/navigation/web_session_storage_web.dart`, `lib/presentation/widgets/app_back_button.dart`.
- **URL-based routing & Deep Link:** `MaterialApp` cài đặt `onGenerateInitialRoutes` và `onGenerateRoute` giải mã URL dạng `/#/search?...`, `/#/room-detail/:roomId?returnTo=...`, `/#/create-room/:roomId`, `/#/chat-detail/:chatId`, `/#/admin`.
- **Browser History & Query Parameters:** Khi thay đổi bộ lọc hoặc trang trên `SearchResultsScreen`, ứng dụng gọi `WebSessionStorage.replaceSearchUrl(...)` dùng `window.history.replaceState` cập nhật URL hiện tại mà không tạo lịch sử trùng lặp.
- **SessionStorage & Khôi phục vị trí cuộn:** Khi cuộn hoặc mở chi tiết phòng, `SearchResultsScreen` lưu `SearchViewSnapshot` (`scrollOffset`, `anchorRoomId`, `anchorIndex`, `page`, `onlyVip`, `isGridView`) vào `window.sessionStorage` gắn riêng theo từng URL tìm kiếm. Khi F5 hoặc bấm Back từ chi tiết phòng (qua `AppNavigation.goBack` ưu tiên `returnTo`), màn hình chờ tải xong dữ liệu Firestore và đợi `WidgetsBinding.instance.addPostFrameCallback` dựng xong layout rồi mới `jumpTo` đúng vị trí cuộn trước đó.

---

### TÓM TẮT NHANH CHƯƠNG 5
- **Phải nhớ:** Tìm kiếm lọc client trên tập phòng tải về (do hạn chế multi-range query của Firestore); RAG 3 bước dùng Parser cục bộ + chấm điểm Top 5 + Gemini Proxy; MoMo Sandbox dùng HMAC-SHA256 + `timingSafeEqual` + Idempotency; URL + `sessionStorage` giữ trạng thái F5/Back.
- **Câu hỏi có thể bị hỏi:** Tại sao không lọc trực tiếp bằng `.where()` trên Firestore cho tất cả 7 bộ lọc cùng lúc? (Trả lời: Firestore chỉ cho phép inequality filter trên 1 field nếu không cấu hình đặc biệt, không hỗ trợ `contains` tiếng Việt không dấu, nên lọc client kết hợp cache 30s là tối ưu cho quy mô đồ án).
- **File code cần mở để kiểm tra:** `lib/data/rag_chat_service.dart`, `lib/data/room_service.dart`, `lib/data/package_service.dart`, `lib/core/navigation/app_route_codec.dart`.

---

# CHƯƠNG 6. BẢO MẬT VÀ TÍNH TOÀN VẸN DỮ LIỆU

### 6.1. Authentication và Authorization
- **Authentication (Xác thực):** Trả lời câu hỏi *"Bạn là ai?"* — Thực hiện bởi Firebase Auth (Email/Password -> cấp JWT ID Token chứa `uid`).
- **Authorization (Phân quyền):** Trả lời câu hỏi *"Bạn được làm gì?"* — Thực hiện ở **3 lớp độc lập**:
  1. *Client UI:* `AuthGuard` (chặn Guest) và `AdminGuard` (chặn User thường vào `/admin`).
  2. *Cloud Firestore Security Rules (`firestore.rules`):* Lớp bảo vệ bắt buộc ở phía máy chủ DB, không thể bị bypass dù hacker sửa code frontend.
  3. *Backend Proxy / Cloud Functions:* Hàm `verifyAuth` kiểm tra `Bearer ID Token` qua `admin.auth().verifyIdToken(token)` và `isUserAdmin` kiểm tra `users/{uid}.role == 'admin'`.

### 6.2. Phân tích cơ chế bảo vệ trong `firestore.rules` (454 dòng)
- **Chặn tài khoản bị khóa toàn diện (`isNotBlocked()`):** Mọi thao tác tạo phòng, yêu thích, đặt lịch, đánh giá, báo cáo, nhắn tin 1-1 đều yêu cầu `status != 'blocked'`.
- **Kiểm tra chủ sở hữu (`ownerId`):** User chỉ được sửa/xóa phòng có `resource.data.ownerId == request.auth.uid`; không được đổi `ownerId`; khi sửa phòng chỉ được đặt `status` là `'pending_approval'`, `'hidden'`, hoặc `'rented'` (nếu đang `'available'`), **cấm tuyệt đối** client tự sửa `priority`, `packageType`, `packageStartAt`, `packageExpiresAt`, `averageRating`, `totalReviews`.
- **Chống leo thang đặc quyền (`users/{uid}`):** User tự sửa hồ sơ không được phép chạm vào 2 field `'role'` và `'status'` (`!request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'status'])`).
- **Chống gian lận thanh toán & rating:** `package_orders`, `payment_transactions`, `room_promotions` chặn hoàn toàn quyền ghi từ User thường (chỉ Admin hoặc Backend Admin SDK bypass rules mới ghi được). `reviews` chặn `update: if false` và `averageRating` trên `rooms` chỉ Server ghi.

### 6.3. Bảo vệ Bí mật Hệ thống (`GEMINI_API_KEY` & `MOMO_SECRET_KEY`)
- **`MOMO_SECRET_KEY`:** Chỉ tồn tại trên Backend (`functions/` và `payment-server/`), không bao giờ xuất hiện trong mã nguồn Flutter `lib/`.
- **`GEMINI_API_KEY` & `system_secrets`:**
  - Nếu lưu qua môi trường server: đặt ở `process.env.GEMINI_API_KEY`.
  - Nếu Admin cấu hình từ giao diện: lưu vào collection `system_secrets/ai_config`, nơi `firestore.rules` quy định **`allow read: if false;`** (cả Guest, User lẫn Admin đều không đọc ngược lại được từ client), chỉ Backend Admin SDK đọc khi gọi Gemini. Đồng thời collection công khai `system_settings/ai_knowledge` có rule `!('apiKey' in request.resource.data)` cấm tuyệt đối lọt API key vào đây.

### 6.4. Kiểm soát dữ liệu đầu vào & Chống tấn công phổ biến
- **Validate đầu vào:** Client dùng `AppValidator` (`@gmail.com`, mật khẩu mạnh, SĐT 10 số); `firestore.rules` kiểm tra kiểu dữ liệu và độ dài (`rating` 1..5, `text` 1..2000 ký tự, `imageUrl` <= 750.000 ký tự); `AppRouteCodec.sanitizeReturnTo` chặn lỗi **Open Redirect** (chỉ cho phép đường dẫn nội bộ bắt đầu `/`).
- **Chống sửa trạng thái thanh toán từ Client:** Kể cả khi người dùng F12 sửa code trình duyệt gọi `update` lên `package_orders`, Firestore Rules từ chối ngay lập tức (`allow create, update, delete: if isAdmin()`). Mọi xác nhận thanh toán phải qua HMAC-SHA256 + `crypto.timingSafeEqual` (chống Timing Attack) và kiểm tra khớp `amount` trên server.

### 6.5. Toàn vẹn dữ liệu: Transaction, Batch Write, Soft/Hard Delete & Migration
- **Firestore Transaction (`runTransaction`):** Dùng trong `AiRateLimitService.checkAndIncrement` để đọc và tăng biến đếm `requestCount` một cách **atomic** (nguyên tử), tránh trường hợp gửi 2 câu hỏi cùng mili-giây làm sai lệch bộ đếm 50 lượt/ngày.
- **Batch Write (`WriteBatch`):** Dùng khi thao tác cần ghi/xóa đồng bộ nhiều tài liệu (ví dụ `RoomService.deleteRoom`, `DirectChatService.sendMessage`, `AdminService.toggleUserBlock`, `activatePromotionForOrder` ghi đồng thời 4 collection trong 1 batch).
- **Soft Delete vs Hard Delete:**
  - *Soft Delete (Ẩn mềm):* `RoomService.hideRoom` / `toggleUserBlock` đặt `status = 'hidden'`, có thể khôi phục lại.
  - *Hard Delete (Xóa cứng):* `RoomService.deleteRoom` và `/deleteUserAccount` xóa vĩnh viễn document khỏi `rooms`/`users` kèm dọn dữ liệu phụ thuộc, nhưng giữ lại bảng tài chính (`package_orders`, `payment_transactions`) và `reports` để kiểm toán.
- **Backup & Migration (`scripts/firestore_integrity_migration.mjs`):** Hỗ trợ xuất bản sao lưu JSON toàn bộ 16 collection (`--backup`) và kiểm tra/dọn dữ liệu mồ côi an toàn (`--dry-run` / `--execute`).

---

### TÓM TẮT NHANH CHƯƠNG 6
- **Phải nhớ:** Bảo mật 3 lớp (UI Guard → `firestore.rules` → Backend ID Token); `system_secrets` có `allow read: if false`; `package_orders`/`room_promotions` cấm client thường ghi; `AiRateLimitService` dùng Transaction, `activatePromotionForOrder` dùng Batch Write.
- **Câu hỏi có thể bị hỏi:** Làm sao chứng minh Gemini API Key không bị lộ nếu hacker dịch ngược file APK hoặc xem Network tab trên Web? (Trả lời: Client chỉ gọi `/aiChatProxy` kèm Firebase ID Token, hoàn toàn không có `GEMINI_API_KEY` trong APK/Web bundle; `system_secrets` bị chặn đọc ở `firestore.rules`).
- **File code cần mở để kiểm tra:** `firestore.rules`, `backend-shared/momo_crypto.ts`, `backend-shared/gemini_proxy.ts`, `lib/data/ai_rate_limit_service.dart`.

---

# CHƯƠNG 7. TRIỂN KHAI HỆ THỐNG

### 7.1. Điều kiện tiên quyết & Chạy dự án Flutter
- **Môi trường:** Flutter SDK `3.47.x` (channel `stable`), Dart `^3.13.4`, Node.js `18` (cho `functions/` và `payment-server/`), Firebase CLI (`firebase-tools`).
- **Cài đặt thư viện & chạy kiểm tra mã:**
```powershell
cd e:\DATN\room_finder_app
flutter pub get
flutter analyze
flutter test
```
- **Chạy ứng dụng Web cục bộ:**
```powershell
flutter run -d chrome
```
- **Chạy ứng dụng Android trên máy thật / giả lập:**
```powershell
flutter run
# Hoặc build file cài đặt APK Release:
flutter build apk --release
```

### 7.2. Cấu hình Firebase, Firestore, Gemini API và MoMo Sandbox
1. **Kết nối Firebase (`lib/firebase_options.dart`, `firebase.json`):** Dự án kết nối Project ID `phongtro-ai`. File `android/app/google-services.json` cấu hình cho Android; `firebase_options.dart` chứa cấu hình Web, Android, iOS, Windows.
2. **Triển khai Security Rules & Composite Indexes:**
```powershell
firebase deploy --only firestore:rules,firestore:indexes
```
3. **Cấu hình & chạy Backend Proxy (`payment-server/`):**
   - Biến môi trường cần thiết trên Render: `FIREBASE_SERVICE_ACCOUNT_JSON`, `GEMINI_API_KEY` (hoặc lưu qua Admin Dashboard vào `system_secrets/ai_config`), `MOMO_ENV=sandbox` (hoặc `production` với `MOMO_PARTNER_CODE`, `MOMO_ACCESS_KEY`, `MOMO_SECRET_KEY`), `CRON_SECRET`.
   ```powershell
   cd e:\DATN\room_finder_app\payment-server
   npm ci
   npm run build
   npm start
   ```
   - Địa chỉ mặc định client gọi: `https://room-finder-app-o3aq.onrender.com` (có thể ghi đè qua `--dart-define=PAYMENT_API_URL=...`).
4. **Cấu hình & triển khai Cloud Functions (`functions/`):**
   ```powershell
   cd e:\DATN\room_finder_app\functions
   npm ci
   npm run build
   firebase deploy --only functions
   ```

### 7.3. Build và Deploy Flutter Web lên Firebase Hosting
- **Build bản Production Web:**
```powershell
cd e:\DATN\room_finder_app
flutter build web --release
```
- **Deploy lên Firebase Hosting (Live Channel `https://phongtro-ai.web.app`):**
```powershell
firebase deploy --only hosting
```
- **Kiểm tra sau Deploy:**
  1. Mở `https://phongtro-ai.web.app`, kiểm tra Trang chủ tải phòng từ Firestore.
  2. Mở trực tiếp một URL con (ví dụ `/#/search?province=Đà+Nẵng` hoặc `/#/admin`), bấm **F5** kiểm tra không bị lỗi 404 (nhờ rewrite `"source": "**", "destination": "/index.html"` trong `firebase.json`).
  3. Kiểm tra Chatbot AI và thanh toán MoMo Sandbox (lưu ý Render Free Tier có thể mất vài giây *cold start* ở request đầu tiên).

### 7.4. Quy trình CI/CD tự động (`.github/workflows/ci_cd.yml`)
Khi `push` lên `main`: GitHub Actions tự chạy song song 3 job kiểm tra (`flutter_analyze_and_test`, `functions_build`, `payment_server_build`), sau đó chạy 2 job build & deploy (`build_android_apk` xuất artifact `app-release.apk` và `build_web` deploy tự động lên Firebase Hosting).

### 7.5. Các lỗi triển khai thường gặp & cách xử lý
- **Lỗi `PERMISSION_DENIED` khi ghi `favorites` / `notifications` / `api_limits`:** Kiểm tra lại `firestore.rules` đã được `firebase deploy --only firestore:rules` lên server chưa, và tài khoản đang test có bị `status == 'blocked'` không.
- **Lỗi `FAILED_PRECONDITION: The query requires an index`:** Chạy `firebase deploy --only firestore:indexes` để đồng bộ đủ 10 composite indexes trong `firestore.indexes.json`.
- **Chatbot trả lời fallback offline hoặc chậm ở lần đầu:** Do Backend Render Free Tier đang ngủ đông (*cold start*) hoặc chưa cấu hình `GEMINI_API_KEY` trong `system_secrets/ai_config` / env Render.
- **MoMo Sandbox trả lỗi WAF 403:** Backend `payment-server` đã có sẵn cơ chế fallback sang cổng giả lập nội bộ `/momoSandboxCheckout` khi `MOMO_ENV=sandbox`.

---

### TÓM TẮT NHANH CHƯƠNG 7
- **Phải nhớ:** Các lệnh `flutter analyze`, `flutter test`, `flutter build web --release`, `firebase deploy --only hosting`, `firebase deploy --only firestore:rules,firestore:indexes`, 5 job trong `.github/workflows/ci_cd.yml`.
- **Câu hỏi có thể bị hỏi:** Tại sao mở URL con trên Web rồi nhấn F5 lại không bị lỗi 404? (Trả lời: Nhờ cấu hình `rewrites` trỏ `"**"` về `"/index.html"` trong `firebase.json` kết hợp `onGenerateInitialRoutes` trong `lib/main.dart`).
- **File code cần mở để kiểm tra:** `firebase.json`, `.github/workflows/ci_cd.yml`, `firestore.indexes.json`.

---

# CHƯƠNG 8. KIỂM THỬ VÀ ĐÁNH GIÁ

### 8.1. Tổng hợp kiểm thử tự động thực tế đã chạy (`flutter test`)
Kết quả thực tế ghi nhận trực tiếp từ lần chạy gần nhất trong workspace:
- **Phân tích tĩnh (`flutter analyze`):** `No issues found!` (**0 lỗi, 0 cảnh báo**).
- **Kiểm thử tự động (`flutter test`):** **100/100 test cases Passed** trên **17 tệp kiểm thử** (`71` unit/logic `test()` + `29` widget `testWidgets()`).
- *(Lưu ý trung thực khi bảo vệ: Các unit/widget test chạy với dữ liệu giả lập/mock HTTP (`MockClient`) và `mock_data.dart`, không gọi trực tiếp Firebase thật hay MoMo Production trong môi trường CI; các luồng thật được kiểm thử thủ công trên `phongtro-ai.web.app` và Android APK).*

### 8.2. Bảng tổng hợp các trường hợp kiểm thử hệ thống

| STT | Chức năng | Trường hợp kiểm thử | Kết quả thực tế | Trạng thái |
|---:|---|---|---|---|
| 1 | **Đăng ký & Đăng nhập** | Kiểm tra validate `@gmail.com`, mật khẩu mạnh, chặn tài khoản `blocked` khi login (`auth_service.dart`) | Kiểm thử thủ công trên Web/APK đạt; unit test `AppUser` pass (`admin_models_test.dart`) | **[ĐÃ HOÀN THÀNH]** |
| 2 | **Phân quyền & Security Rules** | Guest bị chặn bởi `AuthGuard`; User thường vào `/admin` bị `AdminGuard` chặn; kiểm tra kịch bản rules 16 collection (`database_relationships_test.dart`) | 10/10 test cases trong `database_relationships_test.dart` Pass | **[ĐÃ HOÀN THÀNH]** |
| 3 | **Đăng tin phòng trọ** | Kiểm tra form `CreateRoomScreen`, thẻ xem trước `CreateRoomPreviewCard` hiển thị Phường/Quận (`widget_test.dart`) | Pass trong `widget_test.dart`; đăng/duyệt thực tế trên Firestore đạt | **[ĐÃ HOÀN THÀNH]** |
| 4 | **Tìm kiếm & Lọc đa tiêu chí** | Lọc Tỉnh/Quận/Phường, giá, diện tích, tiện ích, sắp xếp VIP trước (`search_and_detail_layout_test.dart`, `RoomSearchCriteria`) | 4/4 test cases Pass (`search_and_detail_layout_test.dart`) | **[ĐÃ HOÀN THÀNH]** |
| 5 | **Đặt lịch xem phòng** | Tạo `Booking`, kiểm tra serialize/deserialize & trạng thái (`admin_models_test.dart`), chống tự đặt phòng mình | Pass unit test; luồng 2 chiều `MyBookingsScreen` chạy thực tế trên Firestore | **[ĐÃ HOÀN THÀNH]** |
| 6 | **Yêu thích phòng** | Lưu/bỏ lưu dùng deterministic ID `{userId}_{roomId}` chống trùng lặp (`database_relationships_test.dart`) | Pass kiểm chứng logic; chạy thực tế trên Firestore đạt | **[ĐÃ HOÀN THÀNH]** |
| 7 | **Đánh giá phòng** | Parse `Review`, kiểm tra `isVerifiedRenter`, gọi `/recalculateRoomRating` (`admin_models_test.dart`, `http_proxy_integration_test.dart`) | Pass unit test & mock HTTP test | **[ĐÃ HOÀN THÀNH]** |
| 8 | **Chat 1-1 trực tiếp** | Parse `DirectChatConversation`/`Message`, mở bảng emoji chèn ký tự, giao diện Guest (`direct_chat_test.dart`) | 6/6 test cases Pass (`direct_chat_test.dart`) | **[ĐÃ HOÀN THÀNH]** |
| 9 | **Chatbot AI & RAG 3 bước** | Chuẩn hóa model, `AiRateLimitService` 50 câu/ngày, chống ảo giác `ROOM_ID`, làm sạch Markdown (`ai_service_test.dart`, `chatbot_evaluation_test.dart`, `chat_markdown_content_test.dart`) | 18/18 test cases Pass (9 + 7 + 2); test HTTP `/aiChatProxy` Pass | **[ĐÃ HOÀN THÀNH]** |
| 10 | **Gói VIP** | Ưu tiên Vàng > Bạc > Đồng > Thường, tự về thường khi hết hạn, giao diện `PackagesScreen` (`package_system_test.dart`, `e2e_user_journey_test.dart`) | 17/17 test cases Pass (10 + 7) | **[ĐÃ HOÀN THÀNH]** |
| 11 | **Thanh toán MoMo Sandbox** | Gọi `/createMoMoPayment`, `/checkPaymentStatus` bằng `MockClient` (`http_proxy_integration_test.dart`), thử nghiệm trên Web với cổng Sandbox | 5/5 mock HTTP tests Pass; thanh toán thật chỉ là Sandbox **[MÔ PHỎNG/DEMO]** | **[MÔ PHỎNG/DEMO]** |
| 12 | **Quản lý Admin** | Parse model quản trị, `AdminDashboardStats` (`admin_models_test.dart`), xử lý báo cáo + nhắn thông báo riêng (`admin_reports_tab.dart`) | Unit test Pass; UI chạy thực tế trên Web | **[ĐÃ HOÀN THÀNH]** |
| 13 | **Khôi phục trạng thái sau F5** | Mã hóa/giải mã `/search?...`, `/room-detail/:roomId?returnTo=...`, `WebSessionStorage`, giữ trang 2 & scroll offset, layout Mobile 360×780 (`navigation_restoration_test.dart`) | 10/10 test cases Pass (`navigation_restoration_test.dart`) | **[ĐÃ HOÀN THÀNH]** |
| 14 | **Google Maps & Hiệu năng ảnh** | Khử lặp địa chỉ Google Maps (`room_google_map_card_test.dart`), LRU Base64 cache (`performance_cache_test.dart`), Header/Thông báo (`header_ui_test.dart`) | 10/10 test cases Pass (3 + 3 + 4) | **[ĐÃ HOÀN THÀNH]** |

### 8.3. Đánh giá Ưu điểm, Hạn chế và Hướng phát triển
- **Ưu điểm:** Kiến trúc rõ ràng; bảo mật khóa API & thanh toán ở Backend; Chatbot AI chống bịa mã phòng bằng dữ liệu thật; trải nghiệm Web mượt (F5/Back không mất trang tìm kiếm); có bộ 100 test tự động và CI/CD.
- **Hạn chế:** Lọc tìm kiếm ở client-side (phụ thuộc số lượng phòng tải về); lưu ảnh Base64 trong Firestore; MoMo ở mức Sandbox; chưa bật Google Sign-In UI dù đã thêm thư viện.
- **Hướng phát triển:** Chuyển ảnh lên Firebase Cloud Storage; thêm Algolia/Typesense cho tìm kiếm toàn văn hàng trăm nghìn phòng; bổ sung Vector Embedding (Vertex AI / pgvector) nếu cần tìm kiếm ngữ nghĩa sâu; tích hợp MoMo Production & chữ ký hợp đồng điện tử.

---

### TÓM TẮT NHANH CHƯƠNG 8
- **Phải nhớ:** `flutter analyze` đạt 0 lỗi, `flutter test` đạt **100/100 Pass** trên **17 file test**; biết rõ sự khác biệt giữa test tự động (dùng mock) và test UAT thực tế trên Web/APK.
- **Câu hỏi có thể bị hỏi:** Em có chạy Security Rules Emulator Test không? (Trả lời trung thực: Bộ `database_relationships_test.dart` kiểm tra logic toàn vẹn trên Dart; còn `firestore.rules` đã được viết chặt chẽ 454 dòng và kiểm chứng thủ công trên môi trường Firebase thật, chưa cài Firebase Local Emulator Suite trong CI).
- **File code cần mở để kiểm tra:** `test/` (17 files), `.github/workflows/ci_cd.yml`.

---

# CHƯƠNG 9. BỘ CÂU HỎI VÀ TRẢ LỜI BẢO VỆ

> *Gồm **105 câu hỏi và trả lời mẫu** chia làm 14 nhóm. Mỗi câu gồm: **Trả lời ngắn (nói ngay khi bảo vệ)** → **Giải thích sâu** → **File liên quan** → **Câu hỏi phản biện tiếp theo**.*

## Nhóm 1: Tổng quan đề tài (7 câu)

**Câu 1: Em hãy tóm tắt đề tài của mình trong 30 giây.**
- **Trả lời ngắn:** Em xây dựng hệ thống **TroTot** bằng **Flutter** chạy đa nền tảng Web và Android, kết nối người thuê và chủ trọ thông qua **Firebase** (Auth, Firestore, Cloud Functions), tích hợp **Chatbot AI Gemini** tư vấn tìm phòng từ dữ liệu thật và mô phỏng thanh toán gói VIP qua **MoMo Sandbox**.
- **Giải thích sâu:** Đề tài tập trung giải quyết bài toán tìm phòng minh bạch và tự động hóa tư vấn người dùng trong lĩnh vực bất động sản cho thuê.
- **File:** `lib/main.dart`, `pubspec.yaml`.
- **Phản biện tiếp:** *Điểm khác biệt lớn nhất của TroTot so với các web đăng tin thông thường là gì?* → Trả lời: Chatbot AI gắn dữ liệu Firestore thật chống bịa tin và khôi phục ngữ cảnh tìm kiếm khi F5 như YouTube.

**Câu 2: Bài toán thực tế mà TroTot giải quyết là gì?**
- **Trả lời ngắn:** TroTot giải quyết tình trạng thông tin phòng trọ rời rạc, mập mờ giá điện nước, khó lọc đúng nhu cầu và thiếu công cụ hẹn xem phòng/nhắn tin tập trung.
- **Giải thích sâu:** Hệ thống chuẩn hóa form đăng tin (bắt buộc giá, diện tích, cọc, điện/nước, Tỉnh/Huyện/Xã), gắn bản đồ Google Maps và quy trình duyệt tin/báo cáo vi phạm.
- **File:** `lib/presentation/room/create_room_screen.dart`, `lib/presentation/widgets/room_google_map_card.dart`.
- **Phản biện tiếp:** *Nếu chủ trọ vẫn cố tình đăng giá ảo để câu khách thì sao?* → Trả lời: Người dùng bấm Báo cáo vi phạm; đủ 5 báo cáo thì Cloud Function `onReportCreatedAutoModerate` tự ẩn tin ngay.

**Câu 3: Đối tượng sử dụng của hệ thống gồm những ai?**
- **Trả lời ngắn:** Gồm 3 nhóm: Khách vãng lai (Guest), Người dùng đã đăng nhập (`user` — kiêm cả người thuê và chủ trọ) và Quản trị viên (`admin`).
- **Giải thích sâu:** Phân tách dựa trên `FirebaseAuth` và trường `role` trong `users/{uid}`.
- **File:** `lib/core/constants/app_constants.dart`, `lib/core/guards/auth_guard.dart`, `lib/core/guards/admin_guard.dart`.
- **Phản biện tiếp:** *Guest được làm những gì?* → Trả lời: Xem trang chủ, tìm kiếm, lọc, xem chi tiết, bản đồ và đánh giá; mọi thao tác ghi dữ liệu đều bị `AuthGuard` chặn.

**Câu 4: Vì sao tên đề tài ghi "đa nền tảng", thực tế em đã build và chạy trên những nền tảng nào?**
- **Trả lời ngắn:** Em đã build và triển khai thực tế trên **Web** (`https://phongtro-ai.web.app`) và **Android** (`app-release.apk` qua CI/CD); iOS/Windows mới có khung cấu hình mặc định của Flutter chứ chưa build phát hành.
- **Giải thích sâu:** Trả lời trung thực giúp hội đồng đánh giá cao tính khách quan, không phóng đại.
- **File:** `firebase.json`, `.github/workflows/ci_cd.yml`.
- **Phản biện tiếp:** *Làm sao một code Flutter chạy được cả Web lẫn Mobile?* → Xem Câu 17 (Nhóm 3).

**Câu 5: Dữ liệu phòng trọ hiện tại trên hệ thống là dữ liệu thật hay dữ liệu mẫu?**
- **Trả lời ngắn:** Đây là dữ liệu thực nghiệm do em tạo phục vụ trình diễn (**[MÔ PHỎNG/DEMO]**): gồm 41 phòng mẫu chuẩn hóa trong `mock_data.dart` cho test tự động và bộ dữ liệu seed ~1.500 phòng của 300 user trải dài 15 tỉnh thành trên Firestore với địa chỉ thật để định vị Google Maps.
- **Giải thích sâu:** Việc dùng địa chỉ có thật giúp kiểm chứng tính năng tìm kiếm và bản đồ chính xác mà không vi phạm dữ liệu cá nhân thật.
- **File:** `lib/data/mock_data.dart`, `scripts/seed_vietnam_200_users_1000_rooms.mjs`.
- **Phản biện tiếp:** *Khi triển khai thật thì dữ liệu sẽ đến từ đâu?* → Từ chính các chủ trọ đăng qua `CreateRoomScreen` và qua Admin kiểm duyệt.

**Câu 6: Trong đồ án, phần nào đã hoàn chỉnh và phần nào mới ở mức mô phỏng?**
- **Trả lời ngắn:** Toàn bộ CRUD phòng, Auth, Tìm kiếm/Lọc, Đặt lịch, Đánh giá, Chat 1-1, Chatbot AI Proxy, Admin 7 tab và CI/CD đã hoàn thành; riêng thanh toán VIP dùng **MoMo Sandbox** là mô phỏng và Google Sign-In chưa bật trên giao diện.
- **Giải thích sâu:** Phân định rõ giúp không bị bắt bẻ khi demo thanh toán không trừ tiền thật.
- **File:** `payment-server/src/server.ts`, `lib/presentation/auth/login_screen.dart`.
- **Phản biện tiếp:** *Để chuyển sang MoMo Production thật cần làm gì?* → Đăng ký doanh nghiệp với MoMo, đổi `MOMO_ENV=production` và thay cặp Key thật trên biến môi trường server.

**Câu 7: Đóng góp lớn nhất của cá nhân em trong đồ án này là gì?**
- **Trả lời ngắn:** Em tự thiết kế và triển khai trọn vẹn hệ thống từ UI Flutter responsive Web/Mobile, 16 collection Firestore kèm `firestore.rules` 454 dòng, Backend Proxy bảo vệ Gemini/MoMo, cơ chế RAG 3 bước chống ảo giác và hệ thống URL restoration khi F5.
- **Giải thích sâu:** Nhấn mạnh tính đồng bộ giữa Frontend, Database, Security Rules và Backend.
- **File:** `firestore.rules`, `lib/data/rag_chat_service.dart`, `backend-shared/`.
- **Phản biện tiếp:** *Phần nào tốn nhiều thời gian xử lý lỗi nhất?* → Đồng bộ `firestore.rules`, khôi phục trạng thái cuộn/trang sau F5 trên Flutter Web và xử lý Fallback cho Chatbot/MoMo Sandbox.

---

## Nhóm 2: Phân tích nghiệp vụ (7 câu)

**Câu 8: Một tài khoản User có thể vừa tìm phòng vừa đăng tin cho thuê được không?**
- **Trả lời ngắn:** Có ạ. Trong TroTot chỉ có 1 vai trò `user`, một người vừa có thể đi thuê phòng vừa có thể đăng phòng cho thuê trên cùng tài khoản.
- **Giải thích sâu:** Thiết kế này giống mô hình Chợ Tốt / Nhà Tốt, giảm rào cản tạo 2 tài khoản. Tại `MyBookingsScreen` chia 2 tab (*Lịch tôi đặt* và *Khách đặt phòng tôi*), còn `ChatListScreen` lọc *Đang thuê* và *Cho thuê*.
- **File:** `lib/presentation/room/my_bookings_screen.dart`, `lib/presentation/chat/chat_list_screen.dart`.
- **Phản biện tiếp:** *Vậy làm sao tránh chủ phòng tự đặt lịch hoặc tự đánh giá 5 sao cho phòng của mình?* → Trả lời: Service và `firestore.rules` đều kiểm tra `ownerId != request.auth.uid`.

**Câu 9: Quy trình kiểm duyệt tin đăng hoạt động như thế nào?**
- **Trả lời ngắn:** Khi User đăng tin mới, trạng thái mặc định là `pending_approval` (chưa hiện trên Trang chủ). Admin vào tab Kiểm duyệt chọn Duyệt (`available`) hoặc Từ chối (`rejected` kèm lý do), hệ thống tự gửi thông báo về cho chủ phòng.
- **Giải thích sâu:** Trong `firestore.rules`, User thường tạo phòng bắt buộc `status == 'pending_approval'`, không thể tự duyệt thành `'available'`. Nếu phòng bị từ chối và chủ phòng sửa lại, `RoomService.updateRoom` tự chuyển lại `'pending_approval'`.
- **File:** `lib/data/room_service.dart`, `lib/presentation/admin/tabs/admin_rooms_tab.dart`, `firestore.rules`.
- **Phản biện tiếp:** *Nếu tin đã duyệt nhưng sau đó bị người dùng tố cáo thì xử lý ra sao?* → Đủ 5 báo cáo sẽ tự ẩn qua Cloud Function `onReportCreatedAutoModerate`, hoặc Admin ẩn/gỡ thủ công ở tab Báo cáo.

**Câu 10: Nếu hai người cùng đặt lịch xem một phòng vào cùng một khung giờ thì xử lý thế nào?**
- **Trả lời ngắn:** Hiện tại hệ thống cho phép nhiều người cùng gửi yêu cầu đặt lịch (`pending`) cho 1 phòng vì đây là *lịch hẹn đến xem phòng* chứ không phải khóa cọc giữ phòng; chủ phòng sẽ chủ động xem danh sách và bấm Xác nhận hoặc Từ chối từng lịch.
- **Giải thích sâu:** Trong `RoomService.createBooking` không khóa slot giờ duy nhất. Nếu muốn tránh trùng lịch ở tương lai, có thể kiểm tra trùng `appointmentDate` với các booking đã `confirmed` của cùng `roomId` bằng Firestore Transaction.
- **File:** `lib/data/room_service.dart`, `lib/presentation/room/my_bookings_screen.dart`.
- **Phản biện tiếp:** *Vậy khi phòng đã cho thuê rồi thì sao?* → Chủ phòng đổi trạng thái phòng sang `'rented'` ở `MyRoomsScreen`, khi đó không cho đặt lịch mới nữa (`status == 'available'`).

**Câu 11: Làm sao đảm bảo người đánh giá phòng thực sự đã từng đi xem/thuê phòng?**
- **Trả lời ngắn:** Bất kỳ user đã đăng nhập (khác chủ phòng) đều có thể đánh giá 1 lần/phòng, nhưng `ReviewService.addReview` sẽ kiểm tra xem user đó có lịch hẹn `bookings` ở trạng thái `'completed'` cho phòng đó hay chưa để gắn huy hiệu **`isVerifiedRenter = true`** (Người thuê xác thực).
- **Giải thích sâu:** Thiết kế này vừa không bóp nghẹt tương tác, vừa giúp người xem phân biệt được đánh giá có xác thực lịch hẹn hoàn thành.
- **File:** `lib/data/review_service.dart`, `lib/presentation/room/widgets/room_reviews_section.dart`.
- **Phản biện tiếp:** *Điểm trung bình sao trên phòng có cho client tự cộng chia không?* → Không, Client bị Rules cấm sửa `averageRating`; Backend `/recalculateRoomRating` và Cloud Function trigger tự tính từ collection `reviews`.

**Câu 12: Nghiệp vụ gia hạn và nâng cấp gói VIP hoạt động ra sao?**
- **Trả lời ngắn:** Nếu mua gia hạn cùng hạng gói khi vẫn còn hạn, số ngày mới được cộng dồn vào ngày hết hạn cũ. Nếu nâng lên hạng cao hơn (ví dụ Đồng → Vàng), thời hạn mới bằng ngày hiện tại + thời hạn gói mới + số ngày còn dư của gói cũ.
- **Giải thích sâu:** Logic này nằm thống nhất ở `activatePromotionForOrder` trong `backend-shared/firestore_ops.ts` và hiển thị xem trước ở `OrderConfirmationScreen`.
- **File:** `backend-shared/firestore_ops.ts`, `lib/presentation/package/order_confirmation_screen.dart`.
- **Phản biện tiếp:** *Gói VIP hết hạn thì tin có bị xóa không?* → Không, tin tự động hạ về `priority: 0`, `packageType: 'normal'` (tin thường).

**Câu 13: Nghiệp vụ Báo cáo vi phạm xử lý những gì cho cả hai phía?**
- **Trả lời ngắn:** Khi nhận báo cáo, Admin xem được chi tiết cả **Người gửi báo cáo** và **Người đăng tin (Chủ phòng)** (tên, email, SĐT, UID), có thể xem phòng, bác bỏ, gỡ tin vi phạm, hoặc gửi thông báo riêng cho từng người ngay trong tab Báo cáo.
- **Giải thích sâu:** Ngoài xử lý thủ công, nếu 1 phòng bị báo cáo từ 5 lần trở lên, Cloud Function tự ẩn phòng và gửi cảnh báo cho Admin + Chủ phòng.
- **File:** `lib/presentation/admin/tabs/admin_reports_tab.dart`, `functions/src/index.ts`.
- **Phản biện tiếp:** *User có thể tự báo cáo 5 lần bằng 1 tài khoản để phá đối thủ không?* → Hiện Rules chưa chặn 1 user gửi nhiều report cho 1 phòng; đây là điểm hạn chế cần bổ sung bằng ID `{reporterId}_{roomId}` (được nêu ở Chương 13).

**Câu 14: Khi Admin khóa một tài khoản (Block User), các phòng trọ đang hiển thị của họ xử lý thế nào?**
- **Trả lời ngắn:** Hệ thống chạy `WriteBatch` chuyển `users/{uid}.status = 'blocked'` đồng thời tự động ẩn tất cả phòng `'available'` của người đó (gắn cờ `hiddenByAccountBlock: true`). Khi Admin mở khóa, các phòng có cờ này được tự động khôi phục lại `'available'`.
- **Giải thích sâu:** Giúp tin của kẻ lừa đảo biến mất ngay lập tức khỏi Trang chủ mà không làm mất dữ liệu gốc nếu mở khóa nhầm.
- **File:** `lib/data/admin_service.dart` (`toggleUserBlock`).
- **Phản biện tiếp:** *Nếu user bị khóa đang giữ phiên đăng nhập sẵn trên điện thoại thì sao?* → `isNotBlocked()` trong `firestore.rules` lập tức từ chối mọi thao tác ghi của user đó ở phía server.

---

## Nhóm 3: Flutter và Dart (7 câu)

**Câu 15: Tại sao em chọn Flutter thay vì React Native hay lập trình Native (Kotlin/Swift)?**
- **Trả lời ngắn:** Vì Flutter biên dịch từ 1 codebase duy nhất sang cả **Web** và **Android** với hiệu năng render nhất quán (tự vẽ UI qua Skia/Impeller), rất phù hợp với thời gian làm đồ án cá nhân và yêu cầu đa nền tảng của đề tài.
- **Giải thích sâu:** React Native dùng cầu nối JS-Native và cần thư viện ngoài cho Web (`react-native-web`) phức tạp hơn; lập trình Native tách rời sẽ nhân đôi công sức bảo trì.
- **File:** `pubspec.yaml`, `lib/main.dart`.
- **Phản biện tiếp:** *Nhược điểm của Flutter Web là gì?* → Kích thước tải lần đầu (initial bundle) lớn hơn web HTML/CSS thuần và SEO kém hơn các framework SSR như Next.js.

**Câu 16: Em quản lý trạng thái (State Management) trong TroTot bằng cách nào?**
- **Trả lời ngắn:** Em không dùng thư viện ngoài như Bloc hay Provider mà dùng kết hợp **`StatefulWidget` + `setState`**, **`StreamBuilder` / `StreamSubscription`** lắng nghe Firestore realtime, và **Static In-Memory Cache** ở tầng Service.
- **Giải thích sâu:** Phù hợp với kiến trúc Firebase realtime: dữ liệu thay đổi ở Firestore đẩy thẳng qua Stream về UI mà không cần tầng boilerplate trung gian phức tạp.
- **File:** `lib/data/room_service.dart`, `lib/presentation/chat/chat_detail_screen.dart`, `lib/presentation/home/home_tab.dart`.
- **Phản biện tiếp:** *Nếu ứng dụng phình to gấp 10 lần, cách này có hạn chế gì?* → Khó chia sẻ state phức tạp giữa nhiều màn hình không liên quan trực tiếp; khi đó nên nâng cấp lên Riverpod hoặc Bloc.

**Câu 17: Làm thế nào giao diện TroTot thích ứng được cả màn hình Web Desktop rộng lẫn điện thoại nhỏ?**
- **Trả lời ngắn:** Em dùng `MediaQuery.sizeOf(context).width` làm breakpoint responsive (ví dụ `>= 850` cho Desktop Header, `>= 720` hoặc `960` cho bố cục 2 cột) kết hợp `LayoutBuilder`, `Wrap` và `ConstrainedBox(maxWidth: ...)`.
- **Giải thích sâu:** Ví dụ ở `HomeScreen`, màn hình rộng hiện `DesktopHeader` cố định ở trên; màn hình nhỏ ẩn `DesktopHeader` và hiện `NavigationBar` dưới đáy. Ở `RoomDetailScreen` và `CreateRoomScreen` tự chuyển từ 2 cột sang 1 cột dọc trên Mobile.
- **File:** `lib/presentation/home/home_screen.dart`, `lib/presentation/room/room_detail_screen.dart`, `lib/main.dart` (`textScaler: 0.92` cho Desktop Web).
- **Phản biện tiếp:** *Em làm sao để chắc chắn giao diện Mobile 360px không bị lỗi tràn chữ (`RenderFlex overflow`)?* → Em đã viết test `Mobile APK 360x780 layout` trong `test/navigation_restoration_test.dart` để kiểm chứng tự động.

**Câu 18: Tại sao trong `AppImage` em lại tự viết `_Base64MemoryCache` (LRU Cache)?**
- **Trả lời ngắn:** Vì ảnh tải từ thiết bị lưu dạng chuỗi Base64 trong Firestore; nếu mỗi lần cuộn trang `build()` lại gọi `base64Decode()` sẽ gây giật lag UI thread. LRU Cache giữ tối đa 100 ảnh đã giải mã trong RAM giúp cuộn mượt mà.
- **Giải thích sâu:** Kết hợp cùng `gaplessPlayback: true` để ảnh không bị nháy trắng khi widget rebuild, và giới hạn `imageCache` 250 ảnh / 120MB trong `main.dart`.
- **File:** `lib/presentation/widgets/app_image.dart`, `lib/main.dart`.
- **Phản biện tiếp:** *LRU Cache hoạt động theo nguyên tắc nào?* → Least Recently Used: ảnh ít dùng nhất sẽ bị đẩy ra khi đầy 100 phần tử (`LinkedHashMap`).

**Câu 19: Conditional Import (`if (dart.library.js_interop)`) trong dự án được dùng để làm gì?**
- **Trả lời ngắn:** Dùng để tách code chỉ chạy trên Web (`window.sessionStorage`, `HtmlElementView` nhúng iframe Google Maps) ra khỏi bản build Android APK để không bị lỗi biên dịch `dart:js_interop` trên Mobile.
- **Giải thích sâu:** Có 2 cặp file sử dụng kỹ thuật này: `web_session_storage_web.dart` / `_stub.dart` và `room_map_embed_web.dart` / `_stub.dart`.
- **File:** `lib/core/navigation/web_session_storage.dart`, `lib/presentation/widgets/room_google_map_card.dart`.
- **Phản biện tiếp:** *Trên Mobile thì bản đồ Google Maps hiển thị thế nào?* → Hiện giao diện thẻ bản đồ giả lập trực quan kèm nút **Mở Google Maps** và **Chỉ đường** qua `url_launcher`.

**Câu 20: Em tối ưu hiệu năng truy vấn danh sách phòng trên Client như thế nào?**
- **Trả lời ngắn:** Em áp dụng **TTL Cache 30 giây** và **Request Coalescing** (`_inFlightRoomsFuture`) trong `RoomService.getRooms()`, sử dụng `CustomScrollView` + `SliverList`/`SliverGrid` và phân trang hiển thị trên UI.
- **Giải thích sâu:** Nếu nhiều widget cùng gọi `getRooms()` trong 1 thời điểm, chúng dùng chung 1 `Future` đang chạy thay vì gửi nhiều request trùng lặp lên Firestore.
- **File:** `lib/data/room_service.dart`, `lib/presentation/admin/tabs/admin_rooms_tab.dart`.
- **Phản biện tiếp:** *Khi có phòng mới đăng hoặc sửa thì cache 30s có làm hiển thị dữ liệu cũ không?* → Không, vì `createRoom`, `updateRoom`, `deleteRoom`, `approveRoom` đều gọi `invalidateCache()`.

**Câu 21: `Future` và `Stream` trong Dart khác nhau thế nào, em dùng từng cái ở đâu?**
- **Trả lời ngắn:** `Future` trả về **một giá trị duy nhất** trong tương lai (dùng khi gọi API MoMo, đăng nhập, lấy chi tiết phòng); `Stream` phát ra **nhiều giá trị liên tục theo thời gian** (dùng cho Chat 1-1, Thông báo, theo dõi trạng thái thanh toán).
- **Giải thích sâu:** Dùng `StreamBuilder` giúp UI tự động vẽ lại mỗi khi Firestore phát sự kiện thay đổi.
- **File:** `lib/data/direct_chat_service.dart` (`Stream`), `lib/data/package_service.dart` (`Future` + `Stream`).
- **Phản biện tiếp:** *Nếu dùng `StreamSubscription` mà quên `.cancel()` trong `dispose()` thì sao?* → Gây rò rỉ bộ nhớ (memory leak) và lỗi `setState() called after dispose()`.

---

## Nhóm 4: Kiến trúc hệ thống (6 câu)

**Câu 22: Kiến trúc tổng thể của TroTot thuộc mô hình nào?**
- **Trả lời ngắn:** Mô hình **Client – BaaS (Backend-as-a-Service) kết hợp Backend Proxy Serverless/Node.js**. Client Flutter giao tiếp trực tiếp Firebase Auth/Firestore cho tác vụ chuẩn, và qua Backend Proxy cho các tác vụ cần bảo mật bí mật hoặc xử lý server.
- **Giải thích sâu:** Kiến trúc phân tầng bên trong Flutter gồm `core`, `domain/models`, `data` (services) và `presentation` (screens/widgets).
- **File:** `lib/main.dart`, `payment-server/src/server.ts`, `functions/src/index.ts`.
- **Phản biện tiếp:** *Tại sao không đưa toàn bộ mọi thứ qua Backend Express mà cho Client đọc ghi thẳng Firestore?* → Đọc ghi thẳng Firestore tận dụng được cơ chế đồng bộ realtime `.snapshots()` và tiết kiệm chi phí/độ trễ server trung gian, vẫn an toàn nhờ `firestore.rules`.

**Câu 23: Vai trò cụ thể của `payment-server` trên Render và `functions` trên Firebase khác nhau thế nào?**
- **Trả lời ngắn:** Cả hai dùng chung thư mục `backend-shared/` (`momo_crypto`, `gemini_proxy`, `firestore_ops`). `payment-server` phục vụ các HTTP API (`/aiChatProxy`, `/createMoMoPayment`, `/momoIpnWebhook`...) chạy Express miễn phí trên Render; còn `functions` đảm nhiệm thêm **Firestore Triggers** (tự ẩn tin, tính lại rating, dọn phòng xóa) và **Cron Job** mỗi 6 giờ.
- **Giải thích sâu:** Cách tách này giữ code không bị lặp (`backend-shared/`) nhưng vượt qua được giới hạn outbound network của gói Firebase Spark nếu chưa bật Blaze cho toàn bộ HTTP proxy.
- **File:** `backend-shared/`, `payment-server/src/server.ts`, `functions/src/index.ts`.
- **Phản biện tiếp:** *`BackendWarmupService` trong `main.dart` dùng để làm gì?* → Ping `/health` của Render mỗi 12 phút để giảm tình trạng server Render Free Tier bị ngủ đông (*cold start*).

**Câu 24: Trong kiến trúc Flutter, TroTot có dùng Repository pattern tách biệt với Service không?**
- **Trả lời ngắn:** Trả lời trung thực là **không tách thư mục `repositories/` riêng**, mà gộp vai trò truy xuất dữ liệu (Repository) và xử lý logic ứng dụng (Service) vào các lớp `*Service` trong `lib/data/`.
- **Giải thích sâu:** Với quy mô 12 service và 14 domain model, gộp chung giúp code gọn, dễ theo dõi hơn là tạo thêm 12 interface/implementation thừa.
- **File:** `lib/data/room_service.dart`, `lib/data/auth_service.dart`.
- **Phản biện tiếp:** *Nếu muốn viết unit test tách rời Firestore thì làm thế nào?* → Các service như `NotificationService`, `AiRateLimitService`, `RagChatService` đã hỗ trợ truyền dependency giả lập qua constructor (`http.Client?`, `FirebaseFirestore?`).

**Câu 25: Tại sao `domain/models` lại phải viết hàm `fromMap` và `toMap` thủ công?**
- **Trả lời ngắn:** Để kiểm soát chặt việc chuyển đổi kiểu giữa Firestore (`Timestamp`, `num`, `List<dynamic>`) và Dart (`DateTime`, `double`, `List<String>`), đồng thời xử lý tương thích ngược với dữ liệu cũ (như `diamond` → `gold`, suy luận `province`).
- **Giải thích sâu:** Không phụ thuộc code generation (`build_runner`), tránh lỗi runtime khi thiếu field trên Firestore.
- **File:** `lib/domain/models/room.dart`, `lib/domain/models/app_user.dart`.
- **Phản biện tiếp:** *Nếu một document trên Firestore bị thiếu field `province` thì `Room.fromMap` xử lý sao?* → Gọi `Room.inferProvinceFromAddress(rawAddress)` để suy luận từ địa chỉ, mặc định `'Hà Nội'`.

**Câu 26: Cơ chế `onGenerateInitialRoutes` và `_generateRoute` trong `main.dart` giải quyết vấn đề gì?**
- **Trả lời ngắn:** Giải quyết việc Flutter Web bị mất trang hiện tại khi người dùng nhấn **F5** hoặc mở **Deep Link** trực tiếp (ví dụ `/#/room-detail/room_1` hoặc `/#/search?province=Đà+Nẵng`).
- **Giải thích sâu:** Thay vì luôn khởi động từ `SplashScreen` và mất hết tham số, `_buildInitialRoutes` phân tích URL hiện tại để dựng đúng màn hình đích ngay lập tức.
- **File:** `lib/main.dart`, `lib/core/navigation/app_route_codec.dart`.
- **Phản biện tiếp:** *Nếu user F5 ở trang `/admin` khi Firebase Auth chưa kịp khôi phục phiên thì sao?* → `AdminGuard` lắng nghe `authStateChanges()` và hiện vòng quay loading cho đến khi Auth khởi tạo xong mới kiểm tra quyền, không redirect vội về trang chủ.

**Câu 27: Hệ thống lưu vị trí cuộn khi Back từ Chi tiết phòng về Danh sách tìm kiếm như thế nào?**
- **Trả lời ngắn:** Trước khi rời `SearchResultsScreen`, hệ thống lưu `scrollOffset`, `anchorRoomId`, `page`, `onlyVip`, `isGridView` vào `window.sessionStorage` gắn theo từng URL tìm kiếm. Khi quay lại, màn hình tải xong dữ liệu và dựng xong layout mới `jumpTo` đúng vị trí cuộn cũ.
- **Giải thích sâu:** Việc lưu `sessionStorage` theo key URL đảm bảo nhiều tab/truy vấn tìm kiếm khác nhau không ghi đè lẫn nhau.
- **File:** `lib/core/navigation/web_session_storage_web.dart`, `lib/presentation/search/search_results_screen.dart`.
- **Phản biện tiếp:** *Nếu bấm nút Back trên giao diện sau khi F5 ở trang chi tiết phòng thì nó về đâu?* → `AppNavigation.goBack` kiểm tra `Navigator.canPop()`; nếu không pop được (do vừa F5), nó dùng tham số `returnTo` đã được sanitize trên URL để quay về đúng `/search?...` trước đó.

---

## Nhóm 5: Firebase Authentication (6 câu)

**Câu 28: UID trong Firebase Authentication là gì và dùng để làm gì trong TroTot?**
- **Trả lời ngắn:** UID là chuỗi định danh duy nhất mà Firebase Auth cấp cho mỗi tài khoản. Trong TroTot, UID được dùng làm **Document ID của `users/{uid}`**, **`api_limits/{uid}`**, làm **`ownerId`** trong `rooms`, **`userId`** trong `bookings`/`favorites`/`reviews`, và ghép ID trong `direct_chats`.
- **Giải thích sâu:** UID không bao giờ thay đổi ngay cả khi user đổi tên hay ảnh đại diện, giúp liên kết dữ liệu ổn định.
- **File:** `lib/data/auth_service.dart`, `firestore.rules`.
- **Phản biện tiếp:** *Tại sao không dùng Email làm Document ID của `users`?* → Vì UID ngắn gọn, chuẩn hóa, gắn trực tiếp với `request.auth.uid` trong Security Rules và không lo vấn đề ký tự đặc biệt hay đổi email.

**Câu 29: Sự khác biệt giữa Firebase Auth và collection `users` trong Firestore là gì?**
- **Trả lời ngắn:** Firebase Auth quản lý **xác thực** (email, password, token đăng nhập); còn Firestore `users/{uid}` quản lý **dữ liệu hồ sơ & phân quyền** (`fullName`, `phoneNumber`, `avatarUrl`, `role`, `status`).
- **Giải thích sâu:** Auth không thể query danh sách toàn bộ người dùng từ client để hiện lên Admin Dashboard, còn Firestore `users` giúp Admin tìm kiếm, lọc, khóa/mở khóa và phân quyền dễ dàng.
- **File:** `lib/data/auth_service.dart`, `lib/data/admin_service.dart`.
- **Phản biện tiếp:** *Nếu xóa một user trực tiếp trên Firebase Auth Console mà không xóa trong Firestore `users` thì sao?* → User đó không đăng nhập được nữa, nhưng document trong `users` sẽ thành dữ liệu thừa; vì vậy TroTot dùng endpoint `/deleteUserAccount` để xóa đồng bộ cả hai.

**Câu 30: Firebase ID Token là gì và Backend dùng nó như thế nào?**
- **Trả lời ngắn:** Là chuỗi JWT do Firebase Auth cấp cho phiên đăng nhập của user. Khi client gọi Backend (`/aiChatProxy`, `/createMoMoPayment`...), client gửi kèm token qua header `Authorization: Bearer <idToken>`, Backend dùng `admin.auth().verifyIdToken()` để giải mã và xác minh chính xác `uid` người gọi.
- **Giải thích sâu:** Nhờ vậy, client **không thể giả mạo `userId` của người khác** khi gửi API lên server.
- **File:** `lib/data/package_service.dart`, `functions/src/index.ts`, `payment-server/src/server.ts`.
- **Phản biện tiếp:** *Nếu token hết hạn thì sao?* → SDK `FirebaseAuth.instance.currentUser?.getIdToken()` tự động làm mới token bằng refresh token trước khi gửi.

**Câu 31: Làm sao hệ thống chặn được người dùng đã bị Admin khóa (`blocked`)?**
- **Trả lời ngắn:** Chặn ở **3 nơi**: (1) khi đăng nhập ở `AuthService.login` đọc `users/{uid}.status == 'blocked'` sẽ `signOut()` ngay; (2) `SplashScreen` và `AdminGuard` kiểm tra `status`; (3) `firestore.rules` dùng `isNotBlocked()` chặn toàn bộ quyền ghi từ client.
- **Giải thích sâu:** Việc kiểm tra ở `firestore.rules` là chốt chặn cuối cùng dù user đang giữ phiên đăng nhập cũ.
- **File:** `lib/data/auth_service.dart`, `firestore.rules`.
- **Phản biện tiếp:** *User bị khóa có xem được Trang chủ không?* → Được xem danh sách phòng công khai như Guest, nhưng không thể đăng tin, chat, đặt lịch hay đánh giá.

**Câu 32: `pubspec.yaml` có thư viện `google_sign_in`, tại sao màn hình đăng nhập chưa có nút Đăng nhập Google?**
- **Trả lời ngắn:** Thư viện đã được khai báo sẵn trong `pubspec.yaml` để mở rộng, nhưng hiện tại hệ thống chỉ triển khai hoàn chỉnh luồng Email/Password (`AuthService.login` & `register`) nên phần Google Sign-In là **[ĐANG HOÀN THIỆN]**.
- **Giải thích sâu:** Trả lời thẳng thắn giúp giảng viên thấy em nắm rất rõ từng dòng `pubspec.yaml` và không nói quá tính năng.
- **File:** `pubspec.yaml`, `lib/presentation/auth/login_screen.dart`.
- **Phản biện tiếp:** *Nếu tích hợp thêm Google Sign-In thì cần lưu ý gì với collection `users`?* → Sau khi `signInWithCredential` thành công, phải kiểm tra nếu `users/{uid}` chưa tồn tại thì tạo mới với `role: 'user'`, `status: 'active'`.

**Câu 33: Khi chưa đăng nhập, người dùng bấm "Đăng tin" hoặc "Lưu tin" thì hệ thống xử lý thế nào và sau khi đăng nhập xong có quay lại đúng trang đó không?**
- **Trả lời ngắn:** `AuthGuard.requireLogin` mở hộp thoại mời đăng nhập, lưu route hiện tại vào `WebSessionStorage.saveAuthReturnTo(...)` trước khi sang `LoginScreen`; sau khi đăng nhập thành công, `LoginScreen` đọc `consumeAuthReturnTo()` để đưa user quay lại đúng trang ban đầu.
- **Giải thích sâu:** Tránh trải nghiệm khó chịu khi đăng nhập xong bị đẩy về Trang chủ và mất trang phòng đang xem dở.
- **File:** `lib/core/guards/auth_guard.dart`, `lib/presentation/auth/login_screen.dart`.
- **Phản biện tiếp:** *Làm sao tránh kẻ xấu chèn URL trang web giả mạo vào tham số `?returnTo=https://evil.com`?* → Hàm `AppRouteCodec.sanitizeReturnTo` chỉ chấp nhận đường dẫn nội bộ bắt đầu bằng `/` và không có `scheme`/`authority`.

---

## Nhóm 6: Cloud Firestore và NoSQL (8 câu)

**Câu 34: Tại sao em chọn Firebase Cloud Firestore (NoSQL) thay vì MySQL (SQL)?**
- **Trả lời ngắn:** Vì Firestore hỗ trợ **đồng bộ thời gian thực (`.snapshots()`)** rất tốt cho Chat 1-1, Thông báo và cập nhật thanh toán; có **Security Rules** phân quyền trực tiếp; dễ lưu dữ liệu linh hoạt của phòng trọ (tiện ích, ảnh dạng mảng) và tích hợp sẵn với Firebase Auth/Hosting/Functions.
- **Giải thích sâu:** Nếu dùng MySQL, em phải tự dựng WebSocket cho Chat/Thông báo và viết toàn bộ REST API CRUD cho 16 bảng, tốn nhiều thời gian hơn trong phạm vi đồ án cá nhân.
- **File:** `DATABASE_RELATIONSHIP.md`, `firestore.rules`.
- **Phản biện tiếp:** *Điểm bất lợi của Firestore so với MySQL trong đề tài này là gì?* → Không có `JOIN`, không có khóa ngoại tự động (`CASCADE DELETE`), và bị giới hạn khi lọc đa điều kiện phức tạp.

**Câu 35: Khi không có Foreign Key trong Firestore, làm sao em đảm bảo dữ liệu tham chiếu là hợp lệ?**
- **Trả lời ngắn:** Em kiểm tra tồn tại tài liệu tham chiếu ở **3 tầng**: kiểm tra ở Service trước khi ghi, dùng hàm `exists(...)` & `get(...)` trong `firestore.rules` (ví dụ tạo `bookings`/`favorites`/`reviews` bắt buộc `rooms/{roomId}` tồn tại), và kiểm tra trên Backend Admin SDK.
- **Giải thích sâu:** Ví dụ trong `firestore.rules` dòng 123: tạo booking bắt buộc `exists(/databases/$(database)/documents/rooms/$(request.resource.data.roomId))`.
- **File:** `firestore.rules`, `lib/data/room_service.dart`.
- **Phản biện tiếp:** *Nếu dùng hàm `exists()` / `get()` trong Security Rules thì có tốn chi phí gì không?* → Có, mỗi lệnh `exists()` hoặc `get()` thành công trong Rules được tính là 1 lượt đọc (Document Read) vào hạn mức Firestore.

**Câu 36: Firestore có giới hạn kích thước document là bao nhiêu và ảnh hưởng gì đến TroTot?**
- **Trả lời ngắn:** Tối đa **1 MiB (1.048.576 bytes)** cho mỗi document. Điều này ảnh hưởng trực tiếp đến TroTot vì ảnh tải từ máy được nén lưu dưới dạng chuỗi Base64 trong `rooms.images` và `direct_chats/.../messages.imageUrl`.
- **Giải thích sâu:** Để không vượt 1 MiB, `AppImage.compressImage` nén ảnh đa mức trước khi lưu và `firestore.rules` giới hạn `imageUrl.size() <= 750000` ký tự trong chat.
- **File:** `lib/presentation/widgets/app_image.dart`, `firestore.rules` (dòng 429).
- **Phản biện tiếp:** *Nếu user đăng 10 ảnh độ phân giải cao thì giải quyết thế nào?* → Giới hạn số ảnh/dung lượng nén ở client hoặc nâng cấp lên Firebase Cloud Storage chỉ lưu URL nhẹ trong Firestore.

**Câu 37: Khi nào em dùng Subcollection thay vì lưu mảng (Array) ngay trong Document cha?**
- **Trả lời ngắn:** Khi danh sách con tăng trưởng không giới hạn theo thời gian như **tin nhắn chat (`messages`)** trong `direct_chats` và `chat_histories`.
- **Giải thích sâu:** Nếu lưu hàng nghìn tin nhắn vào một Array trong `direct_chats/{chatId}`, document sẽ nhanh chóng vượt ngưỡng 1 MiB và mỗi lần mở danh sách hội thoại ở `ChatListScreen` sẽ phải tải thừa toàn bộ lịch sử tin nhắn cũ.
- **File:** `lib/data/direct_chat_service.dart`, `lib/data/ai_service.dart`.
- **Phản biện tiếp:** *Khi xóa document cha `chat_histories/{sessionId}` thì subcollection `messages` bên trong có tự xóa theo không?* → **Không!** Firestore không tự xóa subcollection khi xóa doc cha; vì vậy trong `AiService` và `deleteUserAccount` phải duyệt xóa từng message trong subcollection trước.

**Câu 38: Phi chuẩn hóa (Denormalization) được áp dụng ở đâu trong TroTot và đánh đổi điều gì?**
- **Trả lời ngắn:** Áp dụng ở `bookings`, `direct_chats`, `package_orders` bằng cách lưu sẵn `roomTitle`, `roomPrice`, `roomImage`, `userName`. Đánh đổi là **dữ liệu bị lặp lại** và nếu chủ phòng sửa tiêu đề phòng sau khi đã đặt lịch thì bản ghi `bookings` cũ vẫn giữ tiêu đề tại thời điểm đặt.
- **Giải thích sâu:** Trong nghiệp vụ đặt lịch/đơn hàng, việc giữ ảnh chụp (snapshot) giá và tên phòng tại thời điểm giao dịch thực tế lại là hợp lý và giúp giảm hẳn số lượt đọc Firestore.
- **File:** `lib/domain/models/booking.dart`, `lib/domain/models/direct_chat.dart`.
- **Phản biện tiếp:** *Nếu muốn cập nhật tên phòng đồng bộ sang `direct_chats` khi sửa phòng thì làm sao?* → Viết một Cloud Function `onDocumentUpdated` trên `rooms/{roomId}` để cập nhật theo batch sang `direct_chats`.

**Câu 39: Composite Index trong Firestore là gì? TroTot dùng bao nhiêu Composite Index?**
- **Trả lời ngắn:** Là chỉ mục kết hợp từ 2 trường trở lên dùng cho các truy vấn có cả `.where()` và `.orderBy()` trên các trường khác nhau (hoặc nhiều `.where()`). TroTot khai báo **10 composite indexes** trong `firestore.indexes.json`.
- **Giải thích sâu:** Ví dụ truy vấn `notifications` lọc theo `recipientId` và sắp xếp `createdAt DESC` bắt buộc phải có composite index (`recipientId ASC, createdAt DESC`), nếu thiếu Firestore sẽ báo lỗi `FAILED_PRECONDITION`.
- **File:** `firestore.indexes.json`.
- **Phản biện tiếp:** *Single-field index có cần tự khai báo vào file này không?* → Không, Firestore tự động đánh index cho từng trường đơn lẻ.

**Câu 40: Firestore có giới hạn truy vấn như thế nào và em xử lý lọc đa điều kiện ra sao?**
- **Trả lời ngắn:** Firestore không hỗ trợ tìm chuỗi con (`contains` / `LIKE %...%`) và giới hạn truy vấn bất đẳng thức nhiều trường cùng lúc. Vì vậy em lấy danh sách phòng khả dụng về (có cache 30s) rồi thực hiện lọc kết hợp 7–8 tiêu chí và tìm kiếm không dấu/gần đúng bằng Dart (`RoomSearchCriteria.filterAndSort`).
- **Giải thích sâu:** Cách này cho phép kết hợp tự do Tỉnh, Huyện, Xã, từ khóa, giá, diện tích, loại phòng, nhiều tiện ích và sắp xếp VIP mà không bị lỗi thiếu hàng trăm tổ hợp index.
- **File:** `lib/domain/models/room_search_criteria.dart`, `lib/data/room_service.dart`.
- **Phản biện tiếp:** *Nếu số lượng phòng tăng lên 100.000 phòng thì cách lọc trên Client này có còn chạy được không?* → Không, lúc đó phải chuyển sang phân trang server, dùng Algolia/Typesense hoặc lọc sơ bộ theo `province` + `status` trên Firestore trước khi trả về client.

**Câu 41: `Transaction` và `Batch Write` trong Firestore khác nhau thế nào?**
- **Trả lời ngắn:** `Batch Write` chỉ thực hiện nhóm nhiều thao tác **ghi/xóa** nguyên tử (tất cả thành công hoặc thất bại); còn `Transaction` thực hiện **đọc trước rồi mới ghi** theo cơ chế khóa lạc quan (optimistic locking) — nếu dữ liệu bị ai đó sửa giữa lúc đọc và ghi thì Transaction tự chạy lại.
- **Giải thích sâu:** TroTot dùng `runTransaction` cho `AiRateLimitService` (vì cần đọc `requestCount` rồi mới cộng 1) và dùng `WriteBatch` cho `DirectChatService.sendMessage`, `RoomService.deleteRoom`, `activatePromotionForOrder`.
- **File:** `lib/data/ai_rate_limit_service.dart`, `lib/data/direct_chat_service.dart`, `backend-shared/firestore_ops.ts`.
- **Phản biện tiếp:** *Một `WriteBatch` tối đa chứa được bao nhiêu thao tác?* → Tối đa 500 thao tác; trong `onRoomDeletedCleanup` ở `functions/src/index.ts`, em giới hạn mỗi batch 450 operations để an toàn.

---

## Nhóm 7: Quan hệ dữ liệu (6 câu)

**Câu 42: Giải thích quan hệ giữa `users` – `bookings` – `rooms`.**
- **Trả lời ngắn:** Đây là quan hệ nhiều-nhiều (một user đặt nhiều phòng, một phòng có nhiều lượt đặt) được tách qua collection trung gian `bookings`, trong đó `bookings` lưu `roomId` (trỏ `rooms`), `userId` (trỏ người thuê) và `ownerId` (trỏ chủ phòng).
- **Giải thích sâu:** Lưu cả `ownerId` trực tiếp trong `bookings` giúp chủ phòng truy vấn ngay `bookings.where('ownerId', isEqualTo: uid)` mà không cần join qua `rooms`.
- **File:** `lib/domain/models/booking.dart`, `lib/data/room_service.dart`.
- **Phản biện tiếp:** *Nếu `ownerId` bị truyền sai khi tạo booking thì sao?* → Trong `RoomService.createBooking` lấy `ownerId` từ phòng đã tải; phía UI chủ phòng chỉ thấy lịch của phòng có `ownerId == uid`.

**Câu 43: Làm thế nào để tránh trùng lặp trong `favorites` và `direct_chats`?**
- **Trả lời ngắn:** Dùng **Deterministic Composite ID** (Document ID ghép xác định): `favorites` dùng `${userId}_${roomId}`, còn `direct_chats` dùng `${roomId}_${tenantId}_${ownerId}`.
- **Giải thích sâu:** Khi dùng ID ghép, dù người dùng bấm nút Lưu tin 2 lần liên tiếp thật nhanh, Firestore chỉ ghi đè lên đúng 1 document đó thay vì sinh ra 2 bản ghi trùng lặp.
- **File:** `lib/data/room_service.dart`, `lib/data/direct_chat_service.dart`.
- **Phản biện tiếp:** *Làm sao dọn nếu dữ liệu cũ từng có `favorites` dùng Auto-ID bị trùng?* → Em đã viết logic kiểm tra và xóa cả các document legacy trong `toggleFavorite` và trong script `scripts/firestore_integrity_migration.mjs`.

**Câu 44: Nếu xóa một User thì các phòng do User đó đăng sẽ thế nào?**
- **Trả lời ngắn:** Nếu xóa bằng chức năng chuẩn của hệ thống (`/deleteUserAccount` trong `functions/src/index.ts`), hệ thống sẽ **xóa các phòng do user đó sở hữu**, dọn `favorites`, `api_limits`, `notifications`, `chat_histories`, hủy `bookings` mở, xóa doc `users/{uid}` và xóa tài khoản Auth; nhưng **giữ lại** `package_orders` và `payment_transactions` để kiểm toán.
- **Giải thích sâu:** Còn nếu người quản trị xóa tay trực tiếp trên Firebase Console thì các phòng đó sẽ thành dữ liệu mồ côi vì Firestore không tự cascade.
- **File:** `functions/src/index.ts` (`deleteUserAccount`), `scripts/firestore_integrity_migration.mjs`.
- **Phản biện tiếp:** *Tại sao `deleteUserAccount` lại chặn không cho xóa Admin cuối cùng?* → Để tránh tình huống hệ thống mất sạch tài khoản quản trị viên và không ai vào được `/admin`.

**Câu 45: Quan hệ giữa `package_plans`, `package_orders`, `payment_transactions` và `room_promotions` là gì?**
- **Trả lời ngắn:** `package_plans` là danh mục 3 gói (1-N sang `package_orders`); mỗi đơn `package_orders` có thể có 1 hoặc nhiều giao dịch đối soát `payment_transactions` (1-N theo `orderId`); khi thanh toán thành công sẽ cập nhật trạng thái VIP hiện hành của phòng vào `room_promotions/{roomId}` (1 phòng tối đa 1 promotion).
- **Giải thích sâu:** Tách riêng `package_orders` (đơn hàng) và `payment_transactions` (log đối soát cổng thanh toán) giúp lưu được cả các lần thanh toán lỗi/thử lại và thuận tiện đối chiếu doanh thu.
- **File:** `DATABASE_RELATIONSHIP.md`, `backend-shared/firestore_ops.ts`.
- **Phản biện tiếp:** *Tại sao đã lưu `packageType`/`priority` trên `rooms` rồi mà còn cần thêm collection `room_promotions`?* → `rooms` cần sẵn `priority` để sắp xếp nhanh danh sách phòng không cần join; còn `room_promotions` quản lý tập trung các phòng đang chạy quảng bá để Cron Job (`sweepExpiredPromotions`) quét rất nhẹ thay vì quét toàn bộ hàng nghìn phòng trong `rooms`.

**Câu 46: Dữ liệu mồ côi là gì và TroTot xử lý tình huống dữ liệu mồ côi như thế nào?**
- **Trả lời ngắn:** Dữ liệu mồ côi là bản ghi con trỏ tới một ID cha (`roomId` hoặc `userId`) đã bị xóa. TroTot xử lý bằng `WriteBatch` ở Client (`RoomService.deleteRoom`), Cloud Function trigger `onRoomDeletedCleanup`, endpoint `/deleteUserAccount` và script `firestore_integrity_migration.mjs`.
- **Giải thích sâu:** Đây là điểm rất quan trọng trong thiết kế CSDL NoSQL vì thiếu ràng buộc khóa ngoại.
- **File:** `functions/src/index.ts`, `scripts/firestore_integrity_migration.mjs`.
- **Phản biện tiếp:** *Trong trường hợp có `favorites` trỏ tới phòng không còn tồn tại, script migration xử lý thế nào?* → Script quét `favorites`, đối chiếu `roomId` với tập `rooms` hiện có và xóa các bản ghi mồ côi khi chạy với cờ `--execute`.

**Câu 47: Giải thích quan hệ `system_settings` và `system_secrets`. Tại sao phải tách thành 2 collection?**
- **Trả lời ngắn:** Vì `system_settings/ai_knowledge` chứa tên bot, model, prompt và FAQ cần cho Client đọc khi mở Chatbot; còn `system_secrets/ai_config` chứa `GEMINI_API_KEY` nhạy cảm bắt buộc phải tách riêng để `firestore.rules` khóa đọc hoàn toàn từ Client (`allow read: if false`).
- **Giải thích sâu:** Trước đây nếu để chung `apiKey` trong `system_settings`, bất kỳ ai đăng nhập đều có thể đọc được API Key bằng cách query collection này; tách riêng giải quyết triệt để lỗ hổng bảo mật này.
- **File:** `firestore.rules` (dòng 217–227), `lib/data/admin_service.dart`, `backend-shared/gemini_proxy.ts`.
- **Phản biện tiếp:** *Admin có đọc lại được `apiKey` đã lưu trên giao diện không?* → Không, Admin chỉ thấy trạng thái đã cấu hình hay chưa qua `/admin/aiKeyStatus` và có thể ghi đè key mới.

## Nhóm 8: Gemini và Chatbot AI (9 câu)

**Câu 48: Chatbot AI trong TroTot gọi Gemini API trực tiếp từ Flutter hay qua Server? Tại sao?**
- **Trả lời ngắn:** Gọi qua **Backend Proxy** (`POST /aiChatProxy` trên Render hoặc Cloud Functions), tuyệt đối **không gọi trực tiếp từ Flutter**. Lý do là để giấu `GEMINI_API_KEY` khỏi ứng dụng Web và APK.
- **Giải thích sâu:** Dù `pubspec.yaml` có thư viện `google_generative_ai: ^0.4.7`, toàn bộ luồng thực tế trong `RagChatService` đều gửi HTTP POST kèm Firebase ID Token lên Backend, sau đó `backend-shared/gemini_proxy.ts` mới gọi REST API `generativelanguage.googleapis.com`.
- **File:** `lib/data/rag_chat_service.dart`, `backend-shared/gemini_proxy.ts`.
- **Phản biện tiếp:** *Nếu hacker lấy được URL `/aiChatProxy` rồi tự gọi liên tục thì sao?* → Server xác minh `Bearer ID Token` qua `verifyAuth`, và `AiRateLimitService` giới hạn 50 câu/ngày trên `api_limits/{uid}`.

**Câu 49: Nếu Gemini trả lời sai thông tin phòng hoặc tự bịa mã phòng không có thật thì sao?**
- **Trả lời ngắn:** Hệ thống ép AI chỉ được chọn từ **Top 5 phòng thật** đưa vào Prompt kèm `[MÃ: roomId]`, đồng thời phía Client chỉ dựng thẻ `RoomCard` cho những `roomId` tồn tại trong tập phòng thật (lấy từ Firestore) và xóa tag thô khỏi văn bản.
- **Giải thích sâu:** Trong `test/chatbot_evaluation_test.dart`, có riêng `Eval 5` và `Eval 6` kiểm chứng tỉ lệ ảo giác `ROOM_ID` bằng 0%: nếu không có phòng nào phù hợp (ví dụ "tìm phòng 500k ở Sóc Sơn"), hệ thống không gợi ý phòng giả.
- **File:** `lib/data/rag_chat_service.dart`, `test/chatbot_evaluation_test.dart`.
- **Phản biện tiếp:** *Nếu AI vẫn quên gắn tag `[ROOM_ID: ...]` trong câu trả lời dù có phòng phù hợp thì sao?* → `RagChatService.executeRagChat` tự động fallback lấy tối đa 2 `roomId` đầu tiên từ `topRooms` đã truy xuất (nếu `isRoomSearchQuery == true`).

**Câu 50: Giới hạn 50 câu/ngày của Chatbot AI hoạt động như thế nào và chống race condition ra sao?**
- **Trả lời ngắn:** `AiRateLimitService.checkAndIncrement(userId)` dùng **`_firestore.runTransaction`** đọc/tăng `requestCount` trên `api_limits/{userId}`; đạt 50 sẽ ném `RateLimitExceededException` và qua 23:59:59 cuối ngày (`resetAt`) tự động reset về `1`.
- **Giải thích sâu:** Dùng Firestore Transaction đảm bảo nếu user bấm gửi 2 tin nhắn cùng lúc, bộ đếm vẫn tăng chính xác từng đơn vị.
- **File:** `lib/data/ai_rate_limit_service.dart`, `firestore.rules` (dòng 306–349).
- **Phản biện tiếp:** *Tại sao `AiService` kiểm tra rate limit trước khi tạo session mới trong `chat_histories`?* → Để tránh tạo ra các phiên chat rỗng không có tin nhắn nếu user đã hết quota trong ngày.

**Câu 51: Khi API Gemini gặp lỗi (hết quota Free Tier, model 404 hoặc mất mạng Backend), Chatbot có chết hẳn không?**
- **Trả lời ngắn:** Không ạ. Hệ thống có **2 lớp dự phòng**: (1) Backend `callGeminiRestWithFallback` tự thử lần lượt nhiều model Gemini Flash khác nhau (và tự query `/v1beta/models` tìm model `flash` khả dụng nếu bị 404); (2) nếu vẫn lỗi, Client kích hoạt `_generateSmartOfflineResponse` trả lời từ FAQ và Top 3 phòng tìm được cục bộ.
- **Giải thích sâu:** Nhờ vậy trải nghiệm người dùng không bị đứt gãy ngay cả khi server Render đang khởi động lại.
- **File:** `backend-shared/gemini_proxy.ts`, `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Lúc offline fallback thì kết quả có tự nhiên như LLM không?* → Trung thực là câu trả lời theo mẫu template cố định (liệt kê phòng/FAQ), không mượt như LLM nhưng vẫn đúng dữ liệu thật.

**Câu 52: Làm sao Chatbot không bị nhầm câu hỏi *"Họ thu 100k tiền nước hàng tháng có ổn không?"* thành ngân sách tìm phòng 100.000đ?**
- **Trả lời ngắn:** Trong `_extractIntentFallback` của `RagChatService`, em có bộ nhận diện từ khóa chi phí/thủ tục (`tiền nước`, `tiền điện`, `hợp đồng`, `tiền cọc`) để đánh dấu `isRoomSearchQuery = false` và bỏ qua các mức giá `< 500.000đ` khi trích xuất ngân sách thuê phòng.
- **Giải thích sâu:** Đây là lỗi thực tế đã gặp và được kiểm thử tự động trong `chatbot_evaluation_test.dart` (`Eval 3`).
- **File:** `lib/data/rag_chat_service.dart`, `test/chatbot_evaluation_test.dart`.
- **Phản biện tiếp:** *Nếu user hỏi *"phòng gần ĐH Thủy Lợi"* (không nhắc tên quận) thì AI có tìm đúng quận Đống Đa không?* → Có, bộ ánh xạ địa danh trường ĐH trong `RagChatService` tự map `thủy lợi` → `Đống Đa`.

**Câu 53: Dữ liệu nào được gửi lên Gemini API trong mỗi lượt hỏi?**
- **Trả lời ngắn:** Chỉ gửi: `systemInstruction` (chứa vai trò tư vấn + Top 5 phòng tối ưu + FAQ từ `system_settings`), tối đa 6 tin nhắn lịch sử gần nhất và câu hỏi hiện tại của user. **Không gửi** email, mật khẩu, SĐT người dùng hay toàn bộ 1.500 phòng trong DB.
- **Giải thích sâu:** Giúp tiết kiệm tới ~96% lượng token so với truyền toàn bộ DB và bảo vệ quyền riêng tư.
- **File:** `lib/data/ai_service.dart`, `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Tại sao chỉ lấy tối đa 6 tin nhắn lịch sử gần nhất?* → Để kiểm soát Context Window và chi phí token, đồng thời vẫn giữ đủ ngữ cảnh hội thoại gần nhất.

**Câu 54: Cấu hình Chatbot AI ở Admin Monitor Tab cho phép thay đổi những gì?**
- **Trả lời ngắn:** Admin chỉnh được tên bot (`Trợ lý Trọ Tốt`), model Gemini mặc định, `temperature`, `systemPrompt`, danh sách câu hỏi thường gặp (`faqs`), cập nhật `GEMINI_API_KEY` vào `system_secrets` và bấm **Test kết nối Gemini** trực tiếp qua `/testGeminiConnection`.
- **Giải thích sâu:** Các cấu hình công khai lưu ở `system_settings/ai_knowledge` (cache 2 phút trên client).
- **File:** `lib/presentation/admin/tabs/admin_ai_monitor_tab.dart`, `lib/data/admin_service.dart`.
- **Phản biện tiếp:** *Nếu Admin nhập tên model đã bị Google khai tử như `gemini-1.5-flash` thì sao?* → Hàm `normalizeModelName` tự động ánh xạ sang `gemini-flash-latest`.

**Câu 55: Tại sao tin nhắn của Chatbot hiển thị được chữ in đậm, danh sách và hộp *Mẹo nhỏ* đẹp mà không dính ký tự `**` thô?**
- **Trả lời ngắn:** Nhờ widget `ChatMarkdownContent` tự phân tích cú pháp Markdown (bold, italic, inline code, bullet đa cấp, callout) và loại bỏ sạch tag `[ROOM_ID: ...]` trước khi render.
- **Giải thích sâu:** Ngoài ra còn hỗ trợ nút Sao chép văn bản sạch (`toPlainText`) đã được test ở `chat_markdown_content_test.dart`.
- **File:** `lib/presentation/home/widgets/chat_markdown_content.dart`, `test/chat_markdown_content_test.dart`.
- **Phản biện tiếp:** *Chatbot có thể mở ở những màn hình nào?* → Được ghim cố định ở góc dưới bên phải của cả Trang chủ (`/home`) và Trang tìm kiếm (`/search`), dạng cửa sổ nổi không che mất thao tác nền trên Desktop.

**Câu 56: `temperature` trong cấu hình Gemini có ý nghĩa gì?**
- **Trả lời ngắn:** Là tham số kiểm soát mức độ sáng tạo/ngẫu nhiên của câu trả lời (`0.0` đến `1.0+`). Khi trích xuất JSON ý định (`mode: 'intent'`), hệ thống đặt `temperature: 0.1` để ra JSON chính xác; khi tư vấn tự nhiên (`mode: 'chat'`), đặt `0.5` để câu văn tự nhiên nhưng không bịa đặt.
- **Giải thích sâu:** Xác minh trực tiếp trong `functions/src/index.ts` và `payment-server/src/server.ts`.
- **File:** `functions/src/index.ts`, `payment-server/src/server.ts`.
- **Phản biện tiếp:** *Nếu đặt `temperature = 1.0` cho bước trích xuất JSON thì hậu quả gì?* → Dễ sinh JSON sai cú pháp hoặc thêm lời bình luận thừa làm lỗi `jsonDecode`.

---

## Nhóm 9: RAG và LLM (6 câu)

**Câu 57: Chatbot của em có thực sự dùng RAG không? Hãy giải thích rõ.**
- **Trả lời ngắn:** Có theo nghĩa **Retrieval-Augmented Generation (Sinh văn bản có tăng cường truy xuất dữ liệu ngoài)**: trước khi gọi Gemini, hệ thống truy xuất Top 5 phòng thực tế từ Firestore đưa vào Prompt. Tuy nhiên, bước Retrieval dùng **lọc & chấm điểm đa tiêu chí có cấu trúc** chứ **chưa dùng Vector Embedding Search**.
- **Giải thích sâu:** Cách trả lời trung thực này thể hiện sự am hiểu sâu về RAG (biết phân biệt Keyword/Structured RAG với Vector RAG), tránh bị hội đồng bắt bẻ thuật ngữ.
- **File:** `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Khi nào mới thực sự cần chuyển sang Vector Search (Embedding)?* → Khi dữ liệu mô tả phòng rất dài, người dùng hỏi bằng ngữ nghĩa trừu tượng (ví dụ *"phòng phong cách tối giản Bắc Âu yên tĩnh cho người làm nghệ thuật"*) mà từ khóa cứng không khớp được.

**Câu 58: AI (Gemini) có tự ý kết nối vào Firestore để đọc dữ liệu không?**
- **Trả lời ngắn:** **Không.** Gemini chỉ là một LLM nhận văn bản vào và trả văn bản ra; code Dart (`RagChatService`) mới là bên truy vấn Firestore, chọn Top 5 phòng rồi chèn chuỗi mô tả phòng đó vào `systemInstruction` gửi cho Gemini.
- **Giải thích sâu:** Kiến trúc này an toàn tuyệt đối vì AI không bao giờ có quyền đọc các collection nhạy cảm như `users`, `package_orders` hay `system_secrets`.
- **File:** `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Hiện tại có khái niệm Function Calling / Tool Use để AI gọi hàm tìm kiếm, em có dùng không?* → Hiện TroTot chạy Pipeline 3 bước cố định (Intent -> Retrieve -> Generate) để kiểm soát chặt số lượt gọi API (tối đa 1–2 request/lượt) và dễ cache trên client.

**Câu 59: Bước `rankRoomsForIntent` chấm điểm phòng theo công thức nào?**
- **Trả lời ngắn:** Chấm theo thang điểm cộng dồn: Khớp Quận/Huyện (+40đ, hoặc +30đ nếu có trong địa chỉ), Ngân sách (+30đ nếu ≤ `maxPrice`, +15đ nếu vượt ≤ 15%), Tiện nghi (+20đ × tỷ lệ tiện nghi khớp), Loại phòng (+10đ) và Sao đánh giá (tối đa +5đ). Chỉ lấy phòng có điểm `> 20` và chọn tối đa 5 phòng.
- **Giải thích sâu:** Nhờ chấm điểm thay vì lọc cứng tuyệt đối, nếu phòng vượt nhẹ ngân sách 5% hoặc thiếu 1 tiện ích phụ vẫn được gợi ý kèm giải thích cho người dùng.
- **File:** `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Vì sao `retrieveTopRooms` chỉ lấy tối đa 40 phòng từ Firestore (`limit(40)`)?* → Để cân bằng giữa tốc độ phản hồi và giới hạn số lượt đọc Firestore mỗi phiên chat.

**Câu 60: Token và Context Window ảnh hưởng gì đến bài toán Chatbot tìm phòng?**
- **Trả lời ngắn:** Mỗi model có giới hạn Context Window (tổng token đầu vào + đầu ra) và tính phí/giới hạn tốc độ theo token (TPM/RPM). Nếu nhồi cả 1.500 phòng vào prompt (~hàng trăm nghìn tokens) sẽ chậm, tốn hạn mức và làm AI bị "loãng ngữ cảnh" (*lost in the middle*), dẫn đến trả lời sai.
- **Giải thích sâu:** Chỉ đưa Top 5 phòng (~600 tokens) giúp AI tập trung chính xác và phản hồi nhanh.
- **File:** `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Nếu câu hỏi của user có lịch sử quá dài thì xử lý thế nào?* → `AiService` cắt lấy tối đa 6 tin nhắn gần nhất và tóm tắt ngắn từng phòng.

**Câu 61: Prompt Engineering trong TroTot được thiết kế như thế nào?**
- **Trả lời ngắn:** Chia rõ 3 phần trong `systemInstruction`: (1) Định danh vai trò & giọng văn tư vấn viên Trọ Tốt thân thiện, (2) Ngữ cảnh dữ liệu thật (`roomsContext` + `faqsContext`), (3) Ràng buộc đầu ra bắt buộc (chỉ dùng phòng được cấp, gắn `[ROOM_ID: ...]`, không bịa thông tin).
- **Giải thích sâu:** Định nghĩa rõ quy tắc ràng buộc trong System Instruction giảm đáng kể việc AI trả lời lan man.
- **File:** `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Vì sao ở bước trích xuất ý định (`mode: 'intent'`) lại yêu cầu `responseMimeType: 'application/json'`?* → Để ép Gemini trả về đúng chuỗi JSON hợp lệ cho `UserSearchIntent.fromJson()`, không kèm chữ thừa.

**Câu 62: So sánh Chatbot hỏi đáp thông thường với Chatbot RAG của TroTot?**
- **Trả lời ngắn:** Chatbot thông thường chỉ trả lời dựa trên kiến thức tổng quát khi huấn luyện nên không biết hôm nay TroTot có phòng nào còn trống hay giá bao nhiêu; còn Chatbot của TroTot đọc dữ liệu thực thời gian thực từ Firestore trước khi trả lời.
- **Giải thích sâu:** Đây là lý do vì sao câu trả lời của Trợ lý Trọ Tốt gắn được thẻ phòng thật bấm vào xem ngay được.
- **File:** `lib/presentation/home/widgets/ai_chat_sheet.dart`.
- **Phản biện tiếp:** *Nếu một phòng vừa bị chủ phòng ẩn (`hidden`) cách đây 1 phút thì Chatbot còn gợi ý không?* → Vì `RagChatService` cache phòng khả dụng 2 phút, tối đa sau 2 phút cache hết hạn sẽ không còn phòng đó nữa.

---

## Nhóm 10: MoMo Sandbox và Thanh toán (7 câu)

**Câu 63: Tại sao em dùng MoMo Sandbox mà không tích hợp thanh toán MoMo thật?**
- **Trả lời ngắn:** Vì để tích hợp MoMo Production thật cần giấy phép kinh doanh doanh nghiệp/hộ kinh doanh, hợp đồng thương mại với MoMo và tài khoản ngân hàng đối soát; trong phạm vi đồ án sinh viên, **MoMo Sandbox** là môi trường chuẩn do MoMo cung cấp để kiểm thử đầy đủ quy trình kỹ thuật.
- **Giải thích sâu:** Logic ký HMAC-SHA256, tạo đơn, IPN Webhook và đối soát trên backend được viết chuẩn theo tài liệu MoMo Gateway v2.
- **File:** `backend-shared/momo_config.ts`, `backend-shared/momo_crypto.ts`.
- **Phản biện tiếp:** *Em có khẳng định với hội đồng đây là thanh toán thật không?* → Không, em ghi rõ trong báo cáo và khi trình bày đây là **tích hợp mô phỏng MoMo Sandbox [MÔ PHỎNG/DEMO]**.

**Câu 64: Chữ ký điện tử HMAC-SHA256 trong giao dịch MoMo dùng để làm gì?**
- **Trả lời ngắn:** Dùng để xác thực **tính toàn vẹn dữ liệu** và **nguồn gốc hợp lệ** giữa Server TroTot và MoMo. Cả hai bên dùng chung `MOMO_SECRET_KEY` bí mật để băm chuỗi tham số sắp xếp theo alphabet; nếu hacker sửa số tiền từ `69.000` thành `1.000` trên đường truyền, chữ ký sẽ không khớp.
- **Giải thích sâu:** Khi xác minh chữ ký nhận được từ IPN, backend dùng `crypto.timingSafeEqual` để chống tấn công đoán từng byte theo thời gian (*Timing Attack*).
- **File:** `backend-shared/momo_crypto.ts`.
- **Phản biện tiếp:** *Các tham số trong chuỗi ký tạo giao dịch (`rawSignature`) sắp xếp theo thứ tự nào?* → Theo thứ tự bảng chữ cái (alphabetical): `accessKey`, `amount`, `extraData`, `ipnUrl`, `orderId`, `orderInfo`, `partnerCode`, `redirectUrl`, `requestId`, `requestType`.

**Câu 65: Nếu thanh toán thành công trên MoMo nhưng Server không nhận được IPN Webhook (ví dụ mất mạng tạm thời) thì sao?**
- **Trả lời ngắn:** Hệ thống có **cơ chế đối soát chủ động `/checkPaymentStatus`**: trên màn hình `PaymentProcessingScreen`, người dùng có thể bấm nút *"Tôi đã thanh toán – Kiểm tra kết quả ngay"* để Server gọi MoMo Query API (`/v2/gateway/api/query`) kiểm tra lại trạng thái đơn và kích hoạt gói VIP nếu `resultCode == 0`.
- **Giải thích sâu:** Kết hợp hai cơ chế (Push từ IPN Webhook + Pull từ Query API) đảm bảo đơn hàng không bị treo mãi ở `pending`.
- **File:** `lib/presentation/package/payment_processing_screen.dart`, `payment-server/src/server.ts`.
- **Phản biện tiếp:** *Nếu cả IPN Webhook và người dùng cùng gọi `/checkPaymentStatus` một lúc thì gói VIP có bị cộng 2 lần thời hạn không?* → Không, nhờ kiểm tra **Idempotency** (`if (orderData.status === 'completed') return HTTP 204`).

**Câu 66: Giải thích trang `/momoSandboxCheckout` trong `payment-server/src/server.ts`.**
- **Trả lời ngắn:** Trong quá trình kiểm thử thực tế, cổng `test-payment.momo.vn` thỉnh thoảng bị WAF/Cloudflare chặn request từ server Render (trả HTTP 403/5xx). Khi ở chế độ `sandbox`, server tự động fallback sang trang giả lập nội bộ `/momoSandboxCheckout` có token ký HMAC-SHA256 để quy trình demo luôn thông suốt.
- **Giải thích sâu:** Trang này chỉ hoạt động khi `environment === 'sandbox'`, bị vô hiệu hóa hoàn toàn ở `production`, và vẫn chạy đầy đủ bước verify HMAC + ghi `payment_transactions` + `activatePromotionForOrder`.
- **File:** `payment-server/src/server.ts` (dòng 115–280).
- **Phản biện tiếp:** *Token trên URL `/momoSandboxCheckout` tạo bằng gì?* → Ký HMAC-SHA256 chuỗi `orderId=...&amount=...` bằng `MOMO_SECRET_KEY`.

**Câu 67: Làm sao ngăn người dùng tự sửa giá gói VIP từ `69.000đ` xuống `1.000đ` ở Client?**
- **Trả lời ngắn:** Client **chỉ gửi `packageId`** (`bronze`/`silver`/`gold`) và `roomId` lên `/createMoMoPayment`; Backend tự đọc `price`, `durationDays`, `priority` từ `package_plans` / `PACKAGE_DEFINITIONS` trên server, không bao giờ nhận giá tiền từ Client.
- **Giải thích sâu:** Thêm vào đó, khi nhận IPN Webhook, server kiểm tra lại `Number(orderData.amount) === Number(amount)` trước khi kích hoạt.
- **File:** `backend-shared/momo_config.ts`, `payment-server/src/server.ts`.
- **Phản biện tiếp:** *Nếu user gửi `roomId` của người khác để mua VIP hộ hoặc phá thì sao?* → Server kiểm tra `roomData.ownerId === authUser.uid` (trừ khi là Admin), nếu không khớp trả HTTP 403.

**Câu 68: `PaymentProcessingScreen` làm sao tự động chuyển trang ngay khi thanh toán xong mà không cần user F5?**
- **Trả lời ngắn:** Màn hình này dùng `PackageService.streamOrder(orderId)` mở **Stream realtime** lắng nghe document `package_orders/{orderId}` trên Firestore. Ngay khi Webhook IPN cập nhật `status = 'completed'`, Stream phát sự kiện về và Flutter tự điều hướng sang `PaymentResultScreen`.
- **Giải thích sâu:** Đồng thời chạy đồng hồ đếm ngược 15 phút (`Timer.periodic`) để tự đóng phiên nếu quá hạn.
- **File:** `lib/presentation/package/payment_processing_screen.dart`, `lib/data/package_service.dart`.
- **Phản biện tiếp:** *Trên Web và Mobile, cách mở `payUrl` có khác nhau không?* → Trên Web mở tab mới `_blank`; trên Mobile ưu tiên mở app MoMo qua `deeplink` rồi fallback `payUrl`.

**Câu 69: Khi gói VIP hết hạn thì xử lý tự động như thế nào?**
- **Trả lời ngắn:** Có **2 lớp**: ở tầng UI/Model, `Room.isPromotedActive` so sánh `packageExpiresAt` với `DateTime.now()`, quá hạn lập tức tính `effectivePriority = 0`; ở tầng Backend, Cloud Function `checkExpiredPromotions` và cron trên `payment-server` chạy mỗi **6 giờ** để cập nhật đồng bộ DB và gửi thông báo hết hạn cho chủ phòng.
- **Giải thích sâu:** Lớp Model giúp hiển thị chính xác ngay từng giây, lớp Cron giúp dữ liệu DB sạch sẽ lâu dài.
- **File:** `lib/domain/models/room.dart`, `backend-shared/firestore_ops.ts`, `functions/src/index.ts`.
- **Phản biện tiếp:** *Nếu vừa hết hạn được 10 phút mà Cron 6 giờ chưa chạy thì tin đó còn nằm đầu trang không?* → Không, vì khi sắp xếp `RoomSearchCriteria.filterAndSort` dùng `room.effectivePriority` (đã trả về 0 ngay khi quá giờ hết hạn).

---

## Nhóm 11: Bảo mật (7 câu)

**Câu 70: Phân biệt Authentication và Authorization trong TroTot.**
- **Trả lời ngắn:** Authentication là **xác minh danh tính** (đăng nhập Email/Password qua Firebase Auth); Authorization là **kiểm tra quyền hạn** (User thường không vào được `/admin`, không sửa được phòng người khác, không ghi được `package_orders`).
- **Giải thích sâu:** Thực hiện ở cả UI Guards, `firestore.rules` và Backend Admin SDK.
- **File:** `lib/core/guards/admin_guard.dart`, `firestore.rules`.
- **Phản biện tiếp:** *Nếu hacker tắt `AdminGuard` ở code Flutter Web rồi gọi thẳng Firestore thì sao?* → `firestore.rules` ở máy chủ Google sẽ chặn với lỗi `PERMISSION_DENIED` vì `isAdmin()` kiểm tra `users/{uid}.role == 'admin'` trên server.

**Câu 71: Làm sao biết một người có quyền sửa phòng hay không?**
- **Trả lời ngắn:** Kiểm tra **`resource.data.ownerId == request.auth.uid`** (hoặc `isAdmin()`) trong `firestore.rules` (dòng 68–87), kết hợp kiểm tra lại trong `RoomService.updateRoom`.
- **Giải thích sâu:** Ngoài ra Rules còn chặn không cho đổi `ownerId` và cấm sửa các trường VIP/rating khi user tự cập nhật phòng.
- **File:** `firestore.rules` (dòng 52–93), `lib/data/room_service.dart`.
- **Phản biện tiếp:** *User có thể tự sửa `status` phòng của mình từ `pending_approval` thành `available` (tự duyệt tin) không?* → Không! Rules dòng 78–80 chỉ cho User đổi sang `'pending_approval'`, `'hidden'`, hoặc `'rented'` (nếu đang là `'available'`).

**Câu 72: Nếu một người cố tình dùng Postman hoặc script gọi API sửa trạng thái `package_orders` thành `completed` thì hệ thống chống lại bằng cách nào?**
- **Trả lời ngắn:** Trong `firestore.rules` dòng 360–363, `package_orders` quy định **`allow create, update, delete: if isAdmin()`**, nên mọi client dùng SDK Firestore đều bị chặn tuyệt đối. Còn ở Backend, `/momoIpnWebhook` yêu cầu chữ ký **HMAC-SHA256** khớp với `MOMO_SECRET_KEY`.
- **Giải thích sâu:** Chỉ tài khoản Admin hoặc Server giữ Admin SDK (bypass rules) mới cập nhật được đơn hàng.
- **File:** `firestore.rules`, `payment-server/src/server.ts`.
- **Phản biện tiếp:** *Nếu lộ `FIREBASE_SERVICE_ACCOUNT_JSON` thì sao?* → File này chỉ đặt trong biến môi trường bảo mật trên Render / GitHub Secrets, tuyệt đối không commit lên Git.

**Câu 73: `GEMINI_API_KEY` được bảo vệ như thế nào để không lộ khi dịch ngược APK hoặc Inspect Web?**
- **Trả lời ngắn:** Client không chứa bất kỳ khóa API nào của Gemini. Khóa được lưu ở biến môi trường server (`GEMINI_API_KEY`) hoặc collection `system_secrets/ai_config` có rule `allow read: if false;` trong `firestore.rules`.
- **Giải thích sâu:** Khi Admin bấm "Test kết nối" hoặc User chat, mọi request đều đi qua Backend Render đọc key từ server.
- **File:** `firestore.rules` (dòng 224–227), `backend-shared/gemini_proxy.ts`.
- **Phản biện tiếp:** *Tại sao Admin vẫn ghi được `system_secrets/ai_config` từ Web nhưng lại không đọc được?* → Vì Rules cho phép `allow write: if isAdmin();` nhưng `allow read: if false;`, bảo đảm một chiều (write-only từ Admin UI).

**Câu 74: Làm sao ngăn chặn User tự nâng quyền mình thành `admin` bằng cách gọi `update` vào `users/{uid}`?**
- **Trả lời ngắn:** `firestore.rules` dòng 43–45 kiểm tra `!request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'status'])` — tức user sửa profile của mình tuyệt đối không được đụng vào field `role` và `status`.
- **Giải thích sâu:** Khi tạo mới tài khoản (`create`), Rules cũng ép `role == 'user'` và `status == 'active'`.
- **File:** `firestore.rules` (dòng 29–49).
- **Phản biện tiếp:** *Vậy tài khoản Admin đầu tiên được tạo bằng cách nào?* → Tạo thủ công bằng script Admin SDK hoặc chỉnh trường `role: 'admin'` trực tiếp trong Firebase Console.

**Câu 75: Hệ thống xử lý chống spam thông báo (`notifications`) giữa các user như thế nào?**
- **Trả lời ngắn:** Trong `firestore.rules` dòng 177–210, user thường **không thể gửi thông báo `'all'` hay `'admin'`**, và chỉ được tạo thông báo loại `'booking'` hoặc `'review'` nếu `senderId == uid` và chứng minh được tồn tại document `bookings/{bookingId}` hoặc `reviews/{reviewId}` thật khớp đúng cặp người gửi–người nhận.
- **Giải thích sâu:** Quy tắc này ngăn kẻ xấu lợi dụng quyền tạo `notifications` để gửi tin nhắn rác hàng loạt cho toàn bộ người dùng.
- **File:** `firestore.rules` (dòng 155–214), `lib/data/notification_service.dart`.
- **Phản biện tiếp:** *Thông báo `report_notice` từ tab Báo cáo vi phạm do ai gửi?* → Do tài khoản có quyền `isAdmin()` gửi, nên vượt qua điều kiện `isAdmin()` ở dòng 177.

**Câu 76: Lỗ hổng Open Redirect là gì và TroTot phòng tránh ở `returnTo` ra sao?**
- **Trả lời ngắn:** Open Redirect là lỗi kẻ xấu gửi link `?returnTo=https://phishing.com` khiến sau khi user đăng nhập xong bị chuyển hướng sang trang lừa đảo. TroTot dùng `AppRouteCodec.sanitizeReturnTo()` kiểm tra chuỗi phải bắt đầu bằng `/`, không chứa `//` và không có `scheme`/`authority` (domain ngoài).
- **Giải thích sâu:** Áp dụng tại `LoginScreen`, `AuthGuard` và `RoomDetailScreen`.
- **File:** `lib/core/navigation/app_route_codec.dart` (dòng 64–72), `test/navigation_restoration_test.dart`.
- **Phản biện tiếp:** *Nếu kẻ xấu truyền `?returnTo=//evil.com` thì hàm đó có chặn được không?* → Có, vì có điều kiện `if (!trimmed.startsWith('/') || trimmed.startsWith('//')) return null;`.

---

## Nhóm 12: Kiểm thử (6 câu)

**Câu 77: Em đã thực hiện những loại kiểm thử nào cho đồ án?**
- **Trả lời ngắn:** Em thực hiện **4 cấp độ**: (1) Phân tích tĩnh `flutter analyze` (0 lỗi), (2) Unit Test & Model Test, (3) Widget Test & Evaluation Test cho Chatbot AI (`100` test cases trên `17` file), và (4) Kiểm thử tích hợp HTTP giả lập bằng `MockClient` + kiểm thử UAT thủ công trên Web Production.
- **Giải thích sâu:** Tất cả 100 test cases đều chạy tự động trong CI/CD mỗi lần push code lên GitHub.
- **File:** `test/` (17 files), `.github/workflows/ci_cd.yml`.
- **Phản biện tiếp:** *100 test cases đó có kết nối thẳng lên Firebase thật không?* → Không, các test tự động dùng dữ liệu giả lập, `MockClient` và stub storage để chạy nhanh, độc lập trong môi trường CI; còn Firebase thật được test UAT thủ công trên `phongtro-ai.web.app`.

**Câu 78: Bộ kiểm thử đánh giá Chatbot AI (`chatbot_evaluation_test.dart`) kiểm chứng những tiêu chí gì?**
- **Trả lời ngắn:** Gồm 7 kịch bản đánh giá: trích xuất đa tiêu chí (quận, giá, tiện ích), ánh xạ trường ĐH Hà Nội, phân tách câu hỏi FAQ/tiền điện nước khỏi tìm phòng, xếp hạng Top 5, và **chống ảo giác `ROOM_ID`** (kể cả khi không có phòng phù hợp).
- **Giải thích sâu:** Giúp chứng minh chất lượng của pipeline RAG 3 bước bằng số liệu cụ thể.
- **File:** `test/chatbot_evaluation_test.dart`.
- **Phản biện tiếp:** *Nếu sửa logic tách giá trong `RagChatService`, làm sao biết không làm hỏng các câu hỏi cũ?* → Chỉ cần chạy `flutter test test/chatbot_evaluation_test.dart` để hồi quy ngay lập tức.

**Câu 79: Làm sao em kiểm thử luồng F5 giữ nguyên trang và vị trí cuộn mà không phải bấm tay lại nhiều lần?**
- **Trả lời ngắn:** Em viết 10 test cases trong `test/navigation_restoration_test.dart` để kiểm chứng `AppRouteCodec` (mã hóa/giải mã URL), `WebSessionStorage` (`SearchViewSnapshot`), dựng lại `SearchResultsScreen` kiểm tra khôi phục trang 2 + vị trí cuộn, và cảnh báo khi phòng bị ẩn.
- **Giải thích sâu:** Ngoài ra còn có test kiểm tra màn hình Mobile `360×780` không bị lỗi tràn giao diện (overflow).
- **File:** `test/navigation_restoration_test.dart`.
- **Phản biện tiếp:** *Cảnh báo `hitTestWarning` khi chạy `search_and_detail_layout_test.dart` là gì?* → Là cảnh báo widget test tap vào item trong dropdown overlay, test vẫn chạy qua kiểm chứng không ném exception layout và Pass 4/4.

**Câu 80: Làm sao em kiểm thử API MoMo và AI Proxy mà không cần mạng hay tốn tiền gọi API thật trong CI?**
- **Trả lời ngắn:** Trong `http_proxy_integration_test.dart`, em dùng `http.testing.MockClient` giả lập phản hồi JSON thành công/lỗi của `/aiChatProxy`, `/createMoMoPayment`, `/checkPaymentStatus` và `/health`.
- **Giải thích sâu:** `RagChatService`, `PackageService` và `BackendWarmupService` đều cho phép tiêm `http.Client` tùy chọn phục vụ kiểm thử.
- **File:** `test/http_proxy_integration_test.dart`.
- **Phản biện tiếp:** *Vậy phần TypeScript của `functions/` và `payment-server/` được kiểm tra bằng gì?* → Biên dịch kiểm tra kiểu bằng `npm run build` (`tsc`) trong 2 job riêng của GitHub Actions.

**Câu 81: Nếu giảng viên yêu cầu chạy lại toàn bộ test ngay tại buổi bảo vệ thì em gõ lệnh gì?**
- **Trả lời ngắn:** Mở terminal tại `e:\DATN\room_finder_app` và chạy `flutter analyze` rồi `flutter test`.
- **Giải thích sâu:** Thời gian chạy toàn bộ 100 test cases chỉ mất khoảng 12–30 giây.
- **File:** `e:\DATN\room_finder_app\test\`.
- **Phản biện tiếp:** *Nếu muốn chạy riêng 1 file test thì lệnh thế nào?* → `flutter test test/ten_file_test.dart`.

**Câu 82: Kiểm thử bảo mật `firestore.rules` đã được thực hiện bằng công cụ tự động chưa?**
- **Trả lời ngắn:** Trả lời trung thực: `test/database_relationships_test.dart` kiểm tra 10 kịch bản toàn vẹn và guards ở tầng Dart; còn `firestore.rules` đã được kiểm tra thực tế trên môi trường Firebase Project `phongtro-ai`, hiện **chưa cấu hình bộ test tự động chạy trên Firebase Local Emulator Suite** trong CI.
- **Giải thích sâu:** Trung thực chỉ ra điểm chưa làm tự động và đề xuất hướng bổ sung `@firebase/rules-unit-testing` nếu phát triển tiếp.
- **File:** `firestore.rules`, `test/database_relationships_test.dart`.
- **Phản biện tiếp:** *Tại sao kiểm tra bằng Emulator lại tốt hơn test tay?* → Vì chạy tự động mọi case cho phép/từ chối của cả Guest, User, Blocked User, Owner và Admin mỗi khi sửa rules.

---

## Nhóm 13: Triển khai & Vận hành (6 câu)

**Câu 83: Quy trình CI/CD trên GitHub Actions của dự án làm những việc gì?**
- **Trả lời ngắn:** File `.github/workflows/ci_cd.yml` tự động chạy mỗi khi push lên `main`: (1) `flutter analyze` & `flutter test`, (2) build TypeScript `functions`, (3) build TypeScript `payment-server`, (4) build file cài đặt Android `app-release.apk`, và (5) build Web và deploy thẳng lên **Firebase Hosting** (`https://phongtro-ai.web.app`).
- **Giải thích sâu:** Nếu bước 1, 2 hoặc 3 có bất kỳ lỗi nào thì job build APK và deploy Web sẽ không chạy, đảm bảo bản live luôn ổn định.
- **File:** `.github/workflows/ci_cd.yml`.
- **Phản biện tiếp:** *GitHub Actions lấy quyền gì để deploy được lên Firebase Hosting của em?* → Dùng Service Account lưu bảo mật trong GitHub Secrets (`FIREBASE_SERVICE_ACCOUNT_PHONGTRO_AI`).

**Câu 84: Tại sao `firebase.json` cần cấu hình `rewrites` trỏ `"**"` về `"/index.html"` và `Cache-Control`?**
- **Trả lời ngắn:** Cấu hình `rewrites` giúp mọi URL con (Single Page Application) khi người dùng mở trực tiếp hoặc nhấn F5 đều trả về `index.html` để Flutter Router xử lý thay vì bị lỗi 404. Còn `Cache-Control: immutable` cho `.js`/`.wasm`/ảnh và `no-cache` cho `index.html` giúp tải lại trang cực nhanh mà vẫn nhận được bản cập nhật mới khi deploy.
- **Giải thích sâu:** Đây là cấu hình chuẩn tối ưu cho Flutter Web trên Firebase Hosting.
- **File:** `firebase.json`.
- **Phản biện tiếp:** *Nếu đặt nhầm `Cache-Control: max-age=31536000` cho `index.html` và `flutter_service_worker.js` thì hậu quả gì?* → Trình duyệt người dùng sẽ giữ mãi bản cũ không thấy giao diện mới sau khi deploy.

**Câu 85: Nếu dữ liệu Firestore bị xóa nhầm ngoài ý muốn thì hệ thống có phương án sao lưu/khôi phục nào?**
- **Trả lời ngắn:** Trong dự án có script `scripts/firestore_integrity_migration.mjs` hỗ trợ cờ `--backup` để xuất toàn bộ 16 collection Cloud Firestore ra file JSON lưu trữ dự phòng trong thư mục `backups/`.
- **Giải thích sâu:** Ngoài ra script còn hỗ trợ `--dry-run` để kiểm tra lỗi dữ liệu mồ côi trước khi thực thi (`--execute`).
- **File:** `scripts/firestore_integrity_migration.mjs`.
- **Phản biện tiếp:** *Script đó dùng quyền gì để đọc được cả `system_secrets`?* → Dùng Firebase Admin SDK với file Service Account (`GOOGLE_APPLICATION_CREDENTIALS`).

**Câu 86: Khi không có Internet thì ứng dụng TroTot hoạt động ra sao?**
- **Trả lời ngắn:** Khi mất mạng: (1) Các danh sách phòng đã tải trong vòng 30s vẫn xem được từ cache `RoomService` hoặc cache cục bộ mặc định của Firestore SDK; (2) Chatbot AI có `_generateSmartOfflineResponse` trả lời từ phòng/FAQ đã cache; (3) Tuy nhiên các thao tác cần server như Đăng nhập mới, Đặt lịch, Chat 1-1, Thanh toán MoMo và tải ảnh mạng sẽ không thực hiện được và hiện thông báo lỗi thân thiện.
- **Giải thích sâu:** Không nên nói quá là "chạy full offline" khi đây là ứng dụng kết nối thời gian thực.
- **File:** `lib/data/room_service.dart`, `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Firestore SDK có hỗ trợ offline persistence mặc định không?* → Trên Mobile có bật mặc định cache cục bộ; trên Web có thể gặp hạn chế nếu không cấu hình `Settings(persistenceEnabled: true)` khi mở nhiều tab.

**Câu 87: Hiện tượng Cold Start trên Render là gì và em đã giảm thiểu nó thế nào?**
- **Trả lời ngắn:** Render gói miễn phí sẽ tự tắt (*spin down*) container Node.js sau 15 phút không có traffic, khiến request đầu tiên sau đó mất ~20–50 giây để khởi động lại. Em đã viết `BackendWarmupService.instance.start()` trong `main.dart` để ping `GET /health` ngay khi mở app và lặp lại mỗi 12 phút.
- **Giải thích sâu:** Nhờ vậy khi user vừa mở Trang chủ xem phòng, server Render đã được "đánh thức" sẵn trước khi họ bấm vào Chatbot AI hay Thanh toán.
- **File:** `lib/data/backend_warmup_service.dart`, `lib/main.dart`.
- **Phản biện tiếp:** *Nếu user mở app rồi 5 giây sau bấm ngay Chatbot khi server đang ngủ thì sao?* → Request có thể timeout, và Chatbot tự chuyển sang `_generateSmartOfflineResponse` kèm nút thử lại.

**Câu 88: Làm thế nào để một máy tính mới clone repo về có thể chạy được dự án ngay?**
- **Trả lời ngắn:** Clone repo từ GitHub, cài Flutter `3.47.x`, chạy `flutter pub get` và `flutter run -d chrome` (vì `firebase_options.dart` và `google-services.json` đã cấu hình sẵn kết nối Firebase `phongtro-ai`). Nếu tự dựng Backend riêng thì cần chạy `npm ci` trong `payment-server/` và cấu hình biến môi trường `.env`.
- **Giải thích sâu:** Xem chi tiết các lệnh ở Chương 7.
- **File:** `pubspec.yaml`, `lib/firebase_options.dart`.
- **Phản biện tiếp:** *Tại sao `lib/firebase_options.dart` chứa `apiKey` Firebase mà vẫn commit lên GitHub?* → Vì `apiKey` trong `firebase_options.dart` là **Public Web/App Client Config Key** dùng để định danh Firebase Project, không phải secret key; bảo mật dữ liệu nằm ở `firestore.rules` và Firebase Auth. (Khác hoàn toàn với `GEMINI_API_KEY` hay `MOMO_SECRET_KEY`).

---

## Nhóm 14: Hạn chế, Phản biện khó & Hướng phát triển (17 câu — nâng tổng lên 105 câu)

**Câu 89: Nếu số lượng phòng trên TroTot tăng lên 500.000 phòng thì kiến trúc tìm kiếm hiện tại có sập không?**
- **Trả lời ngắn:** Có, nếu giữ nguyên cách tải danh sách về lọc trên Client (`RoomService.getRooms()` + `filterAndSort`). Để mở rộng quy mô lớn, phải tách lọc cấp tỉnh/quận/trạng thái lên Firestore Query có phân trang `startAfterDocument` + `limit(20)`, hoặc đồng bộ `rooms` sang **Algolia / Typesense / Elasticsearch** để tìm kiếm toàn văn đa điều kiện dưới 50ms.
- **Giải thích sâu:** Trả lời thẳng thắn cho thấy tư duy hệ thống thông tin về khả năng chịu tải (scalability).
- **File:** `lib/data/room_service.dart`, `lib/domain/models/room_search_criteria.dart`.
- **Phản biện tiếp:** *Tại sao đồ án này chưa gắn Algolia ngay?* → Algolia/Elasticsearch là dịch vụ ngoài phát sinh chi phí hoặc cần server riêng; với quy mô ~1.500 phòng thực nghiệm hiện tại, TTL Cache 30s + lọc client hoạt động mượt mà và miễn phí.

**Câu 90: Lưu ảnh Base64 trực tiếp trong Firestore có nhược điểm gì nghiêm trọng?**
- **Trả lời ngắn:** Làm kích thước document phình to (dễ chạm trần 1 MiB của Firestore), tốn băng thông tải danh sách vì mỗi lần đọc 1 room document là phải tải luôn chuỗi Base64, và không tận dụng được CDN cache ảnh tốt như URL tĩnh.
- **Giải thích sâu:** Em lựa chọn giải pháp này vì Firebase Storage hiện yêu cầu nâng cấp lên gói trả phí Blaze. Khi lên Production chỉ cần đổi hàm upload sang `firebase_storage` lưu URL vào `rooms.images`.
- **File:** `lib/presentation/widgets/app_image.dart`, `lib/presentation/room/widgets/create_room_images_section.dart`.
- **Phản biện tiếp:** *Em đã làm gì để giảm nhẹ nhược điểm này trong code?* → Nén ảnh trước khi lưu, dùng `_Base64MemoryCache` (LRU 100 ảnh), `cacheWidth`/`cacheHeight`, và giới hạn kích thước ảnh chat ≤ 750 KB trong Rules.

**Câu 91: Một người dùng có thể dùng 1 tài khoản gửi liên tiếp 5 báo cáo cho cùng 1 phòng để kích hoạt Auto-moderation ẩn phòng đối thủ không?**
- **Trả lời ngắn:** Thưa thầy/cô, đây là một **lỗ hổng nghiệp vụ cần hoàn thiện** em đã tự rà soát được: hiện `reports` dùng Auto-ID nên `onReportCreatedAutoModerate` đếm tổng số document `reports` của `roomId` mà chưa lọc duy nhất theo `reporterId`. Cách khắc phục rất gọn là dùng Document ID `{reporterId}_{roomId}` (tương tự `favorites`) hoặc dùng `Set` đếm `reporterId` duy nhất trong Cloud Function.
- **Giải thích sâu:** Việc tự chỉ ra lỗi và nêu đúng cách sửa theo kiến trúc sẵn có luôn ghi điểm rất cao với hội đồng.
- **File:** `functions/src/index.ts`, `firestore.rules`.
- **Phản biện tiếp:** *Ngoài ra, nếu chủ phòng bị ẩn oan thì làm sao?* → Admin xem trong `AdminReportsTab`, bấm `Bác bỏ` và vào `AdminRoomDetailDialog` bấm `Khôi phục`.

**Câu 92: Nếu 2 người cùng lúc mua gói VIP cho 1 phòng (ví dụ 2 tab mở cùng lúc) hoặc nâng cấp gói thì có lỗi dữ liệu không?**
- **Trả lời ngắn:** Do mỗi đơn tạo 1 `orderId` riêng (`TROTOT_{ts}_{hex}`) và `activatePromotionForOrder` chạy cộng dồn/nâng hạng theo thời gian hiện tại của `room_promotions/{roomId}`, nên dữ liệu không bị hỏng; tuy nhiên nếu 2 giao dịch hoàn tất cách nhau vài mili-giây không bọc trong `runTransaction` thì có thể ghi đè thời hạn cộng dồn của nhau. Hướng khắc phục là bọc `activatePromotionForOrder` trong `db.runTransaction`.
- **Giải thích sâu:** Thể hiện hiểu biết sâu về concurrency (đồng thời).
- **File:** `backend-shared/firestore_ops.ts`.
- **Phản biện tiếp:** *MoMo IPN có cơ chế chống xử lý trùng cho CÙNG một đơn hàng không?* → Có, kiểm tra idempotency `orderData.status === 'completed'`.

**Câu 93: Trong `AdminService.getDashboardStats`, tại sao em dùng `.count().get()` cho `bookings` và `chat_histories` mà không dùng cho `rooms`?**
- **Trả lời ngắn:** Vì với `rooms`, Admin cần thống kê chi tiết số lượng theo từng trạng thái (`pending_approval`, `available`, `hidden`, `rejected`) và `RoomService().getRooms()` đã có sẵn cache 30s dùng lại cho cả tab Kiểm duyệt; còn `bookings` và `chat_histories` chỉ cần tổng số lượng nên dùng `.count().get()` (Aggregation Query) để tiết kiệm chi phí đọc Firestore.
- **Giải thích sâu:** Firestore tính 1 lượt đọc cho tối đa 1.000 document được đếm bởi `.count()`.
- **File:** `lib/data/admin_service.dart`.
- **Phản biện tiếp:** *Nếu có 50.000 `bookings` thì `.count().get()` tốn bao nhiêu lượt đọc?* → Tốn 50 lượt đọc thay vì 50.000 lượt đọc.

**Câu 94: Nếu người dùng nhập sai địa chỉ phòng (ví dụ địa chỉ không có thật) thì Google Maps trên chi tiết phòng hiển thị thế nào?**
- **Trả lời ngắn:** `RoomGoogleMapCard` ghép chuỗi `address + ward + district + province` và truyền vào `maps.google.com/maps?q=...`; nếu địa chỉ cụ thể không tìm thấy số nhà, Google Maps tự động định vị về tâm đường, phường hoặc quận tương ứng.
- **Giải thích sâu:** TroTot chưa lưu tọa độ `lat/lng` cố định (GeoPoint) mà dùng tìm kiếm địa chỉ qua URL Google Maps để giảm chi phí Google Maps Geocoding API.
- **File:** `lib/presentation/widgets/room_google_map_card.dart`.
- **Phản biện tiếp:** *Nếu muốn hiển thị bản đồ có nhiều ghim phòng cùng lúc trên Trang tìm kiếm (Map View) thì cần thêm gì?* → Cần tích hợp Geocoding khi đăng tin để lưu trường `lat`, `lng` vào `rooms` và dùng `google_maps_flutter`.

**Câu 95: Tại sao không tích hợp Notification Push (FCM - Firebase Cloud Messaging) khi đóng app hẳn?**
- **Trả lời ngắn:** Hiện tại thông báo của TroTot là **In-app Realtime Notification** (lắng nghe `notifications` qua Firestore Stream khi đang mở Web/App) chứ **chưa tích hợp FCM Background Push** khi người dùng tắt hẳn trình duyệt/app. Đây là hướng nâng cấp ưu tiên tiếp theo để chủ trọ nhận được tin nhắn/đặt lịch ngay cả khi khóa màn hình điện thoại.
- **Giải thích sâu:** Để làm FCM cần lưu `fcmToken` vào `users/{uid}` và gọi `admin.messaging().send()` trong Cloud Functions.
- **File:** `lib/data/notification_service.dart`.
- **Phản biện tiếp:** *Trong `pubspec.yaml` hiện tại đã có `firebase_messaging` chưa?* → Chưa có ạ.

**Câu 96: Nếu đổi tên hoặc ảnh đại diện của Chủ trọ, các bài đánh giá (`reviews`) cũ hoặc tin nhắn cũ có tự đổi tên/ảnh không?**
- **Trả lời ngắn:** Trên `RoomDetailScreen`, thẻ chủ trọ đọc trực tiếp từ `users/{ownerId}` nên **tự động cập nhật ngay**; riêng `userName`/`userAvatar` lưu phi chuẩn hóa trong các bản ghi `reviews` cũ hoặc `bookings` cũ sẽ giữ giá trị tại thời điểm tạo để tối ưu đọc.
- **Giải thích sâu:** Đây là đặc trưng bình thường của mô hình phi chuẩn hóa NoSQL.
- **File:** `lib/presentation/room/room_detail_screen.dart`, `lib/domain/models/review.dart`.
- **Phản biện tiếp:** *Làm sao nếu muốn avatar ở Header cập nhật ngay sau khi sửa?* → Em đã gắn listener realtime `users/{uid}.snapshots()` vào `DesktopHeader`.

**Câu 97: Tại sao `pubspec.yaml` vẫn giữ `google_generative_ai` nếu đã chuyển sang gọi HTTP `/aiChatProxy`?**
- **Trả lời ngắn:** Ban đầu em thử nghiệm tích hợp trực tiếp từ Flutter bằng gói `google_generative_ai`, sau đó nhận ra rủi ro lộ API Key ở client nên chuyển toàn bộ sang kiến trúc Backend Proxy (`/aiChatProxy`), còn khai báo trong `pubspec.yaml` chưa dọn bỏ. Em ghi nhận cần xóa dependency thừa này để giảm nhẹ kích thước build.
- **Giải thích sâu:** Câu trả lời rất trung thực và có trách nhiệm kỹ thuật.
- **File:** `pubspec.yaml` (dòng 43), `lib/data/rag_chat_service.dart`.
- **Phản biện tiếp:** *Xóa dependency đó có làm lỗi code hiện tại không?* → Cần kiểm tra xem có file nào còn `import 'package:google_generative_ai/...'` không trước khi xóa (hiện tại `RagChatService` chỉ dùng `http`).

**Câu 98: `RoomService.getMyRooms(uid)` và `RoomService.getRooms()` có gì khác nhau?**
- **Trả lời ngắn:** `getRooms()` lấy danh sách phòng công khai toàn hệ thống (dùng cache 30s) cho Trang chủ/Tìm kiếm/Admin; còn `getMyRooms(uid)` truy vấn `.where('ownerId', isEqualTo: uid)` trực tiếp để chủ phòng luôn thấy ngay các tin vừa đăng (`pending_approval`) hoặc vừa ẩn (`hidden`) của mình.
- **Giải thích sâu:** Giúp chủ phòng quản lý tin của chính mình chính xác theo thời gian thực.
- **File:** `lib/data/room_service.dart`, `lib/presentation/room/my_rooms_screen.dart`.
- **Phản biện tiếp:** *Nếu chủ phòng có 200 tin đăng thì `MyRoomsScreen` xử lý sao?* → Có thanh tìm kiếm, lọc trạng thái và chuyển đổi chế độ Lưới/Danh sách ngay trên màn hình.

**Câu 99: Làm sao đảm bảo giá phòng, diện tích hiển thị đồng nhất tiền Việt Nam trên cả Web và Mobile?**
- **Trả lời ngắn:** Dùng package `intl` (`NumberFormat.currency(locale: 'vi_VN', symbol: 'đ')` và `initializeDateFormatting('vi', null)` trong `main.dart`).
- **Giải thích sâu:** Định dạng thống nhất ngày giờ `dd/MM/yyyy HH:mm` và tiền tệ `3.200.000 đ` toàn app.
- **File:** `lib/main.dart`, `lib/presentation/room/my_rooms_screen.dart`.
- **Phản biện tiếp:** *Nếu quên gọi `initializeDateFormatting('vi', null)` thì xảy ra lỗi gì?* → Ném lỗi `LocaleDataException` khi dùng `DateFormat` tiếng Việt.

**Câu 100: Khi người dùng mở trực tiếp link `/#/room-detail/room_khong_ton_tai`, màn hình xử lý thế nào?**
- **Trả lời ngắn:** `RoomDetailScreen` gọi `RoomService.getRoomById(id)`; khi nhận `null` hoặc phòng đang bị `hidden`/`rejected`, giao diện không bị crash trắng màn hình mà hiện thông báo lịch sự kèm nút quay lại Trang chủ.
- **Giải thích sâu:** Được kiểm chứng tự động trong `test/navigation_restoration_test.dart`.
- **File:** `lib/presentation/room/room_detail_screen.dart`, `test/navigation_restoration_test.dart`.
- **Phản biện tiếp:** *Chủ phòng có xem được phòng đang ở trạng thái `pending_approval` của chính mình không?* → Có, trong `MyRoomsScreen` truyền trực tiếp `Room` object hoặc mở xem trước.

**Câu 101: Khi F5 trên `/search?keyword=Cau+Giay&page=2`, làm sao hệ thống biết đang ở trang 2 chứ không nhảy về trang 1?**
- **Trả lời ngắn:** `AppRouteCodec.decodeSearchUri(uri)` đọc tham số `page=2` từ URL (và đối chiếu `WebSessionStorage.loadSearchSnapshot`), đợi `RoomService.getRooms()` tải xong dữ liệu rồi đặt `_currentPage = 2` (clamp trong tổng số trang hợp lệ).
- **Giải thích sâu:** Đồng thời sau khi layout dựng xong mới khôi phục `scrollOffset`.
- **File:** `lib/core/navigation/app_route_codec.dart`, `lib/presentation/search/search_results_screen.dart`.
- **Phản biện tiếp:** *Nếu ở trang 2 chỉ còn 1 phòng và phòng đó vừa bị xóa khiến tổng số trang chỉ còn 1 thì sao?* → Hàm `.clamp(1, totalPages)` tự điều chỉnh an toàn về trang 1, không bị `RangeError`.

**Câu 102: Ở chức năng Chat 1-1, nếu người dùng gửi ảnh quá nặng (ví dụ 5MB từ điện thoại) thì chuyện gì xảy ra?**
- **Trả lời ngắn:** `AppImage.compressImage` tự động nén ảnh đa mức xuống kích thước nhẹ (dưới ngưỡng 750.000 ký tự Base64 mà `firestore.rules` cho phép) trước khi gửi. Nếu vẫn vượt ngưỡng sau nén, hệ thống báo lỗi không thể gửi ảnh quá lớn để tránh lỗi Rules.
- **Giải thích sâu:** Bảo vệ cả giới hạn 1 MiB của Firestore lẫn băng thông người nhận.
- **File:** `lib/presentation/widgets/app_image.dart`, `lib/presentation/chat/chat_detail_screen.dart`, `firestore.rules`.
- **Phản biện tiếp:** *Chat 1-1 có hỗ trợ gửi video hoặc gọi thoại không?* → Chưa ạ, hiện hỗ trợ văn bản, emoji và hình ảnh.

**Câu 103: Điểm khác biệt giữa `ChatListScreen` trên Web Desktop và trên Mobile là gì?**
- **Trả lời ngắn:** Trên Web Desktop (`>= 850px`), `ChatListScreen` hiển thị dạng **Split-view 2 cột** (danh sách hội thoại bên trái, khung `ChatDetailPane` bên phải) kèm `DesktopHeader` ghim ở trên; trên Mobile hiển thị danh sách, bấm vào mới đẩy sang màn hình `ChatDetailScreen`.
- **Giải thích sâu:** Tận dụng tối đa không gian màn hình rộng giống Messenger Web / Zalo Web.
- **File:** `lib/presentation/chat/chat_list_screen.dart`, `lib/presentation/chat/chat_detail_screen.dart`.
- **Phản biện tiếp:** *Nếu F5 khi đang mở 1 cuộc trò chuyện trên URL `/#/chat-detail/:chatId` thì xử lý thế nào?* → `_generateRoute` truyền `chatId` vào `ChatDetailScreen` (hoặc `ChatListScreen(initialSelectedChatId: chatId)`) để tự tải lại cuộc trò chuyện từ Firestore.

**Câu 104: Việc mở rộng dữ liệu ra 15 tỉnh thành có ảnh hưởng đến Chatbot AI không?**
- **Trả lời ngắn:** `RagChatService` lấy danh sách phòng `'available'` từ Firestore nên **có thể gợi ý phòng từ các tỉnh mới** nếu từ khóa địa danh khớp địa chỉ; tuy nhiên bộ trích xuất cục bộ `_extractIntentFallback` hiện ưu tiên danh sách 15 quận Hà Nội, các tỉnh khác sẽ dựa vào bước fallback LLM (`mode: 'intent'`) hoặc tìm theo chuỗi địa chỉ. Đây là điểm cần mở rộng thêm danh mục tỉnh thành vào `_extractIntentFallback`.
- **Giải thích sâu:** Trả lời rất sát thực tế source code `rag_chat_service.dart`.
- **File:** `lib/data/rag_chat_service.dart`, `lib/domain/models/room_search_criteria.dart`.
- **Phản biện tiếp:** *Ở giao diện Tìm kiếm thường thì đã lọc theo 15 tỉnh thành chưa?* → Rồi ạ, `AreaPickerDialog`, `LocationBentoSection`, `SearchRightSidebar` và `RoomSearchCriteria` đều đã hỗ trợ lọc 15 tỉnh thành toàn quốc.

**Câu 105: Nếu em có thêm 1 tháng để phát triển đồ án này thành sản phẩm thương mại thật, 3 việc đầu tiên em sẽ làm là gì?**
- **Trả lời ngắn:** (1) Chuyển lưu trữ ảnh từ Base64 sang **Firebase Cloud Storage / CDN**; (2) Tích hợp **Algolia/Typesense** cho tìm kiếm server-side quy mô lớn và bổ sung **FCM Push Notification**; (3) Kết nối **MoMo Production** chính thức và viết bộ test tự động cho `firestore.rules` bằng Firebase Local Emulator.
- **Giải thích sâu:** Ba cải tiến này giải quyết trực tiếp 3 giới hạn lớn nhất hiện tại của hệ thống.
- **File:** Chương 13 trong tài liệu này.
- **Phản biện tiếp:** *Chi phí vận hành khi lên Production lúc đó dự kiến phát sinh ở đâu?* → Gói Firebase Blaze (Storage, Cloud Functions outbound, Firestore reads), dịch vụ tìm kiếm và VPS/Cloud cho Backend Node.js.

---

# CHƯƠNG 10. KỊCH BẢN BẢO VỆ TRỰC TIẾP (15–20 PHÚT)

> *Ngôn ngữ tự nhiên, mạch lạc, chia mốc thời gian rõ ràng để bạn tập nói trôi chảy trước hội đồng.*

### Phần 1: Chào hội đồng & Giới thiệu đề tài (1.5 phút)
- **Màn hình mở:** Slide tiêu đề (hoặc Trang chủ `https://phongtro-ai.web.app`).
- **Nội dung nói:** *"Em xin kính chào quý thầy cô trong Hội đồng chấm đồ án tốt nghiệp. Em tên là Trần Đức Cơ. Hôm nay em xin phép trình bày đồ án: **'Xây dựng ứng dụng đa nền tảng cho thuê phòng trọ bằng Flutter tích hợp Chatbot AI tư vấn người dùng'** — sản phẩm **TroTot**."*
- **Điểm nhấn:** Nêu rõ 1 câu bài toán cốt lõi: kết nối người thuê và chủ trọ minh bạch giá/vị trí + Chatbot AI tư vấn từ dữ liệu thật.
- **Lỗi cần tránh:** Đọc quá nhanh hoặc cúi gằm nhìn giấy.

### Phần 2: Lý do chọn đề tài & Nghiệp vụ chính (2 phút)
- **Màn hình mở:** Slide tóm tắt khó khăn của người thuê/chủ trọ & sơ đồ Use Case.
- **Nội dung nói:** Nêu 3 nỗi đau của người thuê (tin rời rạc, mập mờ điện nước, khó lọc) và chủ trọ (khó quản lý lịch hẹn, tin bị trôi). Giải thích mô hình 3 nhóm đối tượng (`Guest`, `User` kiêm thuê & cho thuê, `Admin`).
- **Điểm nhấn:** Nhấn mạnh `User` dùng chung 1 tài khoản cho cả thuê và cho thuê, có cơ chế `AuthGuard` bảo vệ khách.

### Phần 3: Công nghệ & Kiến trúc hệ thống (2.5 phút)
- **Màn hình mở:** Sơ đồ kiến trúc PlantUML (Chương 3) / Slide kiến trúc.
- **Nội dung nói:** Trình bày luồng **Flutter Client (Web + Android)** → **Firebase Auth + Cloud Firestore** → **Backend Proxy (Render) & Cloud Functions** → **Gemini API & MoMo Sandbox**.
- **Điểm nhấn:** Giải thích **vì sao phải có Backend Proxy** (giấu `GEMINI_API_KEY` và `MOMO_SECRET_KEY`, xác minh Firebase ID Token).

### Phần 4: Cơ sở dữ liệu NoSQL 16 Collection (2.5 phút)
- **Màn hình mở:** Sơ đồ quan hệ 16 Collection (Chương 4).
- **Nội dung nói:** Trình bày nhanh các nhóm collection chính: Nhóm người dùng & phòng (`users`, `rooms`, `favorites`), Nhóm tương tác (`bookings`, `reviews`, `direct_chats`, `notifications`, `reports`), Nhóm AI (`chat_histories`, `api_limits`, `system_settings`, `system_secrets`), Nhóm gói VIP (`package_plans`, `package_orders`, `payment_transactions`, `room_promotions`).
- **Điểm nhấn:** Nhấn mạnh Firestore không có khóa ngoại tự động nên em dùng `WriteBatch` + Cloud Function `onRoomDeletedCleanup` để dọn dữ liệu mồ côi, và tách `system_secrets` để khóa đọc từ Client.

### Phần 5: Demo trực tiếp các chức năng chính (4 phút)
- **Màn hình mở:** `https://phongtro-ai.web.app` (mở sẵn tab trình duyệt).
- **Thao tác thực tế:**
  1. Ở trạng thái **Guest**: Bấm thử vào **Phòng trọ theo địa điểm** (chọn Hà Nội / TP.HCM / Đà Nẵng) hoặc gõ tìm kiếm → lọc khoảng giá → vào 1 trang kết quả → bấm vào 1 phòng → chỉ bản đồ **Google Maps** và bảng chi phí minh bạch.
  2. Bấm **F5** ngay tại trang Chi tiết phòng (chứng minh không mất trang) → bấm nút **Quay lại** (chứng minh quay về đúng trang tìm kiếm và vị trí cũ).
  3. Bấm **Lưu tin** khi chưa đăng nhập → hiện hộp thoại `AuthGuard` → Đăng nhập tài khoản User mẫu → hệ thống tự quay lại đúng phòng đó.
  4. Thực hiện nhanh **Đặt lịch xem phòng** hoặc **Chat 1-1** (mở 2 tab hoặc chỉ tin nhắn realtime + emoji).

### Phần 6: Demo Chatbot AI Gemini (2.5 phút)
- **Màn hình mở:** Bấm nút **Trợ lý Trọ Tốt** ở góc dưới phải Trang chủ / Tìm kiếm.
- **Thao tác thực tế:**
  1. Hỏi câu tìm phòng tự nhiên: *"Tìm phòng gần ĐH Thủy Lợi dưới 3.5 triệu có điều hòa"*. Chỉ ra: AI hiểu ĐH Thủy Lợi thuộc Đống Đa, trả lời định dạng đẹp và gắn thẻ phòng thật từ Firestore bấm vào được.
  2. Hỏi câu FAQ chi phí: *"Họ thu 100k tiền nước hàng tháng có ổn không?"*. Chỉ ra: AI tư vấn hợp lý và **không gợi ý nhầm phòng giá 100k**.
- **Điểm nhấn:** Nói rõ đây là mô hình truy xuất Top 5 phòng từ Firestore rồi mới đưa vào Prompt để chống bịa mã phòng, giới hạn 50 lượt/ngày qua Transaction.

### Phần 7: Demo Gói VIP (MoMo Sandbox) & Admin Dashboard (2.5 phút)
- **Màn hình mở:** Trang `/packages` và `/admin`.
- **Thao tác thực tế:**
  1. Mở **Gói VIP** → chọn Gói Vàng (69k/30 ngày) → chọn 1 phòng → bấm Thanh toán → giới thiệu luồng ký HMAC-SHA256 sang MoMo Sandbox & cập nhật realtime khi xác nhận. *(Nêu rõ đây là môi trường Sandbox mô phỏng)*.
  2. Đăng nhập tài khoản **Admin** vào `/admin`: lướt nhanh 7 tab (Tổng quan số liệu thật Firestore, Duyệt phòng, Quản lý User khóa/mở khóa, Tab **Báo cáo vi phạm** chỉ phần xem thông tin 2 bên & nút gửi thông báo riêng, Tab Cấu hình AI, Tab Doanh thu VIP).

### Phần 8: Kết luận & Hướng phát triển (1.5 phút)
- **Màn hình mở:** Slide Kết luận & Hướng phát triển.
- **Nội dung nói:** Tóm tắt kết quả (`100/100` test cases pass, `0` lỗi analyze, Web live + Android APK CI/CD). Thừa nhận trung thực 3 giới hạn (lưu ảnh Base64, lọc client-side, MoMo Sandbox) và nêu hướng phát triển (Cloud Storage, Algolia/Typesense, FCM Push, MoMo Production).
- **Kết thúc:** *"Phần trình bày của em xin phép kết thúc tại đây. Em rất mong nhận được những ý kiến đóng góp và câu hỏi phản biện từ quý thầy cô ạ."*

---

# CHƯƠNG 11. DANH SÁCH FILE CODE CẦN THUỘC

| STT | Đường dẫn file | Chức năng chính | Phần cần hiểu sâu | Mức độ quan trọng |
|---:|---|---|---|---|
| 1 | `lib/main.dart` | Điểm vào app, Theme, `TextScaler`, Router (`_buildInitialRoutes`, `_generateRoute`) | Cách xử lý F5 giữ URL & Deep Link | **Bắt buộc phải hiểu** |
| 2 | `firestore.rules` | Bảo mật & phân quyền toàn bộ 16 collection trên Server | `isAdmin()`, `isNotBlocked()`, rules của `rooms`, `users`, `system_secrets`, `package_orders` | **Bắt buộc phải hiểu** |
| 3 | `lib/data/rag_chat_service.dart` | Lõi Chatbot AI 3 bước (Intent -> Top 5 -> Prompt + Offline Fallback) | `extractIntent`, `rankRoomsForIntent`, `executeRagChat`, lọc `[ROOM_ID: ...]` | **Bắt buộc phải hiểu** |
| 4 | `lib/data/room_service.dart` | CRUD phòng, Cache 30s, `favorites`, `bookings` | `getRooms` cache, `updateRoom` bảo vệ field VIP, `deleteRoom` batch, `createBooking` | **Bắt buộc phải hiểu** |
| 5 | `lib/domain/models/room_search_criteria.dart` | Danh mục 15 tỉnh thành + Bộ lọc & sắp xếp phòng | `VietnamAreaCatalog`, `filterAndSort`, sắp xếp `effectivePriority` | **Bắt buộc phải hiểu** |
| 6 | `backend-shared/momo_crypto.ts` & `firestore_ops.ts` | Ký/xác minh HMAC-SHA256 MoMo & kích hoạt/hết hạn gói VIP | `verifyMoMoSignature` (`timingSafeEqual`), `activatePromotionForOrder`, `sweepExpiredPromotions` | **Bắt buộc phải hiểu** |
| 7 | `functions/src/index.ts` | Cloud Functions Triggers, Cron 6h, HTTP Endpoints, `/deleteUserAccount` | `onReportCreatedAutoModerate` (>=5 report), `onRoomDeletedCleanup`, `checkExpiredPromotions` | **Bắt buộc phải hiểu** |
| 8 | `lib/data/ai_service.dart` & `ai_rate_limit_service.dart` | Điều phối Chatbot & đếm quota 50 câu/ngày bằng Transaction | `runTransaction` trong `checkAndIncrement`, luồng gọi `/aiChatProxy` | **Nên hiểu** |
| 9 | `lib/data/auth_service.dart` & `lib/core/guards/admin_guard.dart` | Đăng ký/Đăng nhập, chặn user `blocked`, bảo vệ route `/admin` | Check `status == 'blocked'`, 2 tầng `StreamBuilder` trong `AdminGuard` | **Nên hiểu** |
| 10 | `lib/core/navigation/app_route_codec.dart` & `web_session_storage_web.dart` | Mã hóa URL `/search?...`, lưu scroll/page vào `sessionStorage`, `sanitizeReturnTo` | Cách lưu snapshot theo URL và chống Open Redirect | **Nên hiểu** |
| 11 | `payment-server/src/server.ts` | Server Express trên Render cho AI Proxy, MoMo Sandbox & Cron | `/createMoMoPayment`, `/momoIpnWebhook`, `/momoSandboxCheckout`, `/aiChatProxy` | **Nên hiểu** |
| 12 | `lib/data/direct_chat_service.dart` | Chat 1-1 realtime `direct_chats` & subcollection `messages` | ID `{roomId}_{tenant}_{owner}`, `WriteBatch` + `FieldValue.increment(1)` | **Nên hiểu** |
| 13 | `lib/data/package_service.dart` & `payment_processing_screen.dart` | Tạo đơn MoMo từ client, stream realtime kết quả thanh toán | `streamOrder(orderId)`, nút kiểm tra thủ công `/checkPaymentStatus` | **Nên hiểu** |
| 14 | `lib/data/admin_service.dart` & `admin_reports_tab.dart` | Thống kê Admin `.count()`, khóa user ẩn phòng, xử lý báo cáo | `toggleUserBlock`, `saveAiKnowledge` tách `system_secrets` | **Nên hiểu** |
| 15 | `backend-shared/gemini_proxy.ts` | Lấy `GEMINI_API_KEY` bảo mật & gọi REST API Gemini có fallback model | `getServerGeminiApiKey`, `callGeminiRestWithFallback` | **Nên hiểu** |
| 16 | `lib/presentation/room/room_detail_screen.dart` & `search_results_screen.dart` | Giao diện chi tiết phòng 2 cột & tìm kiếm phân trang/khôi phục cuộn | Tải phòng theo `roomId` khi F5, khôi phục `ScrollController` | **Chỉ cần biết vị trí** |
| 17 | `lib/presentation/widgets/app_image.dart` & `room_google_map_card.dart` | Cache ảnh Base64 (LRU) & nhúng/mở Google Maps | `_Base64MemoryCache`, `buildFullAddress` | **Chỉ cần biết vị trí** |
| 18 | `.github/workflows/ci_cd.yml` & `firebase.json` | Tự động test, build APK và deploy Web Hosting | 5 jobs CI/CD và rule `rewrites` SPA | **Chỉ cần biết vị trí** |

### Giải thích tác động khi sửa các file cốt lõi
- Nếu sửa **`lib/domain/models/room.dart`:** Ảnh hưởng đến gần như toàn bộ app (`RoomService`, `HomeTab`, `SearchResultsScreen`, `RoomDetailScreen`, `CreateRoomScreen`, `AdminRoomsTab`, `RagChatService`).
- Nếu sửa **`firestore.rules`:** Có thể làm toàn bộ thao tác đọc/ghi trên Web và Mobile bị `PERMISSION_DENIED` nếu viết sai điều kiện, và phải nhớ chạy `firebase deploy --only firestore:rules` mới có hiệu lực trên server.
- Nếu sửa **`lib/core/navigation/app_route_codec.dart`:** Ảnh hưởng đến điều hướng `/search`, `/room-detail`, F5 reload và `test/navigation_restoration_test.dart`.
- Nếu sửa **`backend-shared/*`:** Ảnh hưởng đồng thời cả `functions/` và `payment-server/`, bắt buộc chạy `npm run build` ở cả hai thư mục để kiểm tra.

---

# CHƯƠNG 12. BẢNG THUẬT NGỮ CHUYÊN NGÀNH

| Thuật ngữ | Định nghĩa dễ hiểu | Ví dụ minh họa / Liên hệ trực tiếp TroTot |
|---|---|---|
| **Flutter** | Framework UI mã nguồn mở của Google giúp viết 1 bộ code chạy trên nhiều nền tảng | Toàn bộ giao diện Web và Android của TroTot viết bằng Flutter |
| **Dart** | Ngôn ngữ lập trình hướng đối tượng, tối ưu UI và bất đồng bộ do Google phát triển | Toàn bộ thư mục `lib/` viết bằng Dart 3.13 |
| **Widget** | Thành phần giao diện cơ bản nhất trong Flutter (nút, chữ, khung, cả màn hình) | `RoomCard`, `DesktopHeader`, `LocationBentoSection` đều là Widget |
| **State Management** | Cách lưu và cập nhật dữ liệu làm giao diện tự vẽ lại khi trạng thái thay đổi | TroTot dùng `StatefulWidget`, `StreamBuilder` và Static Cache trong Service |
| **Routing** | Cơ chế điều hướng chuyển qua lại giữa các màn hình theo đường dẫn | `_generateRoute` trong `lib/main.dart` xử lý `/home`, `/search`, `/room-detail/:id` |
| **API** | Giao diện lập trình cho phép các phần mềm giao tiếp với nhau qua hàm hoặc mạng | `RoomService` cung cấp hàm API nội bộ; Backend mở HTTP API |
| **REST API** | Kiểu API web dùng HTTP (`GET`, `POST`) trao đổi dữ liệu JSON | `/aiChatProxy`, `/createMoMoPayment`, `/checkPaymentStatus` |
| **JSON** | Định dạng văn bản nhẹ lưu dữ liệu dạng cặp khóa–giá trị (`{"key": "value"}`) | Payload gửi lên Gemini/MoMo và lưu trong `sessionStorage` |
| **Firebase** | Nền tảng BaaS của Google cung cấp Auth, DB, Hosting, Functions | Project `phongtro-ai` là xương sống backend của TroTot |
| **Authentication** | Xác thực danh tính ("Bạn là ai?") bằng email/mật khẩu hoặc token | `FirebaseAuth.instance.signInWithEmailAndPassword` |
| **Authorization** | Phân quyền truy cập ("Bạn được làm gì?") theo vai trò | `AdminGuard` và `firestore.rules` kiểm tra `role == 'admin'` / `ownerId` |
| **Firestore** | Cơ sở dữ liệu NoSQL đám mây thời gian thực của Firebase | Lưu 16 collection của TroTot (`rooms`, `users`, `bookings`...) |
| **NoSQL** | Hệ quản trị CSDL không dùng bảng/JOIN cứng như SQL, phù hợp mở rộng ngang | Cloud Firestore lưu dữ liệu dạng Document giống JSON |
| **Collection** | Tập hợp nhiều Document (tương đương 1 Bảng trong SQL) | Collection `rooms`, `users`, `bookings` |
| **Document** | Một bản ghi dữ liệu trong Collection (tương đương 1 Hàng trong SQL) | Một phòng trọ cụ thể `rooms/room_real_001` |
| **UID** | Mã định danh duy nhất mà Firebase Auth cấp cho mỗi tài khoản | Dùng làm ID của `users/{uid}` và `ownerId` trong `rooms` |
| **Query** | Câu lệnh truy vấn lấy dữ liệu theo điều kiện lọc hoặc sắp xếp | `bookings.where('ownerId', isEqualTo: uid)` |
| **Index** | Cấu trúc chỉ mục giúp tăng tốc câu truy vấn có nhiều điều kiện/sắp xếp | 10 Composite Indexes khai báo trong `firestore.indexes.json` |
| **Transaction** | Nhóm thao tác đọc–ghi nguyên tử, tự chạy lại nếu có xung đột đồng thời | `AiRateLimitService` dùng `runTransaction` tăng bộ đếm 50 lượt/ngày |
| **Batch Write** | Thực hiện nhiều lệnh ghi/xóa cùng lúc: hoặc thành công hết, hoặc hủy hết | `DirectChatService.sendMessage` ghi tin nhắn + tăng `unreadCounts` |
| **Cloud Functions** | Code chạy tự động trên máy chủ đám mây khi có sự kiện hoặc HTTP request | `onReportCreatedAutoModerate` tự ẩn phòng khi đủ 5 báo cáo |
| **LLM** | Mô hình ngôn ngữ lớn được huấn luyện hiểu và sinh văn bản tự nhiên | Google Gemini là LLM đứng sau Trợ lý Trọ Tốt |
| **Gemini** | Dòng mô hình AI đa phương thức của Google | TroTot dùng model `gemini-flash-latest` qua REST API |
| **Prompt Engineering** | Kỹ thuật thiết kế câu lệnh đầu vào giúp AI trả lời đúng định dạng và ít sai | `RagChatService` ép AI chỉ dùng 5 phòng cấp sẵn và gắn `[ROOM_ID: ...]` |
| **Token** | Đơn vị tách văn bản mà AI dùng để đọc/tính chi phí và giới hạn độ dài | Giới hạn Top 5 phòng (~620 tokens) giúp tiết kiệm 96% token |
| **Context Window** | Dung lượng bộ nhớ tối đa (tính bằng token) AI đọc được trong 1 lượt gọi | Chỉ đưa 6 tin lịch sử gần nhất + 5 phòng để không tràn ngữ cảnh |
| **RAG** | Kỹ thuật truy xuất dữ liệu thật ngoài đưa vào Prompt để AI không bịa | `RagChatService` thực hiện 3 bước: Intent → Top 5 Firestore → Prompt |
| **Embedding** | Chuyển văn bản thành mảng số (vector) để so sánh ngữ nghĩa | *Kiến thức mở rộng:* **Chưa triển khai** trong TroTot |
| **Vector Search** | Tìm kiếm dữ liệu gần nghĩa nhất bằng khoảng cách vector | *Kiến thức mở rộng:* **Chưa triển khai** trong TroTot |
| **Callback** | Cơ chế hệ thống ngoài gọi ngược lại báo kết quả sau khi xử lý xong | Redirect URL hoặc IPN gọi về khi người dùng thanh toán MoMo xong |
| **Sandbox** | Môi trường thử nghiệm an toàn mô phỏng hệ thống thật, không tốn tiền thật | Cổng `test-payment.momo.vn` và `/momoSandboxCheckout` |
| **Webhook** | Địa chỉ URL trên server chờ hệ thống khác tự động đẩy thông báo sự kiện tới | `POST /momoIpnWebhook` nhận kết quả từ máy chủ MoMo |
| **Deep Link** | Đường dẫn URL mở thẳng vào một màn hình/nội dung cụ thể bên trong ứng dụng | `/#/room-detail/room_1`, `/#/search?province=Đà+Nẵng` |
| **CI/CD** | Quy trình tự động kiểm tra code, build và triển khai mỗi khi push code | `.github/workflows/ci_cd.yml` chạy test, build APK & deploy Web |
| **Deploy** | Đưa mã nguồn đã biên dịch lên máy chủ thật cho người dùng truy cập | `firebase deploy --only hosting` đưa Web lên `phongtro-ai.web.app` |
| **Git** | Hệ thống quản lý phiên bản mã nguồn phân tán | Lưu lịch sử commit của dự án tại nhánh `main` trên GitHub |
| **Repository** | Kho chứa mã nguồn (hoặc tầng truy xuất dữ liệu trong lập trình) | Kho GitHub `room_finder_app`; tầng dữ liệu TroTot gộp vào `Service` |
| **Service** | Lớp đóng gói logic gọi API/Database tách khỏi giao diện | `RoomService`, `AuthService`, `AiService`, `PackageService` |
| **Model** | Lớp biểu diễn cấu trúc một đối tượng dữ liệu trong code | 14 lớp trong `lib/domain/models/` (`Room`, `AppUser`, `Booking`...) |
| **CRUD** | 4 thao tác dữ liệu cơ bản: Create (Tạo), Read (Đọc), Update (Sửa), Delete (Xóa) | Tạo, xem, sửa, xóa tin phòng trọ trong `RoomService` |

---

# CHƯƠNG 13. NHỮNG ĐIỂM YẾU CẦN CHUẨN BỊ TRƯỚC KHI BẢO VỆ

| STT | Vấn đề / Điểm yếu thực tế | Mức độ | Vì sao là điểm yếu? | Cách khắc phục (nếu còn thời gian) | Cách trả lời trung thực trước hội đồng |
|---:|---|---|---|---|---|
| 1 | **Tìm kiếm & Lọc thực hiện ở Client-side (`filterAndSort`)** | **Cao** | `RoomService.getRooms()` tải danh sách phòng về RAM rồi mới lọc. Nếu có hàng trăm nghìn phòng sẽ chậm và tốn lượt đọc Firestore. | Lọc sơ bộ `status == 'available'` + `province` + `limit` trên Firestore, hoặc tích hợp Algolia/Typesense. | *"Vì Firestore không hỗ trợ tìm chuỗi con và lọc nhiều bất đẳng thức đồng thời, với quy mô ~1.500 phòng đồ án em dùng cache 30s + lọc client để hỗ trợ đủ 8 bộ lọc; khi mở rộng thương mại sẽ gắn Algolia hoặc Typesense."* |
| 2 | **Lưu ảnh Base64 trong Firestore thay vì Cloud Storage** | **Cao** | Gần chạm giới hạn 1 MiB/document, làm nặng băng thông khi tải danh sách phòng. | Upload file lên Firebase Storage và chỉ lưu URL chuỗi ngắn trong Firestore `rooms.images`. | *"Do dùng gói Firebase Spark miễn phí chưa bật Storage (yêu cầu Blaze), em nén ảnh và cache LRU ở client để chạy mượt mà, đồng thời thiết kế sẵn mảng `images` dạng String nên chuyển sang Storage URL không phải sửa cấu trúc UI."* |
| 3 | **Trùng lặp báo cáo từ 1 user (Auto-moderation)** | **Trung bình** | Collection `reports` dùng Auto-ID nên 1 tài khoản có thể gửi 5 lần để tự ẩn tin đối thủ. | Đổi Document ID của `reports` thành `{reporterId}_{roomId}` hoặc đếm `Set<reporterId>` trong `onReportCreatedAutoModerate`. | *"Em ghi nhận đây là điểm cần siết chặt; chỉ cần đổi sang khóa tổ hợp `{reporterId}_{roomId}` tương tự cách em đã làm cho `favorites` và `direct_chats` là xử lý triệt để."* |
| 4 | **Chatbot RAG dùng lọc cấu trúc, chưa có Vector Search & bộ lọc địa phương chủ yếu ở Hà Nội** | **Trung bình** | Câu hỏi ngữ nghĩa trừu tượng hoặc tên quận tỉnh mới ngoài Hà Nội ở bước local parser 0ms sẽ ít chính xác hơn, phải nhờ LLM fallback. | Mở rộng từ điển tỉnh/thành vào `_extractIntentFallback`, hoặc bổ sung Vector Embedding cho mô tả phòng. | *"Hệ thống hiện dùng Structured Hybrid RAG (truy xuất Top 5 phòng Firestore theo điểm đa tiêu chí). Em đã mở rộng bộ lọc UI ra 15 tỉnh thành, còn bộ parser nhanh 0ms của AI sẽ tiếp tục bổ sung thêm từ khóa các tỉnh mới."* |
| 5 | **Thanh toán mới ở mức MoMo Sandbox + trang fallback nội bộ** | **Trung bình** | Chưa giao dịch tiền thật, không chứng minh được khả năng đối soát ngân hàng thương mại. | Đăng ký tài khoản doanh nghiệp MoMo và cấu hình `MOMO_ENV=production`. | *"Đây là phần mô phỏng phục vụ đồ án sinh viên; toàn bộ cơ chế ký HMAC-SHA256, đối soát IPN và Idempotency đã viết theo chuẩn MoMo v2 để sẵn sàng cắm key Production."* |
| 6 | **Thư viện `google_sign_in` & `google_generative_ai` thừa trong `pubspec.yaml`** | **Thấp** | Dễ bị giảng viên mở `pubspec.yaml` hỏi *"Google Sign-In đâu?"* hoặc *"Sao gọi Gemini trực tiếp ở client?"*. | Tích hợp nút Google Sign-In vào `LoginScreen` hoặc xóa 2 dòng package chưa dùng khỏi `pubspec.yaml`. | *"Ban đầu em định thử nghiệm 2 package này ở client, sau đó em chuẩn hóa dùng Email/Password chặt chẽ và đưa Gemini qua Backend Proxy để giấu API Key, chưa kịp gỡ khai báo khỏi `pubspec.yaml`."* |
| 7 | **Chưa có Push Notification (FCM) khi tắt app & chưa có test Emulator cho `firestore.rules`** | **Trung bình** | Khi khóa màn hình điện thoại không nhận được thông báo đẩy; Security Rules chưa chạy test tự động trong CI. | Thêm `firebase_messaging` và bộ `@firebase/rules-unit-testing`. | *"Hiện thông báo hoạt động realtime khi mở Web/App; Security Rules đã được kiểm thử thực tế trên Firebase Project và sẽ là hạng mục em ưu tiên bổ sung test tự động trong giai đoạn tiếp theo."* |
| 8 | **Cold start của Render Free Tier** | **Thấp** | Sau 15 phút không có người dùng, request đầu tiên tới AI hoặc MoMo có thể chậm 20–40 giây. | Chuyển backend Express lên gói trả phí hoặc dùng 100% Cloud Functions Blaze. | *"Em đã viết `BackendWarmupService` ping `/health` mỗi 12 phút và có cơ chế Offline Fallback cho Chatbot để giảm tối đa ảnh hưởng khi demo."* |
