

| ![logo][image1] |  TRƯỜNG ĐẠI HỌC THUỶ LỢI KHOA CÔNG NGHỆ THÔNG TIN  BẢN TÓM TẮT ĐỀ CƯƠNG ĐỒ ÁN TỐT NGHIỆP  |
| :---- | ----- |

**Tên đề tài dự kiến:** Xây dựng ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng   
*Sinh viên thực hiện*:	Trần Đức Cơ  
*Lớp*:	64HTTT2  
*Mã sinh viên:* 2251161959  
*Số điện thoại: 0703672162*  
*Email:*	 2251161959@e.tlu.edu.vn  
*Giáo viên hướng dẫn*: TS. Đỗ Oanh Cường               Email: cuongdo@tlu.edu.vn   

**TÓM TẮT ĐỀ TÀI**  
Trong bối cảnh nhu cầu tìm kiếm và thuê phòng trọ tại các thành phố lớn ngày càng tăng, người đi thuê thường mất nhiều thời gian để lọc và tìm kiếm các căn phòng phù hợp với ngân sách, vị trí và tiện ích mong muốn. Đề tài tập trung phát triển ứng dụng tìm kiếm và cho thuê phòng trọ đa nền tảng (Flutter Web & Android) mang tên **Trọ Tốt** bằng cách tận dụng kiến trúc Serverless (Firebase) kết hợp Backend Node.js/TypeScript Proxy (triển khai trên Render Free Tier song song mã nguồn Firebase Cloud Functions v2) và nền tảng trí tuệ nhân tạo có sẵn (Google Gemini API).  
Toàn bộ phần xác thực, lưu trữ dữ liệu và kiểm soát truy cập được xử lý qua Firebase Authentication, Cloud Firestore kèm Firestore Security Rules, và Backend Server (xử lý Proxy Gemini API, thanh toán MoMo v2 Sandbox, tự động kiểm duyệt báo cáo và cập nhật thống kê đánh giá). Điểm nhấn kỹ thuật của đồ án là việc tích hợp **Chatbot AI theo kiến trúc RAG 3 bước** (Intent Extraction → Top-K Retrieval → Context Injection) và **hệ thống 3 gói đăng tin VIP thanh toán qua cổng MoMo v2 AIO Gateway (Sandbox)** cùng **Admin Dashboard 7 phân hệ** và **Auto-moderation Pipeline**. Quá trình kiểm thử, build Android APK và Flutter Web được tự động hóa bằng GitHub Actions CI/CD và triển khai trực tiếp trên Firebase Hosting.

**CÁC MỤC TIÊU CHÍNH**

1. **Phân tích và thiết kế hệ thống**   
- Xây dựng các biểu đồ UML (Use Case, Activity, Sequence) để làm rõ luồng tương tác giữa Khách vãng lai (Guest), Người thuê, Chủ trọ, Quản trị viên và Chatbot AI.  
2. **Xây dựng ứng dụng đa nền tảng (Flutter Web & Android)**  
- Xây dựng giao diện người dùng (UI/UX) cho các tính năng cốt lõi: Duyệt phòng ở chế độ Khách (Guest Mode + `AuthGuard`), Tìm kiếm & Lọc đa tiêu chí tại Hà Nội và dữ liệu mô phỏng tại 15 tỉnh/TP, điều hướng URL-based routing khôi phục trạng thái (F5/Back), Lưu yêu thích, Đặt lịch xem phòng, Chat trực tiếp 1-1 Người thuê ↔ Chủ trọ, Đánh giá phòng trọ, Báo cáo vi phạm, Đăng tin VIP và Giao diện Chatbot AI.  
3. **Quản lý dữ liệu, Bảo mật và Backend (Firebase + Node.js/TypeScript Server)**  
- Sử dụng Firebase Authentication (Email/Password, Quên mật khẩu, Phân quyền User/Admin) kết hợp Guest Mode.  
- Sử dụng Cloud Firestore làm cơ sở dữ liệu thời gian thực cùng Firestore Security Rules (497 dòng) phân quyền chặt chẽ theo chủ sở hữu dữ liệu và vai trò Admin.  
- Xây dựng Backend Node.js/TypeScript (triển khai trực tiếp trên Render Payment/AI Proxy Server song song mã nguồn Firebase Cloud Functions v2 sẵn sàng cho gói Blaze) để hạn chế lộ lọt `GEMINI_API_KEY`, xử lý chữ ký HMAC-SHA256 + IPN Webhook MoMo v2 Sandbox, tính toán `averageRating`/`totalReviews` và tự động ẩn tin đăng khi đủ 5 báo cáo chờ xử lý từ 5 tài khoản duy nhất (Auto-moderation).  
4. **Tích hợp Chatbot AI (Google Gemini API + RAG Framework)**  
- Sử dụng Google Gemini API thông qua Backend Proxy (hỗ trợ model fallback và kiểm soát rate limit 50 lượt/ngày/user) kết hợp System Prompt và dữ liệu phòng thực tế từ Firestore để gợi ý phòng kèm thẻ `ROOM_ID`, đồng thời có cơ chế phản hồi dự phòng cục bộ khi Backend Proxy/Gemini API gặp sự cố.  
5. **Xây dựng Admin Dashboard 7 phân hệ & Triển khai tự động (GitHub CI/CD)**  
- Hoàn thiện trang quản trị 7 phân hệ (Tổng quan, Quản lý tin đăng, Người dùng, Báo cáo vi phạm, Gửi thông báo, Trợ lý AI & Tri thức, Gói VIP & Doanh thu).  
- Tự động hóa quy trình `flutter analyze`, `flutter test`, build Android APK / Flutter Web bằng GitHub Actions.

**NỘI DUNG CHÍNH**

1. **Nghiên cứu cơ sở lý thuyết**  
- Kiến trúc Đa nền tảng: Nghiên cứu framework Flutter và ngôn ngữ Dart, thiết kế giao diện responsive cho cả Mobile và Desktop Web.  
- Kiến trúc Serverless & Backend Proxy: Nghiên cứu Firebase (Authentication, Cloud Firestore, Firestore Security Rules, Hosting, Cloud Functions v2) kết hợp Node.js/TypeScript Express Server trên Render (giải pháp miễn phí thay thế Firebase Blaze cho các endpoint HTTP như Proxy AI và MoMo Webhook).  
- Trí tuệ nhân tạo (AI): Nghiên cứu LLM (Google Gemini), Prompt Engineering, kỹ thuật RAG 3 bước và Rate Limiting.  
- Thanh toán trực tuyến: Nghiên cứu quy trình tạo đơn hàng, chữ ký điện tử HMAC-SHA256 và đối soát IPN Webhook theo chuẩn MoMo Payment Gateway v2 (Sandbox).  
- DevOps: Nghiên cứu quy trình tích hợp và triển khai liên tục (CI/CD) sử dụng GitHub Actions.  
2. **Phân tích và thiết kế hệ thống**  
- Xác định yêu cầu hệ thống: Phân tích quy trình nghiệp vụ cho 4 nhóm đối tượng: Khách (Guest), Người thuê, Chủ nhà và Quản trị viên (Admin).  
- Thiết kế cơ sở dữ liệu (NoSQL): Xây dựng cấu trúc trên Cloud Firestore với các Collections: `users`, `rooms`, `favorites`, `bookings`, `reviews`, `reports`, `notifications`, `chat_histories` (và subcollection `messages`), `direct_chats` (và subcollection `messages`), `api_limits`, `system_settings`, `system_secrets`, `package_plans`, `package_orders`, `payment_transactions`, `room_promotions`.  
- Thiết kế kiến trúc tổng thể: Luồng dữ liệu giữa Flutter App (Web/Mobile) ↔ Firebase (Auth, Firestore) ↔ Backend Server (Render / Cloud Functions) ↔ Gemini API & MoMo Sandbox API.  
- Xây dựng biểu đồ UML: Đặc tả qua sơ đồ Use Case, Activity Diagram (đăng tin, đặt lịch, thanh toán VIP, chat AI) và Sequence Diagram.  
3. **Xây dựng các module nghiệp vụ chính trên ứng dụng**  
- Module Tài khoản & Chế độ Khách (Firebase Auth + `AuthGuard`): Đăng ký, đăng nhập Email/Password, quên mật khẩu, phân quyền User/Admin; cho phép Khách duyệt danh sách và chi tiết phòng nhưng yêu cầu đăng nhập khi đặt lịch, lưu yêu thích, đánh giá, báo cáo hoặc chat AI. *(Ghi chú phạm vi: Google Sign-In chưa triển khai trong bản hiện tại do tập trung hoàn thiện luồng Email/Password và Guest Mode, được đề xuất là hướng mở rộng).*  
- Module Quản lý tin đăng & Ảnh phòng (Chủ nhà): Thêm/sửa/xóa phòng trọ, quy trình kiểm duyệt (`pending_approval` → `available`/`rejected`/`hidden`). *(Giải trình kỹ thuật về lưu trữ ảnh: Do hệ thống vận hành trên gói Firebase Spark miễn phí không kích hoạt Firebase Cloud Storage trả phí theo gói Blaze, ảnh phòng được nén phía client và mã hóa Base64 hoặc lưu URL HTTPS trực tiếp trong Firestore; thiết kế kiểm soát chặt số lượng/kích thước ảnh nhằm bảo đảm tuân thủ giới hạn 1 MiB/document của Cloud Firestore và định hướng nâng cấp sang Firebase Storage/Cloudinary ở giai đoạn thương mại).*  
- Module Tìm kiếm thông minh, Lọc khu vực (15 tỉnh/TP) & Đặt lịch (Người thuê): Tìm kiếm tiếng Việt có/không dấu, nhận diện từ viết tắt ngữ cảnh, chuẩn hóa giá thuê nghiêm ngặt (`<`, `<=`, `>`, `>=`), tìm kiếm gần đúng (Levenshtein), gợi ý cục bộ (debounce 200ms) kèm lịch sử tìm kiếm và lọc nâng cao (giá, diện tích, loại phòng, tiện ích) theo phân cấp Tỉnh/TP – Quận/Huyện – Phường/Xã (trọng tâm Hà Nội kèm ánh xạ các trường đại học lớn và dữ liệu mô phỏng tại 15 tỉnh/TP), hỗ trợ URL-based routing giữ bộ lọc/vị trí cuộn qua F5/Back và bản đồ trực quan Google Maps (`RoomGoogleMapCard`).  
- Module Đánh giá, Tố cáo vi phạm & Thông báo: Đánh giá sao/bình luận có cập nhật `averageRating`/`totalReviews` phía server; tố cáo vi phạm kích hoạt Auto-moderation ẩn tin sau 5 báo cáo chờ xử lý từ 5 tài khoản duy nhất; thông báo thời gian thực theo từng người dùng và broadcast từ Admin.  
- Module Chat trực tiếp 1-1 (Người thuê ↔ Chủ trọ): Triển khai `DirectChatService` trên collection `direct_chats` và subcollection `messages` với giao diện responsive (`ChatListScreen` split-view 2 cột trên Web Desktop và danh sách trên Mobile, `ChatDetailScreen` ghim thông tin phòng trọ + gợi ý câu hỏi nhanh), đếm tin nhắn chưa đọc (`unreadCounts`) theo thời gian thực kèm Firestore Security Rules chỉ cho phép 2 thành viên tham gia đọc/nhắn.  
- Module Gói VIP & Thanh toán MoMo Sandbox: 3 gói **Đồng (15.000đ / 7 ngày)**, **Bạc (39.000đ / 15 ngày)**, **Vàng (69.000đ / 30 ngày)** sắp xếp ưu tiên hiển thị tin; thanh toán qua MoMo v2 Sandbox (kèm nhánh Sandbox Checkout mô phỏng nội bộ phục vụ kiểm thử UAT) với chữ ký HMAC-SHA256, IPN Webhook và đối soát `checkPaymentStatus` phía server.  
- Module Quản trị viên (Admin Dashboard 7 tab): Tổng quan thống kê, Kiểm duyệt phòng trọ, Quản lý người dùng (khóa/mở khóa, phân quyền), Xử lý báo cáo vi phạm, Gửi thông báo, Giám sát & cấu hình tri thức Chatbot AI, Quản lý Gói VIP & Doanh thu.  
4. **Xây dựng và Tích hợp Chatbot AI Tư vấn (Google Gemini API qua Server Proxy)**  
- Thiết lập Backend AI Proxy (`/aiChatProxy`, `/testGeminiConnection`, `/admin/aiKeyStatus`): Toàn bộ lệnh gọi Google Gemini API thực hiện ở backend với `GEMINI_API_KEY` lưu tại biến môi trường Server / collection bảo mật `system_secrets` (client bị chặn đọc tuyệt đối qua Firestore Rules).  
- Xây dựng System Prompt & RAG 3 bước: Trích xuất tiêu chí (`UserSearchIntent`) cục bộ theo bộ quy tắc (không gọi LLM ở bước rõ ý định, có LLM fallback cho câu mơ hồ) → Truy vấn và chấm điểm Top 5 phòng khả dụng từ Firestore → Inject ngữ cảnh phòng & FAQ vào Gemini để sinh câu trả lời kèm mã `[ROOM_ID: ...]`. Áp dụng Rate Limit 50 lượt/ngày/user và cơ chế Offline Fallback.  
5. **Triển khai tự động hóa (GitHub CI/CD & Hosting)**  
- Cấu hình GitHub Actions (`.github/workflows/ci_cd.yml`): Tự động chạy `flutter analyze`, `flutter test`, build Flutter Web và Android APK khi push/pull request.  
- Triển khai Web trực tiếp trên Firebase Hosting (`https://phongtro-ai.web.app`) và Payment/AI Proxy Server trên Render.  
6. **Kiểm thử và hoàn thiện**

   **\-**	Thực hiện kiểm thử unit/widget/HTTP integration/E2E test (198 test cases trên 26 tệp trong `test/`) cho tìm kiếm thông minh `SmartSearchUtils` (không dấu, viết tắt, giá chặt, Fuzzy Levenshtein, lịch sử/gợi ý), domain models, validator đầu vào, toàn vẹn quan hệ 16 collection Firestore, điều hướng URL-based & khôi phục trạng thái qua F5/Back/Forward, lọc địa lý toàn quốc, trang tìm kiếm `/search` & chi tiết 2 cột, đăng tin 2 cột xem trước trực tiếp & chọn Phường/Xã, bảng gói VIP, Chat 1-1 `direct_chats`, HTTP Proxy & MoMo endpoints (với `MockClient`), `BackendWarmupService`, RAG/intent normalization, lọc cứng ngân sách & đánh giá chống ảo giác, luồng người dùng E2E (`AuthGuard`), widget trang chủ/chi tiết/admin và bản đồ `RoomGoogleMapCard`.

   \- 	Kiểm thử phân quyền Firestore Security Rules (497 dòng), luồng thanh toán MoMo Sandbox, kết nối Gemini API qua Proxy và khả năng đối chiếu mã phòng thực tế từ CSDL.

   \-	Hoàn thiện mã nguồn, tối ưu hóa truy vấn và hoàn thành quyển báo cáo tốt nghiệp.

   **KẾT QUẢ DỰ KIẾN**

1. **Lý thuyết**  
- Nắm được quy trình phân tích, thiết kế và xây dựng hệ thống thông tin cho bài toán quản lý và cho thuê phòng trọ.  
- Hiểu và vận dụng được Flutter/Dart trong xây dựng ứng dụng đa nền tảng (Web & Android).  
- Hiểu mô hình Cloud/Serverless, Firestore Security Rules và giải pháp kết hợp Backend Proxy Node.js/TypeScript nhằm bảo mật API Key và tích hợp cổng thanh toán khi vận hành trên hạ tầng miễn phí.  
- Hiểu nguyên lý Large Language Model (LLM), Prompt Engineering, kỹ thuật RAG 3 bước và cơ chế xác thực chữ ký HMAC-SHA256 trong thanh toán trực tuyến.  
2. **Thực nghiệm**  
- Xây dựng hoàn chỉnh ứng dụng cho thuê phòng trọ Trọ Tốt đa nền tảng (Web trên `https://phongtro-ai.web.app` & Android APK).  
- Hỗ trợ đầy đủ luồng cho Khách vãng lai (Guest), Người thuê (tìm kiếm, lọc, yêu thích, nhắn tin 1-1 với chủ trọ, đặt lịch, đánh giá, báo cáo), Chủ trọ (đăng tin, quản lý lịch hẹn, mua gói VIP MoMo Sandbox) và Quản trị viên (Admin Dashboard 7 phân hệ).  
- Triển khai Chatbot AI tư vấn theo quy trình RAG qua Backend Proxy hạn chế lộ lọt API Key, kiểm soát quota 50 lượt/ngày/user, lọc cứng ngân sách và có cơ chế phản hồi dự phòng cục bộ khi Backend Proxy/Gemini API gặp sự cố.  
- Tự động hóa kiểm thử (`flutter analyze`, 198 ca `flutter test` trên 26 tệp), biên dịch Backend TypeScript và đóng gói APK/Web qua GitHub Actions CI/CD.  
- Hoàn thiện sản phẩm ở mức có thể demo toàn bộ hệ thống từ chế độ Khách → Đăng nhập → Tìm/Lọc phòng → Nhắn tin 1-1, Đặt lịch & Đánh giá → Nâng cấp gói VIP MoMo Sandbox → Quản trị Admin → Tư vấn bằng Chatbot AI.

  **KẾ HOẠCH THỰC HIỆN**

| TT | Thời gian | Nội dung công việc | Kết quả dự kiến đạt được |
| :---: | ----- | ----- | ----- |
| **1** |  Tuần 1 \- 2 | **\-** Khảo sát yêu cầu, thiết kế luồng hệ thống (UML). Thiết lập project Flutter và kết nối Firebase.  | \- Bản đặc tả Use case; Project gốc đã kết nối Firebase Auth. |
| **2** |  Tuần 3 \- 5 | \- Thiết kế 16 collections NoSQL & 497 dòng Firestore Rules; phát triển UI/UX Flutter (Home, Lọc 15 tỉnh/TP, Chi tiết phòng, Đăng tin). | \- Các màn hình cốt lõi; dữ liệu mô phỏng (300 user, 1.500 tin) trên Firestore. |
| **3** |  Tuần 6 \- 8 | \- Xây dựng Backend Proxy Node.js/TypeScript (Render) song song Cloud Functions v2; hoàn thiện CRUD, Chat 1-1, Đặt lịch, VIP MoMo & URL routing. | \- Hoàn thiện đầy đủ luồng đăng tin, tìm kiếm, chat 1-1, đặt lịch và gói VIP. |
| **4** |  Tuần 9 \- 11 | \- Tích hợp Google Gemini API qua Backend Proxy, System Prompt, bộ trích xuất ý định cục bộ và Admin Dashboard 7 phân hệ. | \- Chatbot hiểu ngữ cảnh qua Proxy bảo mật; hoàn thiện Admin Dashboard 7 tab. |
| **5** |  Tuần 12-13 | \- Hoàn thiện RAG 3 bước (truy xuất 40/120 phòng, lọc cứng ngân sách, Top 5 phòng đối chiếu mã ROOM_ID) và quota 50 lượt/ngày. | \- Chatbot gợi ý phòng thực khớp CSDL và có phản hồi dự phòng cục bộ. |
| **6** |  Tuần 14 | \- Thiết lập GitHub Actions CI/CD tự động chạy flutter analyze, flutter test, build Backend/APK và triển khai Firebase Hosting. | \- Pipeline CI/CD tự động chạy xanh toàn bộ job khi push code. |
| **7** |  Tuần 15-16 | \- Thực thi 198 ca kiểm thử tự động (26 tệp), kiểm thử UAT (UAT-01–UAT-05), viết báo cáo đồ án và chuẩn bị kịch bản demo bảo vệ. | \- Hệ thống hoàn thiện (Web/APK), đạt 198/198 test và báo cáo sẵn sàng bảo vệ. |

**TÀI LIỆU THAM KHẢO**  
**\[1\]** Google, Flutter Documentation, 2026\.  
**\[2\]** Google, Firebase Documentation, 2026\.  
**\[3\]** Google, Cloud Firestore Documentation, 2026\.  
**\[4\]** Google, Firebase Authentication Documentation, 2026\.   
**\[5\]** Google, Firebase Cloud Functions Documentation, 2026\.   
**\[6\]** MoMo Developers, MoMo Payment Gateway v2 – All-In-One (AIO) & IPN Specification, 2026\.   
**\[7\]** Google, Gemini API Documentation, 2026\.   
**\[8\]** Z. Li, Z. Wang, W. Wang, K. Hung, H. Xie, and F. L. Wang, “Retrieval-augmented generation for educational application: A systematic survey,” Computers and Education: Artificial Intelligence, vol. 8, 100417, 2025\.  
**\[9\]** W. Zhang, J. Jiang, et al., “Retrieval-Augmented Generation for AI-Generated Content: A Survey,” Data Science and Engineering, 2025\.  
**\[10\]** B. Ni, Z. Liu, L. Wang, et al., “Towards Trustworthy Retrieval Augmented Generation for Large Language Models: A Survey,” 2025\.  
**\[11\]** A. Gan, H. Yu, K. Zhang, et al., “Retrieval Augmented Generation Evaluation in the Era of Large Language Models: A Comprehensive Survey,” 2025\.  
**\[12\]** GitHub, GitHub Actions Documentation, 2026\.

 