# Trọ Tốt – Ứng dụng tìm kiếm và cho thuê phòng trọ tích hợp Chatbot AI

<p align="center">
  <strong>Ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng</strong>
</p>

<p align="center">
  Phiên bản Web triển khai trên Firebase Hosting: <a href="https://phongtro-ai.web.app">https://phongtro-ai.web.app</a>
</p>

---

## 1. Giới thiệu dự án

**Trọ Tốt** là ứng dụng hỗ trợ tìm kiếm và cho thuê phòng trọ đa nền tảng, được phát triển bằng Flutter nhằm cung cấp trải nghiệm thống nhất trên cả Web Desktop và thiết bị di động Android từ cùng một mã nguồn.

Dự án hướng tới việc giải quyết những khó khăn phổ biến trong quá trình tìm kiếm và cho thuê phòng trọ như thông tin phân tán, thiếu công cụ lọc theo khu vực hành chính, thiếu trợ lý tư vấn nhanh và khó quản lý tin đăng, lịch hẹn.

Điểm nổi bật của Trọ Tốt là tích hợp **Chatbot AI Trợ lý Trọ Tốt** sử dụng **Google Gemini API** kết hợp quy trình **RAG 3 bước** (Intent Extraction → Top-K Retrieval → Context Injection), cho phép người dùng tìm kiếm phòng trọ bằng ngôn ngữ tự nhiên với bộ lọc cứng theo khu vực và ngân sách. Hệ thống còn tích hợp chế độ Khách (Guest Mode), điều hướng URL-based khôi phục trạng thái qua F5/Back/Forward, Chat trực tiếp 1-1 thời gian thực, hệ thống 3 gói đăng tin VIP (Đồng – Bạc – Vàng) thanh toán qua MoMo v2 Sandbox và Admin Dashboard gồm 7 phân hệ quản trị.

## 2. Mục tiêu dự án

- Xây dựng ứng dụng tìm kiếm và cho thuê phòng trọ đa nền tảng (Flutter Web & Android).
- Hỗ trợ tìm kiếm, lọc đa tiêu chí toàn quốc (tỉnh/thành phố, quận/huyện, phường/xã, khoảng giá, diện tích, loại phòng, tiện ích) và giữ nguyên trạng thái tìm kiếm qua URL/Browser History.
- Tích hợp Chatbot AI tư vấn bằng ngôn ngữ tự nhiên kết hợp dữ liệu phòng từ Cloud Firestore.
- Xây dựng đầy đủ nghiệp vụ đăng tin, quản lý phòng, lưu yêu thích, đặt lịch xem phòng, đánh giá sao, báo cáo vi phạm và nhắn tin trực tiếp 1-1.
- Tích hợp hệ thống gói đăng tin VIP (Đồng, Bạc, Vàng) đọc giá động từ Firestore (`package_plans`) và quy trình thanh toán MoMo v2 Sandbox.
- Xây dựng Admin Dashboard 7 phân hệ cùng quy trình kiểm thử tự động và GitHub Actions CI/CD.

## 3. Các chức năng chính

### 3.1. Chức năng dành cho người dùng (Guest & User)

| Chức năng | Mô tả |
|---|---|
| Chế độ Khách (Guest Mode) | Duyệt trang chủ, tìm kiếm, lọc phòng, xem chi tiết và bản đồ trước khi đăng nhập; `AuthGuard` nhắc đăng nhập cho thao tác cá nhân |
| Đăng ký / Đăng nhập / Quên mật khẩu | Xác thực tài khoản qua Firebase Authentication kèm kiểm tra định dạng email và độ mạnh mật khẩu |
| Quản lý hồ sơ | Cập nhật họ tên, số điện thoại, ảnh đại diện (hỗ trợ ảnh tải lên chuẩn hóa Base64/URL) |
| Tìm kiếm thông minh & Lọc nâng cao toàn quốc | Hỗ trợ tiếng Việt không dấu, viết tắt ngữ cảnh (`pt`/`cc`/`nt`/`đh`/`vs`/`tr`), giá chặt (`<`/`<=`/`>`/`>=`), Fuzzy Search Levenshtein, gợi ý debounce 200ms kèm lịch sử tìm kiếm, lọc đa tiêu chí 15 tỉnh/TP và chỉ lọc khi Enter/bấm Tìm kiếm |
| Điều hướng URL & Khôi phục trạng thái | Hỗ trợ URL riêng (`/search?...`, `/room-detail/:roomId?returnTo=...`), giữ nguyên bộ lọc, trang hiện tại và vị trí cuộn qua F5, Back và Forward |
| Xem chi tiết phòng & Bản đồ | Xem bộ sưu tập ảnh, chi phí điện/nước/tiền cọc, thông tin chủ phòng, bản đồ Google Maps và phòng tương tự |
| Yêu thích | Lưu và quản lý danh sách phòng quan tâm |
| Đặt lịch xem phòng | Đặt lịch hẹn và quản lý 2 chiều (Lịch tôi đặt / Khách đặt phòng tôi) |
| Đánh giá & Báo cáo vi phạm | Đánh giá sao kèm nhận xét, gửi báo cáo tin đăng vi phạm |
| Chat 1-1 Người thuê – Chủ trọ | Nhắn tin trực tiếp theo ngữ cảnh từng phòng, đồng bộ thời gian thực và đếm tin chưa đọc |
| Chatbot AI (Trợ lý Trọ Tốt) | Khung chat nổi gọn góc phải, tư vấn và gợi ý phòng bằng ngôn ngữ tự nhiên, hỗ trợ lịch sử phiên và Rich Markdown |
| Đăng tin & Quản lý tin đăng | Đăng phòng kèm ảnh và địa chỉ chi tiết; chỉnh sửa, xóa, đổi trạng thái phòng |
| Gói đăng tin VIP | Nâng cấp/gia hạn gói Đồng, Bạc, Vàng và theo dõi lịch sử giao dịch |

### 3.2. Chức năng dành cho quản trị viên (Admin)

Admin Dashboard gồm 7 phân hệ:

1. **Tổng quan hệ thống:** Thống kê người dùng, tin đăng, tin chờ duyệt, báo cáo vi phạm và doanh thu gói VIP theo thời gian thực.
2. **Quản lý tin đăng:** Lọc theo trạng thái, xem chi tiết, duyệt, từ chối, tạm ẩn hoặc xóa tin đăng.
3. **Quản lý người dùng:** Tra cứu tài khoản, phân quyền User/Admin, khóa/mở khóa tài khoản và xem tin đăng theo chủ phòng.
4. **Báo cáo vi phạm:** Tiếp nhận báo cáo kèm thông tin người gửi báo cáo và chủ phòng, bác bỏ hoặc gỡ tin, gửi thông báo riêng cho từng bên.
5. **Gửi thông báo:** Gửi thông báo toàn hệ thống (Broadcast) hoặc tới từng người dùng cụ thể theo UID/Email.
6. **Trợ lý AI & Tri thức:** Cấu hình model Gemini, Temperature, System Prompt, cập nhật Gemini API Key bảo mật và quản lý Kho Tri thức / FAQ.
7. **Gói VIP & Doanh thu:** Quản lý danh mục gói VIP (`package_plans`), đơn hàng (`package_orders`) và đối soát giao dịch MoMo.

## 4. Chatbot AI và kỹ thuật RAG 3 bước

Trợ lý Trọ Tốt kết hợp **Google Gemini API** (gọi qua Backend Proxy) với dữ liệu phòng trọ lưu trên Cloud Firestore theo quy trình 3 bước:

1. **Bước 1 – Trích xuất ý định (`UserSearchIntent`):** Phân tích cục bộ theo bộ quy tắc (không gọi LLM, 0 token; có LLM fallback cho câu mơ hồ) để nhận diện khu vực (quận/huyện, tỉnh/thành phố, trường đại học lớn), ngân sách tối đa (phân biệt nghiêm ngặt `"dưới X triệu"` `<` với `"không quá X triệu"` `<=`), loại phòng, tiện ích và phân loại câu hỏi FAQ/chào hỏi.
2. **Bước 2 – Truy xuất & Xếp hạng (`Top-K Retrieval`):** Ưu tiên truy vấn tối đa `40` phòng có trạng thái `available` theo quận được chỉ định; trong trường hợp không tìm thấy kết quả trực tiếp hoặc người dùng không cung cấp khu vực, hệ thống dùng truy vấn dự phòng tối đa `120` phòng khả dụng. Danh sách ứng viên được lưu cache `5 phút`, lọc cứng theo khu vực và ngân sách, sau đó chấm điểm tương đồng để chọn tối đa `5` phòng phù hợp nhất.
3. **Bước 3 – Chèn ngữ cảnh & Sinh câu trả lời (`Context Injection & Generation`):** Nạp Top 5 phòng và FAQ từ `system_settings/ai_knowledge` vào System Instruction gửi qua `POST /aiChatProxy`. Backend áp dụng `thinkingConfig: { thinkingBudget: 0 }`, giới hạn `maxOutputTokens`, kiểm soát quota `50 lượt/ngày/user` và cache API Key 60 giây để giảm độ trễ. Phản hồi trả về được đối chiếu mã `ROOM_ID` với danh sách phòng hợp lệ, làm sạch tag kỹ thuật và hiển thị bằng `ChatMarkdownContent` kèm thẻ phòng tương tác.

Khi Backend Proxy hoặc Gemini API gặp sự cố, hệ thống có cơ chế sinh phản hồi dự phòng cục bộ từ dữ liệu phòng/FAQ đã truy xuất hoặc cache.

## 5. Hệ thống gói VIP và thanh toán MoMo

Trọ Tốt cung cấp 3 hạng gói đẩy tin mặc định (được lưu và đọc động từ Firestore collection `package_plans`, có fallback về `PACKAGE_DEFINITIONS`):

| Gói | Giá mặc định | Thời hạn | Priority |
|---|---:|---:|---:|
| Gói Đồng (`bronze`) | 15.000 VNĐ | 7 ngày | 1 |
| Gói Bạc (`silver`) | 39.000 VNĐ | 15 ngày | 2 |
| Gói Vàng (`gold`) | 69.000 VNĐ | 30 ngày | 3 |

Thứ tự ưu tiên hiển thị: **Gói Vàng → Gói Bạc → Gói Đồng → Tin thường**.

### Quy trình tích hợp MoMo v2 Sandbox

Các endpoint chính chạy thực tế trên **Render Free Tier (`payment-server/`)** (và đồng bộ mã nguồn trong `functions/` thông qua `backend-shared/`):

- `POST /createMoMoPayment`: Xác thực Firebase ID Token, kiểm tra quyền sở hữu phòng, đọc giá từ `package_plans/{packageId}`, ký chữ ký HMAC-SHA256 và tạo đơn hàng.
- `POST /momoIpnWebhook`: Xác minh chữ ký HMAC-SHA256, kiểm tra idempotency và kích hoạt/gia hạn gói VIP bằng Firestore Batch Write.
- `POST /checkPaymentStatus`: Đối soát trạng thái đơn hàng theo `orderId`.
- `GET /momoSandboxCheckout` & `POST /momoSandboxConfirm`: Nhánh mô phỏng nội bộ dự phòng khi cổng `test-payment.momo.vn` gặp lỗi mạng hoặc bị chặn trong quá trình kiểm thử/trình diễn.

> **Lưu ý:** Tích hợp MoMo trong dự án sử dụng môi trường **Sandbox** (kèm nhánh mô phỏng nội bộ khi cổng Sandbox gián đoạn) phục vụ mục đích học tập và trình diễn, không phải cổng thanh toán thương mại chính thức.

## 6. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Frontend đa nền tảng | Flutter, Dart (Web Desktop & Mobile Android) |
| Backend HTTP vận hành thực tế | Node.js 18, TypeScript, Express trên Render Free Tier (`payment-server/`) |
| Backend Serverless sẵn sàng mở rộng | Mã nguồn Firebase Cloud Functions v2 (`functions/`, sẵn sàng triển khai trên gói Blaze) |
| Lõi Backend dùng chung | `backend-shared/` (MoMo crypto/config, Gemini proxy, Firestore ops) |
| Xác thực & CSDL | Firebase Authentication, Cloud Firestore, Firestore Security Rules |
| Triển khai Web | Firebase Hosting (`https://phongtro-ai.web.app`) |
| AI / LLM | Google Gemini REST API (`v1beta`) + RAG 3 bước |
| Thanh toán thử nghiệm | MoMo v2 AIO Gateway (Sandbox) |
| Kiểm thử & CI/CD | Flutter Test, Flutter Analyze, TypeScript Build, GitHub Actions |

## 7. Kiến trúc hệ thống

```text
                             USER / ADMIN
                                  |
                                  v
                     FLUTTER CLIENT (WEB & ANDROID)
                  (Core/Guards, 14 Domain Models, Services, UI)
                       /                     \
                      /                       \
                     v                         v
            FIREBASE INFRASTRUCTURE     BACKEND PROXY (NODE/TS)
        +---------------------------+   +-----------------------------+
        | Firebase Hosting (Web)    |   | payment-server (Render)     |
        | Firebase Auth (JWT)       |   | functions (Cloud Func v2)*  |
        | Firestore Security Rules  |   | backend-shared (Core Logic) |
        | Cloud Firestore (16 Cols) |   +--------------+--------------+
        +---------------------------+                  |
                                            +----------+----------+
                                            |                     |
                                            v                     v
                                    Google Gemini API      MoMo v2 Sandbox

  * Ghi chú: Dự án chạy thực tế trên gói miễn phí Firebase Spark nên toàn bộ
    HTTP API chạy trên Render Free Tier; mã nguồn functions/ được hoàn thiện
    và kiểm chứng biên dịch CI/CD, sẵn sàng triển khai khi nâng cấp gói Blaze.
```

## 8. Thiết kế cơ sở dữ liệu

Hệ thống sử dụng **Cloud Firestore** (NoSQL hướng tài liệu) gồm **16 collection cấp cao nhất** và **2 subcollection** (chi tiết xem thêm tại [DATABASE_RELATIONSHIP.md](DATABASE_RELATIONSHIP.md)):

| Nhóm | Collections |
|---|---|
| Người dùng & Phòng trọ | `users`, `rooms`, `favorites`, `bookings`, `reviews`, `reports`, `notifications` |
| Hội thoại | `chat_histories` (subcollection `messages`), `direct_chats` (subcollection `messages`) |
| Gói VIP & Thanh toán | `package_plans`, `package_orders`, `payment_transactions`, `room_promotions` |
| Cấu hình & Bảo mật | `system_settings`, `system_secrets`, `api_limits` |

## 9. Cấu trúc dự án

```text
room_finder_app/
├── .github/workflows/ci_cd.yml           # Pipeline CI/CD (Analyze, Test, Build APK, Deploy Web)
├── DATABASE_RELATIONSHIP.md              # Tài liệu thiết kế & chuẩn hóa quan hệ 16 collections
├── firestore.rules                       # Quy tắc bảo mật phân quyền Cloud Firestore
├── firestore.indexes.json                # Khai báo 10 Composite Indexes cho Firestore
├── firebase.json                         # Cấu hình Firebase Hosting, Rules/Indexes & Functions
├── render.yaml                           # Cấu hình triển khai payment-server trên Render
├── scripts/                              # Script kiểm tra toàn vẹn dữ liệu & tạo dữ liệu mẫu
├── lib/
│   ├── main.dart                         # Khởi tạo Firebase, URL-based routing & khôi phục trạng thái
│   ├── core/                             # Constants, AuthGuard, AdminGuard, AppValidator, RouteCodec, SmartSearchUtils
│   ├── domain/models/                    # 14 Domain Models (Room, AppUser, Booking, Review...)
│   ├── data/                             # Services (Auth, Room, RAG, DirectChat, Package, Admin...)
│   └── presentation/                     # Màn hình & Widgets (Auth, Home, Search, Room, Chat, Package, Admin)
├── backend-shared/                       # Lõi TypeScript dùng chung (MoMo, Gemini, Firestore ops)
├── payment-server/                       # Server Express Node.js/TS chạy thực tế trên Render
├── functions/                            # Mã nguồn Firebase Cloud Functions v2 (sẵn sàng gói Blaze)
├── docs/                                 # Báo cáo đồ án tốt nghiệp & tài liệu kỹ thuật
└── test/                                 # 26 tệp kiểm thử tự động (198 test cases)
```

## 10. Hướng dẫn cài đặt và chạy dự án

### 10.1. Yêu cầu môi trường

- Flutter SDK 3.7 trở lên và Dart SDK tương ứng.
- Node.js 18+ và npm (cho `payment-server` và `functions`).
- Git, Visual Studio Code hoặc Android Studio.
- Tài khoản Firebase và trình duyệt Chrome (cho Flutter Web).

Kiểm tra môi trường:

```bash
flutter doctor
```

### 10.2. Clone và cài đặt dependencies

```bash
git clone https://github.com/tranducco/room_finder_app.git
cd room_finder_app
flutter pub get
```

### 10.3. Chạy và build ứng dụng

Chạy trên Web (Chrome):

```bash
flutter run -d chrome
```

Build bản Web Release:

```bash
flutter build web --release
```

Build Android APK Release:

```bash
flutter build apk --release
```

File APK xuất tại `build/app/outputs/flutter-apk/app-release.apk`.

### 10.4. Build Backend TypeScript (`payment-server` và `functions`)

```bash
cd payment-server
npm install
npm run build

cd ../functions
npm install
npm run build
```

> Không đưa `GEMINI_API_KEY`, `MOMO_SECRET_KEY`, `MOMO_ACCESS_KEY`, tệp Service Account JSON hoặc các tệp CSV chứa mật khẩu lên GitHub.

## 11. Kiểm thử và CI/CD

Dự án hiện có **198 ca kiểm thử tự động** phân bổ trên **26 tệp kiểm thử** (`flutter analyze`: 0 lỗi; `flutter test`: **198/198 Pass**):

| STT | Tệp kiểm thử (`test/`) | Số test |
|---:|---|---:|
| 1 | `smart_search_utils_test.dart` | 18 |
| 2 | `room_model_and_criteria_test.dart` | 16 |
| 3 | `app_validator_test.dart` | 15 |
| 4 | `rag_intent_and_district_matching_test.dart` | 15 |
| 5 | `booking_and_review_model_test.dart` | 12 |
| 6 | `admin_models_test.dart` | 11 |
| 7 | `database_relationships_test.dart` | 10 |
| 8 | `package_system_test.dart` | 10 |
| 9 | `navigation_restoration_test.dart` | 10 |
| 10 | `ai_service_test.dart` | 9 |
| 11 | `room_detail_widgets_test.dart` | 8 |
| 12 | `chatbot_evaluation_test.dart` | 7 |
| 13 | `e2e_user_journey_test.dart` | 7 |
| 14 | `direct_chat_test.dart` | 6 |
| 15 | `http_proxy_integration_test.dart` | 5 |
| 16 | `home_widgets_test.dart` | 5 |
| 17 | `guest_and_auth_ui_test.dart` | 5 |
| 18 | `search_and_detail_layout_test.dart` | 4 |
| 19 | `header_ui_test.dart` | 4 |
| 20 | `admin_widgets_test.dart` | 4 |
| 21 | `footer_info_pages_test.dart` | 3 |
| 22 | `room_google_map_card_test.dart` | 3 |
| 23 | `home_banner_carousel_test.dart` | 3 |
| 24 | `performance_cache_test.dart` | 3 |
| 25 | `widget_test.dart` | 3 |
| 26 | `chat_markdown_content_test.dart` | 2 |
| | **Tổng cộng** | **198** |

Chạy kiểm thử và phân tích tĩnh:

```bash
flutter analyze
flutter test
```

### GitHub Actions CI/CD (`.github/workflows/ci_cd.yml`)

1. `flutter_analyze_and_test`: Chạy `flutter pub get`, `flutter analyze` và toàn bộ `flutter test` (`198/198`).
2. `functions_build` & `payment_server_build`: Kiểm tra biên dịch TypeScript (`npm ci && npm run build`) song song cho cả hai backend.
3. `build_android_apk`: Build `flutter build apk --release` và lưu artifact `trotot-release-apk`.
4. `build_web`: Build `flutter build web --release`, lưu artifact và triển khai tự động lên Firebase Hosting (`https://phongtro-ai.web.app`).

## 12. Bảo mật

- Xác thực người dùng qua Firebase Authentication (JWT ID Token) và phân quyền User/Admin.
- Kiểm soát quyền đọc/ghi dữ liệu trên Firestore bằng `firestore.rules` (chặn tài khoản bị khóa `isNotBlocked()`, bảo vệ `system_secrets`, chặn người thuê tự sửa trạng thái booking thành `completed`, chặn client tự sửa `priority` và `packageExpiresAt`).
- Hạn chế lộ lọt `GEMINI_API_KEY` và khóa bí mật MoMo thông qua cơ chế Backend Proxy và biến môi trường.
- Kiểm soát hạn mức Chatbot AI `50 lượt/ngày/user` đồng thời ở cả Client và Server (`api_limits`), chống spam báo cáo bằng kiểm tra `reporterId` duy nhất và whitelist `returnUrl` trên trang Sandbox Checkout.

## 13. Thông tin dự án

| Nội dung | Thông tin |
|---|---|
| Tên dự án | Trọ Tốt |
| Tên đề tài | Xây dựng ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng |
| Sinh viên thực hiện | Trần Đức Cơ |
| Mã sinh viên | 2251161959 |
| Lớp | 64HTTT2 |
| Ngành | Hệ thống thông tin |
| Khoa | Công nghệ Thông tin |
| Trường | Đại học Thủy lợi |
| Giảng viên hướng dẫn | TS. Đỗ Oanh Cường |

## 14. License

Dự án được xây dựng phục vụ mục đích học tập và thực hiện đồ án tốt nghiệp.
