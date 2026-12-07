<div align="center">

**BỘ NÔNG NGHIỆP VÀ MÔI TRƯỜNG — BỘ GIÁO DỤC VÀ ĐÀO TẠO**
**TRƯỜNG ĐẠI HỌC THỦY LỢI**
**KHOA CÔNG NGHỆ THÔNG TIN**

---

### BÁO CÁO ĐỒ ÁN TỐT NGHIỆP

# XÂY DỰNG ỨNG DỤNG CHO THUÊ PHÒNG TRỌ ĐA NỀN TẢNG BẰNG FLUTTER TÍCH HỢP CHATBOT AI TƯ VẤN NGƯỜI DÙNG

*(Hệ thống TroTot – Nền tảng tìm kiếm, cho thuê phòng trọ tại Hà Nội)*

| Thông tin thực hiện | Chi tiết |
|---|---|
| **Sinh viên thực hiện** | Trần Đức Cơ |
| **Mã sinh viên** | 2251161959 |
| **Lớp / Ngành** | 64HTTT2 — Hệ thống Thông tin |
| **Email / Điện thoại** | 2251161959@e.tlu.edu.vn / 0703672162 |
| **Giảng viên hướng dẫn** | TS. Đỗ Oanh Cường (cuongdo@tlu.edu.vn) |
| **Địa chỉ triển khai Web** | https://phongtro-ai.web.app |
| **Mã nguồn dự án** | https://github.com/tranducco/room_finder_app |

*Hà Nội – Năm 2026*

</div>

---

## LỜI CAM ĐOAN

Tôi xin cam đoan toàn bộ nội dung trong quyển Báo cáo Đồ án Tốt nghiệp với đề tài **"Xây dựng ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng"** là công trình nghiên cứu và phát triển nghiêm túc của bản thân dưới sự hướng dẫn khoa học của **TS. Đỗ Oanh Cường**.

Các số liệu, thiết kế cơ sở dữ liệu, mã nguồn ứng dụng Flutter, mã nguồn Backend Proxy/Cloud Functions, quy tắc bảo mật Firestore Security Rules và kết quả kiểm thử tự động trình bày trong báo cáo đều phản ánh trung thực hệ thống đã xây dựng và vận hành thực tế. Các tài liệu tham khảo, thư viện mã nguồn mở và API của bên thứ ba được sử dụng đều có trích dẫn rõ ràng theo quy định học thuật.

*Hà Nội, tháng 12 năm 2026*
**Sinh viên thực hiện**
*Trần Đức Cơ*

---

## LỜI CẢM ƠN

Để hoàn thành Đồ án Tốt nghiệp này, trước hết em xin gửi lời cảm ơn chân thành và sâu sắc nhất tới **TS. Đỗ Oanh Cường**, giảng viên Khoa Công nghệ Thông tin – Trường Đại học Thủy Lợi, người đã tận tình định hướng đề tài, góp ý kiến trúc hệ thống, theo sát quá trình hiện thực hóa sản phẩm và chỉnh sửa chi tiết nội dung báo cáo.

Em cũng xin bày tỏ lòng biết ơn tới các thầy cô giáo Khoa Công nghệ Thông tin – Trường Đại học Thủy Lợi đã trang bị nền tảng kiến thức vững chắc về Phân tích thiết kế hệ thống thông tin, Cơ sở dữ liệu, Phát triển phần mềm và An toàn thông tin trong suốt những năm học đại học.

Cuối cùng, em xin cảm ơn gia đình, bạn bè lớp 64HTTT2 đã luôn động viên, hỗ trợ thử nghiệm ứng dụng thực tế và đóng góp nhiều ý kiến quý báu để sản phẩm **TroTot** ngày càng hoàn thiện hơn.

---

## TÓM TẮT ĐỒ ÁN

### Tóm tắt (Tiếng Việt)
Thị trường thuê phòng trọ tại Hà Nội có nhu cầu rất lớn, đặc biệt từ sinh viên và người lao động trẻ, tuy nhiên thông tin thường phân tán, thiếu chuẩn hóa chi phí điện/nước/cọc, khó định vị bản đồ chính xác và thiếu công cụ tư vấn thông minh theo ngữ cảnh. Đồ án tốt nghiệp **"Xây dựng ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng" (TroTot)** giải quyết các vấn đề trên thông qua một hệ sinh thái phần mềm hoàn chỉnh chạy trên cả Web (`https://phongtro-ai.web.app`) và Android APK.

Về mặt kiến trúc, hệ thống kết hợp **Flutter/Dart Responsive** với mô hình **Firebase Serverless** (Firebase Authentication, Cloud Firestore với Security Rules phân quyền chặt chẽ, Firebase Hosting) và **Backend Proxy Node.js/TypeScript** (triển khai song song trên Render và Firebase Cloud Functions v2 thông qua module dùng chung `backend-shared/`). Các điểm nhấn kỹ thuật chính gồm:
1. **Chatbot AI kiến trúc RAG 3 bước** (Intent Extraction → Top-K Firestore Retrieval → Context Injection qua Google Gemini API Server Proxy), chống "ảo giác" bằng thẻ `ROOM_ID`, giới hạn 50 lượt/ngày/người dùng (`api_limits`), hỗ trợ **Offline Fallback** và hiển thị **Rich Markdown** chuyên nghiệp.
2. **Hệ thống gói đăng tin VIP & Thanh toán trực tuyến**: 3 hạng **Đồng – Bạc – Vàng** ưu tiên hiển thị theo thứ tự `gold > silver > bronze > normal`, thanh toán qua **MoMo v2 AIO Gateway (Sandbox)** sử dụng chữ ký điện tử **HMAC-SHA256**, **IPN Webhook** đối soát giao dịch bất đồng bộ và kiểm tra idempotency.
3. **Giao tiếp thời gian thực, Tìm kiếm chuyên biệt & Tiện ích đầy đủ**: **Trang Kết quả Tìm kiếm chuyên biệt (`/search`)** tách biệt với Trang chủ (`HomeTab` hiển thị **Phòng trọ nổi bật**, danh mục và khu vực), hỗ trợ hộp thoại chọn Quận/Huyện – Phường/Xã Hà Nội, lọc đa tiêu chí, sắp xếp và chuyển đổi Danh sách/Lưới; **Trang Chi tiết tin đăng 2 cột trên Desktop** với cột phải thông tin chủ phòng, **Chat nhanh** và khối **Tin đăng tương tự** ở cuối trang; **Chat 1-1 Người thuê ↔ Chủ trọ** (`direct_chats` hỗ trợ văn bản, emoji, gửi ảnh nén kèm xem phóng to & đếm tin chưa đọc), **Đặt lịch xem phòng**, **Đánh giá sao**, **Bản đồ Google Maps**, **Guest Mode (`AuthGuard`)**, **Trang thông tin Footer**, **Admin Dashboard 7 phân hệ** và **Auto-moderation Pipeline** (5 báo cáo tự động ẩn tin).
4. **Hiệu năng, Toàn vẹn Dữ liệu, Kiểm thử & DevOps**: Chuẩn hóa quan hệ logic NoSQL giữa **16 collection** và **2 subcollection** (`DATABASE_RELATIONSHIP.md`), bổ sung kiểm tra tham chiếu trước khi ghi, xử lý vòng đời xóa/khóa `User` & `Room` chống dữ liệu mồ côi (`onRoomDeletedCleanup`, `deleteUserAccount`, `RoomService.deleteRoom`, `AdminService.toggleUserBlock`), kiểm soát `isNotBlocked()` trong `firestore.rules`, khai báo 10 Composite Index (`firestore.indexes.json`) và script kiểm tra/migration Dry-Run an toàn; tối ưu bộ nhớ đệm TTL 30s (`RoomService`), `.count()` phía server (`AdminService`), LRU cache ảnh (`AppImage`); **81/81 ca kiểm thử tự động** đạt 100%, `flutter analyze` đạt 0 cảnh báo, tự động hóa CI/CD qua GitHub Actions.

**Từ khóa:** Flutter, Firebase, Cloud Firestore, Chatbot AI, Retrieval-Augmented Generation (RAG), Google Gemini, MoMo Payment Gateway, CI/CD.

### Abstract (English)
Finding reliable rental rooms in Hanoi remains fragmented and time-consuming for students and young professionals due to scattered listings, inconsistent utility pricing, inaccurate addresses, and the lack of intelligent conversational assistance. This capstone project presents **TroTot**, a cross-platform rental housing platform built with **Flutter (Web & Android)**, **Firebase Serverless**, and a **Node.js/TypeScript Backend Proxy**.

The platform implements a **3-stage Retrieval-Augmented Generation (RAG) AI Chatbot** powered by Google Gemini via a secure server proxy (`GEMINI_API_KEY` hidden from clients), strict daily rate limiting (50 requests/day/user), offline fallback, and rich Markdown rendering. Monetization and listing promotion are handled through three VIP tiers (**Bronze, Silver, Gold**) integrated with **MoMo v2 AIO Payment Gateway (Sandbox)** using **HMAC-SHA256** signatures and idempotent **IPN webhooks**. Additional core modules include a dedicated **Search Results Page (`/search`)** with Hanoi district/ward filtering, a **2-column Desktop Room Detail Page** with a right seller sidebar (quick-chat suggestions) and bottom **Similar Listings** carousel, Guest Mode (`AuthGuard`), embedded Google Maps location cards, real-time 1-on-1 Tenant–Landlord chat (text, emoji picker, and compressed image attachments), booking schedules, server-aggregated ratings, a **7-tab Admin Dashboard**, automated violation moderation, normalized **16-collection NoSQL referential integrity & lifecycle cleanup** (`firestore.rules`, `firestore.indexes.json`, Cloud Functions triggers), performance caching, and a GitHub Actions CI/CD pipeline achieving **81/81 passing automated tests** and zero static analyzer issues.

**Keywords:** Flutter, Firebase, Cloud Firestore, AI Chatbot, Retrieval-Augmented Generation (RAG), Google Gemini API, MoMo Sandbox, CI/CD.

---

## MỤC LỤC TỔNG QUÁT

- **LỜI CAM ĐOAN & LỜI CẢM ƠN**
- **TÓM TẮT ĐỒ ÁN (TIẾNG VIỆT & ABSTRACT)**
- **DANH MỤC TỪ VIẾT TẮT**
- **DANH MỤC HÌNH VẼ & BẢNG BIỂU**
- **CHƯƠNG 1: TỔNG QUAN ĐỀ TÀI**
  - 1.1. Đặt vấn đề và tính cấp thiết của đề tài
  - 1.2. Khảo sát hiện trạng và phân tích các giải pháp tương tự
  - 1.3. Mục tiêu và phạm vi nghiên cứu
  - 1.4. Phương pháp nghiên cứu và quy trình thực hiện
  - 1.5. Bố cục của báo cáo đồ án
- **CHƯƠNG 2: CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG**
  - 2.1. Công nghệ phát triển đa nền tảng Flutter & Ngôn ngữ Dart
  - 2.2. Kiến trúc Serverless với Firebase & Firestore Security Rules
  - 2.3. Giải pháp Backend Proxy Node.js/TypeScript và tái sử dụng mã nguồn
  - 2.4. Mô hình ngôn ngữ lớn (Google Gemini) và kỹ thuật RAG 3 bước
  - 2.5. Quy trình thanh toán trực tuyến MoMo v2 AIO Gateway & chữ ký HMAC-SHA256
  - 2.6. Kiểm thử tự động và quy trình CI/CD với GitHub Actions
- **CHƯƠNG 3: PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG**
  - 3.1. Phân tích yêu cầu chức năng và phi chức năng
  - 3.2. Mô hình hóa Use Case (Sơ đồ tổng quát, phân rã, bảng 27 Use Cases & đặc tả chi tiết)
  - 3.3. Biểu đồ hoạt động (Activity Diagrams) cho các nghiệp vụ cốt lõi
  - 3.4. Biểu đồ tuần tự (Sequence Diagrams)
  - 3.5. Thiết kế kiến trúc tổng thể hệ thống
  - 3.6. Thiết kế cơ sở dữ liệu NoSQL trên Cloud Firestore (16 Collections)
  - 3.7. Thiết kế cơ chế bảo mật và ma trận phân quyền
- **CHƯƠNG 4: XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG**
  - 4.1. Môi trường phát triển và cấu trúc thư mục dự án
  - 4.2. Triển khai các phân hệ giao diện và nghiệp vụ Flutter Client
  - 4.3. Triển khai Backend Proxy (`payment-server`), `functions` và `backend-shared`
  - 4.4. Thiết lập quy trình tự động hóa CI/CD và triển khai thực tế
- **CHƯƠNG 5: KIỂM THỬ VÀ ĐÁNH GIÁ KẾT QUẢ**
  - 5.1. Chiến lược và môi trường kiểm thử
  - 5.2. Kết quả kiểm thử tự động (Unit, Widget, HTTP Integration & E2E Tests)
  - 5.3. Kịch bản kiểm thử chức năng nghiệp vụ đầu-cuối (UAT)
  - 5.4. Đánh giá hiệu năng Chatbot AI RAG và khả năng chống ảo giác
- **CHƯƠNG 6: KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN**
  - 6.1. Các kết quả đạt được
  - 6.2. Những hạn chế còn tồn tại
  - 6.3. Hướng phát triển trong tương lai
- **TÀI LIỆU THAM KHẢO**
- **PHỤ LỤC**

---

## DANH MỤC TỪ VIẾT TẮT

| Từ viết tắt | Tiếng Anh / Đầy đủ | Ý nghĩa trong đồ án |
|---|---|---|
| **AI** | Artificial Intelligence | Trí tuệ nhân tạo |
| **API** | Application Programming Interface | Giao diện lập trình ứng dụng |
| **APK** | Android Application Package | Tệp cài đặt ứng dụng Android |
| **CI/CD** | Continuous Integration / Continuous Delivery | Tích hợp liên tục và Triển khai liên tục |
| **CRUD** | Create, Read, Update, Delete | 4 thao tác cơ bản trên dữ liệu |
| **E2E** | End-to-End | Kiểm thử luồng nghiệp vụ đầu – cuối |
| **FAQ** | Frequently Asked Questions | Câu hỏi thường gặp trong cơ sở tri thức AI |
| **HMAC** | Hash-based Message Authentication Code | Mã xác thực thông điệp dựa trên hàm băm (HMAC-SHA256) |
| **HTTP/HTTPS** | Hypertext Transfer Protocol (Secure) | Giao thức truyền tải siêu văn bản (bảo mật) |
| **IPN** | Instant Payment Notification | Thông báo kết quả thanh toán tức thời từ cổng thanh toán |
| **JSON** | JavaScript Object Notation | Định dạng trao đổi dữ liệu có cấu trúc |
| **LLM** | Large Language Model | Mô hình ngôn ngữ lớn (Google Gemini) |
| **NoSQL** | Not Only SQL | Cơ sở dữ liệu phi quan hệ dạng tài liệu (Cloud Firestore) |
| **RAG** | Retrieval-Augmented Generation | Tạo sinh tăng cường truy xuất |
| **SDK** | Software Development Kit | Bộ công cụ phát triển phần mềm |
| **TTL** | Time To Live | Thời gian sống / thời hạn hiển thị tin đăng |
| **UC** | Use Case | Ca sử dụng đặc tả tương tác tác nhân – hệ thống |
| **UI/UX** | User Interface / User Experience | Giao diện và trải nghiệm người dùng |
| **UML** | Unified Modeling Language | Ngôn ngữ mô hình hóa thống nhất |
| **VIP** | Very Important Person (Promoted Listing) | Nhóm gói tin đăng trả phí ưu tiên hiển thị (Đồng/Bạc/Vàng) |

---

## DANH MỤC HÌNH VẼ & BẢNG BIỂU

### Danh mục sơ đồ & biểu đồ (Chương 3)
- **Sơ đồ 3.1:** Sơ đồ Use Case tổng quát toàn hệ thống TroTot
- **Sơ đồ 3.2:** Sơ đồ Use Case phân rã nhóm Tìm kiếm, Tương tác Người thuê & Chat 1-1
- **Sơ đồ 3.3:** Sơ đồ Use Case phân rã nhóm Chatbot AI RAG, Chủ trọ, Gói VIP & Admin
- **Sơ đồ 3.4:** Biểu đồ hoạt động quy trình Đăng tin & Kiểm duyệt phòng trọ
- **Sơ đồ 3.5:** Biểu đồ hoạt động quy trình Thanh toán gói VIP qua MoMo Sandbox
- **Sơ đồ 3.6:** Biểu đồ hoạt động luồng Chatbot AI RAG 3 bước
- **Sơ đồ 3.7:** Biểu đồ tuần tự tư vấn phòng trọ qua Chatbot AI RAG Proxy
- **Sơ đồ 3.8:** Biểu đồ tuần tự thanh toán gói VIP MoMo Sandbox & IPN Webhook
- **Sơ đồ 3.9:** Biểu đồ tuần tự Chat trực tiếp 1-1 Người thuê ↔ Chủ trọ
- **Sơ đồ 3.10:** Kiến trúc tổng thể hệ thống theo mô hình Phân lớp & Hybrid Serverless
- **Sơ đồ 3.11:** Sơ đồ quan hệ dữ liệu mức khái niệm (ER Diagram)

### Danh mục ảnh chụp giao diện thực tế (Phụ lục B)
- **Hình B.1:** Giao diện Trang chủ Web Desktop (`phongtro-ai.web.app`) với Header nổi bật, Banner Chatbot AI, chip khu vực và lưới phòng trọ
- **Hình B.2:** Giao diện Chi tiết phòng trọ (phần đầu): Bộ sưu tập ảnh, nhãn loại phòng, trạng thái gói VIP Bạc và thông tin cơ bản
- **Hình B.3:** Giao diện Chi tiết phòng trọ (phần giữa): Bản đồ Google Maps định vị địa chỉ thực tế, Chi phí & Tiền cọc, Thông tin người đăng
- **Hình B.4:** Giao diện Chi tiết phòng trọ (phần cuối): Thông tin bài đăng VIP Vàng, Tiện ích phòng, Mô tả chi tiết và Đánh giá & Nhận xét
- **Hình B.5:** Giao diện khởi tạo Chatbot AI **Trợ lý Trọ Tốt** kèm lời chào và các câu hỏi gợi ý nhanh
- **Hình B.6:** Chatbot AI **Trợ lý Trọ Tốt** tư vấn giá phòng khu vực Cầu Giấy, đính kèm thẻ phòng đề xuất từ Firestore và hướng dẫn thủ tục thuê phòng
- **Hình B.7:** Chatbot AI **Trợ lý Trọ Tốt** tư vấn giá điện nước nhà trọ và đánh giá mức thu khoán bằng định dạng Rich Markdown & hộp Mẹo nhỏ
- **Hình B.8:** Giao diện Lịch sử các phiên hội thoại Chatbot AI hỗ trợ mở lại và xóa phiên cũ
- **Hình B.9:** Giao diện Tin nhắn trực tiếp 1-1 Người thuê ↔ Chủ trọ (bố cục 2 cột trên Web Desktop, ghim thẻ phòng)
- **Hình B.10:** Giao diện Bảng Giá Gói Đăng Tin VIP (Gói Đồng, Gói Bạc, Gói Vàng)
- **Hình B.11:** Giao diện Xác Nhận Đơn Hàng nâng cấp Gói VIP và chọn thanh toán Ví điện tử MoMo Sandbox
- **Hình B.12:** Giao diện Đang chờ thanh toán MoMo hiển thị mã đơn hàng và bộ đếm thời gian 15 phút
- **Hình B.13:** Giao diện Cổng thanh toán thử nghiệm MoMo Wallet Sandbox xác nhận giao dịch Gói Vàng 69.000đ
- **Hình B.14:** Giao diện Kích Hoạt Gói Thành Công hiển thị mã giao dịch MoMo Sandbox và thời hạn hiệu lực
- **Hình B.15:** Giao diện Admin Dashboard – Tổng quan hệ thống với 7 phân hệ quản trị và các chỉ số thời gian thực
- **Hình B.16:** Admin Dashboard – Quản lý & Kiểm duyệt tin đăng dạng lưới (tìm kiếm, lọc trạng thái, ẩn/xem/xóa tin)
- **Hình B.17:** Admin Dashboard – Quản lý Người dùng & Trạng thái tài khoản (lọc vai trò User/Admin, khóa/mở tài khoản)
- **Hình B.18:** Admin Dashboard – Tiếp nhận & Xử lý Báo cáo vi phạm (xem phòng, bác bỏ hoặc gỡ tin vi phạm)
- **Hình B.19:** Admin Dashboard – Gửi thông báo Broadcast toàn hệ thống hoặc gửi riêng theo UID/Email kèm lịch sử đã gửi
- **Hình B.20:** Admin Dashboard – Cấu hình Trợ lý AI Chatbot & Tri thức (mô hình LLM, độ sáng tạo Temperature và System Prompt)
- **Hình B.21:** Admin Dashboard – Quản lý Gemini API Key bảo mật (`system_secrets` write-only) và Kho Tri thức / FAQ
- **Hình B.22:** Admin Dashboard – Quản lý Gói VIP & Doanh thu MoMo (doanh thu xác minh 192.000đ, đối soát IPN và cấu hình gói)
- **Hình B.23:** Giao diện Phân trang danh sách phòng và Chân trang (Footer) nền tảng Trọ Tốt
- **Hình B.24:** Trang thông tin Quy trình tiếp nhận & Giải quyết tranh chấp (4 bước khiếu nại và nguyên tắc tránh lừa đảo cọc)
- **Hình B.25:** Trang thông tin Về nền tảng Trọ Tốt (sứ mệnh, công nghệ cốt lõi và đơn vị phát triển Khoa CNTT – ĐH Thủy Lợi)
- **Hình B.26:** Giao diện Phòng đã lưu hiển thị danh sách phòng yêu thích kèm huy hiệu VIP Vàng/Bạc/Đồng
- **Hình B.27:** Giao diện Lịch hẹn xem phòng với 2 tab (Lịch tôi đặt / Khách đặt phòng tôi) và xác nhận hoàn thành
- **Hình B.28:** Hộp thoại Thông Báo – Tab Hoạt Động (thông báo kích hoạt Gói VIP và đánh giá phòng mới)
- **Hình B.29:** Hộp thoại Thông Báo – Tab Tin Tức / Hệ Thống (khuyến cáo an toàn thuê phòng và thông báo hệ thống)
- **Hình B.30:** Giao diện Đăng phòng cho thuê chuẩn hóa thông tin giá thuê, diện tích, tiền cọc, điện nước và địa chỉ Hà Nội
- **Hình B.31:** Hộp thoại Bộ lọc nâng cao theo khoảng giá, diện tích, loại phòng và tiện ích bắt buộc
- **Hình B.32:** Kết quả lọc phòng khu vực Cầu Giấy sắp xếp ưu tiên theo hạng VIP (Vàng → Bạc → Đồng → Tin thường)
- **Hình B.33:** Trang cá nhân người dùng (phần đầu) hiển thị thống kê Tin đăng, Yêu thích, Lịch hẹn và Quản lý tin đăng
- **Hình B.34:** Trang cá nhân người dùng (phần dưới) gồm nhóm Hoạt động của bạn và quản lý Tài khoản
- **Hình B.35:** Giao diện Quản lý tin đăng của chủ trọ với bộ lọc trạng thái, số ngày VIP còn lại và thao tác Gia hạn/Sửa/Xóa
- **Hình B.36:** Giao diện Quản lý Gói Đăng Tin (Gói đang áp dụng & Lịch sử mua gói) kèm nút Gia hạn gói
- **Hình B.37:** Hộp thoại Chỉnh sửa hồ sơ cá nhân (ảnh đại diện, họ tên, số điện thoại và URL ảnh)
- **Hình B.38:** Menu thả xuống tài khoản trên thanh Header Web Desktop hỗ trợ điều hướng nhanh
- **Hình B.39:** Giao diện Đăng nhập hệ thống Trọ Tốt trên Web Desktop
- **Hình B.40:** Giao diện Tạo tài khoản mới kèm kiểm tra độ mạnh mật khẩu
- **Hình B.41:** Giao diện Quên mật khẩu gửi liên kết khôi phục qua Email (Firebase Authentication)

### Danh mục bảng biểu
- **Bảng 1.1:** So sánh hiện trạng các giải pháp tìm phòng trọ hiện nay với hệ thống TroTot
- **Bảng 3.1:** Bảng tổng hợp 27 Use Cases (UC01 – UC27) của hệ thống TroTot
- **Bảng 3.2 – 3.11:** Bảng đặc tả chi tiết 10 Use Cases trọng tâm
- **Bảng 3.12:** Đặc tả chi tiết 16 Collections trên Cloud Firestore
- **Bảng 3.13:** Ma trận phân quyền bảo mật theo vai trò (Guest / User / Admin)
- **Bảng 4.1:** Danh sách các HTTP Routes và Cloud Functions Triggers
- **Bảng 5.1:** Kết quả chạy 64 ca kiểm thử tự động trên 13 tệp kiểm thử
- **Bảng 5.2:** Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT-01 đến UAT-05)

---

## CHƯƠNG 1: TỔNG QUAN ĐỀ TÀI

### 1.1. Đặt vấn đề và tính cấp thiết của đề tài
Tại các đô thị lớn như Hà Nội, nhu cầu tìm kiếm và cho thuê phòng trọ, chung cư mini, căn hộ dịch vụ và ký túc xá tư nhân của sinh viên, người mới đi làm và hộ gia đình trẻ diễn ra liên tục quanh năm. Tuy nhiên, quá trình kết nối giữa người thuê và chủ trọ hiện nay vẫn gặp nhiều bất cập rõ rệt:
1. **Thông tin phân tán và thiếu minh bạch:** Tin đăng nằm rải rác trên nhiều hội nhóm mạng xã hội; nhiều bài đăng không ghi rõ tiền đặt cọc, đơn giá điện, đơn giá nước hoặc thời điểm đăng tin, khiến người thuê mất nhiều thời gian xác minh.
2. **Tìm kiếm thủ công kém hiệu quả:** Người thuê phải lướt hàng trăm bài viết để tự đối chiếu các ràng buộc đồng thời như khu vực gần trường học/nơi làm việc, mức giá tối đa, diện tích, loại hình phòng và tiện ích đi kèm (điều hòa, thang máy, gác lửng, khóa vân tay...).
3. **Thiếu công cụ định vị và liên hệ trực tiếp an toàn:** Địa chỉ phòng trọ trên mạng xã hội thường viết tắt hoặc thiếu tên phường/quận chuẩn, khó xem trực tiếp trên Google Maps; việc nhắn tin qua ứng dụng bên thứ ba dễ bị trôi ngữ cảnh phòng đang hỏi.
4. **Rủi ro tin rác, tin giả và thiếu cơ chế kiểm duyệt:** Không có cơ chế kiểm duyệt tin trước khi hiển thị (`pending_approval`), thiếu quy trình báo cáo – tự động ẩn tin vi phạm và thiếu kênh thương mại hóa minh bạch để chủ trọ quảng bá phòng uy tín.

Xuất phát từ thực tế đó, việc xây dựng ứng dụng **TroTot** đa nền tảng (Web & Android) tích hợp **Chatbot AI tư vấn theo dữ liệu thực tế (RAG)**, bản đồ Google Maps, chat trực tiếp 1-1, thanh toán MoMo cho gói tin ưu tiên và bảng điều khiển quản trị tập trung là hoàn toàn thiết thực và có tính ứng dụng cao.

### 1.2. Khảo sát hiện trạng và phân tích các giải pháp tương tự
Hiện nay, người dùng tại Việt Nam thường tiếp cận phòng trọ qua 3 nhóm kênh phổ biến: hội nhóm Facebook, các sàn rao vặt tổng hợp (Chợ Tốt / Nhà Tốt) và các website chuyên phòng trọ (Phongtro123, Ohana). Bảng dưới đây tổng hợp ưu điểm và khoảng trống của các giải pháp hiện có so với **TroTot**:

| Tiêu chí so sánh | Nhóm Facebook | Sàn rao vặt truyền thống | Website phòng trọ chuyên biệt | Hệ thống **TroTot** (Đề tài) |
|---|---|---|---|---|
| **Đa nền tảng Web & Android** | Có app riêng nhưng không chuyên tìm trọ | Có Web + App | Chủ yếu Web | **Một codebase Flutter chạy Web & Android** |
| **Tìm kiếm ngôn ngữ tự nhiên (Chatbot AI)** | Không có | Hạn chế / chưa có RAG phòng trọ | Không có | **Chatbot AI RAG 3 bước + Offline Fallback** |
| **Chống "ảo giác" dữ liệu AI** | Không áp dụng | Không áp dụng | Không áp dụng | **Truy vấn phòng thật Firestore + thẻ `ROOM_ID`** |
| **Lọc địa lý Hà Nội & ánh xạ đại học** | Tìm từ khóa rời rạc | Lọc theo quận/phường | Lọc theo quận/phường | **Quận/Phường/Đường + ánh xạ các ĐH lớn** |
| **Minh bạch chi phí & thời gian đăng** | Thường thiếu chi phí điện/nước/cọc | Hiển thị cơ bản | Hiển thị khá đầy đủ | **Chuẩn hóa cọc, điện, nước, mã tin, hạn 10 ngày** |
| **Định vị Google Maps & chỉ đường** | Không có | Có bản đồ cơ bản | Có bản đồ cơ bản | **Google Maps tích hợp + Sao chép/Chỉ đường** |
| **Chat 1-1 theo ngữ cảnh phòng** | Nhắn Messenger dễ trôi bài | Có chat nội bộ | Chủ yếu gọi điện / Zalo | **Chat 1-1 thời gian thực ghim thông tin phòng** |
| **Kiểm duyệt & tự động ẩn vi phạm** | Phụ thuộc admin nhóm thủ công | Kiểm duyệt sau | Kiểm duyệt cơ bản | **Duyệt tin + Auto-moderation khi ≥ 5 tố cáo** |

### 1.3. Mục tiêu và phạm vi nghiên cứu
#### Mục tiêu đề tài
- **Mục tiêu 1 – Phân tích & Thiết kế:** Đặc tả đầy đủ các tác nhân (Khách, Người thuê, Chủ trọ, Quản trị viên), sơ đồ Use Case, Activity, Sequence, kiến trúc hệ thống và mô hình dữ liệu NoSQL cho hệ thống cho thuê phòng trọ.
- **Mục tiêu 2 – Ứng dụng đa nền tảng Flutter:** Xây dựng hoàn chỉnh giao diện Responsive trên Web Desktop và Mobile cho các luồng duyệt phòng, Guest Mode, tìm kiếm & lọc nâng cao, yêu thích, đặt lịch xem phòng, đánh giá, tố cáo, chat 1-1, bản đồ và trang thông tin/hỗ trợ.
- **Mục tiêu 3 – Backend, Thanh toán & Bảo mật:** Kết hợp Firebase Auth, Cloud Firestore Security Rules và Backend Server Node.js/TypeScript để xử lý nghiệp vụ nhạy cảm (Proxy Gemini API, thanh toán MoMo v2 Sandbox HMAC-SHA256 + IPN, tổng hợp đánh giá, auto-moderation).
- **Mục tiêu 4 – Chatbot AI RAG:** Thiết kế trợ lý ảo "Trợ lý Trọ Tốt" hiểu câu hỏi tiếng Việt tự nhiên, truy xuất đúng Top 5 phòng khả dụng, chèn ngữ cảnh an toàn vào Gemini, kiểm soát hạn mức 50 lượt/ngày/user, hỗ trợ fallback offline và hiển thị Rich Markdown.
- **Mục tiêu 5 – Quản trị & CI/CD:** Hoàn thiện Admin Dashboard 7 phân hệ và pipeline CI/CD trên GitHub Actions tự động kiểm thử, build APK và triển khai Web lên Firebase Hosting.

#### Phạm vi nghiên cứu và triển khai
- **Phạm vi địa lý:** Tập trung chuẩn hóa dữ liệu phòng trọ tại **12 quận nội thành Hà Nội** (Cầu Giấy, Đống Đa, Thanh Xuân, Hai Bà Trưng, Ba Đình, Nam Từ Liêm, Bắc Từ Liêm, Hoàng Mai, Hà Đông, Tây Hồ, Long Biên, Hoàn Kiếm) với 210 phòng mẫu có địa chỉ thực tế.
- **Phạm vi thanh toán:** Tích hợp cổng **MoMo Payment Gateway v2 môi trường Sandbox** phục vụ trình diễn và kiểm thử giao dịch điện tử an toàn, không thực hiện thu tiền thương mại thực tế.
- **Phạm vi xác thực & lưu trữ ảnh:** Xác thực bằng Firebase Email/Password và Guest Mode; ảnh phòng được nén phía client và lưu dưới dạng Data URI Base64 hoặc URL HTTPS nhằm vận hành hoàn toàn trên gói Firebase Spark miễn phí.

### 1.4. Phương pháp nghiên cứu và quy trình thực hiện
1. **Phương pháp nghiên cứu tài liệu và phân tích hệ thống:** Nghiên cứu tài liệu chính thức của Flutter, Firebase, Cloud Firestore Security Rules, Google Gemini API, đặc tả MoMo Payment v2 và các công trình khoa học về RAG; áp dụng phân tích hướng đối tượng với UML (Use Case, Activity, Sequence, ER).
2. **Phương pháp phát triển lặp (Iterative & Incremental Development):** Chia hệ thống thành từng phân hệ độc lập (Core Models & Auth → Rooms & Search → Booking & Reviews → VIP & MoMo Payment → Chatbot RAG → Chat 1-1 → Admin 7 tabs → UI/UX & Footer), hoàn thiện và viết kiểm thử song song theo từng phân hệ.
3. **Phương pháp kiểm thử thực nghiệm:** Sử dụng bộ kiểm thử tự động `flutter analyze`, `flutter test` (Unit, Widget, HTTP Integration, Anti-Hallucination Evaluation, E2E) kết hợp kiểm thử thực tế trên trình duyệt Web (`https://phongtro-ai.web.app`).

### 1.5. Bố cục của báo cáo đồ án
Ngoài phần mở đầu, tài liệu tham khảo và phụ lục, nội dung chính của báo cáo được tổ chức thành 6 chương:
- **Chương 1 – Tổng quan đề tài:** Trình bày bối cảnh, khảo sát hiện trạng, mục tiêu, phạm vi và phương pháp nghiên cứu.
- **Chương 2 – Cơ sở lý thuyết và Công nghệ sử dụng:** Hệ thống hóa kiến thức nền tảng về Flutter/Dart, Firebase Serverless, Backend Proxy TypeScript, Google Gemini & RAG 3 bước, thanh toán MoMo HMAC-SHA256 và GitHub Actions.
- **Chương 3 – Phân tích và Thiết kế hệ thống:** Đặc tả yêu cầu, xây dựng đầy đủ sơ đồ Use Case (27 UC và 10 bảng đặc tả chi tiết), Activity, Sequence, kiến trúc hệ thống, thiết kế 16 collections Firestore và ma trận bảo mật.
- **Chương 4 – Xây dựng và Triển khai hệ thống:** Trình bày cấu trúc mã nguồn, cách hiện thực hóa từng module nghiệp vụ, Backend API và quy trình CI/CD.
- **Chương 5 – Kiểm thử và Đánh giá kết quả:** Báo cáo chiến lược kiểm thử, bảng kết quả 64/64 test cases tự động, kịch bản kiểm thử đầu-cuối và đánh giá khả năng chống ảo giác của Chatbot RAG.
- **Chương 6 – Kết luận và Hướng phát triển:** Tổng kết kết quả đạt được, phân tích hạn chế và đề xuất hướng nâng cấp.

---

## CHƯƠNG 2: CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG

### 2.1. Công nghệ phát triển đa nền tảng Flutter & Ngôn ngữ Dart
**Flutter** là bộ công cụ phát triển giao diện đa nền tảng mã nguồn mở do Google phát triển, cho phép biên dịch từ một cơ sở mã nguồn **Dart** duy nhất ra mã máy cho Android/iOS và JavaScript/Wasm cho Web. Kiến trúc của Flutter dựa trên nguyên lý cây Widget (*Everything is a Widget*) và công cụ dựng hình riêng (Skia/Impeller), giúp giao diện đồng nhất trên mọi kích thước màn hình.

Trong đề tài **TroTot**, Flutter & Dart được khai thác ở các khía cạnh chính:
- **Thiết kế đáp ứng (Responsive Web & Mobile):** Phân tách bố cục theo ngưỡng `screenWidth >= 850` (hoặc `768`/`1024` tùy màn hình). Trên Desktop Web, thanh điều hướng dưới đáy (`NavigationBar`) được thay thế bằng `DesktopHeader` cố định ở đỉnh trang; danh sách phòng chuyển sang dạng lưới nhiều cột linh hoạt (`SliverGrid` / `GridView`); màn hình Chat 1-1 hiển thị dạng 2 cột (Master–Detail) giúp thao tác thuận tiện như một ứng dụng web chuyên nghiệp.
- **Lập trình phản ứng với Stream:** Sử dụng `StreamBuilder` gắn với các luồng dữ liệu thời gian thực từ Cloud Firestore (tin nhắn Chat 1-1, lịch sử Chatbot AI, thông báo chưa đọc, danh sách phòng yêu thích) và quản lý vòng đời listener an toàn trong `StatefulWidget`.

### 2.2. Kiến trúc Serverless với Firebase & Firestore Security Rules
Thay vì tự quản trị máy chủ vật lý và CSDL quan hệ truyền thống, đồ án sử dụng nền tảng **Firebase** của Google theo mô hình Serverless (BaaS – *Backend as a Service*):
- **Firebase Authentication:** Quản lý phiên đăng nhập an toàn qua JWT (`IdToken`), hỗ trợ đăng ký/đăng nhập Email–Password và khôi phục mật khẩu qua email. Token được Backend sử dụng để xác minh danh tính người gọi API qua `admin.auth().verifyIdToken(...)`.
- **Cloud Firestore:** Cơ sở dữ liệu NoSQL hướng tài liệu (*Document–Collection*), hỗ trợ đồng bộ thời gian thực, truy vấn điều kiện (`where`), sắp xếp (`orderBy`), giao dịch nguyên tử (`runTransaction` – dùng cho bộ đếm rate limit `api_limits`) và ghi hàng loạt (`WriteBatch` – dùng khi kích hoạt gói VIP và seed 210 phòng mẫu).
- **Firestore Security Rules:** Lớp tường lửa thực thi ở phía máy chủ cho mọi truy vấn trực tiếp từ Client SDK. Quy tắc kiểm soát quyền đọc/ghi theo chủ sở hữu (`request.auth.uid`), vai trò (`role == 'admin'`), tách biệt quyền `get` và `list` (đặc biệt quan trọng cho `direct_chats` và `chat_histories`), khóa các trường nhạy cảm (`priority`, `packageType`, `packageExpiresAt`, `averageRating`, `totalReviews`, `role`, `status`) và ngăn người dùng tự ý đặt lại bộ đếm giới hạn AI (`api_limits`).

### 2.3. Giải pháp Backend Proxy Node.js/TypeScript và tái sử dụng mã nguồn
Trong thực tế triển khai trên gói Firebase miễn phí (Spark Plan), việc bật Cloud Functions v2 cần nâng cấp lên gói trả phí Blaze. Để khắc phục rào cản chi phí mà vẫn bảo đảm tuyệt đối nguyên tắc **không lưu khóa bí mật (`GEMINI_API_KEY`, `MOMO_ACCESS_KEY`, `MOMO_SECRET_KEY`) ở ứng dụng Client**, hệ thống áp dụng kiến trúc lai (*Hybrid Backend*):
- **`backend-shared/`**: Thư mục chứa lõi logic nghiệp vụ viết bằng **TypeScript** dùng chung: cấu hình MoMo (`momo_config.ts`), hàm ký & xác thực HMAC-SHA256 (`momo_crypto.ts`), hàm gọi Gemini API có cơ chế thử lại/fallback (`gemini_proxy.ts`) và các thao tác kích hoạt gói VIP/thu hồi gói hết hạn trên Firestore Admin SDK (`firestore_ops.ts`).
- **`payment-server/` (Express + TypeScript trên Render)**: Chạy miễn phí các endpoint HTTP phục vụ ứng dụng trực tiếp (`/aiChatProxy`, `/testGeminiConnection`, `/admin/aiKeyStatus`, `/createMoMoPayment`, `/momoIpnWebhook`, `/checkPaymentStatus`, `/momoSandboxCheckout`, `/momoSandboxConfirm`, `/recalculateRoomRating`, `/checkExpiredPromotions`).
- **`functions/` (Firebase Cloud Functions v2)**: Tái sử dụng cùng các hàm trong `backend-shared/` để cung cấp HTTPS Triggers, Firestore Triggers (`onReportCreatedAutoModerate`, `onReviewCreatedRecalculateRating`, `onReviewDeletedRecalculateRating`) và Scheduled Trigger (`checkExpiredPromotions`) sẵn sàng cho môi trường production Firebase Blaze.

### 2.4. Mô hình ngôn ngữ lớn (Google Gemini) và kỹ thuật RAG 3 bước
Các mô hình ngôn ngữ lớn (LLM) như **Google Gemini** có khả năng hiểu ngữ nghĩa câu hỏi tiếng Việt linh hoạt nhưng tồn tại nhược điểm cố hữu là **"ảo giác" (*Hallucination*)** — tức tự sinh ra phòng trọ, giá thuê hoặc mã phòng không hề có thật trong hệ thống.

Để khắc phục nhược điểm này, đồ án áp dụng kiến trúc **RAG (Retrieval-Augmented Generation) 3 bước** tối ưu cửa sổ ngữ cảnh:
1. **Bước 1 – Trích xuất ý định (`Intent Extraction`):** Chuyển đổi câu hỏi tự nhiên (ví dụ: *"Tìm phòng gần ĐH Thủy Lợi tầm 3tr5 có ban công"*) thành đối tượng có cấu trúc `UserSearchIntent` (`district: 'Đống Đa'`, `maxPrice: 3500000`, `amenities: ['Ban công']`). Hệ thống kết hợp bộ phân tích cục bộ siêu tốc (0ms, 0 token, nhận diện được cả các câu hỏi chi phí điện/nước/cọc để không nhầm với tìm phòng) và LLM intent extractor fallback cho câu mơ hồ.
2. **Bước 2 – Truy xuất & Xếp hạng (`Top-K Retrieval`):** Truy vấn tối đa 40 phòng trạng thái `available` từ Firestore, chấm điểm tương quan theo quận, mức giá, loại phòng, tiện ích và hạng tin VIP, chỉ chọn lọc **Top 5 phòng phù hợp nhất** thay vì nạp toàn bộ 210 phòng vào prompt.
3. **Bước 3 – Chèn ngữ cảnh & Sinh câu trả lời (`Context Injection & Generation`):** Đưa danh sách Top 5 phòng kèm `[MÃ: room_id]` và FAQ cấu hình từ Admin (`system_settings/ai_knowledge`) vào System Instruction gửi qua Backend Proxy tới Gemini API (`gemini-flash-latest` / `gemini-flash-lite-latest`). Câu trả lời trả về được trích xuất `[ROOM_ID: ...]` để dựng thẻ `Room` tương tác ngay trong khung chat, làm sạch tag thô và hiển thị bằng bộ dựng **Rich Markdown** (`ChatMarkdownContent`). Ngoài ra, hệ thống áp dụng **Rate Limiting 50 câu/ngày/user** và **Offline Fallback** sinh phản hồi từ dữ liệu truy xuất được khi mất kết nối API.

### 2.5. Quy trình thanh toán trực tuyến MoMo v2 AIO Gateway & chữ ký HMAC-SHA256
Cổng thanh toán **MoMo Payment Gateway v2** sử dụng cơ chế bảo mật dựa trên chữ ký điện tử **HMAC-SHA256** để đảm bảo toàn vẹn dữ liệu giao dịch giữa Merchant Server (`TroTot`) và máy chủ MoMo:
- Khi tạo đơn hàng (`createMoMoPayment`), server dựng chuỗi `rawSignature` chuẩn theo thứ tự tham số alphabet (`accessKey`, `amount`, `extraData`, `ipnUrl`, `orderId`, `orderInfo`, `partnerCode`, `redirectUrl`, `requestId`, `requestType`) rồi ký bằng `secretKey` (`MOMO_SECRET_KEY`).
- Khi MoMo gọi về `momoIpnWebhook` (hoặc khi người dùng xác nhận trên trang giả lập MoMo Sandbox nội bộ), server bắt buộc kiểm tra lại chữ ký điện tử (`verifyMoMoIpnSignature`) và trạng thái `completed` của đơn hàng (*Idempotency Check*) trước khi thực thi giao dịch batch kích hoạt gói VIP và lưu lịch sử thanh toán.

### 2.6. Kiểm thử tự động và quy trình CI/CD với GitHub Actions
Để bảo đảm chất lượng phần mềm xuyên suốt quá trình phát triển và mở rộng tính năng, đồ án kết hợp 4 tầng kiểm thử tự động trong Flutter (`flutter analyze` và `flutter test`): Unit Test cho mô hình/nghiệp vụ, Widget Test cho giao diện Responsive/Chatbot/Bản đồ/Footer, HTTP Integration Test bằng `MockClient` và Evaluation Test chống ảo giác cho Chatbot RAG. Toàn bộ quy trình kiểm thử, biên dịch backend TypeScript (`functions`, `payment-server`), build tệp **Android Release APK** và triển khai **Flutter Web** tự động lên **Firebase Hosting** được điều phối thông qua workflow GitHub Actions tại `.github/workflows/ci_cd.yml`.

---
## CHƯƠNG 3: PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

### 3.1. Phân tích yêu cầu hệ thống

#### 3.1.1. Xác định tác nhân (Actors)
Hệ thống **TroTot** phục vụ 4 nhóm tác nhân chính (cùng 2 hệ thống ngoại vi là Google Gemini API và MoMo Sandbox Gateway):
1. **Khách vãng lai (Guest):** Người dùng chưa đăng nhập ứng dụng. Có quyền xem danh sách phòng, tìm kiếm/lọc theo khu vực Hà Nội, xem chi tiết phòng, bản đồ Google Maps, đánh giá công khai, sử dụng các trang thông tin ở Footer và xem banner quảng bá. Các thao tác tương tác dữ liệu cá nhân được bảo vệ bởi `AuthGuard`.
2. **Người thuê phòng (Tenant – Role `user`):** Người dùng đã xác thực qua Firebase Auth. Có toàn bộ quyền của Khách cộng với: lưu/xóa phòng yêu thích, đặt lịch xem phòng và theo dõi trạng thái lịch hẹn, nhắn tin trực tiếp 1-1 với chủ trọ, sử dụng Chatbot AI (tối đa 50 lượt/ngày), viết đánh giá sau khi đã hoàn thành xem phòng, báo cáo tin vi phạm, nhận thông báo và cập nhật hồ sơ cá nhân.
3. **Chủ trọ / Người đăng tin (Landlord – Role `user`):** Dùng chung tài khoản phân quyền `user` trên hệ thống nhưng ở vai trò người cung cấp phòng. Có quyền tạo tin đăng mới (kèm tải ảnh, chi phí điện/nước/cọc, địa chỉ chuẩn Hà Nội), quản lý/chỉnh sửa/ẩn/xóa tin đăng, trả lời tin nhắn 1-1 từ người thuê, xác nhận hoặc từ chối lịch hẹn xem phòng, và mua gói tin VIP (Đồng/Bạc/Vàng) qua MoMo Sandbox.
4. **Quản trị viên (Admin – Role `admin`):** Vận hành và giám sát toàn hệ thống qua Admin Dashboard 7 phân hệ: xem thống kê tổng quan, kiểm duyệt/từ chối/khóa tin đăng, quản lý tài khoản và phân quyền người dùng, xử lý báo cáo vi phạm, gửi thông báo cá nhân/hệ thống, cấu hình tri thức/FAQ/model Chatbot AI và quản lý gói VIP & doanh thu.

#### 3.1.2. Yêu cầu chức năng (Functional Requirements)
- **FR1 – Xác thực & Guest Mode:** Đăng ký, đăng nhập Email/Password, khôi phục mật khẩu, kiểm tra trạng thái khóa tài khoản (`locked`), hỗ trợ chế độ Khách (`Guest Mode`) và cửa sổ điều hướng đăng nhập (`AuthGuard`).
- **FR2 – Tìm kiếm, Lọc & Xem chi tiết phòng:** Tìm theo từ khóa, lọc nâng cao (giá thuê, diện tích, loại hình phòng, tiện ích, quận/phường/đường tại Hà Nội), sắp xếp ưu tiên theo gói VIP (`Vàng > Bạc > Đồng > Thường`), xem gallery ảnh, chi phí điện/nước/cọc, thời gian đăng tin, bản đồ Google Maps và chỉ đường.
- **FR3 – Tương tác Người thuê ↔ Chủ trọ:** Lưu phòng yêu thích, đặt lịch xem phòng với trạng thái (`pending` → `confirmed`/`rejected` → `completed` / `cancelled`), Chat trực tiếp 1-1 thời gian thực theo phòng (`direct_chats`) kèm bộ đếm tin chưa đọc.
- **FR4 – Đánh giá & Kiểm duyệt tự động:** Đánh giá phòng (1–5 sao) chỉ khi có lịch hẹn `completed`; tố cáo vi phạm tạo bản ghi `reports` và tự động ẩn tin đăng khi đạt ngưỡng 5 báo cáo hợp lệ.
- **FR5 – Quản lý tin đăng & Gói VIP MoMo:** Đăng tin mới (`pending_approval`), quản lý tin, chọn mua gói Đồng/Bạc/Vàng, tạo đơn hàng `package_orders`, thanh toán MoMo Sandbox (chữ ký HMAC-SHA256 + IPN Webhook) và tự động cộng dồn/thu hồi khi hết hạn.
- **FR6 – Chatbot AI RAG 3 bước:** Hỗ trợ hội thoại đa lượt, trích xuất ý định `UserSearchIntent`, truy xuất Top 5 phòng khả dụng, nhúng thẻ phòng gợi ý tương tác, hiển thị Rich Markdown, giới hạn 50 lượt/ngày/user, lưu lịch sử phiên chat và có Offline Fallback.
- **FR7 – Quản trị hệ thống & Trang thông tin Footer:** Admin Dashboard 7 tab; Footer điều hướng tới các trang Giới thiệu, Quy chế hoạt động, Chính sách bảo mật, Giải quyết tranh chấp (gửi phiếu hỗ trợ vào `reports`), Điều khoản sử dụng và Hướng dẫn cài đặt ứng dụng.

#### 3.1.3. Yêu cầu phi chức năng (Non-Functional Requirements)
- **Hiệu năng & Đáp ứng:** Trích xuất ý định Chatbot cục bộ trong < 10 ms; truy vấn danh sách phòng có cache nhẹ; giao diện web và mobile phản hồi mượt mà, phân trang danh sách phòng hợp lý.
- **Bảo mật:** Tuyệt đối không lộ `GEMINI_API_KEY`, `MOMO_ACCESS_KEY`, `MOMO_SECRET_KEY` ở mã nguồn Flutter Client; xác thực IdToken trên mọi endpoint HTTP quan trọng; áp dụng Firestore Security Rules ngăn leo thang đặc quyền (`role`, `status`, `priority`, `averageRating`, `api_limits`).
- **Độ tin cậy & Khả dụng:** Chatbot tự động fallback sang bộ sinh câu trả lời offline khi mất kết nối Proxy; thanh toán MoMo kiểm tra idempotency chống kích hoạt trùng.
- **Khả năng bảo trì:** Tái sử dụng logic TypeScript qua `backend-shared/` cho cả `payment-server` và `functions`; kiểm soát chất lượng bằng `flutter analyze` và bộ kiểm thử tự động trong CI/CD.

---

### 3.2. Mô hình hóa Use Case

#### 3.2.1. Sơ đồ Use Case tổng quát toàn hệ thống

```mermaid
flowchart TB
    Guest["Khách (Guest)"] --> Tenant["Người thuê (User)"]
    Guest --> Landlord["Chủ trọ (User)"]
    Admin["Quản trị viên (Admin)"]

    subgraph TroTot ["Hệ thống TroTot (Web & Android)"]
        direction LR
        subgraph C1 [" "]
            direction TB
            UC_Auth["UC01–04: Xác thực &\nHồ sơ cá nhân"]
            UC_Search["UC05–08: Tìm kiếm, Lọc,\nMaps & Footer"]
            UC_Interact["UC09–13: Yêu thích, Lịch hẹn,\nĐánh giá & Tố cáo"]
            UC_Chat11["UC14–15: Chat 1-1\nNgười thuê – Chủ trọ"]
        end
        subgraph C2 [" "]
            direction TB
            UC_Chatbot["UC16–18: Chatbot AI RAG\n& Lịch sử chat"]
            UC_Room["UC19–21: Đăng tin &\nQuản lý phòng"]
            UC_VIP["UC22–24: Gói VIP &\nThanh toán MoMo"]
            UC_Admin["UC25–27: Admin 7 Tab\n& Kiểm duyệt"]
        end
    end

    Gemini["Google Gemini API"]
    MoMo["MoMo Sandbox API"]

    Guest --- UC_Auth
    Guest --- UC_Search
    Tenant --- UC_Interact
    Tenant --- UC_Chat11
    Tenant --- UC_Chatbot
    Landlord --- UC_Chat11
    Landlord --- UC_Room
    Landlord --- UC_VIP
    Admin --- UC_Admin

    UC_Chatbot -.-> Gemini
    UC_VIP -.-> MoMo

    style C1 fill:transparent,stroke:transparent
    style C2 fill:transparent,stroke:transparent
```

#### 3.2.2. Sơ đồ Use Case chi tiết theo nhóm chức năng

**a) Nhóm Tìm kiếm, Tương tác Người thuê & Chat 1-1**

```mermaid
flowchart TB
    Guest["Khách (Guest)"] --> Tenant["Người thuê (User)"]
    Landlord["Chủ trọ (User)"]

    subgraph SearchAndInteract ["Phân hệ Tìm kiếm, Tương tác & Chat 1-1"]
        direction LR
        subgraph S1 [" "]
            direction TB
            UC05["UC05: Tìm kiếm & Lọc"]
            UC06["UC06: Chi tiết & Maps"]
            UC08["UC08: Footer & Hỗ trợ"]
            UC09["UC09: Lưu yêu thích"]
            UC10["UC10: Đặt lịch xem"]
        end
        subgraph S2 [" "]
            direction TB
            UC11["UC11: Đánh giá sao"]
            UC12["UC12: Báo cáo vi phạm"]
            UC14["UC14: Chat 1-1 phòng"]
            UC15["UC15: Tin chưa đọc"]
        end
    end

    Guest --- UC05
    Guest --- UC06
    Guest --- UC08
    Tenant --- UC09
    Tenant --- UC10
    Tenant --- UC11
    Tenant --- UC12
    Tenant --- UC14
    Tenant --- UC15
    Landlord --- UC14
    Landlord --- UC15

    style S1 fill:transparent,stroke:transparent
    style S2 fill:transparent,stroke:transparent
```

**b) Nhóm Chatbot AI RAG, Quản lý tin, Thanh toán MoMo & Admin**

```mermaid
flowchart TB
    Tenant["Người thuê (User)"]
    Landlord["Chủ trọ (User)"]
    Admin["Quản trị viên (Admin)"]

    subgraph CoreAndAdmin ["Phân hệ Chatbot AI, Chủ trọ, VIP & Admin"]
        direction LR
        subgraph A1 [" "]
            direction TB
            UC16["UC16: Hỏi đáp AI RAG"]
            UC17["UC17: Lịch sử Chatbot"]
            UC19["UC19: Đăng tin mới"]
            UC20["UC20: Quản lý phòng/lịch"]
            UC22["UC22: Chọn gói VIP"]
        end
        subgraph A2 [" "]
            direction TB
            UC23["UC23: Thanh toán MoMo"]
            UC25["UC25: Duyệt / Ẩn tin"]
            UC26["UC26: User, Report, VIP"]
            UC27["UC27: Tri thức AI & TB"]
        end
    end

    Gemini["Google Gemini API"]
    MoMo["MoMo Gateway v2"]

    Tenant --- UC16
    Tenant --- UC17
    Landlord --- UC19
    Landlord --- UC20
    Landlord --- UC22
    Landlord --- UC23
    Admin --- UC25
    Admin --- UC26
    Admin --- UC27

    UC16 -.-> Gemini
    UC23 -.-> MoMo

    style A1 fill:transparent,stroke:transparent
    style A2 fill:transparent,stroke:transparent
```

#### 3.2.3. Bảng tổng hợp 27 Use Cases của hệ thống TroTot

| Mã UC | Tên Use Case | Tác nhân chính | Phân hệ |
|---|---|---|---|
| **UC01** | Đăng ký tài khoản mới | Khách | Tài khoản |
| **UC02** | Đăng nhập & Kiểm tra trạng thái khóa | Khách / User / Admin | Tài khoản |
| **UC03** | Khôi phục mật khẩu qua Email | Khách | Tài khoản |
| **UC04** | Cập nhật hồ sơ & Ảnh đại diện | Người thuê / Chủ trọ | Tài khoản |
| **UC05** | Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng | Khách / Người thuê | Tìm kiếm |
| **UC06** | Xem chi tiết phòng & Bản đồ Google Maps | Khách / Người thuê | Tìm kiếm |
| **UC07** | Sử dụng chế độ Khách (`AuthGuard`) | Khách | Tìm kiếm |
| **UC08** | Xem trang thông tin Footer & Gửi hỗ trợ tranh chấp | Khách / Người thuê | Thông tin & Hỗ trợ |
| **UC09** | Lưu / Bỏ lưu phòng yêu thích | Người thuê | Tương tác |
| **UC10** | Đặt lịch xem phòng & Theo dõi trạng thái | Người thuê | Đặt lịch |
| **UC11** | Đánh giá sao & Nhận xét phòng trọ | Người thuê | Đánh giá |
| **UC12** | Báo cáo tin đăng vi phạm | Người thuê | Kiểm duyệt |
| **UC13** | Xem & Đánh dấu đã đọc thông báo | Người thuê / Chủ trọ | Thông báo |
| **UC14** | Khởi tạo & Nhắn tin trực tiếp 1-1 theo phòng | Người thuê / Chủ trọ | Chat 1-1 |
| **UC15** | Quản lý danh sách hội thoại & Số tin chưa đọc | Người thuê / Chủ trọ | Chat 1-1 |
| **UC16** | Gửi câu hỏi & Nhận tư vấn từ Chatbot AI RAG | Người thuê / Chủ trọ | Chatbot AI |
| **UC17** | Xem lại, Tiếp tục hoặc Xóa phiên hội thoại AI cũ | Người thuê / Chủ trọ | Chatbot AI |
| **UC18** | Kiểm tra & Áp dụng hạn mức AI hàng ngày (`api_limits`) | Hệ thống / User | Chatbot AI |
| **UC19** | Đăng tin cho thuê phòng mới | Chủ trọ | Quản lý phòng |
| **UC20** | Chỉnh sửa, Đổi trạng thái, Ẩn/Xóa tin đăng | Chủ trọ | Quản lý phòng |
| **UC21** | Xác nhận / Từ chối / Hoàn thành lịch hẹn xem phòng | Chủ trọ | Đặt lịch |
| **UC22** | Chọn phòng & Chọn gói quảng bá VIP (Đồng/Bạc/Vàng) | Chủ trọ | Gói VIP |
| **UC23** | Thanh toán qua MoMo v2 Sandbox & Đối soát IPN | Chủ trọ / MoMo API | Thanh toán |
| **UC24** | Xem lịch sử đơn hàng & Gói VIP đang kích hoạt | Chủ trọ | Gói VIP |
| **UC25** | Kiểm duyệt, Từ chối, Khóa/Mở khóa tin đăng | Quản trị viên | Admin Dashboard |
| **UC26** | Quản lý User, Báo cáo vi phạm & Doanh thu VIP | Quản trị viên | Admin Dashboard |
| **UC27** | Cấu hình Tri thức/FAQ Chatbot AI & Gửi thông báo | Quản trị viên | Admin Dashboard |

#### 3.2.4. Đặc tả chi tiết các Use Case trọng tâm

**1) Đặc tả UC02: Đăng nhập & Kiểm tra trạng thái tài khoản**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC02 – Đăng nhập & Kiểm tra trạng thái tài khoản |
| **Tác nhân** | Khách vãng lai (User / Admin) |
| **Mô tả** | Người dùng xác thực bằng Email/Mật khẩu để sử dụng đầy đủ tính năng và điều hướng vào Giao diện chính hoặc Admin Dashboard. |
| **Tiền điều kiện** | Người dùng đã có tài khoản Firebase Auth hợp lệ; thiết bị có kết nối mạng. |
| **Hậu điều kiện** | Phiên đăng nhập được thiết lập; nếu tài khoản bị `locked`, hệ thống tự động đăng xuất và thông báo lý do. |
| **Luồng sự kiện chính** | 1. Người dùng nhập Email và Mật khẩu trên `LoginScreen`.<br>2. Hệ thống kiểm tra định dạng hợp lệ qua `AppValidator`.<br>3. Hệ thống gọi `FirebaseAuth.signInWithEmailAndPassword()`.<br>4. Đọc tài liệu `users/{uid}` trên Cloud Firestore để kiểm tra `status` và `role`.<br>5. Nếu `status == 'active'`, điều hướng vào `HomeScreen` (hoặc tùy chọn `AdminDashboardScreen` nếu `role == 'admin'`). |
| **Luồng phụ / Ngoại lệ** | - Sai email hoặc mật khẩu: hiển thị thông báo lỗi tiếng Việt thân thiện.<br>- Nếu `status == 'locked'`: gọi `signOut()` ngay lập tức và hiển thị cảnh báo tài khoản đã bị khóa. |

**2) Đặc tả UC05: Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC05 – Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng |
| **Tác nhân** | Khách vãng lai, Người thuê |
| **Mô tả** | Cho phép tìm kiếm phòng theo từ khóa đường/phố, lọc theo quận Hà Nội, giá, diện tích, loại hình, tiện ích và hiển thị dạng lưới phân trang. |
| **Tiền điều kiện** | Danh sách phòng trạng thái `available` đã được tải từ `rooms`. |
| **Hậu điều kiện** | Hiển thị danh sách phòng khớp tiêu chí, sắp xếp theo thứ tự `Vàng (3) > Bạc (2) > Đồng (1) > Thường (0)` và thời gian mới nhất. |
| **Luồng sự kiện chính** | 1. Người dùng nhập từ khóa trên thanh tìm kiếm hoặc chọn chip Quận trên `HomeTab`.<br>2. Tùy chọn bấm nút **Bộ lọc** để mở `RoomFilterSheet` chọn khoảng giá (1–15 triệu), diện tích (15–80m²), loại phòng và tiện ích.<br>3. Hệ thống lọc và sắp xếp lại danh sách phòng (`effectivePriority` giảm dần, sau đó `packageStartAt`/`createdAt` giảm dần).<br>4. Hiển thị tối đa 18–24 phòng/trang kèm thanh phân trang `HomePaginationBar`. |
| **Luồng phụ / Ngoại lệ** | - Không có phòng nào khớp: hiển thị trạng thái rỗng kèm nút **"Đặt lại bộ lọc"**. |

**3) Đặc tả UC10 & UC21: Đặt lịch xem phòng và Xử lý lịch hẹn**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC10 / UC21 – Đặt lịch xem phòng và Xử lý lịch hẹn |
| **Tác nhân** | Người thuê (khởi tạo), Chủ trọ (xử lý) |
| **Mô tả** | Người thuê chọn ngày giờ muốn đến xem phòng thực tế; chủ trọ xác nhận, từ chối hoặc đánh dấu đã hoàn thành xem phòng. |
| **Tiền điều kiện** | Người thuê đã đăng nhập (`AuthGuard`); phòng đang ở trạng thái `available`. |
| **Hậu điều kiện** | Bản ghi mới lưu trong `bookings` (`status: 'pending'`), chủ trọ nhận thông báo; khi chuyển `completed`, người thuê đủ điều kiện viết đánh giá. |
| **Luồng sự kiện chính** | 1. Tại `RoomDetailScreen`, người thuê bấm **"ĐẶT LỊCH XEM PHÒNG"**.<br>2. Chọn ngày, khung giờ và nhập ghi chú gửi lên Firestore `bookings`.<br>3. Hệ thống tạo thông báo cho chủ trọ trong `notifications`.<br>4. Chủ trọ mở màn hình quản lý lịch hẹn và chọn **Xác nhận** (`confirmed`) hoặc **Từ chối** (`rejected`).<br>5. Sau khi gặp xem phòng xong, chủ trọ bấm **Hoàn thành** (`completed`). |
| **Luồng phụ / Ngoại lệ** | - Khách chưa đăng nhập bấm nút: `AuthGuard` hiển thị popup yêu cầu đăng nhập.<br>- Người thuê có thể tự **Hủy lịch** (`cancelled`) khi lịch còn ở trạng thái `pending`. |

**4) Đặc tả UC11: Đánh giá sao & Nhận xét phòng trọ**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC11 – Đánh giá sao & Nhận xét phòng trọ |
| **Tác nhân** | Người thuê |
| **Mô tả** | Người thuê đã từng xem phòng thực tế gửi đánh giá 1–5 sao và nhận xét công khai cho phòng. |
| **Tiền điều kiện** | Người thuê có ít nhất 1 booking thuộc phòng đó ở trạng thái `completed`. |
| **Hậu điều kiện** | Tài liệu `reviews` được tạo; `averageRating` và `totalReviews` của phòng được tính lại từ Backend. |
| **Luồng sự kiện chính** | 1. Người thuê mở mục Đánh giá trong `RoomDetailScreen`.<br>2. `ReviewService` kiểm tra điều kiện có booking `completed`.<br>3. Người thuê chọn 1–5 sao và nhập nhận xét.<br>4. Client ghi review vào `reviews`, sau đó gọi endpoint `/recalculateRoomRating` (hoặc Firestore trigger) để server cập nhật `averageRating` và `totalReviews` lên `rooms/{roomId}`. |
| **Luồng phụ / Ngoại lệ** | - Chưa có booking `completed`: hệ thống chặn gửi đánh giá và thông báo lý do.<br>- Firestore Rules khóa quyền ghi `averageRating` từ client để tránh giả mạo điểm sao. |

**5) Đặc tả UC12: Báo cáo vi phạm & Auto-moderation**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC12 – Báo cáo tin đăng vi phạm |
| **Tác nhân** | Người thuê / Khách đã đăng nhập |
| **Mô tả** | Người dùng tố cáo tin đăng có dấu hiệu lừa đảo, sai sự thật hoặc nội dung không phù hợp. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; mỗi người dùng chỉ báo cáo 1 lần/phòng hoặc theo quy định. |
| **Hậu điều kiện** | Tạo tài liệu trong `reports`; nếu phòng tích lũy ≥ 5 báo cáo chưa xử lý, tin đăng tự động chuyển sang `hidden`. |
| **Luồng sự kiện chính** | 1. Người dùng bấm icon cờ báo cáo trên `RoomDetailScreen`.<br>2. Chọn lý do vi phạm và nhập mô tả chi tiết.<br>3. Hệ thống lưu bản ghi vào collection `reports`.<br>4. Trigger `onReportCreatedAutoModerate` đếm tổng số báo cáo của phòng; nếu `>= 5` sẽ tự động chuyển `rooms/{roomId}.status = 'hidden'` và thông báo cho chủ trọ & Admin. |
| **Luồng phụ / Ngoại lệ** | - Admin có thể xem danh sách trong tab **Báo cáo vi phạm**, chọn **Khôi phục tin** hoặc **Khóa tin/Khóa tài khoản**. |

**6) Đặc tả UC14: Nhắn tin trực tiếp 1-1 Người thuê ↔ Chủ trọ**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC14 – Nhắn tin trực tiếp 1-1 theo ngữ cảnh phòng |
| **Tác nhân** | Người thuê, Chủ trọ |
| **Mô tả** | Tạo hoặc mở lại phòng chat riêng tư giữa người thuê và chủ trọ gắn với phòng đang quan tâm. |
| **Tiền điều kiện** | Người dùng đã đăng nhập và không phải chủ sở hữu của chính phòng đó. |
| **Hậu điều kiện** | Tài liệu `direct_chats/{chatId}` và tin nhắn trong `messages` được đồng bộ thời gian thực; `unreadCounts` của người nhận tăng lên 1. |
| **Luồng sự kiện chính** | 1. Tại `RoomDetailScreen`, người thuê bấm nút **"Nhắn tin"**.<br>2. `DirectChatService` tạo `chatId` xác định (`roomId_tenantId_ownerId`) bằng `get` an toàn rồi khởi tạo/cập nhật document trong `direct_chats`.<br>3. Giao diện `ChatDetailScreen` hiển thị thẻ phòng ghim ở đầu và các gợi ý câu hỏi nhanh (*"Phòng còn trống không ạ?"*, *"Cho em xin lịch xem phòng"*).<br>4. Người dùng có thể nhập văn bản, mở bảng chọn **biểu tượng cảm xúc (emoji)** theo 3 chủ đề (*Cảm xúc*, *Cử chỉ*, *Phòng trọ*), hoặc chọn **gửi ảnh từ thiết bị** (tự động nén dung lượng, xem trước kèm chú thích tùy chọn và bấm phóng to toàn màn hình).<br>5. Khi gửi, hệ thống ghi vào `direct_chats/{chatId}/messages` (`type: 'text'` hoặc `'image'`), cập nhật `lastMessage` (`📷 Đã gửi một ảnh` nếu gửi ảnh) và tăng `unreadCounts[receiverId]`.<br>6. Khi người nhận mở hội thoại, `markAsRead()` đặt `unreadCounts[myUid] = 0`. |
| **Luồng phụ / Ngoại lệ** | - Nếu người bấm là chính chủ phòng: hiển thị thông báo *"Đây là tin đăng của bạn"*.<br>- Trên Web Desktop (`>= 850px`), `ChatListScreen` hiển thị dạng 2 cột cho phép chuyển nhanh giữa nhiều cuộc trò chuyện. |

**7) Đặc tả UC16: Gửi câu hỏi & Nhận tư vấn Chatbot AI RAG 3 bước**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC16 – Gửi câu hỏi & Nhận tư vấn Chatbot AI RAG 3 bước |
| **Tác nhân** | Người thuê / Chủ trọ, Google Gemini API |
| **Mô tả** | Trợ lý ảo phân tích câu hỏi tự nhiên, kiểm tra quota ngày, truy xuất phòng thật trên Firestore và phản hồi kèm thẻ phòng gợi ý. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; lượt hỏi trong ngày `< 50`. |
| **Hậu điều kiện** | Lưu tin nhắn user & model vào `chat_histories/{sessionId}/messages`; bộ đếm `api_limits/{uid}` tăng 1; câu trả lời hiển thị Rich Markdown và thẻ phòng thực tế. |
| **Luồng sự kiện chính** | 1. Người dùng nhập câu hỏi hoặc chọn gợi ý nhanh trong `AiChatSheet`.<br>2. `AiRateLimitService.checkAndIncrement` chạy Firestore Transaction tăng bộ đếm (hoặc reset về `1` nếu đã qua `resetAt`).<br>3. Nếu chưa có phiên, `AiService` tạo document `chat_histories/{sessionId}` sau khi kiểm tra quota thành công.<br>4. `RagChatService` trích xuất `UserSearchIntent`, truy vấn & xếp hạng **Top 5 phòng `available`** từ Firestore.<br>5. Gửi `userMessage` + ngữ cảnh Top 5 phòng + FAQ + 6 tin gần nhất tới `POST /aiChatProxy` kèm Firebase IdToken.<br>6. Backend xác thực token, gọi Gemini API, trả về nội dung; client trích xuất `[ROOM_ID: ...]`, làm sạch tag thừa và hiển thị bằng `ChatMarkdownContent` kèm `RoomCard` nhúng. |
| **Luồng phụ / Ngoại lệ** | - Vượt 50 câu/ngày: ném `RateLimitExceededException` và hiện SnackBar cảnh báo cam.<br>- Hỏi chi phí sinh hoạt (ví dụ *"100k tiền nước"*): nhận diện là FAQ, không gán nhầm làm ngân sách tìm phòng.<br>- Lỗi mạng/Proxy: kích hoạt `_generateSmartOfflineResponse` từ dữ liệu Top 5 phòng/FAQ cục bộ. |

**8) Đặc tả UC17: Xem lại, Tiếp tục hoặc Xóa phiên hội thoại AI cũ**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC17 – Quản lý lịch sử phiên hội thoại Chatbot AI |
| **Tác nhân** | Người thuê / Chủ trọ |
| **Mô tả** | Cho phép xem danh sách các cuộc trò chuyện AI trước đây, mở lại nội dung tin nhắn cũ để tiếp tục hỏi đáp hoặc xóa phiên không cần thiết. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; Firestore Rules cho phép chủ phiên (`userId == auth.uid`) đọc/xóa `chat_histories/{sessionId}` và `messages`. |
| **Hậu điều kiện** | Hiển thị đúng danh sách tin nhắn của phiên được chọn, giữ nguyên các thẻ phòng gợi ý đã lưu. |
| **Luồng sự kiện chính** | 1. Người dùng bấm biểu tượng Lịch sử trên thanh tiêu đề `AiChatSheet`.<br>2. Hệ thống stream danh sách `chat_histories` theo `userId` (preview đã làm sạch Markdown).<br>3. Người dùng chọn một phiên → cache stream tin nhắn theo `sessionId` và chuyển về giao diện hội thoại.<br>4. Nếu phiên gặp lỗi kết nối hoặc là phiên trống từ lần lỗi trước, hiển thị rõ nút **Thử lại** hoặc **Xóa phiên trống này**. |
| **Luồng phụ / Ngoại lệ** | - Bấm icon thùng rác để xóa phiên và toàn bộ subcollection `messages` bằng `WriteBatch`. |

**9) Đặc tả UC19 & UC20: Đăng tin & Quản lý phòng trọ**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC19 / UC20 – Đăng tin & Quản lý tin đăng phòng trọ |
| **Tác nhân** | Chủ trọ |
| **Mô tả** | Chủ trọ tạo bài đăng mới kèm tối đa 6 ảnh, chi phí, địa chỉ Hà Nội và theo dõi/cập nhật trạng thái tin. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; các trường bắt buộc hợp lệ. |
| **Hậu điều kiện** | Tài liệu phòng mới được tạo trong `rooms` với trạng thái bắt buộc `pending_approval` (chờ Admin duyệt) và hạn mặc định 10 ngày. |
| **Luồng sự kiện chính** | 1. Chủ trọ mở `CreateRoomScreen`, chọn ảnh từ thiết bị (nén tự động phía client), nhập tiêu đề, giá, diện tích, cọc, điện, nước, chọn Quận/Phường/Đường, tiện ích.<br>2. Lưu bài đăng lên `rooms` với `ownerId = auth.uid`, `status = 'pending_approval'`.<br>3. Chủ trọ vào `MyRoomsScreen` (giao diện lưới có bộ lọc) để xem trạng thái duyệt, chỉnh sửa, đổi trạng thái `available`/`rented`, hoặc bấm nâng cấp gói VIP. |
| **Luồng phụ / Ngoại lệ** | - Client cố tình gán `status = 'available'` ngay khi tạo: bị Firestore Rules từ chối. |

**10) Đặc tả UC22 & UC23: Mua gói VIP & Thanh toán MoMo Sandbox**

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC22 / UC23 – Mua gói quảng bá VIP & Thanh toán MoMo v2 Sandbox |
| **Tác nhân** | Chủ trọ, MoMo Payment Gateway v2 |
| **Mô tả** | Chủ trọ nâng cấp tin đăng lên gói Đồng/Bạc/Vàng để ưu tiên vị trí hiển thị và gắn huy hiệu nổi bật. |
| **Tiền điều kiện** | Chủ trọ có ít nhất 1 phòng đang hoạt động; đã chọn gói (`bronze`, `silver` hoặc `gold`). |
| **Hậu điều kiện** | Đơn hàng `package_orders` hoàn tất (`completed`), giao dịch lưu tại `payment_transactions`, phòng cập nhật `packageType`/`priority`/`packageExpiresAt`, tạo `room_promotions` và thông báo thành công. |
| **Luồng sự kiện chính** | 1. Chủ trọ chọn gói trên `PackagesScreen` → xác nhận phòng & thanh toán trên `OrderConfirmationScreen`.<br>2. Client gọi `POST /createMoMoPayment` kèm IdToken.<br>3. Server kiểm tra quyền sở hữu phòng, đọc giá chuẩn từ `package_plans`, tạo `orderId` & chữ ký `HMAC-SHA256`, gửi MoMo API hoặc dựng trang Sandbox Checkout (`payUrl`).<br>4. Người dùng thanh toán trên MoMo / Sandbox Checkout.<br>5. MoMo gửi callback tới `/momoIpnWebhook` (hoặc client gọi `/checkPaymentStatus`).<br>6. Server xác minh chữ ký, kiểm tra idempotency và thực thi `activatePromotionBatch` cập nhật đồng thời 5 collection (`rooms`, `room_promotions`, `package_orders`, `payment_transactions`, `notifications`). |
| **Luồng phụ / Ngoại lệ** | - Người dùng hủy hoặc thanh toán thất bại: đơn hàng ghi nhận `failed`, gói VIP của phòng không thay đổi.<br>- Đang còn gói hạng thấp và nâng cấp lên hạng cao: số ngày còn lại của gói cũ được cộng bảo lưu vào thời hạn mới. |

---

### 3.3. Biểu đồ hoạt động (Activity Diagrams)

#### 3.3.1. Biểu đồ hoạt động: Quy trình Đăng tin & Kiểm duyệt phòng

```mermaid
flowchart LR
    Start(["1. Chủ trọ\nĐăng tin"]) --> InputForm["2. Nhập tin &\nkiểm tra hợp lệ"]
    InputForm -- "Lỗi" --> InputForm
    InputForm -- "Hợp lệ" --> SavePending["3. Lưu room\npending_approval"]
    SavePending --> AdminReview{"4. Admin\nduyệt?"}
    AdminReview -- "Từ chối" --> SetRejected(["5a. rejected +\nThông báo"])
    AdminReview -- "Duyệt" --> CheckReports{"5b. available\nBáo cáo >= 5?"}
    CheckReports -- "Có" --> AutoHide(["Auto-hide\n(hidden)"])
    CheckReports -- "Không" --> ActiveListing(["Hiển thị\ntrên sàn"])
```

#### 3.3.2. Biểu đồ hoạt động: Quy trình Thanh toán gói VIP qua MoMo Sandbox

```mermaid
flowchart LR
    Start(["1. Chọn Gói VIP\n-> /createMoMoPayment"]) --> VerifyServer{"2. Token &\nChủ phòng?"}
    VerifyServer -- "Sai" --> EndFail(["Lỗi 401/403"])
    VerifyServer -- "Đúng" --> SignMoMo["3. Ký HMAC-SHA256\n& mở MoMo payUrl"]
    SignMoMo --> UserPay{"4. Kết quả\nthanh toán?"}
    UserPay -- "Hủy / Lỗi" --> MarkFail(["Cập nhật failed\n& báo thất bại"])
    UserPay -- "OK" --> VerifyIPN{"5. IPN HMAC đúng\n& Chưa xử lý?"}
    VerifyIPN -- "Idempotent" --> ShowSuccess(["Thành công\n(ResultScreen)"])
    VerifyIPN -- "Hợp lệ" --> BatchActivate(["6. Batch kích hoạt VIP\n& Hiện Thành công"])
```

#### 3.3.3. Biểu đồ hoạt động: Luồng Chatbot AI RAG 3 bước

```mermaid
flowchart LR
    Start(["1. User gửi\ncâu hỏi"]) --> CheckLimit{"2. api_limits\n< 50/ngày?"}
    CheckLimit -- "Vượt" --> EndStop(["Báo hết lượt\ntrong ngày"])
    CheckLimit -- "Hợp lệ" --> Step1["3. Lưu tin & B1:\nTrích SearchIntent"]
    Step1 --> IsSearch{"4. Hỏi tìm\nphòng?"}
    IsSearch -- "Có" --> Step2["B2: Top 5 phòng\nFirestore"]
    IsSearch -- "FAQ" --> SkipRooms["Không gán\nphòng trọ"]
    Step2 --> Step3["5. B3: Gọi Proxy\nGemini / Offline"]
    SkipRooms --> Step3
    Step3 --> RenderUI(["6. Tách ROOM_ID &\nhiện Rich Markdown"])
```

---

### 3.4. Biểu đồ tuần tự (Sequence Diagrams)

#### 3.4.1. Biểu đồ tuần tự: Tư vấn phòng trọ qua Chatbot AI RAG Proxy

```mermaid
sequenceDiagram
    actor U as Người dùng
    participant App as AiChatSheet /<br/>AiService
    participant FS as Cloud<br/>Firestore
    participant RAG as RagChat<br/>Service
    participant Server as Backend<br/>AI Proxy
    participant AI as Google<br/>Gemini API

    U->>App: Nhập câu hỏi và bấm Gửi
    App->>FS: checkAndIncrement(<br/>api_limits/uid)
    FS-->>App: Hợp lệ (count <= 50)
    App->>FS: Lưu chat_histories & tin user
    App->>RAG: executeRagChat(userMessage)
    RAG->>RAG: Bước 1: extractIntent()
    RAG->>FS: Bước 2: Query<br/>Top 5 phòng
    FS-->>RAG: Danh sách phòng phù hợp
    RAG->>Server: POST /aiChatProxy<br/>(IdToken + Prompt + Top 5)
    Server->>Server: Verify Token & đọc GEMINI_API_KEY
    Server->>AI: generateContent(<br/>model, prompt)
    AI-->>Server: Nội dung +<br/>[ROOM_ID]
    Server-->>RAG: JSON { text }
    RAG->>RAG: Tách ROOM_ID & làm sạch text
    RAG-->>App: RagChatResult
    App->>FS: Lưu tin model & cập nhật session
    App-->>U: Hiện Rich Markdown + Thẻ phòng
```

#### 3.4.2. Biểu đồ tuần tự: Thanh toán Gói VIP MoMo Sandbox & IPN Webhook

```mermaid
sequenceDiagram
    actor L as Chủ trọ
    participant App as PackageService<br/>(Client)
    participant Server as Payment Server /<br/>Cloud Function
    participant MoMo as MoMo v2<br/>Sandbox
    participant DB as Cloud<br/>Firestore

    L->>App: Chọn phòng + Gói Vàng -> Thanh toán
    App->>Server: POST /createMoMoPayment<br/>(IdToken, roomId, packageId)
    Server->>DB: Kiểm tra chủ phòng<br/>& giá gói
    Server->>Server: Ký HMAC-SHA256 & tạo orderId
    Server->>DB: Lưu package_orders<br/>(pending)
    Server->>MoMo: Gửi yêu cầu thanh toán<br/>AIO v2
    MoMo-->>Server: Trả về payUrl
    Server-->>App: { orderId, payUrl }
    App-->>L: Mở payUrl thanh toán
    L->>MoMo: Xác nhận thanh toán thành công
    MoMo->>Server: POST /momoIpnWebhook<br/>(resultCode = 0, signature)
    Server->>Server: Verify HMAC & kiểm tra Idempotency
    Server->>DB: Batch kích hoạt VIP<br/>& thông báo
    App->>Server: Polling /checkPaymentStatus
    Server-->>App: { status: 'completed' }
    App-->>L: Hiện PaymentResultScreen
```

#### 3.4.3. Biểu đồ tuần tự: Chat trực tiếp 1-1 Người thuê ↔ Chủ trọ

```mermaid
sequenceDiagram
    actor T as Người thuê
    participant ChatUI as RoomDetail /<br/>ChatScreen
    participant Service as DirectChat<br/>Service
    participant FS as Cloud<br/>Firestore
    actor L as Chủ trọ

    T->>ChatUI: Bấm "Nhắn tin" tại trang phòng
    ChatUI->>Service: createOrGetChat(<br/>tenant, landlord, room)
    Service->>FS: get(direct_chats/<br/>uid1_uid2_roomId)
    alt Chưa có cuộc trò chuyện
        Service->>FS: set(direct_chats, participants)
    end
    Service-->>ChatUI: Trả về DirectChat
    T->>ChatUI: Gửi "Phòng còn trống không ạ?"
    ChatUI->>Service: sendMessage(chatId, text)
    Service->>FS: Batch thêm msg &<br/>tăng unreadCounts
    FS-->>L: Real-time Stream cập nhật tin mới
    L->>ChatUI: Mở ChatDetailScreen -> markAsRead()
    ChatUI->>FS: Cập nhật unreadCounts[chủ trọ] = 0
```

---

### 3.5. Thiết kế kiến trúc tổng thể hệ thống
Hệ thống **TroTot** được tổ chức theo mô hình phân lớp (*Layered Architecture*) kết hợp *Hybrid Serverless* nhằm tách biệt rõ tầng giao diện, tầng nghiệp vụ, tầng dữ liệu và biên bảo mật máy chủ:

```mermaid
flowchart LR
    subgraph ClientTier ["1. Flutter Client (Web & Android)"]
        direction TB
        UI["Presentation UI\n(Home, Maps, Chat 1-1,\nAiChat, Admin 7 Tab)"]
        Guard["Core & Guards\n(AuthGuard, AdminGuard)"]
        Data["Data Services &\n13 Domain Models"]
        UI --> Guard
        UI --> Data
    end

    subgraph FirebaseTier ["2. Hạ tầng Firebase"]
        direction TB
        Auth["Firebase Auth (JWT)"]
        Rules["Firestore Rules"]
        Firestore["Cloud Firestore\n(16 Collections)"]
        Hosting["Firebase Hosting\n(phongtro-ai.web.app)"]
        Auth --> Rules --> Firestore
    end

    subgraph BackendTier ["3. Backend Tin cậy (Node/TS)"]
        direction TB
        Shared["backend-shared/\n(MoMo, Gemini, Ops)"]
        Render["payment-server\n(Render Express)"]
        Functions["functions\n(Cloud Functions v2)"]
        Shared --> Render
        Shared --> Functions
    end

    subgraph ExternalTier ["4. Dịch vụ Ngoài"]
        direction TB
        GMaps["Google Maps\nEmbed & Chỉ đường"]
        Gemini["Google\nGemini API"]
        MoMo["MoMo Gateway\nv2 Sandbox"]
    end

    Data -- "Firebase SDK" --> Rules
    Data -- "HTTPS + IdToken" --> Render
    Render -- "Admin SDK" --> Firestore
    Functions -- "Admin SDK" --> Firestore
    UI -- "URL / Iframe" --> GMaps
    Render --> Gemini
    Render --> MoMo
```

---

### 3.6. Thiết kế cơ sở dữ liệu NoSQL trên Cloud Firestore

#### 3.6.1. Sơ đồ quan hệ dữ liệu mức khái niệm (ER Diagram)

```mermaid
erDiagram
    USERS ||--o{ ROOMS : "owns"
    USERS ||--o{ BOOKINGS : "books"
    ROOMS ||--o{ BOOKINGS : "has"
    USERS ||--o{ REVIEWS : "writes"
    ROOMS ||--o{ REVIEWS : "receives"
    USERS ||--o{ REPORTS : "submits"
    ROOMS ||--o{ REPORTS : "reported"
    USERS ||--o{ NOTIFICATIONS : "notifies"
    USERS ||--o{ CHAT_HISTORIES : "asks"
    USERS ||--o{ DIRECT_CHATS : "chats"
    ROOMS ||--o{ DIRECT_CHATS : "topic"
    USERS ||--|| API_LIMITS : "quota"
    ROOMS ||--o{ PACKAGE_ORDERS : "promotes"
    USERS ||--o{ PACKAGE_ORDERS : "orders"
    PACKAGE_PLANS ||--o{ PACKAGE_ORDERS : "plan"
    PACKAGE_ORDERS ||--o{ PAYMENT_TRANSACTIONS : "pays"
    ROOMS ||--o| ROOM_PROMOTIONS : "active"

    USERS {
        string uid PK
        string role
    }
    ROOMS {
        string roomId PK
        string ownerId FK
        string packageType
    }
    BOOKINGS {
        string bookingId PK
        string roomId FK
        string status
    }
    PACKAGE_ORDERS {
        string orderId PK
        string roomId FK
        string status
    }
```

#### 3.6.2. Đặc tả chi tiết 16 Collections cấp cao nhất & 2 Subcollection trên Cloud Firestore

Hệ thống tổ chức dữ liệu theo mô hình NoSQL hướng tài liệu với **16 collection cấp cao nhất** (liên kết logic qua Document ID và Reference ID, không phải khóa ngoại vật lý SQL) và **2 subcollection** tin nhắn (`chat_histories/{sessionId}/messages`, `direct_chats/{chatId}/messages`). Toàn bộ đặc tả trường dữ liệu, bảng quan hệ và quy trình vòng đời được tài liệu hóa chi tiết trong `DATABASE_RELATIONSHIP.md`:

| STT | Tên Collection | Document ID | Các trường dữ liệu chính | Tham chiếu & Mục đích |
|---:|---|---|---|---|
| 1 | `users` | `{uid}` (Auth UID) | `uid`, `email`, `fullName`, `phoneNumber`, `avatarUrl`, `role` (`user`/`admin`), `status` (`active`/`blocked`), `createdAt`, `updatedAt` | Lưu hồ sơ người dùng & phân quyền |
| 2 | `rooms` | Auto-ID / `room_real_XXX` | `ownerId`, `title`, `description`, `price`, `area`, `address`, `district`, `ward`, `street`, `deposit`, `electricityPrice`, `waterPrice`, `averageRating`, `totalReviews`, `images`, `amenities`, `roomType`, `status` (`pending_approval`/`available`/`rented`/`hidden`/`rejected`), `packageType`, `priority`, `packageStartAt`, `packageExpiresAt`, `createdAt`, `expiredAt` | Kho tin đăng phòng trọ (`ownerId` → `users/{uid}`) |
| 3 | `favorites` | `{userId}_{roomId}` | `userId`, `roomId`, `createdAt` | Lưu phòng yêu thích chống trùng lặp (`userId` → `users`, `roomId` → `rooms`) |
| 4 | `bookings` | Auto-ID | `roomId`, `roomTitle`, `roomAddress`, `roomPrice`, `roomImage`, `userId`, `userName`, `userPhone`, `userEmail`, `ownerId`, `appointmentDate`, `phone`, `note`, `status` (`pending`/`confirmed`/`cancelled`/`completed`), `createdAt` | Lịch hẹn xem phòng (`userId`/`ownerId` → `users`, `roomId` → `rooms`) |
| 5 | `reviews` | Auto-ID | `roomId`, `userId`, `userName`, `userAvatar`, `ownerId`, `rating` (1–5), `comment`, `isVerifiedRenter`, `createdAt` | Đánh giá phòng trọ công khai (`roomId` → `rooms`, `userId`/`ownerId` → `users`) |
| 6 | `reports` | Auto-ID | `roomId`, `roomTitle`, `reporterId`, `reporterEmail`, `reason`, `description`, `status` (`pending`/`resolved`/`dismissed`), `adminNote`, `resolvedAt`, `createdAt` | Tố cáo vi phạm & phiếu tranh chấp Footer |
| 7 | `notifications` | Auto-ID | `recipientId` (`uid`/`all`/`admin`), `senderId`, `bookingId`, `reviewId`, `roomId`, `orderId`, `type`, `title`, `body`, `isRead`, `createdAt` | Thông báo thời gian thực kèm chứng từ tham chiếu |
| 8 | `chat_histories` | Auto-ID (`sessionId`) | `userId`, `title`, `lastMessage`, `createdAt`, `updatedAt` + subcollection `messages` (`sender`, `text`, `suggestedRoomIds`, `createdAt`) | Phiên hội thoại Chatbot AI RAG (`userId` → `users`) |
| 9 | `direct_chats` | `{roomId}_{tenantId}_{ownerId}` | `roomId`, `roomTitle`, `roomPrice`, `roomImage`, `tenantId`, `ownerId`, `participants`, `lastMessage`, `lastSenderId`, `lastMessageAt`, `unreadCounts`, `createdAt`, `updatedAt` + subcollection `messages` (`senderId`, `senderName`, `text`, `imageUrl`, `type`, `isRead`, `createdAt`) | Hội thoại Chat 1-1 Người thuê ↔ Chủ trọ |
| 10 | `api_limits` | `{userId}` | `userId`, `requestCount`, `resetAt`, `updatedAt` | Kiểm soát hạn mức 50 lượt hỏi AI/ngày |
| 11 | `system_settings` | `ai_knowledge` | `botName`, `modelName`, `temperature`, `systemPrompt`, `faqs`, `updatedAt` | Cấu hình công khai Chatbot AI (cấm chứa `apiKey`) |
| 12 | `system_secrets` | `ai_config` | `apiKey`, `updatedAt` | Lưu secret Gemini (chỉ Server Admin SDK đọc; Client bị chặn tuyệt đối) |
| 13 | `package_plans` | `bronze`/`silver`/`gold` | `id`, `name`, `price`, `durationDays`, `priority`, `badgeText`, `colorHex`, `description`, `benefits`, `isPopular` | Bảng giá và cấu hình 3 gói VIP |
| 14 | `package_orders` | `TROTOT_{ts}_{hex}` | `orderId`, `userId`, `userEmail`, `roomId`, `roomTitle`, `packageId`, `packageName`, `amount`, `durationDays`, `priority`, `status`, `paymentMethod`, `transactionId`, `payUrl`, `paidAt`, `startAt`, `expiresAt`, `createdAt`, `updatedAt` | Đơn hàng mua gói VIP (`userId` → `users`, `roomId` → `rooms`, `packageId` → `package_plans`) |
| 15 | `payment_transactions` | `MOMO_{transId}` | `orderId`, `userId`, `roomId`, `amount`, `gateway`, `transId`, `resultCode`, `message`, `payType`, `rawResponse`, `createdAt` | Lịch sử giao dịch đối soát cổng MoMo Sandbox |
| 16 | `room_promotions` | `{roomId}` | `roomId`, `ownerId`, `packageId`, `packageName`, `priority`, `status` (`active`/`expired`/`cancelled`), `startAt`, `expiresAt`, `lastOrderId`, `updatedAt` | Trạng thái gói VIP hiện hành của từng phòng |

#### 3.6.3. Quy tắc toàn vẹn tham chiếu, Vòng đời xóa dữ liệu & Composite Indexes
- **Kiểm tra tham chiếu trước khi ghi:** Xác minh `users/{ownerId}` tồn tại và không bị `blocked` trước khi tạo `rooms`; xác minh `rooms/{roomId}` tồn tại và `status == 'available'` trước khi tạo `bookings`; chặn tự đặt lịch hoặc tự đánh giá phòng của chính mình; chuẩn hóa `favorites` theo Document ID xác định `{userId}_{roomId}` chống trùng lặp.
- **Vòng đời xóa & vô hiệu hóa dữ liệu:**
  - *Khi xóa `Room` (`RoomService.deleteRoom` & trigger `onRoomDeletedCleanup`):* Tự động xóa `favorites` tham chiếu `roomId`, hủy các `bookings` đang `'pending'`/`'confirmed'` (vẫn giữ lịch sử đã hoàn tất), chuyển `room_promotions` đang `'active'` sang `'cancelled'`, và bảo toàn nguyên vẹn `package_orders`, `payment_transactions`, `reports`, `reviews` phục vụ kiểm toán.
  - *Khi khóa `User` (`AdminService.toggleUserBlock`):* Chuyển `users/{uid}.status = 'blocked'`, tự động ẩn các phòng `'available'` của chủ trọ đó (`hiddenByAccountBlock: true`, khôi phục lại khi mở khóa) và chặn mọi thao tác ghi qua hàm `isNotBlocked()` trong `firestore.rules`.
  - *Khi xóa `User` (`deleteUserAccount` Cloud Function):* Bảo vệ không xóa Quản trị viên cuối cùng, dọn `favorites`, `api_limits/{uid}`, thông báo cá nhân, `chat_histories` kèm subcollection `messages`, xóa/thu dọn `rooms`, hủy `bookings` mở, giữ lại lịch sử tài chính (`package_orders`, `payment_transactions`, `reports`) và xóa tài khoản Firebase Authentication.
- **Composite Indexes (`firestore.indexes.json`):** Khai báo 10 chỉ mục kết hợp cho `favorites` (`userId, roomId`), `bookings` (`userId, roomId, status`; `ownerId, appointmentDate`), `reviews` (`userId, roomId`; `roomId, createdAt`), `package_orders` (`userId, createdAt`; `status, createdAt`), `room_promotions` (`status, expiresAt`; `ownerId, status`) và `notifications` (`recipientId, createdAt`).

---

### 3.7. Thiết kế cơ chế bảo mật và ma trận phân quyền

Hệ thống áp dụng phòng thủ đa lớp thông qua `firestore.rules` (tích hợp hàm `isNotBlocked()` và kiểm tra `exists(...)` đối với document tham chiếu) kết hợp Backend Admin SDK:

| Collection | Khách (Chưa đăng nhập) | User thường (`role == 'user'`, `status != 'blocked'`) | Admin (`role == 'admin'`) |
|---|---|---|---|
| `users/{uid}` | Không được đọc/ghi | Đọc profile; chỉ sửa profile của mình (cấm sửa `role`, `status`) | Toàn quyền đọc, khóa/mở khóa, phân quyền, xóa |
| `rooms/{roomId}` | Đọc công khai | Tạo phòng khi `status == 'pending_approval'` & tài khoản không bị khóa; chỉ sửa/xóa phòng mình (cho phép chuyển `'available'` → `'rented'`, cấm sửa `averageRating`, `totalReviews`, `priority`, `package*`) | Toàn quyền duyệt, từ chối, ẩn, khôi phục, xóa |
| `favorites` | Không | Đọc/tạo/xóa cho chính mình khi `rooms/{roomId}` tồn tại | Đọc & xóa |
| `bookings` | Không | Tạo khi `rooms/{roomId}` tồn tại & `ownerId != auth.uid`; đọc/cập nhật khi là người đặt hoặc chủ phòng | Toàn quyền |
| `reviews` | Đọc công khai | Tạo khi `rooms/{roomId}` tồn tại, `ownerId != auth.uid`, rating 1–5; cấm sửa/xóa sau khi đăng | Đọc & xóa review vi phạm |
| `reports` | Không | Tạo báo cáo mới (khi không bị khóa) hoặc phiếu tranh chấp | Đọc, xử lý & xóa |
| `chat_histories` | Không | Đọc/ghi/xóa phiên & subcollection `messages` của chính mình (`get`/`list` tách biệt) | Toàn quyền |
| `direct_chats` | Không | Chỉ `get`/`list`/gửi tin nhắn (`text` ≤ 2.000 ký tự hoặc `type == 'image'` kèm `imageUrl` ≤ 750 KB) khi `auth.uid in participants` và `rooms/{roomId}` tồn tại | Toàn quyền |
| `api_limits/{uid}` | Không | Đọc/tăng counter của mình; chỉ được reset về `1` khi hết hạn `resetAt` | Toàn quyền |
| `system_settings` | Không | Chỉ đọc cấu hình công khai (cấm trường `apiKey`) | Đọc & ghi cấu hình (cấm chứa `apiKey`) |
| `system_secrets` | Chặn tuyệt đối (`false`) | Chặn tuyệt đối (`false`) | Chỉ Admin ghi; Backend Admin SDK đọc |
| `package_orders`, `payment_transactions`, `room_promotions` | Chỉ đọc `room_promotions` | Chỉ đọc đơn hàng & giao dịch của mình; cấm client tự tạo/kích hoạt | Chỉ Admin / Backend Admin SDK được ghi |

---
## CHƯƠNG 4: XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG

### 4.1. Môi trường phát triển và cấu trúc thư mục dự án

#### 4.1.1. Công cụ và phiên bản sử dụng
- **Flutter SDK:** `3.47.x` (Channel `stable`) — **Dart SDK:** `^3.13.4`
- **Các thư viện Flutter chính (`pubspec.yaml`):** `firebase_core (^4.15.0)`, `firebase_auth (^6.7.0)`, `cloud_firestore (^6.10.0)`, `http (^1.6.0)`, `intl (^0.20.3)`, `image_picker (^1.1.2)`, `url_launcher (^6.3.3)`, `cupertino_icons (^1.0.8)`, `web (^1.1.1)`.
- **Backend & Hạ tầng:** Node.js 18, TypeScript, Express (triển khai trên Render), Firebase Cloud Functions v2, Firebase Authentication, Cloud Firestore, Firebase Hosting (`phongtro-ai.web.app`).

#### 4.1.2. Cấu trúc tổ chức mã nguồn dự án
```text
room_finder_app/
├── .github/workflows/ci_cd.yml         # Pipeline CI/CD tự động (Analyze, Test, Build APK & Deploy Web)
├── DATABASE_RELATIONSHIP.md            # Tài liệu thiết kế & chuẩn hóa quan hệ 16 collection Firestore
├── firestore.rules                     # Quy tắc bảo mật phân quyền Cloud Firestore (tích hợp isNotBlocked())
├── firestore.indexes.json              # Khai báo 10 Composite Indexes cho truy vấn Firestore
├── firebase.json                       # Cấu hình Firebase Hosting, Firestore Rules/Indexes & Cloud Functions
├── scripts/
│   └── firestore_integrity_migration.mjs # Script kiểm tra toàn vẹn, Backup JSON & Migration Dry-Run an toàn
├── lib/
│   ├── main.dart                       # Khởi tạo Firebase, routing hệ thống (/home, /chats, /info, /admin...)
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── guards/                     # AuthGuard (Guest Mode), AdminGuard
│   │   └── utils/app_validator.dart    # Kiểm tra hợp lệ biểu mẫu
│   ├── domain/models/                  # 14 Domain Models (Room, RoomSearchCriteria, AppUser, Booking, Review, DirectChat...)
│   ├── data/                           # 11 Services & 41 phòng mẫu địa chỉ thật Hà Nội (mock_data.dart)
│   └── presentation/
│       ├── auth/                       # SplashScreen, LoginScreen (toàn khung), RegisterScreen, ForgotPasswordScreen
│       ├── home/                       # HomeScreen, HomeTab (Banner, Danh mục, Phòng nổi bật, Khu vực), FavoritesTab
│       ├── search/                     # SearchResultsScreen (/search), AreaPickerDialog, SearchRoomListItem, SearchRightSidebar
│       ├── room/                       # RoomDetailScreen (2 cột + Tin tương tự), RoomSellerSidebarCard, CreateRoomScreen
│       ├── chat/                       # ChatListScreen (Split-view Web), ChatDetailScreen (Emoji + Ảnh)
│       ├── package/                    # PackagesScreen, OrderConfirmationScreen, PaymentProcessing/Result
│       ├── profile/                    # ProfileTab, GuestProfileTab, EditProfileSheet
│       ├── info/                       # InfoPageScreen & InfoPageData (6 trang Footer hoàn chỉnh)
│       ├── admin/                      # AdminDashboardScreen + 7 tabs quản trị tối ưu Sliver & phân trang
│       └── widgets/                    # RoomCard, RoomGoogleMapCard, AppButtonStyle, AppImage (LRU Cache), AppLogo
├── backend-shared/                     # Lõi TypeScript dùng chung (momo_config, momo_crypto, gemini_proxy, firestore_ops)
├── payment-server/                     # Server Express Node.js/TS chạy trên Render (AI Proxy + MoMo Sandbox)
├── functions/                          # Firebase Cloud Functions v2 & Triggers (onRoomDeletedCleanup, deleteUserAccount...)
└── test/                               # 16 file kiểm thử tự động (81 test cases)
```

---

### 4.2. Triển khai các phân hệ chính trên Flutter Client

#### 4.2.1. Phân hệ Xác thực, Giao diện Đăng nhập tối giản, Chế độ Khách (`Guest Mode`) & Hồ sơ
- **Trang Đăng nhập (`LoginScreen`):** Thiết kế theo phong cách tối giản chuyên nghiệp với ảnh nền thương hiệu toàn khung (`assets/images/login_bg.jpg`), loại bỏ các chi tiết và icon trang trí dư thừa, đặt thẻ form nổi bật bên phải trên nền chuyển sắc dịu (Desktop/Web) và bố cục responsive phủ tối dịu (Mobile), kèm các liên kết chính sách hoạt động trực tiếp tới `/info/privacy`, `/info/terms`, `/info/regulations`.
- `AuthService` đóng gói thao tác Firebase Authentication và đồng bộ tài liệu người dùng trên `users/{uid}`. Ngay sau khi đăng nhập thành công, ứng dụng kiểm tra trường `status`; nếu tài khoản đang ở trạng thái `'locked'`, phiên bị thu hồi tức thì để bảo vệ hệ thống.
- `AuthGuard.requireLogin(context, featureName: ...)` cho phép người dùng chưa đăng nhập vẫn trải nghiệm mượt mà Trang chủ, tìm kiếm, lọc khu vực và xem chi tiết phòng (`GuestProfileTab`), đồng thời hiển thị bảng nhắc đăng nhập lịch sự khi chạm vào các tính năng cần định danh (Lưu phòng, Đặt lịch, Chat 1-1, Chatbot AI, Đăng tin, Báo cáo).

#### 4.2.2. Phân hệ Trang chủ, Trang Kết quả Tìm kiếm (`/search`), Dữ liệu Hà Nội & Tối ưu hiệu năng
- **Trang chủ khám phá & Phòng nổi bật (`HomeTab`, `DesktopHeader`):** Header độ tương phản cao (`#1A1A2E` trên nền trắng), ô tìm kiếm và nút chọn khu vực `Hà Nội`. Giao diện Trang chủ hiển thị **Hero Banner Carousel** (giữ nguyên chất lượng ảnh gốc 2172×724px), dải **Danh mục cho thuê**, mục **Phòng trọ nổi bật** (lưới 8 phòng ưu tiên VIP/mới nhất kèm nút *Xem tất cả*), danh sách **Quận/Huyện Hà Nội** và **Khoảng giá nhanh**. Mọi thao tác tìm kiếm hoặc chọn bộ lọc từ Trang chủ đều điều hướng sang trang kết quả chuyên biệt `/search`.
- **Trang Kết quả Tìm kiếm chuyên biệt (`SearchResultsScreen`, `RoomSearchCriteria`):** Hiển thị Breadcrumb, tiêu đề động theo khu vực/từ khoá và nút *Lưu tìm kiếm*; dải bộ lọc ngang (`Lọc`, `Khu vực`, `Loại phòng`, `Khoảng giá`, `Diện tích`, `Tiện ích`, `Xoá lọc`); hộp thoại **Tìm theo khu vực (`AreaPickerDialog`)** lọc theo Tỉnh/Thành → Quận/Huyện → Phường/Xã + tìm gần tôi; dải icon chọn nhanh loại phòng; sắp xếp (*Liên quan trước*, *Tin mới nhất*, *Giá thấp trước*, *Giá cao trước*); chuyển đổi chế độ **Danh sách ngang (`SearchRoomListItem`) / Lưới (`RoomCard`)** và cột phải gợi ý lọc nhanh (`SearchRightSidebar`).
- **41 phòng trọ mẫu địa chỉ thật tại Hà Nội (`mock_data.dart`):** Bộ địa chỉ thực tế *Số nhà + Đường/Phố + Phường + Quận + Hà Nội* trải đều các quận nội thành, mỗi phòng dùng ảnh bìa độc lập không trùng lặp (giữ nguyên độ phân giải gốc, không giảm chất lượng), trạng thái `'normal'` và quy tắc `firestore.rules` cho phép Admin nạp dữ liệu mẫu trực tiếp.
- **Tối ưu hiệu năng Web & Admin:** Áp dụng bộ nhớ đệm TTL 30 giây và khử trùng lặp request đồng thời trong `RoomService`, truy vấn đếm phía máy chủ `.count().get()` trong `AdminService`, nạp lười tab (`AdminDashboardScreen`), `CustomScrollView` + `SliverGrid`/`SliverList` phân trang 24 mục (`AdminRoomsTab`), bộ nhớ đệm LRU giải mã Base64 (`AppImage`) và cấu hình `Cache-Control` bất biến trong `firebase.json`.
- **Bản đồ vị trí (`RoomGoogleMapCard`) & Footer (`InfoPageScreen`):** Chuẩn hóa địa chỉ Google Maps kèm nút *Sao chép*, *Mở Google Maps*, *Chỉ đường*; triển khai 6 trang thông tin Footer đầy đủ chức năng.

#### 4.2.3. Phân hệ Chi tiết Tin đăng 2 cột, Đặt lịch, Đánh giá & Chat trực tiếp 1-1
- **Trang Chi tiết Tin đăng 2 cột (`RoomDetailScreen`, `RoomSellerSidebarCard`, `SimilarRoomsSection`):** Trên màn hình Desktop, phía trên hiển thị Breadcrumb điều hướng; cột trái chứa bộ sưu tập ảnh, thông số, bản đồ Google Maps, chi phí điện nước, tiện ích, mô tả và đánh giá; **cột phải** bố trí thẻ thông tin chủ phòng (Avatar, tên, trạng thái hoạt động, số tin đăng, hiện/sao chép SĐT, nút **`Chat với chủ phòng`**, **`Đặt lịch xem phòng`** và dải **`Chat nhanh:`** gửi câu hỏi mẫu trực tiếp vào hội thoại). Cuối trang bổ sung khối **`Tin đăng tương tự`** tự động gợi ý các phòng cùng khu vực, loại phòng và tầm giá kèm nút **`Xem thêm`**.
- **Hiển thị thời gian đăng & hạng tin đồng bộ:** `Room` chuẩn hóa hiển thị `postedTimeAgo`, hạn hiển thị 10 ngày và đồng bộ 4 hạng tin duy nhất (`Thường`, `Đồng`, `Bạc`, `Vàng`).
- **`MyRoomsScreen` & `AdminRoomsTab`:** Thiết kế dạng lưới (`GridView`) trực quan giúp chủ trọ và Admin xem ảnh bìa, giá, thời gian đăng, badge gói VIP hiệu lực và thực hiện các thao tác sửa/ẩn/duyệt nhanh chóng.
- **Chat 1-1 Thời gian thực (`DirectChatService`, `ChatListScreen`, `ChatDetailScreen`):** Dùng khóa xác định `roomId_tenantId_ownerId`, cập nhật `unreadCounts` bằng `FieldValue.increment(1)` trong `WriteBatch`, hiển thị dạng 2 cột trên Web Desktop và ghim thẻ thông tin phòng ở đầu cuộc trò chuyện. Khung soạn tin hỗ trợ **bảng chọn biểu tượng cảm xúc (emoji)** chia 3 nhóm (*Cảm xúc*, *Cử chỉ*, *Phòng trọ*) chèn trực tiếp tại vị trí con trỏ, và **gửi ảnh từ thiết bị** (tự động nén đa mức qua `AppImage.compressImage` bảo đảm an toàn dưới ngưỡng Firestore, hiển thị thanh xem trước kèm chú thích tùy chọn và xem phóng to toàn màn hình bằng `InteractiveViewer`).

#### 4.2.4. Phân hệ Chatbot AI RAG 3 bước & Hiển thị Rich Markdown
- **`AiRateLimitService`:** Dùng `runTransaction` bảo đảm kiểm soát atomic 50 lượt/ngày/người dùng trong `api_limits/{userId}`. Khi sang ngày mới (`shouldResetQuota` kiểm tra `resetAt`), bộ đếm tự động reset về `1` phù hợp với quy tắc cập nhật trong `firestore.rules`.
- **`AiService`:** Chỉ tạo document `chat_histories/{sessionId}` sau khi vượt qua kiểm tra hạn mức nhằm tránh sinh session rỗng khi gặp lỗi; đồng thời `AiChatSheet` cache stream hội thoại, xử lý rõ trạng thái lỗi/thử lại và cho phép xóa nhanh phiên trống.
- **`RagChatService`:** Trích xuất `UserSearchIntent` cục bộ 0ms (hỗ trợ các cụm từ đại học lớn như ĐH Thủy Lợi → Đống Đa, ĐH Bách Khoa → Hai Bà Trưng, ĐHQG → Cầu Giấy... và tách riêng câu hỏi chi phí sinh hoạt như *"100k tiền nước"* để không gợi ý nhầm phòng), chấm điểm lấy **Top 5 phòng**, chèn ngữ cảnh gửi qua `/aiChatProxy` và làm sạch tag `[ROOM_ID: ...]` sau khi dựng thẻ gợi ý.
- **`ChatMarkdownContent`:** Phân tích và định dạng **in đậm**, *in nghiêng*, `code`, danh sách đánh số (`1.`, `2.`), gạch đầu dòng đa cấp (`•`, `◦`), khung callout *Mẹo nhỏ / Lưu ý* nền xanh nhạt, hỗ trợ chọn văn bản (`SelectionArea`) và nút **Sao chép** văn bản sạch.

#### 4.2.5. Phân hệ Gói VIP & Thanh toán MoMo Sandbox
- Hỗ trợ 3 gói: **Gói Đồng (15.000đ / 7 ngày – Priority 1)**, **Gói Bạc (39.000đ / 15 ngày – Priority 2)**, **Gói Vàng (69.000đ / 30 ngày – Priority 3)**.
- Chuỗi màn hình hoàn chỉnh: `PackagesScreen` → `OrderConfirmationScreen` → `PaymentProcessingScreen` (mở trang MoMo/Sandbox Checkout & polling trạng thái mỗi 3 giây) → `PaymentResultScreen`, cùng `MyPackagesScreen` theo dõi lịch sử giao dịch.

#### 4.2.6. Phân hệ Quản trị viên (`AdminDashboardScreen` – 7 tab)
1. **Tổng quan:** Thống kê người dùng, tổng phòng, phòng trống/chờ duyệt/đã thuê, báo cáo chờ xử lý, tổng doanh thu VIP.
2. **Quản lý tin đăng:** Lọc theo trạng thái (`pending_approval`, `available`, `rented`, `rejected`, `hidden`), duyệt/từ chối kèm lý do, ẩn/khôi phục tin.
3. **Quản lý người dùng:** Tìm kiếm, khóa/mở khóa tài khoản, chuyển đổi vai trò `user`/`admin`.
4. **Báo cáo vi phạm:** Xem danh sách báo cáo phòng & phiếu tranh chấp từ Footer, xử lý khôi phục hoặc khóa tin.
5. **Gửi thông báo:** Gửi thông báo broadcast tới toàn hệ thống hoặc cá nhân.
6. **Trợ lý AI & Tri thức:** Cấu hình `botName`, `modelName`, `temperature`, `systemPrompt`, danh sách `faqs`, kiểm tra trạng thái key (`getServerAiKeyStatus`) và kiểm thử kết nối Gemini Proxy (`testGeminiConnection`).
7. **Gói VIP & Doanh thu:** Quản lý cấu hình `package_plans`, thống kê đơn hàng `package_orders` và đối soát giao dịch `payment_transactions`.

---

### 4.3. Triển khai Backend Proxy (`payment-server`), `functions` và `backend-shared`

Bảng dưới đây liệt kê toàn bộ các endpoint HTTP và Cloud Functions Triggers đã triển khai trong `payment-server/src/server.ts` và `functions/src/index.ts` dùng chung lõi `backend-shared/`:

| Thành phần | Tên Route / Trigger | Phương thức / Sự kiện | Chức năng chính & Bảo mật |
|---|---|---|---|
| **Health Check** | `/`, `/health` | `GET` | Kiểm tra trạng thái sống của Backend Server trên Render |
| **MoMo Payment** | `/createMoMoPayment` | `POST` (Auth) | Xác minh IdToken & chủ phòng; đọc giá từ `package_plans`; ký HMAC-SHA256 tạo `payUrl` |
| **MoMo IPN** | `/momoIpnWebhook` | `POST` (Webhook) | Xác thực chữ ký `verifyMoMoIpnSignature`, kiểm tra idempotency, gọi `activatePromotionBatch` |
| **MoMo Polling** | `/checkPaymentStatus` | `POST` (Auth) | Đối soát kết quả từ MoMo Query API hoặc Sandbox và kích hoạt gói nếu `resultCode == 0` |
| **MoMo Sandbox UI** | `/momoSandboxCheckout`, `/momoSandboxConfirm` | `GET` / `POST` | Trang cổng thanh toán giả lập nội bộ cho phép kiểm thử đầy đủ luồng thành công/hủy mà không phụ thuộc ví thật |
| **AI Chat Proxy** | `/aiChatProxy` | `POST` (Auth) | Xác minh IdToken, đọc `GEMINI_API_KEY` (env hoặc `system_secrets`), gọi Gemini kèm model fallback |
| **AI Admin Tools** | `/testGeminiConnection`, `/admin/aiKeyStatus` | `POST` / `GET` (Admin) | Kiểm tra kết nối Gemini thực tế và trạng thái cấu hình API Key từ Admin Dashboard |
| **Rating Sync** | `/recalculateRoomRating` | `POST` (Auth) | Tính lại `averageRating` & `totalReviews` từ collection `reviews` và cập nhật lên `rooms/{roomId}` |
| **Promo Sweeper** | `/checkExpiredPromotions` | `POST` / Schedule | Thu hồi các gói VIP đã hết hạn (`expiresAt <= now`) về tin thường và gửi thông báo |
| **Auto-moderation** | `onReportCreatedAutoModerate` | Firestore `onDocumentCreated` | Tự động ẩn tin (`status = 'hidden'`) khi số lượng báo cáo chưa xử lý cho phòng đạt `>= 5` |
| **Review Triggers** | `onReviewCreatedRecalculateRating`, `onReviewDeletedRecalculateRating` | Firestore Triggers | Tự động tính lại điểm trung bình phòng ngay khi có đánh giá mới hoặc xóa đánh giá |
| **Room Cleanup** | `onRoomDeletedCleanup` | Firestore `onDocumentDeleted` | Tự động xóa `favorites`, hủy `bookings` mở và hủy `room_promotions` active khi phòng bị xóa |
| **Account Lifecycle** | `deleteUserAccount` | `POST` (Auth / Admin) | Xóa tài khoản an toàn (bảo vệ Admin cuối cùng), dọn `favorites`, `api_limits`, `chat_histories/messages`, `rooms`, giữ lịch sử tài chính và xóa Firebase Auth |

---

### 4.4. Thiết lập quy trình tự động hóa CI/CD và triển khai thực tế
Workflow `.github/workflows/ci_cd.yml` tự động kích hoạt khi có sự kiện `push` vào nhánh `main`/`develop` hoặc `pull_request` vào `main`, gồm 5 job tuần tự và song song:
1. **`flutter_analyze_and_test`:** Cài đặt Flutter `3.47.x`, chạy `flutter pub get`, `flutter analyze` và toàn bộ `flutter test`.
2. **`functions_build` & `payment_server_build`:** Chạy song song trên Node.js 18, thực thi `npm ci` và `npm run build` để kiểm tra biên dịch TypeScript cho cả hai backend.
3. **`build_android_apk`:** Chạy sau khi 3 job kiểm tra trên thành công trên nhánh `main`; thiết lập Java 17 + Flutter, build `flutter build apk --release` và xuất artifact `trotot-release-apk` (lưu 14 ngày).
4. **`build_web`:** Build `flutter build web --release`, lưu artifact `trotot-web-build` và triển khai tự động lên **Firebase Hosting (Live Channel)** tại địa chỉ `https://phongtro-ai.web.app` bằng `FirebaseExtended/action-hosting-deploy@v0`.

---

## CHƯƠNG 5: KIỂM THỬ VÀ ĐÁNH GIÁ KẾT QUẢ

### 5.1. Chiến lược và môi trường kiểm thử
Quá trình kiểm thử được thực hiện kết hợp giữa kiểm thử tự động cục bộ/CI và kiểm thử nghiệm thu thực tế trên trình duyệt Web (`https://phongtro-ai.web.app`) với 4 cấp độ:
- **Static Analysis (`flutter analyze`):** Quét toàn bộ mã nguồn Dart tìm lỗi cú pháp, kiểu dữ liệu, async `BuildContext` và quy ước lint (`flutter_lints`).
- **Unit Test & Model Resilience Test:** Kiểm tra logic tính hạn gói VIP, chuẩn hóa dữ liệu cũ (`diamond` → `gold`), parse dữ liệu lỗi/thiếu trường, tính toán thời gian đăng, thuật toán reset quota `AiRateLimitService`, làm sạch Markdown và logic chuẩn hóa địa chỉ Google Maps.
- **Widget & Evaluation Test:** Kiểm thử giao diện `RoomCard`, `HomeBannerCarousel`, `RoomGoogleMapCard`, điều hướng trang `InfoPageScreen`, `ChatListScreen`, `ChatMarkdownContent`, `Header` độ tương phản cao, và 6 bài đánh giá RAG chống ảo giác (`chatbot_evaluation_test.dart`).
- **HTTP Integration Test:** Mô phỏng các request HTTP tới Proxy AI và MoMo Payment Server bằng `http.testing.MockClient` để kiểm tra xử lý phản hồi thành công, lỗi mạng và chữ ký xác thực.

### 5.2. Kết quả kiểm thử tự động
Kết quả chạy kiểm thử toàn hệ thống sau lần chỉnh sửa cuối cùng đạt **0 lỗi phân tích tĩnh (`No issues found!`)** và **81/81 test cases passed (tỉ lệ đạt 100%, 0 fail, 0 skip)** phân bổ trên 16 tệp kiểm thử:

| STT | Tệp kiểm thử (`test/`) | Số test | Nội dung trọng tâm đã kiểm chứng | Kết quả |
|---:|---|---:|---|---|
| 1 | `admin_models_test.dart` | 11 | Model `AppUser`, `Report`, `AppNotification`, `Room` (`diamond` → `gold`), `ChatSession`, `Booking`, `Review`, kiểm chứng 41 phòng mẫu địa chỉ thật, toàn bộ `'normal'`, ảnh bìa độc lập không trùng | **Pass (11/11)** |
| 2 | `database_relationships_test.dart` | 10 | Kiểm chứng 23 kịch bản quan hệ 16 collection + 2 subcollection, kiểm tra tham chiếu `createRoom`/`createBooking`/`toggleFavorite`/`addReview`, vòng đời xóa `Room`/`User`, khóa tài khoản (`isNotBlocked()`), tách biệt `system_secrets` & 10 Composite Indexes | **Pass (10/10)** |
| 3 | `ai_service_test.dart` | 9 | Chuẩn hóa tên model Gemini (`flash`, `3.8`, deprecated `1.5`/`2.0`), trích xuất ý định `extractIntent`, ngữ cảnh `[MÃ: room_id]`, logic `shouldResetQuota` & `computeEndOfDay`, parse `ChatMessage`/`ChatSession` an toàn | **Pass (9/9)** |
| 4 | `package_system_test.dart` | 9 | Gói Đồng/Bạc/Vàng, `isPromotedActive`, hết hạn tự về `'normal'`, thứ tự sắp xếp `Vàng > Bạc > Đồng > Thường`, mở rộng thời hạn nâng cấp gói | **Pass (9/9)** |
| 5 | `chatbot_evaluation_test.dart` | 6 | 6 kịch bản đánh giá RAG: trích xuất đa tiêu chí, ánh xạ ĐH Hà Nội, phân biệt chào hỏi/FAQ/tiền nước (`isRoomSearchQuery == false`), xếp hạng Top 5 và **chống ảo giác `[ROOM_ID]`** | **Pass (6/6)** |
| 6 | `e2e_user_journey_test.dart` | 6 | Hành trình người dùng đầu – cuối từ Guest Mode, điều hướng chọn gói VIP truyền `roomId`, sắp xếp ưu tiên và xử lý hết hạn | **Pass (6/6)** |
| 7 | `direct_chat_test.dart` | 6 | Parse `DirectChat` & `DirectChatMessage` (văn bản và ảnh kèm chú thích), đếm tin chưa đọc, bật bảng emoji chèn biểu tượng vào ô nhập và giao diện khách trên `ChatListScreen` | **Pass (6/6)** |
| 8 | `http_proxy_integration_test.dart` | 4 | Kiểm thử tích hợp HTTP Proxy AI (`/aiChatProxy`, `/testGeminiConnection`) và MoMo (`/createMoMoPayment`, `/checkPaymentStatus`) | **Pass (4/4)** |
| 9 | `search_and_detail_layout_test.dart` | 4 | Logic lọc/sắp xếp `RoomSearchCriteria`, thuật toán `findSimilarRooms`, giao diện `SearchResultsScreen` + `AreaPickerDialog` và bố cục `RoomDetailScreen` 2 cột + `SimilarRoomsSection` | **Pass (4/4)** |
| 10 | `footer_info_pages_test.dart` | 3 | Điều hướng 6 trang Footer tới `InfoPageScreen`, chuyển mục sidebar, gửi phiếu tranh chấp và mở hướng dẫn tải app | **Pass (3/3)** |
| 11 | `room_google_map_card_test.dart` | 3 | Khử trùng lặp địa chỉ `P.`/`Q.`/`Phường`/`Quận`, sinh URL nhúng/tìm kiếm/chỉ đường và render widget `RoomGoogleMapCard` | **Pass (3/3)** |
| 12 | `chat_markdown_content_test.dart` | 2 | Loại bỏ ký tự `**` thô, tag `[ROOM_ID: ...]` và tiền tố bot thừa; render in đậm, in nghiêng, danh sách đánh số và callout *Mẹo nhỏ* | **Pass (2/2)** |
| 13 | `home_banner_carousel_test.dart` | 2 | Hiển thị banner carousel Desktop (mũi tên 2 bên + chấm chỉ báo) và Mobile (tỉ lệ khung hình) | **Pass (2/2)** |
| 14 | `performance_cache_test.dart` | 2 | Kiểm thử giải mã Base64 qua LRU Cache trong `AppImage` (`gaplessPlayback`) và bộ nhớ đệm hiển thị ảnh hiệu năng cao | **Pass (2/2)** |
| 15 | `widget_test.dart` | 2 | Tính toán nhãn thời gian `postedTimeAgo` và kiểm thử dựng thẻ `RoomCard` | **Pass (2/2)** |
| 16 | `header_ui_test.dart` | 1 | Hiển thị nút tròn Header độ tương phản cao (`#1A1A2E` trên nền trắng), chip vị trí và badge số lượng (`12`, `99+`) | **Pass (1/1)** |
| | **Tổng cộng** | **81** | **Toàn bộ mã nguồn & kiểm thử đạt `flutter analyze: No issues found!`** | **81/81 Pass (100%)** |

### 5.3. Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT)

| Mã kịch bản | Kịch bản kiểm thử thực tế | Kết quả mong đợi & Ghi nhận | Trạng thái |
|---|---|---|---|
| **UAT-01** | Truy cập Web chưa đăng nhập → Lọc quận Cầu Giấy → Bấm xem chi tiết phòng → Xem Google Maps → Bấm Lưu phòng | Hiển thị phòng đúng bộ lọc; bản đồ Google Maps định vị đúng địa chỉ Hà Nội; bấm Lưu hiện hộp thoại `AuthGuard` mời đăng nhập | **Đạt** |
| **UAT-02** | Đăng ký / Đăng nhập tài khoản Người thuê → Lưu phòng → Nhắn tin 1-1 cho chủ trọ | Danh sách Yêu thích đồng bộ tức thời; tạo hội thoại `direct_chats` thành công ngay lần đầu mở; chủ trọ thấy badge tin chưa đọc tăng lên 1 | **Đạt** |
| **UAT-03** | Mở Chatbot AI → Hỏi `"họ thu 100k tiền nước hàng tháng có oke không"` và hỏi tìm phòng Đống Đa | Trả lời sạch đẹp theo Rich Markdown không dính `**`; câu hỏi tiền nước không bị gợi ý nhầm phòng; câu tìm phòng kèm thẻ `RoomCard` khớp DB; mở lại lịch sử chat cũ ổn định | **Đạt** |
| **UAT-04** | Chủ trọ đăng tin mới → Admin duyệt tin → Chủ trọ mua Gói Vàng MoMo Sandbox | Tin từ `pending_approval` sang `available`; thanh toán MoMo Sandbox cập nhật đồng bộ `GÓI VÀNG` (Priority 3) lên đầu Trang chủ và ghi doanh thu vào Admin Tab 7 | **Đạt** |
| **UAT-05** | Tài khoản gửi 5 báo cáo vi phạm cho 1 phòng → Kiểm tra tự động ẩn tin | Trigger `onReportCreatedAutoModerate` tự động đặt `status = 'hidden'`, tin biến mất khỏi Trang chủ và xuất hiện trong Tab Báo cáo vi phạm của Admin | **Đạt** |

### 5.4. Đánh giá hiệu năng Chatbot AI RAG và khả năng chống ảo giác
1. **Giảm thiểu Token & Độ trễ:** Với kiến trúc RAG 3 bước, thay vì truyền toàn bộ 210 phòng vào prompt (~40.000+ tokens), hệ thống chỉ trích xuất ý định cục bộ (0ms) và chọn lọc **Top 5 phòng phù hợp nhất (~600 tokens)** để đưa vào System Instruction, giúp tốc độ phản hồi nhanh và giảm chi phí API.
2. **Đảm bảo tính xác thực dữ liệu (Anti-Hallucination):** Mọi mã phòng được gợi ý đều được đối chiếu qua tag `[ROOM_ID: ...]` trích xuất từ 5 phòng thực tế truy xuất trên Firestore (`Eval 5` trong `chatbot_evaluation_test.dart`). Khi không có phòng nào thỏa mãn yêu cầu (ví dụ *"Tìm phòng Sóc Sơn 500k"*), hệ thống tuyệt đối không bịa mã phòng (`Eval 6`).
3. **Ổn định vận hành (Graceful Degradation):** Đã xử lý triệt để lỗi quyền ghi khi reset quota ngày (`api_limits`), ngăn tạo phiên rỗng trước khi xác thực quota, và duy trì **Offline Fallback** để trợ lý ảo luôn phản hồi hữu ích ngay cả khi Backend Proxy đang khởi động lại hoặc mất kết nối tới Gemini API.

---

## CHƯƠNG 6: KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN

### 6.1. Các kết quả đạt được
Sau quá trình nghiên cứu và triển khai nghiêm túc, đồ án đã hoàn thành toàn bộ các mục tiêu đề ra và cho ra sản phẩm hoàn chỉnh ở mức có thể vận hành và trình diễn thực tế:
1. Xây dựng hoàn chỉnh ứng dụng **TroTot** đa nền tảng (Flutter Web đã triển khai trực tiếp tại `https://phongtro-ai.web.app` và Android Release APK) với giao diện hiện đại, tương phản rõ nét và tương thích tốt cả màn hình máy tính lẫn điện thoại.
2. Hoàn thiện đầy đủ hệ sinh thái nghiệp vụ cho 4 vai trò (**Guest**, **Người thuê**, **Chủ trọ**, **Admin**): tìm kiếm & lọc địa lý Hà Nội kèm 210 phòng mẫu địa chỉ thật và bản đồ Google Maps; đặt lịch xem phòng; đánh giá sao; chat 1-1 thời gian thực; đăng tin & kiểm duyệt; auto-moderation; Footer thông tin & gửi phiếu hỗ trợ tranh chấp; Admin Dashboard 7 phân hệ.
3. Tích hợp thành công **Chatbot AI RAG 3 bước** qua Backend Proxy bảo mật tuyệt đối API Key, kiểm soát hạn mức 50 lượt/ngày, hiển thị Rich Markdown chuyên nghiệp, lưu lịch sử ổn định và chống ảo giác.
4. Tích hợp đầy đủ quy trình thanh toán **MoMo Gateway v2 (Sandbox)** với chữ ký **HMAC-SHA256**, IPN Webhook và đối soát idempotency cho 3 gói VIP **Đồng – Bạc – Vàng**.
5. Thiết lập quy trình **GitHub Actions CI/CD** tự động kiểm tra chất lượng mã (`flutter analyze`: 0 lỗi), chạy **81/81 ca kiểm thử tự động**, biên dịch Backend TypeScript, đóng gói APK và triển khai Web Hosting tự động.

### 6.2. Những hạn chế còn tồn tại
Bên cạnh những kết quả đạt được, hệ thống vẫn còn một số điểm giới hạn mang tính kỹ thuật và phạm vi học thuật:
- **Lưu trữ ảnh trên gói miễn phí:** Do sử dụng gói Firebase Spark miễn phí chưa kích hoạt Firebase Cloud Storage (yêu cầu gói Blaze), ảnh tải lên từ thiết bị được nén và lưu dạng chuỗi Base64 (hoặc URL ngoài), do đó phải giới hạn số lượng/dung lượng ảnh để không vượt ngưỡng 1 MiB/document của Firestore.
- **Cổng thanh toán & Xác thực mở rộng:** Cổng MoMo hiện vận hành ở môi trường Sandbox phục vụ mô phỏng và kiểm thử; đăng nhập bên thứ ba (Google Sign-In / Số điện thoại OTP) chưa được bật đồng thời trên màn hình đăng nhập.
- **Chi phí vận hành Free Tier:** Server Proxy trên Render Free Tier có hiện tượng ngủ đông (*cold start*) sau thời gian dài không có truy cập, làm yêu cầu đầu tiên chậm hơn vài giây.

### 6.3. Hướng phát triển trong tương lai
Trong các phiên bản nâng cấp tiếp theo để đưa sản phẩm vào thương mại hóa thực tế, hệ thống có thể mở rộng theo 6 hướng chính:
1. **Nâng cấp lưu trữ & hạ tầng Cloud:** Chuyển sang Firebase Cloud Storage / Cloudinary để lưu ảnh/video 360° không giới hạn kích thước document và chạy toàn bộ Backend trên Cloud Functions v2 chính thức.
2. **Bản đồ tương tác bán kính GPS:** Cho phép người dùng kéo chọn vị trí trực tiếp trên bản đồ để tìm phòng theo bán kính (1km, 3km, 5km) quanh trường học hoặc nơi làm việc.
3. **Chatbot AI đa phương thức:** Hỗ trợ nhập liệu bằng giọng nói tiếng Việt (*Speech-to-Text*) và gợi ý cá nhân hóa dựa trên lịch sử xem/lưu phòng của người dùng.
4. **Hợp đồng thuê trọ điện tử & Thanh toán đa kênh:** Bổ sung biểu mẫu tạo hợp đồng điện tử, chữ ký số và tích hợp thêm VNPay, VietQR bên cạnh MoMo Production.
5. **Xác thực đa phương thức & eKYC chủ trọ:** Bổ sung Google Sign-In, xác thực OTP số điện thoại và huy hiệu "Chủ trọ đã xác minh CCCD" để tăng độ tin cậy.
6. **Thông báo đẩy (Push Notifications):** Tích hợp Firebase Cloud Messaging (FCM) để gửi thông báo ngay lập tức ra màn hình khóa điện thoại khi có tin nhắn chat 1-1 hoặc lịch hẹn mới.

---

## TÀI LIỆU THAM KHẢO

**[1]** Google, *Flutter Documentation & Architecture Overview*, 2026. Truy cập tại: https://docs.flutter.dev  
**[2]** Google, *Dart Language Specification*, 2026. Truy cập tại: https://dart.dev/guides  
**[3]** Google Firebase, *Firebase Authentication Documentation*, 2026. Truy cập tại: https://firebase.google.com/docs/auth  
**[4]** Google Firebase, *Cloud Firestore & Security Rules Documentation*, 2026. Truy cập tại: https://firebase.google.com/docs/firestore  
**[5]** Google Firebase, *Cloud Functions for Firebase (2nd gen)*, 2026. Truy cập tại: https://firebase.google.com/docs/functions  
**[6]** Google AI for Developers, *Gemini API Documentation*, 2026. Truy cập tại: https://ai.google.dev/gemini-api/docs  
**[7]** MoMo Developers, *MoMo Payment Gateway v2 – All-In-One (AIO) & IPN Specification*, 2026. Truy cập tại: https://developers.momo.vn  
**[8]** Z. Li, Z. Wang, W. Wang, K. Hung, H. Xie, and F. L. Wang, *"Retrieval-augmented generation for educational application: A systematic survey,"* Computers and Education: Artificial Intelligence, vol. 8, 100417, 2025.  
**[9]** W. Zhang, J. Jiang, et al., *"Retrieval-Augmented Generation for AI-Generated Content: A Survey,"* Data Science and Engineering, 2025.  
**[10]** B. Ni, Z. Liu, L. Wang, et al., *"Towards Trustworthy Retrieval Augmented Generation for Large Language Models: A Survey,"* 2025.  
**[11]** A. Gan, H. Yu, K. Zhang, et al., *"Retrieval Augmented Generation Evaluation in the Era of Large Language Models: A Comprehensive Survey,"* 2025.  
**[12]** P. Lewis et al., *"Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks,"* Advances in Neural Information Processing Systems (NeurIPS), 2020.  
**[13]** GitHub, *GitHub Actions Documentation – Automating CI/CD Workflows*, 2026. Truy cập tại: https://docs.github.com/actions  
**[14]** Trường Đại học Thủy Lợi – Khoa Công nghệ Thông tin, *Quy định trình bày Khóa luận / Đồ án tốt nghiệp*, 2026.

---

## PHỤ LỤC

### Phụ lục A: Hướng dẫn cài đặt, chạy và kiểm thử hệ thống từ mã nguồn

```powershell
# 1. Cài đặt phụ thuộc Flutter & kiểm tra mã nguồn
cd e:\DATN\room_finder_app
flutter pub get
flutter analyze
flutter test

# 2. Chạy ứng dụng trên Web Chrome (hoặc build bản Release Web)
flutter run -d chrome
flutter build web --release

# 3. Build file cài đặt Android Release APK
flutter build apk --release

# 4. Triển khai quy tắc bảo mật Firestore
firebase deploy --only firestore:rules --project phongtro-ai

# 5. Biên dịch Backend TypeScript (functions & payment-server)
cd functions; npm install; npm run build
cd ..\payment-server; npm install; npm run build
```

### Phụ lục B: Ảnh chụp giao diện thực tế hệ thống TroTot

#### B.1. Giao diện Trang chủ và Chi tiết phòng trọ

![Hình B.1: Giao diện Trang chủ Web Desktop (phongtro-ai.web.app) với thanh Header nổi bật, Banner Chatbot AI, chip chọn khu vực Hà Nội và lưới phòng trọ](report_images/phu_luc_b/hinh_B01.jpg)

![Hình B.2: Giao diện Chi tiết phòng trọ (phần đầu): Bộ sưu tập ảnh, nhãn loại phòng, trạng thái gói VIP Bạc, giá thuê, diện tích và địa chỉ cụ thể](report_images/phu_luc_b/hinh_B02.jpg)

![Hình B.3: Giao diện Chi tiết phòng trọ (phần giữa): Bản đồ Google Maps định vị địa chỉ thực tế, Chi phí & Tiền cọc, Thông tin người đăng và Thông tin bài đăng](report_images/phu_luc_b/hinh_B03.jpg)

![Hình B.4: Giao diện Chi tiết phòng trọ (phần cuối): Thẻ Thông tin bài đăng VIP Vàng, Tiện ích phòng, Mô tả chi tiết và Đánh giá & Nhận xét](report_images/phu_luc_b/hinh_B04.png)

#### B.2. Giao diện Chatbot AI Trợ lý Trọ Tốt (RAG & Lịch sử hội thoại)

![Hình B.5: Giao diện khởi tạo Chatbot AI Trợ lý Trọ Tốt kèm lời chào và các câu hỏi gợi ý nhanh](report_images/phu_luc_b/hinh_B05.png)

![Hình B.6: Chatbot AI Trợ lý Trọ Tốt tư vấn giá phòng trọ Cầu Giấy, đính kèm thẻ phòng đề xuất từ Firestore và hướng dẫn thủ tục thuê phòng dạng Rich Markdown](report_images/phu_luc_b/hinh_B06.jpg)

![Hình B.7: Chatbot AI Trợ lý Trọ Tốt tư vấn chi phí điện nước nhà trọ và đánh giá mức thu khoán 100.000 VNĐ/tháng với định dạng danh mục và hộp Mẹo nhỏ](report_images/phu_luc_b/hinh_B07.jpg)

![Hình B.8: Giao diện Lịch sử các phiên hội thoại Chatbot AI cho phép xem lại, chuyển đổi hoặc xóa phiên hội thoại cũ](report_images/phu_luc_b/hinh_B08.png)

#### B.3. Giao diện Nhắn tin trực tiếp 1-1 Người thuê ↔ Chủ trọ

![Hình B.9: Giao diện Tin nhắn trực tiếp 1-1 Người thuê ↔ Chủ trọ với bố cục 2 cột trên Web Desktop và thẻ phòng được ghim theo ngữ cảnh](report_images/phu_luc_b/hinh_B09.png)

#### B.4. Giao diện Gói Đăng Tin VIP và Luồng thanh toán MoMo Sandbox

![Hình B.10: Giao diện Bảng Giá Gói Đăng Tin VIP gồm 3 hạng (Gói Đồng 15.000đ/7 ngày, Gói Bạc 39.000đ/15 ngày, Gói Vàng 69.000đ/30 ngày)](report_images/phu_luc_b/hinh_B10.jpg)

![Hình B.11: Giao diện Xác Nhận Đơn Hàng nâng cấp Gói VIP: chọn phòng áp dụng, phương thức Ví điện tử MoMo Sandbox và chi tiết thanh toán](report_images/phu_luc_b/hinh_B11.png)

![Hình B.12: Giao diện Đang chờ thanh toán MoMo hiển thị mã đơn hàng TROTOT, đồng hồ đếm ngược 15 phút và nút mở cổng thanh toán](report_images/phu_luc_b/hinh_B12.png)

![Hình B.13: Giao diện Cổng thanh toán thử nghiệm MoMo Wallet Sandbox trên Render xác nhận thanh toán Gói Vàng 69.000đ](report_images/phu_luc_b/hinh_B13.jpg)

![Hình B.14: Giao diện Kích Hoạt Gói Thành Công hiển thị mã đơn hàng, mã giao dịch MoMo Sandbox, hạng VIP Vàng (Hạng 3) và ngày hết hiệu lực](report_images/phu_luc_b/hinh_B14.png)

#### B.5. Giao diện Bảng điều khiển Quản trị viên (Admin Dashboard – 7 phân hệ)

![Hình B.15: Giao diện Admin Dashboard – Tổng quan hệ thống với 7 phân hệ quản trị, thống kê tin đăng, lịch hẹn xem phòng, phiên Chatbot AI và cảnh báo báo cáo vi phạm](report_images/phu_luc_b/hinh_B15.png)

![Hình B.16: Admin Dashboard – Quản lý & Kiểm duyệt tin đăng dạng lưới hỗ trợ tìm kiếm theo mã tin/Owner ID, lọc trạng thái và thao tác ẩn/xem/xóa tin](report_images/phu_luc_b/hinh_B16.jpg)

![Hình B.17: Admin Dashboard – Quản lý Người dùng & Trạng thái tài khoản với bộ lọc vai trò User/Admin, trạng thái hoạt động và nút gửi thông báo/khóa tài khoản](report_images/phu_luc_b/hinh_B17.png)

![Hình B.18: Admin Dashboard – Tiếp nhận & Xử lý Báo cáo vi phạm cho phép xem phòng bị tố cáo, bác bỏ hoặc gỡ tin vi phạm](report_images/phu_luc_b/hinh_B18.png)

![Hình B.19: Admin Dashboard – Gửi thông báo toàn bộ người dùng (Broadcast) hoặc gửi riêng theo UID/Email kèm lịch sử thông báo đã gửi](report_images/phu_luc_b/hinh_B19.png)

![Hình B.20: Admin Dashboard – Cấu hình Trợ lý AI Chatbot & Tri thức gồm lựa chọn mô hình LLM, thanh chỉnh Temperature và System Prompt chính](report_images/phu_luc_b/hinh_B20.jpg)

![Hình B.21: Admin Dashboard – Cập nhật khóa Google Gemini API Key bảo mật (lưu write-only tại system_secrets), nút Kiểm tra kết nối và Kho Tri thức / FAQ](report_images/phu_luc_b/hinh_B21.jpg)

![Hình B.22: Admin Dashboard – Quản lý Gói VIP & Doanh thu MoMo hiển thị doanh thu xác minh 192.000đ, 4 đơn hàng thành công và danh sách đối soát giao dịch IPN](report_images/phu_luc_b/hinh_B22.jpg)

#### B.6. Giao diện Chân trang (Footer) và Các trang thông tin hỗ trợ

![Hình B.23: Giao diện thanh phân trang danh sách phòng và Chân trang (Footer) hiển thị thông tin nền tảng, liên kết hỗ trợ và CSKH](report_images/phu_luc_b/hinh_B23.jpg)

![Hình B.24: Trang thông tin Quy trình tiếp nhận & Giải quyết tranh chấp gồm 4 bước xử lý khiếu nại, thời hạn cam kết và lưu ý phòng tránh lừa đảo cọc trọ](report_images/phu_luc_b/hinh_B24.jpg)

![Hình B.25: Trang thông tin Về nền tảng Trọ Tốt trình bày sứ mệnh phát triển, công nghệ cốt lõi và đơn vị thực hiện Khoa CNTT – ĐH Thủy Lợi](report_images/phu_luc_b/hinh_B25.jpg)

#### B.7. Các chức năng tương tác người dùng và Đăng phòng cho thuê

![Hình B.26: Giao diện Phòng đã lưu hiển thị danh sách phòng yêu thích kèm nhãn gói VIP (Vàng/Bạc/Đồng) và số lượng đồng bộ trên Header](report_images/phu_luc_b/hinh_B26.jpg)

![Hình B.27: Giao diện Lịch hẹn xem phòng phân tách 2 tab (Lịch tôi đặt / Khách đặt phòng tôi) cùng trạng thái xác nhận và nút hoàn thành tiếp khách](report_images/phu_luc_b/hinh_B27.png)

![Hình B.28: Hộp thoại Thông Báo – Tab Hoạt Động cập nhật tự động kết quả kích hoạt Gói VIP và đánh giá phòng mới nhất](report_images/phu_luc_b/hinh_B28.jpg)

![Hình B.29: Hộp thoại Thông Báo – Tab Tin Tức / Hệ Thống hiển thị khuyến cáo an toàn thuê phòng và thông báo từ quản trị viên](report_images/phu_luc_b/hinh_B29.jpg)

![Hình B.30: Giao diện Đăng phòng cho thuê với biểu mẫu chuẩn hóa giá thuê, diện tích, tiền cọc, đơn giá điện nước, loại phòng và địa chỉ quận/huyện Hà Nội](report_images/phu_luc_b/hinh_B30.png)

#### B.8. Bộ lọc nâng cao, Quản lý hồ sơ chủ trọ và Xác thực tài khoản

![Hình B.31: Hộp thoại Bộ lọc nâng cao cho phép lọc kết hợp khoảng giá thuê (triệu/tháng), diện tích (m²), loại phòng và các tiện ích bắt buộc phải có](report_images/phu_luc_b/hinh_B31.jpg)

![Hình B.32: Kết quả lọc phòng theo khu vực Cầu Giấy hiển thị thứ tự ưu tiên theo hạng gói VIP (Vàng → Bạc → Đồng → Tin thường) kèm nút Đặt lại tất cả](report_images/phu_luc_b/hinh_B32.jpg)

![Hình B.33: Trang cá nhân người dùng (phần đầu) hiển thị ảnh đại diện, bộ đếm Tin đăng / Yêu thích / Lịch hẹn và nhóm Quản lý tin đăng](report_images/phu_luc_b/hinh_B33.jpg)

![Hình B.34: Trang cá nhân người dùng (phần dưới) gồm nhóm Hoạt động của bạn (Tin nhắn, Lịch hẹn, Phòng đã lưu) và nhóm Tài khoản](report_images/phu_luc_b/hinh_B34.jpg)

![Hình B.35: Giao diện Quản lý tin đăng của chủ trọ hỗ trợ lọc theo trạng thái, xem số ngày VIP còn lại, nút Gia hạn VIP, chỉnh sửa/xóa và Đăng phòng mới](report_images/phu_luc_b/hinh_B35.png)

![Hình B.36: Giao diện Quản lý Gói Đăng Tin với 2 tab Gói đang áp dụng và Lịch sử mua gói, hiển thị mã phòng, ngày hết hạn và nút Gia hạn gói](report_images/phu_luc_b/hinh_B36.png)

![Hình B.37: Hộp thoại Chỉnh sửa hồ sơ cá nhân hỗ trợ tải ảnh đại diện, chọn ảnh mẫu, cập nhật họ tên, số điện thoại và URL ảnh](report_images/phu_luc_b/hinh_B37.jpg)

![Hình B.38: Menu thả xuống tài khoản trên Header Web Desktop cung cấp lối tắt tới Trang cá nhân, Tin đăng của tôi, Tin nhắn, Lịch hẹn và Đăng xuất](report_images/phu_luc_b/hinh_B38.jpg)

![Hình B.39: Giao diện Đăng nhập hệ thống Trọ Tốt trên Web Desktop với tùy chọn Duy trì đăng nhập, Quên mật khẩu và liên kết Đăng ký ngay](report_images/phu_luc_b/hinh_B39.jpg)

![Hình B.40: Giao diện Tạo tài khoản mới gồm Họ và tên, Email, Số điện thoại, Mật khẩu có kiểm tra độ mạnh và Xác nhận mật khẩu](report_images/phu_luc_b/hinh_B40.png)

![Hình B.41: Giao diện Quên mật khẩu cho phép nhập Email đã đăng ký để nhận liên kết khôi phục mật khẩu qua Firebase Authentication](report_images/phu_luc_b/hinh_B41.png)
