<div align="center">

**BỘ GIÁO DỤC VÀ ĐÀO TẠO     BỘ NÔNG NGHIỆP VÀ MÔI TRƯỜNG**
**TRƯỜNG ĐẠI HỌC THỦY LỢI**

TRẦN ĐỨC CƠ

# XÂY DỰNG ỨNG DỤNG CHO THUÊ PHÒNG TRỌ ĐA NỀN TẢNG BẰNG FLUTTER TÍCH HỢP CHATBOT AI TƯ VẤN NGƯỜI DÙNG

ĐỒ ÁN TỐT NGHIỆP

Ngành : Hệ thống thông tin
Mã số: 7480104

NGƯỜI HƯỚNG DẪN: 1. TS. Đỗ Oanh Cường

HÀ NỘI, NĂM 2026

</div>

---

## LỜI CAM ĐOAN

Tôi xin cam đoan toàn bộ nội dung trong quyển Đồ án tốt nghiệp với đề tài **"Xây dựng ứng dụng cho thuê phòng trọ đa nền tảng bằng Flutter tích hợp Chatbot AI tư vấn người dùng"** là công trình nghiên cứu và phát triển nghiêm túc của bản thân dưới sự hướng dẫn khoa học của **TS. Đỗ Oanh Cường**.

Các số liệu, thiết kế cơ sở dữ liệu, mã nguồn ứng dụng Flutter, mã nguồn Backend Proxy/Cloud Functions, quy tắc bảo mật Firestore Security Rules và kết quả kiểm thử tự động trình bày trong đồ án đều phản ánh trung thực hệ thống đã xây dựng và vận hành thực tế. Các tài liệu tham khảo, thư viện mã nguồn mở và API của bên thứ ba được sử dụng đều có trích dẫn rõ ràng theo quy định học thuật. Tôi xin hoàn toàn chịu trách nhiệm trước Hội đồng về lời cam đoan này.

Tác giả ĐATN

*Chữ ký*

**Trần Đức Cơ**

---

## LỜI CẢM ƠN

Để hoàn thành Đồ án tốt nghiệp này, trước hết em xin gửi lời cảm ơn chân thành và sâu sắc nhất tới **TS. Đỗ Oanh Cường**, giảng viên Khoa Công nghệ Thông tin – Trường Đại học Thủy Lợi, người đã tận tình định hướng đề tài, góp ý kiến trúc hệ thống, theo sát quá trình hiện thực hóa sản phẩm và chỉnh sửa chi tiết nội dung báo cáo.

Em cũng xin bày tỏ lòng biết ơn tới các thầy cô giáo Khoa Công nghệ Thông tin – Trường Đại học Thủy Lợi đã trang bị nền tảng kiến thức vững chắc về Phân tích thiết kế hệ thống thông tin, Cơ sở dữ liệu, Phát triển phần mềm và An toàn thông tin trong suốt những năm học đại học.

Cuối cùng, em xin cảm ơn gia đình, bạn bè lớp 64HTTT2 đã luôn động viên, hỗ trợ thử nghiệm ứng dụng thực tế và đóng góp nhiều ý kiến quý báu để sản phẩm **Trọ Tốt** ngày càng hoàn thiện hơn.

---

## MỤC LỤC

- **LỜI CAM ĐOAN**
- **LỜI CẢM ƠN**
- **MỤC LỤC**
- **DANH MỤC CÁC HÌNH ẢNH**
- **DANH MỤC BẢNG BIỂU**
- **DANH MỤC CÁC TỪ VIẾT TẮT VÀ GIẢI THÍCH CÁC THUẬT NGỮ**
- **CHƯƠNG 1 TỔNG QUAN ĐỀ TÀI**
  - 1.1 Đặt vấn đề và tính cấp thiết của đề tài
  - 1.2 Khảo sát hiện trạng và phân tích các giải pháp tương tự
  - 1.3 Mục tiêu và phạm vi nghiên cứu
  - 1.4 Phương pháp nghiên cứu và quy trình thực hiện
  - 1.5 Bố cục của báo cáo đồ án
- **CHƯƠNG 2 CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG**
  - 2.1 Công nghệ phát triển đa nền tảng Flutter & Ngôn ngữ Dart
  - 2.2 Kiến trúc Serverless với Firebase & Firestore Security Rules
  - 2.3 Giải pháp Backend Proxy Node.js/TypeScript và tái sử dụng mã nguồn
  - 2.4 Mô hình ngôn ngữ lớn (Google Gemini) và kỹ thuật RAG 3 bước
  - 2.5 Quy trình thanh toán trực tuyến MoMo v2 AIO Gateway & chữ ký HMAC-SHA256
  - 2.6 Kiểm thử tự động và quy trình CI/CD với GitHub Actions
- **CHƯƠNG 3 PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG**
  - 3.1 Phân tích yêu cầu hệ thống
  - 3.2 Mô hình hóa Use Case
  - 3.3 Biểu đồ hoạt động (Activity Diagrams)
  - 3.4 Biểu đồ tuần tự (Sequence Diagrams)
  - 3.5 Thiết kế kiến trúc tổng thể hệ thống
  - 3.6 Thiết kế cơ sở dữ liệu NoSQL trên Cloud Firestore
  - 3.7 Thiết kế cơ chế bảo mật và ma trận phân quyền
- **CHƯƠNG 4 XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG**
  - 4.1 Môi trường phát triển và cấu trúc thư mục dự án
  - 4.2 Triển khai các phân hệ chính trên Flutter Client
  - 4.3 Triển khai Backend Proxy (payment-server), functions và backend-shared
  - 4.4 Thiết lập quy trình tự động hóa CI/CD và triển khai thực tế
- **CHƯƠNG 5 KIỂM THỬ VÀ ĐÁNH GIÁ KẾT QUẢ**
  - 5.1 Chiến lược và môi trường kiểm thử
  - 5.2 Kết quả kiểm thử tự động
  - 5.3 Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT)
  - 5.4 Đánh giá hiệu năng Chatbot AI RAG và khả năng chống ảo giác
- **CHƯƠNG 6 KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN**
  - 6.1 Các kết quả đạt được
  - 6.2 Những hạn chế còn tồn tại
  - 6.3 Hướng phát triển trong tương lai
- **TÀI LIỆU THAM KHẢO**
- **PHỤ LỤC**

---

## DANH MỤC CÁC HÌNH ẢNH

- Hình 3.1 Sơ đồ Use Case tổng quát toàn hệ thống Trọ Tốt
- Hình 3.2 Sơ đồ Use Case phân rã nhóm Tài khoản, Tìm kiếm, Tương tác Người thuê & Chat 1-1
- Hình 3.3 Sơ đồ Use Case phân rã nhóm Chatbot AI RAG, Chủ trọ, Gói VIP & Admin
- Hình 3.4 Biểu đồ hoạt động quy trình Đăng tin & Kiểm duyệt phòng trọ
- Hình 3.5 Biểu đồ hoạt động quy trình Thanh toán gói VIP qua MoMo Sandbox
- Hình 3.6 Biểu đồ hoạt động luồng Chatbot AI RAG 3 bước
- Hình 3.7 Biểu đồ tuần tự tư vấn phòng trọ qua Chatbot AI RAG Proxy
- Hình 3.8 Biểu đồ tuần tự thanh toán gói VIP MoMo Sandbox & IPN Webhook
- Hình 3.9 Biểu đồ tuần tự Chat trực tiếp 1-1 Người thuê ↔ Chủ trọ
- Hình 3.10 Kiến trúc tổng thể hệ thống theo mô hình Phân lớp & Hybrid Serverless
- Hình 3.11 Sơ đồ quan hệ dữ liệu mức khái niệm (ER Diagram)
- Hình 4.1 Giao diện Đăng nhập hệ thống Trọ Tốt trên Web Desktop
- Hình 4.2 Giao diện Trang chủ Web Desktop với thanh Header, Banner Chatbot AI và danh sách phòng trọ
- Hình 4.3 Giao diện Kết quả lọc phòng khu vực Cầu Giấy sắp xếp ưu tiên theo hạng gói VIP
- Hình 4.4 Giao diện Chi tiết phòng trọ tích hợp bản đồ Google Maps và bảng chi phí minh bạch
- Hình 4.5 Giao diện Đăng phòng cho thuê chuẩn hóa chi phí và địa chỉ Quận/Huyện Hà Nội
- Hình 4.6 Giao diện Tin nhắn trực tiếp 1-1 Người thuê ↔ Chủ trọ bố cục 2 cột trên Web Desktop
- Hình 4.7 Giao diện Chatbot AI Trợ lý Trọ Tốt tư vấn phòng khu vực Cầu Giấy kèm thẻ phòng thực tế
- Hình 4.8 Giao diện Bảng giá Gói đăng tin VIP (Gói Đồng, Gói Bạc, Gói Vàng)
- Hình 4.9 Giao diện Cổng thanh toán thử nghiệm MoMo Wallet Sandbox xác nhận giao dịch Gói Vàng
- Hình 4.10 Giao diện Admin Dashboard – Tổng quan hệ thống với 7 phân hệ quản trị thời gian thực
- Hình 4.11 [Chờ chèn ảnh] Giao diện ứng dụng Mobile Android (Trang chủ, Tìm kiếm và Chi tiết phòng)
- Hình 4.12 [Chờ chèn ảnh] Giao diện ứng dụng Mobile Android (Chatbot AI RAG và Chat trực tiếp 1-1)
- Hình B.1 Giao diện Chi tiết phòng trọ (phần đầu): Bộ sưu tập ảnh, nhãn loại phòng và trạng thái gói VIP Bạc
- Hình B.2 Giao diện Chi tiết phòng trọ (phần cuối): Thẻ thông tin bài đăng VIP Vàng, tiện ích và đánh giá
- Hình B.3 Giao diện khởi tạo Chatbot AI Trợ lý Trọ Tốt kèm lời chào và các câu hỏi gợi ý nhanh
- Hình B.4 Chatbot AI Trợ lý Trọ Tốt tư vấn chi phí điện nước nhà trọ bằng định dạng Rich Markdown và hộp Mẹo nhỏ
- Hình B.5 Giao diện Lịch sử các phiên hội thoại Chatbot AI hỗ trợ xem lại hoặc xóa phiên cũ
- Hình B.6 Giao diện Xác nhận đơn hàng nâng cấp Gói VIP và chọn phương thức Ví điện tử MoMo Sandbox
- Hình B.7 Giao diện Đang chờ thanh toán MoMo hiển thị mã đơn hàng và đồng hồ đếm ngược 15 phút
- Hình B.8 Giao diện Kích hoạt gói thành công hiển thị mã giao dịch MoMo Sandbox và thời hạn hiệu lực
- Hình B.9 Admin Dashboard – Quản lý & Kiểm duyệt tin đăng dạng lưới kèm bộ lọc trạng thái
- Hình B.10 Admin Dashboard – Quản lý Người dùng & Trạng thái tài khoản (khóa/mở khóa, phân quyền)
- Hình B.11 Admin Dashboard – Tiếp nhận & Xử lý Báo cáo vi phạm từ người dùng
- Hình B.12 Admin Dashboard – Gửi thông báo Broadcast toàn hệ thống hoặc theo UID/Email
- Hình B.13 Admin Dashboard – Cấu hình Trợ lý AI Chatbot (mô hình LLM, Temperature và System Prompt)
- Hình B.14 Admin Dashboard – Cập nhật khóa Gemini API Key bảo mật và Kho Tri thức / FAQ
- Hình B.15 Admin Dashboard – Quản lý Gói VIP & Đối soát doanh thu giao dịch MoMo IPN
- Hình B.16 Giao diện thanh phân trang danh sách phòng và Chân trang (Footer) nền tảng Trọ Tốt
- Hình B.17 Trang thông tin Quy trình tiếp nhận & Giải quyết tranh chấp (4 bước xử lý khiếu nại)
- Hình B.18 Trang thông tin Về nền tảng Trọ Tốt và đơn vị phát triển Khoa CNTT – ĐH Thủy Lợi
- Hình B.19 Giao diện Phòng đã lưu hiển thị danh sách yêu thích kèm huy hiệu gói VIP
- Hình B.20 Giao diện Lịch hẹn xem phòng phân tách 2 tab (Lịch tôi đặt / Khách đặt phòng tôi)
- Hình B.21 Hộp thoại Thông báo – Tab Hoạt động cập nhật kết quả kích hoạt Gói VIP và đánh giá mới
- Hình B.22 Hộp thoại Thông báo – Tab Tin tức / Hệ thống hiển thị khuyến cáo an toàn thuê phòng
- Hình B.23 Hộp thoại Bộ lọc nâng cao theo khoảng giá, diện tích, loại phòng và tiện ích bắt buộc
- Hình B.24 Trang cá nhân người dùng (phần đầu) hiển thị thống kê Tin đăng, Yêu thích và Lịch hẹn
- Hình B.25 Trang cá nhân người dùng (phần dưới) gồm nhóm Hoạt động của bạn và quản lý Tài khoản
- Hình B.26 Giao diện Quản lý tin đăng của chủ trọ kèm bộ lọc trạng thái và thao tác Gia hạn VIP/Sửa/Xóa
- Hình B.27 Giao diện Quản lý Gói đăng tin (Gói đang áp dụng & Lịch sử mua gói)
- Hình B.28 Hộp thoại Chỉnh sửa hồ sơ cá nhân (ảnh đại diện, họ tên, số điện thoại)
- Hình B.29 Menu thả xuống tài khoản trên thanh Header Web Desktop hỗ trợ điều hướng nhanh
- Hình B.30 Giao diện Tạo tài khoản mới kèm kiểm tra độ mạnh mật khẩu
- Hình B.31 Giao diện Quên mật khẩu gửi liên kết khôi phục qua Email (Firebase Authentication)

---

## DANH MỤC BẢNG BIỂU

- Bảng 1.1 So sánh hiện trạng các giải pháp tìm phòng trọ hiện nay với hệ thống Trọ Tốt
- Bảng 3.1 Tổng hợp 27 Use Cases (UC01 – UC27) của hệ thống Trọ Tốt
- Bảng 3.2 Đặc tả UC02: Đăng nhập & Kiểm tra trạng thái tài khoản
- Bảng 3.3 Đặc tả UC05: Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng
- Bảng 3.4 Đặc tả UC10 & UC21: Đặt lịch xem phòng và Xử lý lịch hẹn
- Bảng 3.5 Đặc tả UC11: Đánh giá sao & Nhận xét phòng trọ
- Bảng 3.6 Đặc tả UC12: Báo cáo vi phạm & Auto-moderation
- Bảng 3.7 Đặc tả UC14: Nhắn tin trực tiếp 1-1 Người thuê ↔ Chủ trọ
- Bảng 3.8 Đặc tả UC16: Gửi câu hỏi & Nhận tư vấn Chatbot AI RAG 3 bước
- Bảng 3.9 Đặc tả UC17: Xem lại, Tiếp tục hoặc Xóa phiên hội thoại AI cũ
- Bảng 3.10 Đặc tả UC19 & UC20: Đăng tin & Quản lý phòng trọ
- Bảng 3.11 Đặc tả UC22 & UC23: Mua gói VIP & Thanh toán MoMo Sandbox
- Bảng 3.12 Đặc tả chi tiết 16 Collections cấp cao nhất và 2 Subcollection trên Cloud Firestore
- Bảng 3.13 Ma trận phân quyền bảo mật theo vai trò (Guest / User / Admin)
- Bảng 4.1 Danh sách các HTTP Routes và Cloud Functions Triggers
- Bảng 5.1 Kết quả chạy 198 ca kiểm thử tự động trên 26 tệp kiểm thử
- Bảng 5.2 Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT-01 đến UAT-05)
- Bảng 5.3 Kết quả đánh giá định lượng hiệu năng và độ chính xác của Chatbot AI RAG

---

## DANH MỤC CÁC TỪ VIẾT TẮT VÀ GIẢI THÍCH CÁC THUẬT NGỮ

- **AI** Artificial Intelligence (Trí tuệ nhân tạo)
- **API** Application Programming Interface (Giao diện lập trình ứng dụng)
- **APK** Android Application Package (Tệp cài đặt ứng dụng Android)
- **CI/CD** Continuous Integration / Continuous Delivery (Tích hợp liên tục và Triển khai liên tục)
- **CRUD** Create, Read, Update, Delete (Bốn thao tác cơ bản trên dữ liệu)
- **ĐATN** Đồ án tốt nghiệp
- **E2E** End-to-End (Kiểm thử luồng nghiệp vụ đầu – cuối)
- **FAQ** Frequently Asked Questions (Câu hỏi thường gặp trong cơ sở tri thức AI)
- **HMAC** Hash-based Message Authentication Code (Mã xác thực thông điệp dựa trên hàm băm HMAC-SHA256)
- **HTTP/HTTPS** Hypertext Transfer Protocol (Secure) (Giao thức truyền tải siêu văn bản bảo mật)
- **IPN** Instant Payment Notification (Thông báo kết quả thanh toán tức thời từ cổng thanh toán)
- **JSON** JavaScript Object Notation (Định dạng trao đổi dữ liệu có cấu trúc)
- **LLM** Large Language Model (Mô hình ngôn ngữ lớn, ví dụ Google Gemini)
- **NoSQL** Not Only SQL (Cơ sở dữ liệu phi quan hệ dạng tài liệu như Cloud Firestore)
- **RAG** Retrieval-Augmented Generation (Kỹ thuật tạo sinh tăng cường truy xuất)
- **SDK** Software Development Kit (Bộ công cụ phát triển phần mềm)
- **TTL** Time To Live (Thời gian sống / thời hạn bộ nhớ đệm hoặc hiển thị tin đăng)
- **UAT** User Acceptance Testing (Kiểm thử nghiệm thu người dùng)
- **UC** Use Case (Ca sử dụng đặc tả tương tác giữa tác nhân và hệ thống)
- **UI/UX** User Interface / User Experience (Giao diện và trải nghiệm người dùng)
- **UML** Unified Modeling Language (Ngôn ngữ mô hình hóa thống nhất)
- **VIP** Very Important Person / Promoted Listing (Nhóm gói tin đăng trả phí ưu tiên hiển thị Đồng/Bạc/Vàng)

---

## CHƯƠNG 1 TỔNG QUAN ĐỀ TÀI

### 1.1 Đặt vấn đề và tính cấp thiết của đề tài
Tại các đô thị lớn như Hà Nội, nhu cầu tìm kiếm và cho thuê phòng trọ, chung cư mini, căn hộ dịch vụ và ký túc xá tư nhân của sinh viên, người mới đi làm và hộ gia đình trẻ diễn ra liên tục quanh năm. Tuy nhiên, quá trình kết nối giữa người thuê và chủ trọ hiện nay vẫn gặp nhiều bất cập rõ rệt:
1. **Thông tin phân tán và thiếu minh bạch:** Tin đăng nằm rải rác trên nhiều hội nhóm mạng xã hội; nhiều bài đăng không ghi rõ tiền đặt cọc, đơn giá điện, đơn giá nước hoặc thời điểm đăng tin, khiến người thuê mất nhiều thời gian xác minh.
2. **Tìm kiếm thủ công kém hiệu quả:** Người thuê phải lướt hàng trăm bài viết để tự đối chiếu các ràng buộc đồng thời như khu vực gần trường học/nơi làm việc, mức giá tối đa, diện tích, loại hình phòng và tiện ích đi kèm (điều hòa, thang máy, gác lửng, khóa vân tay...).
3. **Thiếu công cụ định vị và liên hệ trực tiếp an toàn:** Địa chỉ phòng trọ trên mạng xã hội thường viết tắt hoặc thiếu tên phường/quận chuẩn, khó xem trực tiếp trên Google Maps; việc nhắn tin qua ứng dụng bên thứ ba dễ bị trôi ngữ cảnh phòng đang hỏi.
4. **Rủi ro tin rác, tin giả và thiếu cơ chế kiểm duyệt:** Không có cơ chế kiểm duyệt tin trước khi hiển thị (`pending_approval`), thiếu quy trình báo cáo – tự động ẩn tin vi phạm và thiếu kênh thương mại hóa minh bạch để chủ trọ quảng bá phòng uy tín.

Xuất phát từ thực tế đó, việc xây dựng ứng dụng **Trọ Tốt** đa nền tảng (Web & Android) tích hợp **Chatbot AI tư vấn theo dữ liệu thực tế (RAG)**, bản đồ Google Maps, chat trực tiếp 1-1, thanh toán MoMo cho gói tin ưu tiên và bảng điều khiển quản trị tập trung là hoàn toàn thiết thực và có tính ứng dụng cao.

### 1.2 Khảo sát hiện trạng và phân tích các giải pháp tương tự
Hiện nay, người dùng tại Việt Nam thường tiếp cận phòng trọ qua 3 nhóm kênh phổ biến: hội nhóm Facebook, các sàn rao vặt tổng hợp (Chợ Tốt / Nhà Tốt) và các website chuyên phòng trọ (Phongtro123, Ohana). Kết quả đối sánh chi tiết giữa các nhóm giải pháp hiện nay và hệ thống **Trọ Tốt** được tổng hợp tại Bảng 1.1:

*Bảng 1.1 So sánh hiện trạng các giải pháp tìm phòng trọ hiện nay với hệ thống Trọ Tốt*

| Tiêu chí so sánh | Nhóm Facebook | Sàn rao vặt truyền thống | Website phòng trọ chuyên biệt | Hệ thống **Trọ Tốt** (Đề tài) |
|---|---|---|---|---|
| **Đa nền tảng Web & Android** | Có app riêng nhưng không chuyên tìm trọ | Có Web + App | Chủ yếu Web | **Một codebase Flutter chạy Web & Android** |
| **Tìm kiếm ngôn ngữ tự nhiên (Chatbot AI)** | Không có | Hạn chế / chưa có RAG phòng trọ | Không có | **Chatbot AI RAG 3 bước + Offline Fallback** |
| **Chống "ảo giác" dữ liệu AI** | Không áp dụng | Không áp dụng | Không áp dụng | **Truy vấn phòng thật Firestore + thẻ `ROOM_ID`** |
| **Lọc địa lý Hà Nội & ánh xạ đại học** | Tìm từ khóa rời rạc | Lọc theo quận/phường | Lọc theo quận/phường | **Quận/Phường/Đường + ánh xạ các ĐH lớn** |
| **Minh bạch chi phí & thời gian đăng** | Thường thiếu chi phí điện/nước/cọc | Hiển thị cơ bản | Hiển thị khá đầy đủ | **Chuẩn hóa cọc, điện, nước, mã tin, hạn 10 ngày** |
| **Định vị Google Maps & chỉ đường** | Không có | Có bản đồ cơ bản | Có bản đồ cơ bản | **Google Maps tích hợp + Sao chép/Chỉ đường** |
| **Chat 1-1 theo ngữ cảnh phòng** | Nhắn Messenger dễ trôi bài | Có chat nội bộ | Chủ yếu gọi điện / Zalo | **Chat 1-1 thời gian thực ghim thông tin phòng** |
| **Kiểm duyệt & tự động ẩn vi phạm** | Phụ thuộc admin nhóm thủ công | Kiểm duyệt sau | Kiểm duyệt cơ bản | **Duyệt tin + Auto-moderation khi ≥ 5 tố cáo** |

### 1.3 Mục tiêu và phạm vi nghiên cứu
#### 1.3.1 Mục tiêu đề tài
- **Mục tiêu 1 – Phân tích & Thiết kế:** Đặc tả đầy đủ các tác nhân (Khách, Người thuê, Chủ trọ, Quản trị viên), sơ đồ Use Case, Activity, Sequence, kiến trúc hệ thống và mô hình dữ liệu NoSQL cho hệ thống cho thuê phòng trọ.
- **Mục tiêu 2 – Ứng dụng đa nền tảng Flutter:** Xây dựng hoàn chỉnh giao diện Responsive trên Web Desktop và Mobile cho các luồng duyệt phòng, Guest Mode, tìm kiếm & lọc nâng cao, yêu thích, đặt lịch xem phòng, đánh giá, tố cáo, chat 1-1, bản đồ và trang thông tin/hỗ trợ.
- **Mục tiêu 3 – Backend, Thanh toán & Bảo mật:** Kết hợp Firebase Auth, Cloud Firestore Security Rules và Backend Server Node.js/TypeScript để xử lý nghiệp vụ nhạy cảm (Proxy Gemini API, thanh toán MoMo v2 Sandbox HMAC-SHA256 + IPN, tổng hợp đánh giá, auto-moderation).
- **Mục tiêu 4 – Chatbot AI RAG:** Thiết kế trợ lý ảo "Trợ lý Trọ Tốt" hiểu câu hỏi tiếng Việt tự nhiên, truy xuất đúng Top 5 phòng khả dụng, chèn ngữ cảnh an toàn vào Gemini, kiểm soát hạn mức 50 lượt/ngày/user, hỗ trợ fallback offline và hiển thị Rich Markdown.
- **Mục tiêu 5 – Quản trị & CI/CD:** Hoàn thiện Admin Dashboard 7 phân hệ và pipeline CI/CD trên GitHub Actions tự động kiểm thử, build APK và triển khai Web lên Firebase Hosting.

#### 1.3.2 Phạm vi nghiên cứu và triển khai
- **Phạm vi địa lý & Dữ liệu thực nghiệm:** Mở rộng chuẩn hóa dữ liệu và giao diện lọc địa lý ra **15 tỉnh/thành phố** (Hà Nội, TP. Hồ Chí Minh, Đà Nẵng, Thừa Thiên Huế, Nghệ An, Hải Phòng, Cần Thơ, Bình Dương, Đồng Nai, Khánh Hòa, Lâm Đồng, Quảng Ninh, Thanh Hóa, Bắc Ninh, Thái Nguyên) với **41 phòng mẫu chuẩn hóa** dùng trong kiểm thử đơn vị và **1.500 tin đăng mô phỏng** phân bổ cho **300 tài khoản người dùng** (`5` phòng/tài khoản, mỗi phòng kèm `5` ảnh ngang `1200×800` vừa khung chi tiết và địa chỉ tổng hợp theo danh mục hành chính thực tế, chưa định vị Geocoding từng số nhà, phục vụ kiểm thử lọc địa lý và Google Maps).
- **Phạm vi thanh toán:** Tích hợp cổng **MoMo Payment Gateway v2 môi trường Sandbox** phục vụ trình diễn và kiểm thử giao dịch điện tử an toàn, không thực hiện thu tiền thương mại thực tế.
- **Phạm vi xác thực & lưu trữ ảnh:** Xác thực bằng Firebase Email/Password và Guest Mode; ảnh phòng được nén phía client và lưu dưới dạng Data URI Base64 hoặc URL HTTPS nhằm vận hành hoàn toàn trên gói Firebase Spark miễn phí.

### 1.4 Phương pháp nghiên cứu và quy trình thực hiện
1. **Phương pháp nghiên cứu tài liệu và phân tích hệ thống:** Nghiên cứu tài liệu kiến trúc của Flutter [1], đặc tả ngôn ngữ Dart [2], dịch vụ xác thực Firebase Authentication [3], cơ sở dữ liệu Cloud Firestore & Security Rules [4], Cloud Functions thế hệ 2 [5], Google Gemini API [6], đặc tả cổng thanh toán MoMo v2 [7], các công trình nghiên cứu khoa học về kỹ thuật tạo sinh tăng cường truy xuất (RAG) [8], [9], [10], [11], [12] và quy trình tự động hóa GitHub Actions [13]; đồng thời áp dụng phân tích thiết kế hướng đối tượng bằng ngôn ngữ UML.
2. **Phương pháp phát triển lặp (Iterative & Incremental Development):** Chia hệ thống thành từng phân hệ độc lập (Core Models & Auth → Rooms & Search → Booking & Reviews → VIP & MoMo Payment → Chatbot RAG → Chat 1-1 → Admin 7 tabs → UI/UX & Footer), hoàn thiện và viết kiểm thử song song theo từng phân hệ.
3. **Phương pháp kiểm thử thực nghiệm:** Sử dụng bộ kiểm thử tự động `flutter analyze`, `flutter test` (Unit, Widget, HTTP Integration, Anti-Hallucination Evaluation, E2E) kết hợp kiểm thử thực tế trên trình duyệt Web (`https://phongtro-ai.web.app`).

### 1.5 Bố cục của báo cáo đồ án
Ngoài phần mở đầu, tài liệu tham khảo và phụ lục được trình bày theo đúng quy định của Trường Đại học Thủy Lợi [14], nội dung chính của báo cáo được tổ chức thành 6 chương:
- **Chương 1 – Tổng quan đề tài:** Trình bày bối cảnh, khảo sát hiện trạng, mục tiêu, phạm vi và phương pháp nghiên cứu.
- **Chương 2 – Cơ sở lý thuyết và Công nghệ sử dụng:** Hệ thống hóa kiến thức nền tảng về Flutter/Dart, Firebase Serverless, Backend Proxy TypeScript, Google Gemini & RAG 3 bước, thanh toán MoMo HMAC-SHA256 và GitHub Actions.
- **Chương 3 – Phân tích và Thiết kế hệ thống:** Đặc tả yêu cầu, xây dựng đầy đủ sơ đồ Use Case (27 UC và 10 bảng đặc tả chi tiết), Activity, Sequence, kiến trúc hệ thống, thiết kế 16 collections Firestore và ma trận bảo mật.
- **Chương 4 – Xây dựng và Triển khai hệ thống:** Trình bày cấu trúc mã nguồn, cách hiện thực hóa từng module nghiệp vụ, Backend API và quy trình CI/CD.
- **Chương 5 – Kiểm thử và Đánh giá kết quả:** Báo cáo chiến lược kiểm thử, bảng kết quả 198/198 test cases tự động (26 tệp), kịch bản kiểm thử đầu-cuối và đánh giá khả năng chống ảo giác của Chatbot RAG.
- **Chương 6 – Kết luận và Hướng phát triển:** Tổng hợp kết quả đạt được, phân tích hạn chế và đề xuất hướng nâng cấp.

---

## CHƯƠNG 2 CƠ SỞ LÝ THUYẾT VÀ CÔNG NGHỆ SỬ DỤNG

### 2.1 Công nghệ phát triển đa nền tảng Flutter & Ngôn ngữ Dart
**Flutter** [1] là bộ công cụ phát triển giao diện đa nền tảng mã nguồn mở do Google phát triển, cho phép biên dịch từ một cơ sở mã nguồn **Dart** [2] duy nhất ra mã máy gốc (ARM/x64) cho Android/iOS và JavaScript/WebAssembly cho nền tảng Web. Kiến trúc của Flutter dựa trên nguyên lý cây Widget (*Everything is a Widget*) và công cụ dựng hình riêng (Skia/Impeller), giúp giao diện đồng nhất trên mọi kích thước màn hình.

Trong đề tài **Trọ Tốt**, Flutter & Dart được khai thác ở các khía cạnh chính:
- **Thiết kế đáp ứng (Responsive Web & Mobile):** Phân tách bố cục theo ngưỡng `screenWidth >= 850` (hoặc `768`/`1024` tùy màn hình). Trên Desktop Web, thanh điều hướng dưới đáy (`NavigationBar`) được thay thế bằng `DesktopHeader` cố định ở đỉnh trang; danh sách phòng chuyển sang dạng lưới nhiều cột linh hoạt (`SliverGrid` / `GridView`); màn hình Chat 1-1 hiển thị dạng 2 cột (Master–Detail) giúp thao tác thuận tiện như một ứng dụng web chuyên nghiệp.
- **Lập trình phản ứng với Stream:** Sử dụng `StreamBuilder` gắn với các luồng dữ liệu thời gian thực từ Cloud Firestore (tin nhắn Chat 1-1, lịch sử Chatbot AI, thông báo chưa đọc, danh sách phòng yêu thích) và quản lý vòng đời listener an toàn trong `StatefulWidget`.

### 2.2 Kiến trúc Serverless với Firebase & Firestore Security Rules
Thay vì tự quản trị máy chủ vật lý và CSDL quan hệ truyền thống, đồ án sử dụng nền tảng **Firebase** của Google theo mô hình Serverless (BaaS – *Backend as a Service*):
- **Firebase Authentication [3]:** Quản lý phiên đăng nhập an toàn qua JWT (`IdToken`), hỗ trợ đăng ký/đăng nhập Email–Password và khôi phục mật khẩu qua email. Token được Backend sử dụng để xác minh danh tính người gọi API qua `admin.auth().verifyIdToken(...)`.
- **Cloud Firestore [4]:** Cơ sở dữ liệu NoSQL hướng tài liệu (*Document–Collection*), hỗ trợ đồng bộ thời gian thực, truy vấn điều kiện (`where`), sắp xếp (`orderBy`), giao dịch nguyên tử (`runTransaction` – dùng cho bộ đếm rate limit `api_limits`) và ghi hàng loạt (`WriteBatch` – dùng khi kích hoạt gói VIP và nạp dữ liệu phòng trọ thực nghiệm lên Firestore).
- **Firestore Security Rules [4]:** Lớp tường lửa phân quyền thực thi ở phía máy chủ cho mọi truy vấn trực tiếp từ Client SDK. Quy tắc kiểm soát quyền đọc/ghi theo chủ sở hữu (`request.auth.uid`), vai trò (`role == 'admin'`), tách biệt quyền `get` và `list` (đặc biệt quan trọng cho `direct_chats` và `chat_histories`), khóa các trường nhạy cảm (`priority`, `packageType`, `packageExpiresAt`, `averageRating`, `totalReviews`, `role`, `status`) và ngăn người dùng tự ý đặt lại bộ đếm giới hạn AI (`api_limits`).

### 2.3 Giải pháp Backend Proxy Node.js/TypeScript và tái sử dụng mã nguồn
Trong thực tế triển khai trên gói Firebase miễn phí (Spark Plan), việc bật Cloud Functions v2 cần nâng cấp lên gói trả phí Blaze. Để khắc phục rào cản chi phí mà vẫn bảo đảm tuyệt đối nguyên tắc **không lưu khóa bí mật (`GEMINI_API_KEY`, `MOMO_ACCESS_KEY`, `MOMO_SECRET_KEY`) ở ứng dụng Client**, hệ thống áp dụng kiến trúc lai (*Hybrid Backend*):
- **`backend-shared/`**: Thư mục chứa lõi logic nghiệp vụ viết bằng **TypeScript** dùng chung: cấu hình MoMo (`momo_config.ts`), hàm ký & xác thực HMAC-SHA256 (`momo_crypto.ts`), hàm gọi Gemini API có cơ chế thử lại/fallback (`gemini_proxy.ts`) và các thao tác kích hoạt gói VIP/thu hồi gói hết hạn trên Firestore Admin SDK (`firestore_ops.ts`).
- **`payment-server/` (Express + TypeScript trên Render)**: Chạy miễn phí các endpoint HTTP phục vụ ứng dụng trực tiếp (`/aiChatProxy`, `/testGeminiConnection`, `/admin/aiKeyStatus`, `/createMoMoPayment`, `/momoIpnWebhook`, `/checkPaymentStatus`, `/momoSandboxCheckout`, `/momoSandboxConfirm`, `/recalculateRoomRating`, `/checkExpiredPromotions`).
- **`functions/` (Firebase Cloud Functions v2 [5])**: Tái sử dụng cùng các hàm trong `backend-shared/` để cung cấp HTTPS Triggers, Firestore Triggers (`onReportCreatedAutoModerate`, `onReviewCreatedRecalculateRating`, `onReviewDeletedRecalculateRating`) và Scheduled Trigger (`checkExpiredPromotions`) sẵn sàng cho môi trường production Firebase Blaze.

### 2.4 Mô hình ngôn ngữ lớn (Google Gemini) và kỹ thuật RAG 3 bước
Các mô hình ngôn ngữ lớn (LLM) như **Google Gemini** [6] có khả năng hiểu ngữ nghĩa câu hỏi tiếng Việt linh hoạt nhưng tồn tại nhược điểm cố hữu là **"ảo giác" (*Hallucination*)** — tức tự sinh ra thông tin phòng trọ, giá thuê hoặc mã phòng không có thật trong cơ sở dữ liệu [10].

Kế thừa mô hình tạo sinh tăng cường truy xuất (RAG) nền tảng của Lewis và cộng sự [12] cùng các nghiên cứu tổng quan mới nhất về tối ưu ngữ cảnh và độ tin cậy của hệ thống RAG [8], [9], [10], [11], đồ án thiết kế kiến trúc **RAG 3 bước** chuyên biệt cho bài toán tư vấn phòng trọ:
1. **Bước 1 – Trích xuất ý định (`Intent Extraction`):** Chuyển đổi câu hỏi tự nhiên (ví dụ: *"Tìm phòng gần ĐH Thủy Lợi tầm 3tr5 có ban công"*) thành đối tượng có cấu trúc `UserSearchIntent` (`district: 'Đống Đa'`, `maxPrice: 3500000`, `amenities: ['Ban công']`). Hệ thống kết hợp bộ phân tích cục bộ siêu tốc (xử lý cục bộ (không gọi LLM), 0 token, nhận diện được cả các câu hỏi chi phí điện/nước/cọc để không nhầm với tìm phòng) và LLM intent extractor fallback cho câu mơ hồ.
2. **Bước 2 – Truy xuất & Xếp hạng (`Top-K Retrieval`):** Hệ thống ưu tiên truy vấn tối đa 40 phòng có trạng thái `available` theo quận được chỉ định. Trong trường hợp không tìm thấy kết quả trực tiếp hoặc người dùng không cung cấp khu vực, hệ thống sử dụng truy vấn dự phòng tối đa 120 phòng khả dụng. Danh sách ứng viên được lưu cache trong 5 phút, sau đó lọc cứng theo khu vực và ngân sách (phân biệt nghiêm ngặt `"dưới X triệu"` với `"không quá X triệu"`), chấm điểm tương đồng và chọn tối đa 5 phòng phù hợp nhất để đưa vào ngữ cảnh Chatbot AI.
3. **Bước 3 – Chèn ngữ cảnh & Sinh câu trả lời (`Context Injection & Generation`):** Đưa danh sách Top 5 phòng kèm `[MÃ: room_id]` và FAQ cấu hình từ Admin (`system_settings/ai_knowledge`) vào System Instruction gửi qua Backend Proxy tới Gemini API (mặc định `gemini-flash-latest` / `gemini-flash-lite-latest`, đồng thời hỗ trợ quản trị viên tùy chỉnh mã mô hình trong `system_settings/ai_knowledge` như `gemini-3.6-flash` minh họa ở Hình B.13 kèm cơ chế tự động chuẩn hóa fallback khi cần). Câu trả lời trả về được trích xuất `[ROOM_ID: ...]` để dựng thẻ `Room` tương tác ngay trong khung chat, làm sạch tag thô và hiển thị bằng bộ dựng **Rich Markdown** (`ChatMarkdownContent`). Ngoài ra, hệ thống áp dụng **Rate Limiting 50 câu/ngày/user** và **Offline Fallback** sinh phản hồi từ dữ liệu truy xuất được khi mất kết nối API.

### 2.5 Quy trình thanh toán trực tuyến MoMo v2 AIO Gateway & chữ ký HMAC-SHA256
Theo đặc tả tích hợp All-In-One của **MoMo Payment Gateway v2** [7], hệ thống sử dụng cơ chế bảo mật dựa trên chữ ký điện tử **HMAC-SHA256** để đảm bảo toàn vẹn dữ liệu giao dịch giữa Merchant Server (`Trọ Tốt`) và máy chủ MoMo:
- Khi tạo đơn hàng (`createMoMoPayment`), server dựng chuỗi `rawSignature` chuẩn theo thứ tự tham số alphabet (`accessKey`, `amount`, `extraData`, `ipnUrl`, `orderId`, `orderInfo`, `partnerCode`, `redirectUrl`, `requestId`, `requestType`) rồi ký bằng `secretKey` (`MOMO_SECRET_KEY`).
- Khi MoMo gọi về `momoIpnWebhook` (hoặc khi người dùng xác nhận trên trang giả lập MoMo Sandbox nội bộ), server bắt buộc kiểm tra lại chữ ký điện tử (`verifyMoMoSignature`) và trạng thái `completed` của đơn hàng (*Idempotency Check*) trước khi thực thi giao dịch batch kích hoạt gói VIP và lưu lịch sử thanh toán.

### 2.6 Kiểm thử tự động và quy trình CI/CD với GitHub Actions
Để bảo đảm chất lượng phần mềm xuyên suốt quá trình phát triển và mở rộng tính năng, đồ án kết hợp 4 tầng kiểm thử tự động trong Flutter (`flutter analyze` và `flutter test`): Unit Test cho mô hình/nghiệp vụ, Widget Test cho giao diện Responsive/Chatbot/Bản đồ/Footer, HTTP Integration Test bằng `MockClient` và Evaluation Test chống ảo giác cho Chatbot RAG. Toàn bộ quy trình kiểm thử, biên dịch backend TypeScript (`functions`, `payment-server`), build tệp **Android Release APK** và triển khai **Flutter Web** tự động lên **Firebase Hosting** được điều phối tự động thông qua nền tảng **GitHub Actions** [13] tại tệp cấu hình `.github/workflows/ci_cd.yml`.

---
## CHƯƠNG 3 PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG

### 3.1 Phân tích yêu cầu hệ thống

#### 3.1.1 Xác định tác nhân (Actors)
Hệ thống **Trọ Tốt** phục vụ 4 nhóm tác nhân chính (cùng 2 hệ thống ngoại vi là Google Gemini API và MoMo Sandbox Gateway):
1. **Khách vãng lai (Guest):** Người dùng chưa đăng nhập ứng dụng. Có quyền xem danh sách phòng, tìm kiếm thông minh/lọc theo 15 tỉnh/thành phố, xem chi tiết phòng, bản đồ Google Maps, đánh giá công khai, sử dụng các trang thông tin ở Footer và xem banner quảng bá. Các thao tác tương tác dữ liệu cá nhân được bảo vệ bởi `AuthGuard`.
2. **Người thuê phòng (Tenant – Role `user`):** Người dùng đã xác thực qua Firebase Auth. Có toàn bộ quyền của Khách cộng với: lưu/xóa phòng yêu thích, đặt lịch xem phòng và theo dõi trạng thái lịch hẹn, nhắn tin trực tiếp 1-1 với chủ trọ, sử dụng Chatbot AI (tối đa 50 lượt/ngày), viết đánh giá sau khi đã hoàn thành xem phòng, báo cáo tin vi phạm, nhận thông báo và cập nhật hồ sơ cá nhân.
3. **Chủ trọ / Người đăng tin (Landlord – Role `user`):** Dùng chung tài khoản phân quyền `user` trên hệ thống nhưng ở vai trò người cung cấp phòng. Có quyền tạo tin đăng mới (kèm tải ảnh, chi phí điện/nước/cọc, địa chỉ chuẩn Hà Nội), quản lý/chỉnh sửa/ẩn/xóa tin đăng, trả lời tin nhắn 1-1 từ người thuê, xác nhận hoặc từ chối lịch hẹn xem phòng, và mua gói tin VIP (Đồng/Bạc/Vàng) qua MoMo Sandbox.
4. **Quản trị viên (Admin – Role `admin`):** Vận hành và giám sát toàn hệ thống qua Admin Dashboard 7 phân hệ: xem thống kê tổng quan, kiểm duyệt/từ chối/khóa tin đăng, quản lý tài khoản và phân quyền người dùng, xử lý báo cáo vi phạm, gửi thông báo cá nhân/hệ thống, cấu hình tri thức/FAQ/model Chatbot AI và quản lý gói VIP & doanh thu.

#### 3.1.2 Yêu cầu chức năng (Functional Requirements)
- **FR1 – Xác thực & Guest Mode:** Đăng ký, đăng nhập Email/Password, khôi phục mật khẩu, kiểm tra trạng thái khóa tài khoản (`blocked`), hỗ trợ chế độ Khách (`Guest Mode`) và cửa sổ điều hướng đăng nhập (`AuthGuard`).
- **FR2 – Tìm kiếm thông minh, Lọc & Xem chi tiết phòng:** Tìm kiếm tiếng Việt có/không dấu, nhận diện từ viết tắt ngữ cảnh (`pt`, `cc`, `nt`, `đh`, `vs`, `tr`), chuẩn hóa giá thuê nghiêm ngặt (`<` với *dưới*, `<=` với *không quá*, `>` với *trên*, `>=` với *từ*), Fuzzy Search theo khoảng cách Levenshtein, bảng gợi ý cục bộ (debounce 200ms) kèm lịch sử tìm kiếm và chỉ thực thi lọc khi nhấn Enter/bấm nút Tìm kiếm; kết hợp lọc nâng cao (giá thuê, diện tích, loại hình phòng, tiện ích, địa chỉ 3 cấp tại 15 tỉnh/TP), sắp xếp ưu tiên theo gói VIP (`Vàng > Bạc > Đồng > Thường`), xem gallery ảnh, chi phí điện/nước/cọc, thời gian đăng tin, bản đồ Google Maps và chỉ đường.
- **FR3 – Tương tác Người thuê ↔ Chủ trọ:** Lưu phòng yêu thích, đặt lịch xem phòng với trạng thái (`pending` → `confirmed` → `completed` / `cancelled`), Chat trực tiếp 1-1 thời gian thực theo phòng (`direct_chats`) kèm bộ đếm tin chưa đọc, xóa tin nhắn và xóa hội thoại.
- **FR4 – Đánh giá & Kiểm duyệt tự động:** Đánh giá phòng (1–5 sao) chỉ khi có lịch hẹn `completed`; tố cáo vi phạm tạo bản ghi `reports` và tự động ẩn tin đăng khi đạt ngưỡng 5 báo cáo hợp lệ.
- **FR5 – Quản lý tin đăng & Gói VIP MoMo:** Đăng tin mới (`pending_approval`), quản lý tin, chọn mua gói Đồng/Bạc/Vàng, tạo đơn hàng `package_orders`, thanh toán MoMo Sandbox (chữ ký HMAC-SHA256 + IPN Webhook) và tự động cộng dồn/thu hồi khi hết hạn.
- **FR6 – Chatbot AI RAG 3 bước:** Hỗ trợ hội thoại đa lượt, trích xuất ý định `UserSearchIntent`, truy xuất Top 5 phòng khả dụng, nhúng thẻ phòng gợi ý tương tác, hiển thị Rich Markdown, giới hạn 50 lượt/ngày/user, lưu lịch sử phiên chat và có Offline Fallback.
- **FR7 – Quản trị hệ thống & Trang thông tin Footer:** Admin Dashboard 7 tab; Footer điều hướng tới các trang Giới thiệu, Quy chế hoạt động, Chính sách bảo mật, Giải quyết tranh chấp (gửi phiếu hỗ trợ vào `reports`), Điều khoản sử dụng và Hướng dẫn cài đặt ứng dụng.

#### 3.1.3 Yêu cầu phi chức năng (Non-Functional Requirements)
- **Hiệu năng & Đáp ứng:** Trích xuất ý định Chatbot xử lý cục bộ theo bộ quy tắc (không gọi LLM ở bước rõ ý định); truy vấn danh sách phòng có cache nhẹ; giao diện web và mobile phản hồi mượt mà, phân trang danh sách phòng hợp lý.
- **Bảo mật:** Tuyệt đối không lộ `GEMINI_API_KEY`, `MOMO_ACCESS_KEY`, `MOMO_SECRET_KEY` ở mã nguồn Flutter Client; xác thực IdToken trên mọi endpoint HTTP quan trọng; áp dụng Firestore Security Rules ngăn leo thang đặc quyền (`role`, `status`, `priority`, `averageRating`, `api_limits`).
- **Độ tin cậy & Khả dụng:** Chatbot tự động fallback sang bộ sinh câu trả lời offline khi mất kết nối Proxy; thanh toán MoMo kiểm tra idempotency chống kích hoạt trùng.
- **Khả năng bảo trì:** Tái sử dụng logic TypeScript qua `backend-shared/` cho cả `payment-server` và `functions`; kiểm soát chất lượng bằng `flutter analyze` và bộ kiểm thử tự động trong CI/CD.

---

### 3.2 Mô hình hóa Use Case

#### 3.2.1 Sơ đồ Use Case tổng quát toàn hệ thống

Mối quan hệ tổng thể giữa 3 nhóm tác nhân người dùng (Khách/Guest chưa đăng nhập, Người dùng mang Role `User` đảm nhiệm cả vai trò nghiệp vụ Người thuê và Chủ trọ, Quản trị viên mang Role `Admin`), 8 nhóm ca sử dụng của hệ thống Trọ Tốt (`UC01–UC27`) và 2 tác nhân hệ thống ngoại vi (`Google Gemini API`, `MoMo Sandbox API`) được mô hình hóa theo chuẩn UML Use Case Diagram tại Hình 3.1.

```mermaid
flowchart LR
    User["Người dùng (Role: User)\nVai trò Người thuê & Chủ trọ"]
    Guest["Khách (Guest)\nChưa đăng nhập"]
    Admin["Quản trị viên\n(Role: Admin)"]
    Gemini["«system»\nGoogle Gemini API\n(Dịch vụ ngoài phục vụ Chatbot)"]
    MoMo["«system»\nMoMo Sandbox API\n(Dịch vụ thanh toán thử nghiệm)"]

    subgraph TroTot ["Hệ thống Trọ Tốt (Web SPA & Android APK)"]
        direction TB
        UC_Auth(["UC01–04: Xác thực (UC01–03) & Hồ sơ cá nhân (UC04 — chỉ User)"])
        UC_Search(["UC05–08: Tìm kiếm thông minh, lọc phòng, xem chi tiết và vị trí bản đồ"])
        UC_Interact(["UC09–13: Quản lý yêu thích, đặt lịch xem phòng, đánh giá, báo cáo và thông báo"])
        UC_Chat11(["UC14–15: Nhắn tin trực tiếp 1-1 giữa người thuê và chủ trọ"])
        UC_Chatbot(["UC16–18: Chatbot AI RAG tư vấn phòng trọ, lịch sử hội thoại và giới hạn sử dụng"])
        UC_Room(["UC19–21: Đăng tin, quản lý phòng trọ và xử lý lịch hẹn"])
        UC_VIP(["UC22–24: Quản lý gói VIP, thanh toán MoMo Sandbox và lịch sử giao dịch"])
        UC_Admin(["UC25–27: Quản trị người dùng, phòng trọ, báo cáo vi phạm, giao dịch và cấu hình AI"])
    end

    User --- UC_Auth
    User --- UC_Search
    User --- UC_Interact
    User --- UC_Chat11
    User --- UC_Chatbot
    User --- UC_Room
    User --- UC_VIP

    UC_Auth ---|"Chỉ UC01–03"| Guest
    UC_Search --- Guest
    UC_Admin --- Admin

    UC_Chatbot -.-> Gemini
    UC_VIP -.-> MoMo
```

#### 3.2.2 Sơ đồ Use Case chi tiết theo nhóm chức năng

**a) Nhóm Tài khoản, Tìm kiếm, Tương tác Người thuê & Chat 1-1**

Sơ đồ phân rã chi tiết nhóm chức năng tài khoản, tìm kiếm phòng trọ thông minh, tương tác người dùng và nhắn tin trực tiếp 1-1 (đầy đủ UC01–UC15, thể hiện Khách và User là 2 tác nhân độc lập không dùng kế thừa) được trình bày tại Hình 3.2.

```mermaid
flowchart LR
    Guest["Khách (Guest)\nChưa đăng nhập"]
    User["Người dùng (Role: User)\nNgười thuê & Chủ trọ"]
    Admin["Quản trị viên\n(Role: Admin)"]

    subgraph SearchAndInteract ["Phân hệ Tài khoản, Tìm kiếm thông minh, Tương tác Người dùng & Chat 1-1 (UC01 – UC15)"]
        UC01["UC01: Đăng ký tài khoản mới"]
        UC02["UC02: Đăng nhập & Kiểm tra khóa"]
        UC03["UC03: Khôi phục mật khẩu (4 bước)"]
        UC04["UC04: Cập nhật hồ sơ & Ảnh đại diện"]
        UC05["UC05: Tìm kiếm thông minh (không dấu, viết tắt, giá, gần đúng) & Lọc phòng"]
        UC06["UC06: Xem chi tiết phòng & Tin tương tự"]
        UC07["UC07: Xem vị trí & Chỉ đường Google Maps"]
        UC08["UC08: Xem thông tin hỗ trợ và liên hệ"]
        UC09["UC09: Lưu / Bỏ lưu phòng yêu thích"]
        UC10["UC10: Đặt lịch hẹn xem phòng"]
        UC11["UC11: Đánh giá sao & Nhận xét phòng"]
        UC12["UC12: Báo cáo tin đăng vi phạm"]
        UC13["UC13: Xem & Đánh dấu đã đọc thông báo"]
        UC14["UC14: Khởi tạo & Chat trực tiếp 1-1"]
        UC15["UC15: Quản lý hội thoại & Tin chưa đọc"]
    end

    Guest --- UC01
    Guest --- UC02
    Guest --- UC03
    Guest --- UC05
    Guest --- UC06
    Guest --- UC07
    Guest --- UC08

    UC02 --- Admin
    UC02 --- User
    UC04 --- User
    UC05 --- User
    UC06 --- User
    UC07 --- User
    UC08 --- User
    UC09 --- User
    UC10 --- User
    UC11 --- User
    UC12 --- User
    UC13 --- User
    UC14 --- User
    UC15 --- User
```

**b) Nhóm Chatbot AI RAG, Quản lý tin, Thanh toán MoMo & Admin**

Sơ đồ phân rã chi tiết nhóm chức năng tư vấn Chatbot AI RAG, quản lý tin đăng, lựa chọn & thanh toán gói VIP qua MoMo Sandbox và quản trị hệ thống (đầy đủ UC16–UC27) được thể hiện tại Hình 3.3.

```mermaid
flowchart LR
    User["Người dùng (Role: User)\nĐã đăng nhập (Người thuê & Chủ trọ)"]
    Admin["Quản trị viên\n(Role: Admin)"]
    Gemini["«system»\nGoogle Gemini API"]
    MoMo["«system»\nMoMo Sandbox API"]

    subgraph AIAndAdmin ["Phân hệ Chatbot AI RAG, Quản lý tin, Gói VIP MoMo Sandbox & Quản trị Admin (UC16 – UC27)"]
        UC16["UC16: Hỏi đáp Chatbot AI RAG"]
        UC17["UC17: Xem lại & Xóa lịch sử hội thoại AI"]
        UC18["UC18: Kiểm tra hạn mức AI (50 lượt/ngày — User)"]
        UC19["UC19: Đăng tin cho thuê phòng mới"]
        UC20["UC20: Chỉnh sửa, Ẩn/Xóa tin đăng"]
        UC21["UC21: Xử lý lịch hẹn xem phòng"]
        UC22["UC22: Lựa chọn gói VIP và đăng ký nâng cấp tin đăng"]
        UC23["UC23: Thanh toán gói VIP qua MoMo Sandbox"]
        UC24["UC24: Xem lịch sử đơn & Gói VIP active"]
        UC25["UC25: Duyệt, Từ chối & Ẩn tin đăng"]
        UC26["UC26: Quản lý User, Báo cáo & Doanh thu"]
        UC27["UC27: Cấu hình Tri thức AI & Thông báo"]
    end

    User --- UC16
    User --- UC17
    User --- UC19
    User --- UC20
    User --- UC21
    User --- UC22
    User --- UC23
    User --- UC24

    UC16 -.->|«include»| UC18
    UC16 -.-> Gemini
    UC23 -.-> MoMo

    UC25 --- Admin
    UC26 --- Admin
    UC27 --- Admin
```

#### 3.2.3 Tổng hợp 27 Use Cases của hệ thống Trọ Tốt

Danh sách tổng hợp đầy đủ 27 ca sử dụng (UC01 – UC27) phân loại theo tác nhân chính và phân hệ chức năng được trình bày trong Bảng 3.1.

*Bảng 3.1 Tổng hợp 27 Use Cases (UC01 – UC27) của hệ thống Trọ Tốt*

| Mã UC | Tên Use Case | Tác nhân chính | Phân hệ |
|---|---|---|---|
| **UC01** | Đăng ký tài khoản mới | Khách | Tài khoản |
| **UC02** | Đăng nhập & Kiểm tra trạng thái khóa | Khách / User / Admin | Tài khoản |
| **UC03** | Khôi phục mật khẩu qua Email | Khách | Tài khoản |
| **UC04** | Cập nhật hồ sơ & Ảnh đại diện | Người dùng (User) | Tài khoản |
| **UC05** | Tìm kiếm thông minh (không dấu, viết tắt, giá, gần đúng), Lọc phòng & Phân trang | Khách / User | Tìm kiếm |
| **UC06** | Xem chi tiết phòng, chi phí & Tin đăng tương tự | Khách / User | Tìm kiếm |
| **UC07** | Xem vị trí phòng & Chỉ đường Google Maps | Khách / User | Tìm kiếm |
| **UC08** | Xem thông tin hỗ trợ và liên hệ | Khách / User | Thông tin & Hỗ trợ |
| **UC09** | Lưu / Bỏ lưu phòng yêu thích | Người thuê | Tương tác |
| **UC10** | Đặt lịch xem phòng & Theo dõi trạng thái | Người thuê | Đặt lịch |
| **UC11** | Đánh giá sao & Nhận xét phòng trọ | Người thuê | Đánh giá |
| **UC12** | Báo cáo tin đăng vi phạm | Người thuê | Kiểm duyệt |
| **UC13** | Xem & Đánh dấu đã đọc thông báo | Người thuê / Chủ trọ | Thông báo |
| **UC14** | Khởi tạo & Nhắn tin trực tiếp 1-1 theo phòng | Người thuê / Chủ trọ | Chat 1-1 |
| **UC15** | Quản lý danh sách hội thoại & Số tin chưa đọc | Người thuê / Chủ trọ | Chat 1-1 |
| **UC16** | Gửi câu hỏi & Nhận tư vấn từ Chatbot AI RAG | Người dùng (User) / Gemini API | Chatbot AI |
| **UC17** | Xem lại, Tiếp tục hoặc Xóa lịch sử hội thoại AI | Người dùng (User) | Chatbot AI |
| **UC18** | Kiểm tra & Áp dụng hạn mức AI hàng ngày (50 lượt/ngày) | Hệ thống (`include` từ UC16) | Chatbot AI |
| **UC19** | Đăng tin cho thuê phòng mới | Chủ trọ | Quản lý phòng |
| **UC20** | Chỉnh sửa, Đổi trạng thái, Ẩn/Xóa tin đăng | Chủ trọ | Quản lý phòng |
| **UC21** | Xác nhận / Từ chối / Hoàn thành lịch hẹn xem phòng | Chủ trọ | Đặt lịch |
| **UC22** | Lựa chọn gói VIP và đăng ký nâng cấp tin đăng (Đồng/Bạc/Vàng) | Người dùng (Chủ trọ) | Gói VIP |
| **UC23** | Thanh toán gói VIP qua MoMo Sandbox | Người dùng (Chủ trọ) / MoMo Sandbox API | Thanh toán |
| **UC24** | Xem lịch sử đơn hàng & Gói VIP đang kích hoạt | Chủ trọ | Gói VIP |
| **UC25** | Kiểm duyệt, Từ chối, Khóa/Mở khóa tin đăng | Quản trị viên | Admin Dashboard |
| **UC26** | Quản lý User, Báo cáo vi phạm & Doanh thu VIP | Quản trị viên | Admin Dashboard |
| **UC27** | Cấu hình Tri thức/FAQ Chatbot AI & Gửi thông báo | Quản trị viên | Admin Dashboard |

#### 3.2.4 Đặc tả chi tiết các Use Case trọng tâm

Mười ca sử dụng cốt lõi đại diện cho các luồng nghiệp vụ quan trọng nhất của hệ thống được đặc tả chi tiết lần lượt từ Bảng 3.2 đến Bảng 3.11. Trước hết, quy trình xác thực đăng nhập và kiểm tra khóa tài khoản (UC02) được mô tả tại Bảng 3.2.

*Bảng 3.2 Đặc tả UC02: Đăng nhập & Kiểm tra trạng thái tài khoản*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC02 – Đăng nhập & Kiểm tra trạng thái tài khoản |
| **Tác nhân** | Khách vãng lai (User / Admin) |
| **Mô tả** | Người dùng xác thực bằng Email/Mật khẩu để sử dụng đầy đủ tính năng và điều hướng vào Giao diện chính hoặc Admin Dashboard. |
| **Tiền điều kiện** | Người dùng đã có tài khoản Firebase Auth hợp lệ; thiết bị có kết nối mạng. |
| **Hậu điều kiện** | Phiên đăng nhập được thiết lập; nếu tài khoản bị `blocked`, hệ thống tự động đăng xuất và thông báo lý do. |
| **Luồng sự kiện chính** | 1. Người dùng nhập Email và Mật khẩu trên `LoginScreen`.<br>2. Hệ thống kiểm tra định dạng hợp lệ qua `AppValidator`.<br>3. Hệ thống gọi `FirebaseAuth.signInWithEmailAndPassword()`.<br>4. Đọc tài liệu `users/{uid}` trên Cloud Firestore để kiểm tra `status` và `role`.<br>5. Nếu `status == 'active'`, điều hướng vào `HomeScreen` (hoặc tùy chọn `AdminDashboardScreen` nếu `role == 'admin'`). |
| **Luồng phụ / Ngoại lệ** | - Sai email hoặc mật khẩu: hiển thị thông báo lỗi tiếng Việt thân thiện.<br>- Nếu `status == 'blocked'`: gọi `signOut()` ngay lập tức và hiển thị cảnh báo tài khoản đã bị khóa. |

Nghiệp vụ tìm kiếm thông minh, lọc đa tiêu chí trên 15 tỉnh/thành phố và sắp xếp ưu tiên gói VIP (UC05) được đặc tả tại Bảng 3.3.

*Bảng 3.3 Đặc tả UC05: Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC05 – Tìm kiếm, Lọc đa tiêu chí & Phân trang phòng |
| **Tác nhân** | Khách vãng lai, Người thuê |
| **Mô tả** | Cho phép tìm kiếm phòng thông minh bằng tiếng Việt có/không dấu, từ viết tắt ngữ cảnh, lỗi chính tả gần đúng (Levenshtein) và truy vấn tự nhiên (khu vực, giá chặt, tiện ích), kết hợp lọc theo 15 tỉnh/TP, giá, diện tích, loại hình, tiện ích và hiển thị phân trang. |
| **Tiền điều kiện** | Danh sách phòng trạng thái `available` đã được tải từ `rooms`. |
| **Hậu điều kiện** | Hiển thị danh sách phòng khớp tiêu chí, sắp xếp theo thứ tự `Vàng (3) > Bạc (2) > Đồng (1) > Thường (0)` và thời gian mới nhất. |
| **Luồng sự kiện chính** | 1. Người dùng nhập từ khóa hoặc câu tự nhiên (vd: `phòng trọ Hà Đông dưới 3tr có điều hòa`, `pt ha dng 2tr5`) trên thanh tìm kiếm hoặc chọn khu vực tại khối Bento trên `HomeTab`; `SearchSuggestionsAnchor` hiển thị gợi ý cục bộ (debounce 200ms) gồm lịch sử gần đây, nhận diện ý định, sửa lỗi chính tả, địa điểm, loại phòng và tiện ích mà không truy vấn Firestore/Gemini khi đang gõ.<br>2. Khi người dùng nhấn Enter, bấm nút **Tìm kiếm** hoặc chọn một gợi ý, `SmartSearchUtils` phân tích truy vấn thành tiêu chí cứng `RoomSearchCriteria` (giữ nguyên so sánh giá chặt `<` với *dưới*, `<=` với *không quá*, `>` với *trên*, `>=` với *từ*), lưu lịch sử tìm kiếm và đồng bộ URL (`/search?...` kèm `strictMax=1`/`strictMin=1`).<br>3. Tùy chọn mở bộ lọc nhanh trên dải pill, cột phải hoặc `RoomFilterSheet` để tinh chỉnh khoảng giá (1–15 triệu, ghi đè ràng buộc giá trước đó), diện tích (15–80m²), loại phòng, tiện ích; hệ thống lọc và sắp xếp lại danh sách phòng (phòng còn trống trước, sau đó `effectivePriority` và thời gian mới nhất).<br>4. Hiển thị 20 phòng/trang kèm thanh phân trang `HomePaginationBar`. |
| **Luồng phụ / Ngoại lệ** | - Không có phòng nào khớp: hiển thị trạng thái rỗng kèm chip gợi ý sửa lỗi chính tả (`Có phải bạn muốn tìm...`) nếu phát hiện gần đúng và nút **"Xem tất cả phòng trên toàn quốc"** để đặt lại bộ lọc. |

Quy trình phối hợp hai chiều giữa người thuê và chủ trọ trong nghiệp vụ đặt lịch hẹn xem phòng (UC10 & UC21) được trình bày tại Bảng 3.4.

*Bảng 3.4 Đặc tả UC10 & UC21: Đặt lịch xem phòng và Xử lý lịch hẹn*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC10 / UC21 – Đặt lịch xem phòng và Xử lý lịch hẹn |
| **Tác nhân** | Người thuê (khởi tạo), Chủ trọ (xử lý) |
| **Mô tả** | Người thuê chọn ngày giờ muốn đến xem phòng thực tế; chủ trọ xác nhận, từ chối hoặc đánh dấu đã hoàn thành xem phòng. |
| **Tiền điều kiện** | Người thuê đã đăng nhập (`AuthGuard`); phòng đang ở trạng thái `available`. |
| **Hậu điều kiện** | Bản ghi mới lưu trong `bookings` (`status: 'pending'`), chủ trọ nhận thông báo; khi chuyển `completed`, người thuê đủ điều kiện viết đánh giá. |
| **Luồng sự kiện chính** | 1. Tại `RoomDetailScreen`, người thuê bấm **"ĐẶT LỊCH XEM PHÒNG"**.<br>2. Chọn ngày, khung giờ và nhập ghi chú gửi lên Firestore `bookings`.<br>3. Hệ thống tạo thông báo cho chủ trọ trong `notifications`.<br>4. Chủ trọ mở màn hình quản lý lịch hẹn và chọn **Xác nhận** (`confirmed`) hoặc **Hủy/Từ chối** (`cancelled`).<br>5. Sau khi gặp xem phòng xong, chủ trọ bấm **Hoàn thành** (`completed`). |
| **Luồng phụ / Ngoại lệ** | - Khách chưa đăng nhập bấm nút: `AuthGuard` hiển thị popup yêu cầu đăng nhập.<br>- Người thuê có thể tự **Hủy lịch** (`cancelled`) khi lịch còn ở trạng thái `pending`. |

Cơ chế kiểm tra điều kiện hoàn tất xem phòng trước khi gửi đánh giá sao và đồng bộ điểm trung bình từ máy chủ (UC11) được đặc tả trong Bảng 3.5.

*Bảng 3.5 Đặc tả UC11: Đánh giá sao & Nhận xét phòng trọ*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC11 – Đánh giá sao & Nhận xét phòng trọ |
| **Tác nhân** | Người thuê |
| **Mô tả** | Người thuê đã từng xem phòng thực tế gửi đánh giá 1–5 sao và nhận xét công khai cho phòng. |
| **Tiền điều kiện** | Người thuê có ít nhất 1 booking thuộc phòng đó ở trạng thái `completed`. |
| **Hậu điều kiện** | Tài liệu `reviews` được tạo; `averageRating` và `totalReviews` của phòng được tính lại từ Backend. |
| **Luồng sự kiện chính** | 1. Người thuê mở mục Đánh giá trong `RoomDetailScreen`.<br>2. `ReviewService` kiểm tra điều kiện có booking `completed`.<br>3. Người thuê chọn 1–5 sao và nhập nhận xét.<br>4. Client ghi review vào `reviews`, sau đó gọi endpoint `/recalculateRoomRating` (hoặc Firestore trigger) để server cập nhật `averageRating` và `totalReviews` lên `rooms/{roomId}`. |
| **Luồng phụ / Ngoại lệ** | - Chưa có booking `completed`: hệ thống chặn gửi đánh giá và thông báo lý do.<br>- Firestore Rules khóa quyền ghi `averageRating` từ client để tránh giả mạo điểm sao. |

Luồng tiếp nhận báo cáo tin đăng vi phạm và kích hoạt cơ chế tự động ẩn tin khi chạm ngưỡng 5 lượt tố cáo (UC12) được trình bày tại Bảng 3.6.

*Bảng 3.6 Đặc tả UC12: Báo cáo vi phạm & Auto-moderation*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC12 – Báo cáo tin đăng vi phạm |
| **Tác nhân** | Người thuê / Khách đã đăng nhập |
| **Mô tả** | Người dùng tố cáo tin đăng có dấu hiệu lừa đảo, sai sự thật hoặc nội dung không phù hợp. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; mỗi người dùng chỉ báo cáo 1 lần/phòng hoặc theo quy định. |
| **Hậu điều kiện** | Tạo tài liệu trong `reports`; nếu phòng tích lũy ≥ 5 báo cáo chưa xử lý, tin đăng tự động chuyển sang `hidden`. |
| **Luồng sự kiện chính** | 1. Người dùng bấm icon cờ báo cáo trên `RoomDetailScreen`.<br>2. Chọn lý do vi phạm và nhập mô tả chi tiết.<br>3. Hệ thống lưu bản ghi vào collection `reports`.<br>4. Trigger `onReportCreatedAutoModerate` đếm tổng số báo cáo của phòng; nếu `>= 5` sẽ tự động chuyển `rooms/{roomId}.status = 'hidden'` và thông báo cho chủ trọ & Admin. |
| **Luồng phụ / Ngoại lệ** | - Admin có thể xem danh sách trong tab **Báo cáo vi phạm**, chọn **Khôi phục tin** hoặc **Khóa tin/Khóa tài khoản**. |

Đặc tả chi tiết luồng nhắn tin trực tiếp 1-1 thời gian thực kèm gửi biểu tượng cảm xúc và hình ảnh nén (UC14) được thể hiện tại Bảng 3.7.

*Bảng 3.7 Đặc tả UC14: Nhắn tin trực tiếp 1-1 Người thuê ↔ Chủ trọ*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC14 – Nhắn tin trực tiếp 1-1 theo ngữ cảnh phòng |
| **Tác nhân** | Người thuê, Chủ trọ |
| **Mô tả** | Tạo hoặc mở lại phòng chat riêng tư giữa người thuê và chủ trọ gắn với phòng đang quan tâm. |
| **Tiền điều kiện** | Người dùng đã đăng nhập và không phải chủ sở hữu của chính phòng đó. |
| **Hậu điều kiện** | Tài liệu `direct_chats/{chatId}` và tin nhắn trong `messages` được đồng bộ thời gian thực; `unreadCounts` của người nhận tăng lên 1. |
| **Luồng sự kiện chính** | 1. Tại `RoomDetailScreen`, người thuê bấm nút **"Nhắn tin"**.<br>2. `DirectChatService` tạo `chatId` xác định (`roomId_tenantId_ownerId`) bằng `get` an toàn rồi khởi tạo/cập nhật document trong `direct_chats`.<br>3. Giao diện `ChatDetailScreen` hiển thị thẻ phòng ghim ở đầu và các gợi ý câu hỏi nhanh (*"Phòng còn trống không ạ?"*, *"Cho em xin lịch xem phòng"*).<br>4. Người dùng có thể nhập văn bản, mở bảng chọn **biểu tượng cảm xúc (emoji)** theo 3 chủ đề (*Cảm xúc*, *Cử chỉ*, *Phòng trọ*), hoặc chọn **gửi ảnh từ thiết bị** (tự động nén dung lượng, xem trước kèm chú thích tùy chọn và bấm phóng to toàn màn hình).<br>5. Khi gửi, hệ thống ghi vào `direct_chats/{chatId}/messages` (`type: 'text'` hoặc `'image'`), cập nhật `lastMessage` (`📷 Đã gửi một ảnh` nếu gửi ảnh) và tăng `unreadCounts[receiverId]`.<br>6. Khi người nhận mở hội thoại, `markAsRead()` đặt `unreadCounts[myUid] = 0`; người dùng có thể xóa tin nhắn (xóa với mọi người với tin của mình hoặc xóa ở phía tôi qua `deletedFor`) và xóa cuộc trò chuyện khỏi danh sách (`hiddenFor`, `clearedAt`). |
| **Luồng phụ / Ngoại lệ** | - Nếu người bấm là chính chủ phòng: hiển thị thông báo *"Đây là tin đăng của bạn"*.<br>- Trên Web Desktop (`>= 850px`), `ChatListScreen` hiển thị dạng 2 cột cho phép chuyển nhanh giữa nhiều cuộc trò chuyện. |

Quy trình xử lý câu hỏi tư vấn phòng trọ qua kiến trúc Chatbot AI RAG 3 bước kết hợp kiểm soát hạn mức ngày (UC16) được đặc tả trong Bảng 3.8.

*Bảng 3.8 Đặc tả UC16: Gửi câu hỏi & Nhận tư vấn Chatbot AI RAG 3 bước*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC16 – Gửi câu hỏi & Nhận tư vấn Chatbot AI RAG 3 bước |
| **Tác nhân** | Người thuê / Chủ trọ, Google Gemini API |
| **Mô tả** | Trợ lý ảo phân tích câu hỏi tự nhiên, kiểm tra quota ngày, truy xuất phòng thật trên Firestore và phản hồi kèm thẻ phòng gợi ý. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; lượt hỏi trong ngày `< 50`. |
| **Hậu điều kiện** | Lưu tin nhắn user & model vào `chat_histories/{sessionId}/messages`; bộ đếm `api_limits/{uid}` tăng 1; câu trả lời hiển thị Rich Markdown và thẻ phòng thực tế. |
| **Luồng sự kiện chính** | 1. Người dùng nhập câu hỏi hoặc chọn gợi ý nhanh trong `AiChatSheet`.<br>2. `AiRateLimitService.checkAndIncrement` chạy Firestore Transaction tăng bộ đếm (hoặc reset về `1` nếu đã qua `resetAt`).<br>3. Nếu chưa có phiên, `AiService` tạo document `chat_histories/{sessionId}` sau khi kiểm tra quota thành công.<br>4. `RagChatService` trích xuất `UserSearchIntent`, truy vấn & xếp hạng **Top 5 phòng `available`** từ Firestore.<br>5. Gửi `userMessage` + ngữ cảnh Top 5 phòng + FAQ + 6 tin gần nhất tới `POST /aiChatProxy` kèm Firebase IdToken.<br>6. Backend xác thực token, gọi Gemini API, trả về nội dung; client trích xuất `[ROOM_ID: ...]`, làm sạch tag thừa và hiển thị bằng `ChatMarkdownContent` kèm `RoomCard` nhúng. |
| **Luồng phụ / Ngoại lệ** | - Vượt 50 câu/ngày: ném `RateLimitExceededException` và hiện SnackBar cảnh báo cam.<br>- Hỏi chi phí sinh hoạt (ví dụ *"100k tiền nước"*): nhận diện là FAQ, không gán nhầm làm ngân sách tìm phòng.<br>- Lỗi mạng/Proxy: kích hoạt `_generateSmartOfflineResponse` từ dữ liệu Top 5 phòng/FAQ cục bộ. |

Chức năng quản lý, mở lại hoặc xóa lịch sử các phiên hội thoại Chatbot AI cũ (UC17) được mô tả chi tiết tại Bảng 3.9.

*Bảng 3.9 Đặc tả UC17: Xem lại, Tiếp tục hoặc Xóa phiên hội thoại AI cũ*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC17 – Quản lý lịch sử phiên hội thoại Chatbot AI |
| **Tác nhân** | Người thuê / Chủ trọ |
| **Mô tả** | Cho phép xem danh sách các cuộc trò chuyện AI trước đây, mở lại nội dung tin nhắn cũ để tiếp tục hỏi đáp hoặc xóa phiên không cần thiết. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; Firestore Rules cho phép chủ phiên (`userId == auth.uid`) đọc/xóa `chat_histories/{sessionId}` và `messages`. |
| **Hậu điều kiện** | Hiển thị đúng danh sách tin nhắn của phiên được chọn, giữ nguyên các thẻ phòng gợi ý đã lưu. |
| **Luồng sự kiện chính** | 1. Người dùng bấm biểu tượng Lịch sử trên thanh tiêu đề `AiChatSheet`.<br>2. Hệ thống stream danh sách `chat_histories` theo `userId` (preview đã làm sạch Markdown).<br>3. Người dùng chọn một phiên → cache stream tin nhắn theo `sessionId` và chuyển về giao diện hội thoại.<br>4. Nếu phiên gặp lỗi kết nối hoặc là phiên trống từ lần lỗi trước, hiển thị rõ nút **Thử lại** hoặc **Xóa phiên trống này**. |
| **Luồng phụ / Ngoại lệ** | - Bấm icon thùng rác để xóa phiên và toàn bộ subcollection `messages` bằng `WriteBatch`. |

Nghiệp vụ đăng tin phòng trọ mới chờ kiểm duyệt và quản lý vòng đời tin đăng của chủ trọ (UC19 & UC20) được trình bày tại Bảng 3.10.

*Bảng 3.10 Đặc tả UC19 & UC20: Đăng tin & Quản lý phòng trọ*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC19 / UC20 – Đăng tin & Quản lý tin đăng phòng trọ |
| **Tác nhân** | Chủ trọ |
| **Mô tả** | Chủ trọ tạo bài đăng mới kèm tối đa 6 ảnh, chi phí, địa chỉ 3 cấp (15 tỉnh/TP) và theo dõi/cập nhật trạng thái tin. |
| **Tiền điều kiện** | Người dùng đã đăng nhập; các trường bắt buộc hợp lệ. |
| **Hậu điều kiện** | Tài liệu phòng mới được tạo trong `rooms` với trạng thái bắt buộc `pending_approval` (chờ Admin duyệt) và hạn mặc định 10 ngày. |
| **Luồng sự kiện chính** | 1. Chủ trọ mở `CreateRoomScreen`, chọn ảnh từ thiết bị (nén tự động phía client), nhập tiêu đề, giá, diện tích, cọc, điện, nước, chọn Quận/Phường/Đường, tiện ích.<br>2. Lưu bài đăng lên `rooms` với `ownerId = auth.uid`, `status = 'pending_approval'`.<br>3. Chủ trọ vào `MyRoomsScreen` (giao diện lưới có bộ lọc) để xem trạng thái duyệt, chỉnh sửa, đổi trạng thái `available`/`rented`, hoặc bấm nâng cấp gói VIP. |
| **Luồng phụ / Ngoại lệ** | - Client cố tình gán `status = 'available'` ngay khi tạo: bị Firestore Rules từ chối. |

Cuối cùng, quy trình nâng cấp gói quảng bá VIP và đối soát thanh toán qua cổng MoMo Sandbox (UC22 & UC23) được đặc tả tại Bảng 3.11.

*Bảng 3.11 Đặc tả UC22 & UC23: Mua gói VIP & Thanh toán MoMo Sandbox*

| Thuộc tính | Nội dung đặc tả |
|---|---|
| **Mã & Tên UC** | UC22 / UC23 – Lựa chọn gói VIP, đăng ký nâng cấp tin đăng & Thanh toán qua MoMo Sandbox |
| **Tác nhân** | Chủ trọ, MoMo Payment Gateway v2 |
| **Mô tả** | Chủ trọ nâng cấp tin đăng lên gói Đồng/Bạc/Vàng để ưu tiên vị trí hiển thị và gắn huy hiệu nổi bật. |
| **Tiền điều kiện** | Chủ trọ có ít nhất 1 phòng đang hoạt động; đã chọn gói (`bronze`, `silver` hoặc `gold`). |
| **Hậu điều kiện** | Đơn hàng `package_orders` hoàn tất (`completed`), giao dịch lưu tại `payment_transactions`, phòng cập nhật `packageType`/`priority`/`packageExpiresAt`, tạo `room_promotions` và thông báo thành công. |
| **Luồng sự kiện chính** | 1. Chủ trọ chọn gói trên `PackagesScreen` → xác nhận phòng & thanh toán trên `OrderConfirmationScreen`.<br>2. Client gọi `POST /createMoMoPayment` kèm IdToken.<br>3. Server kiểm tra quyền sở hữu phòng, đọc giá chuẩn từ `package_plans`, tạo `orderId` & chữ ký `HMAC-SHA256`, gửi MoMo API hoặc dựng trang Sandbox Checkout (`payUrl`).<br>4. Người dùng thanh toán trên MoMo / Sandbox Checkout.<br>5. MoMo gửi callback IPN (cơ chế callback kỹ thuật thuộc UC23, không phải Use Case độc lập) tới `/momoIpnWebhook` (hoặc client gọi `/checkPaymentStatus`).<br>6. Server xác minh chữ ký, kiểm tra idempotency và thực thi `activatePromotionForOrder` cập nhật đồng thời 5 collection (`rooms`, `room_promotions`, `package_orders`, `payment_transactions`, `notifications`). |
| **Luồng phụ / Ngoại lệ** | - Người dùng hủy hoặc thanh toán thất bại: đơn hàng ghi nhận `failed`, gói VIP của phòng không thay đổi.<br>- Đang còn gói hạng thấp và nâng cấp lên hạng cao: số ngày còn lại của gói cũ được cộng bảo lưu vào thời hạn mới. |

---

### 3.3 Biểu đồ hoạt động (Activity Diagrams)

#### 3.3.1 Biểu đồ hoạt động: Quy trình Đăng tin & Kiểm duyệt phòng

Biểu đồ hoạt động mô tả vòng đời tin đăng từ bước nhập biểu mẫu, chờ quản trị viên phê duyệt đến cơ chế tự động ẩn khi vi phạm được thể hiện tại Hình 3.4.

```mermaid
flowchart TD
    Start((●)) --> S1["1. Chủ trọ bấm Đăng tin phòng mới"]
    S1 --> S2["2. Nhập thông tin phòng, chi phí, địa chỉ\n& Kiểm tra hợp lệ (AppValidator)"]
    S2 --> D1{"Dữ liệu\nhợp lệ?"}
    D1 -- "[Không hợp lệ]" --> S2
    D1 -- "[Hợp lệ]" --> S3["3. Lưu vào Cloud Firestore (rooms)\nvới status = 'pending_approval'"]
    S3 --> D2{"4. Quản trị viên\nphê duyệt tin?"}
    D2 -- "[Từ chối]" --> S5a["5a. Cập nhật status = 'rejected'\n& Gửi thông báo lý do cho Chủ trọ"] --> End1((◉))
    D2 -- "[Phê duyệt]" --> S5b["5b. Chuyển status = 'available'\nHiển thị công khai trên sàn Trọ Tốt"]
    S5b --> D3{"Tích lũy ≥ 5 báo cáo\npending từ 5 tài khoản\nkhác nhau?"}
    D3 -- "[Có (≥ 5)]" --> Hide["Auto-moderation: Ẩn tin\n(status = 'hidden') & Cảnh báo"] --> End2((◉))
    D3 -- "[Không (< 5)]" --> Keep["Tiếp tục hiển thị tin đăng\ncho thuê trên sàn Trọ Tốt"] --> End3((◉))
```

#### 3.3.2 Biểu đồ hoạt động: Quy trình Thanh toán gói VIP qua MoMo Sandbox

Luồng xử lý tạo chữ ký điện tử HMAC-SHA256, thanh toán trên cổng MoMo Sandbox và kiểm tra tính bất biến (Idempotency) khi kích hoạt gói VIP được biểu diễn tại Hình 3.5.

```mermaid
flowchart TD
    Start((●)) --> S1["1. Chủ trọ chọn Phòng & Gói VIP\n-> POST /createMoMoPayment (Render Server)"]
    S1 --> D1{"2. Hợp lệ IdToken\n& Đúng chủ phòng?"}
    D1 -- "[Không hợp lệ]" --> FailAuth["Từ chối yêu cầu\n(HTTP 401 / 403)"] --> End1((◉))
    D1 -- "[Hợp lệ]" --> S3["3. Đọc giá package_plans, lưu đơn pending,\nký HMAC-SHA256 & mở MoMo / Sandbox UAT"]
    S3 --> D2{"4. Kết quả thanh\ntoán của chủ trọ?"}
    D2 -- "[Hủy / Lỗi]" --> MarkFail["Cập nhật status = failed\n& Báo thanh toán thất bại"] --> End2((◉))
    D2 -- "[Thành công]" --> D3{"5. Chữ ký IPN HMAC\nđúng & Đơn chưa\ncompleted?"}
    D3 -- "[Trùng]" --> Idemp["Đã xử lý trước đó\n(Idempotent — HTTP 204)"] --> Merge{" "}
    D3 -- "[Hợp lệ & Mới]" --> Batch["6. WriteBatch kích hoạt VIP đồng bộ 5 collection\n(rooms, room_promotions, orders, trans, notifs)"] --> Merge
    Merge --> S7["7. Hiển thị PaymentResultScreen\nKích hoạt gói VIP thành công"] --> End3((◉))
```

#### 3.3.3 Biểu đồ hoạt động: Luồng Chatbot AI RAG 3 bước

Quy trình kiểm tra hạn mức 50 lượt/ngày, phân nhánh câu hỏi tìm phòng với câu hỏi FAQ và trích xuất thẻ phòng gợi ý được minh họa tại Hình 3.6.

```mermaid
flowchart TD
    Start((●)) --> S1["1. Người dùng gửi câu hỏi trong AiChatSheet"]
    S1 --> D1{"2. Kiểm tra hạn mức\napi_limits < 50/ngày?"}
    D1 -- "[Vượt 50 lượt]" --> StopLimit["Thông báo hết lượt hỏi\ntrong ngày (RateLimit)"] --> End1((◉))
    D1 -- "[Hợp lệ (< 50)]" --> S3["3. Lưu tin user & Bước 1: Trích xuất UserSearchIntent\ncục bộ qua SmartSearchUtils (không gọi LLM)"]
    S3 --> D2{"4. Câu hỏi có ý định\ntìm phòng trọ?"}
    D2 -- "[Có (Tìm phòng)]" --> Step2["Bước 2: Truy vấn 40/120 phòng\n(cache 5 phút), lọc cứng ngân sách\n& xếp hạng chọn Top 5 phòng"] --> Merge{" "}
    D2 -- "[Không (FAQ / Chào)]" --> SkipRooms["Bỏ qua truy vấn phòng trọ\nChỉ nạp Kho tri thức FAQ\n(tránh gợi ý nhầm phòng)"] --> Merge
    Merge --> S5["5. Bước 3: Gọi POST /aiChatProxy -> Google Gemini API\n(hoặc kích hoạt Offline Fallback nếu lỗi mạng/Proxy)"]
    S5 --> S6["6. Đối chiếu [ROOM_ID] hợp lệ, xóa tag thô,\nlưu Firestore & hiển thị Rich Markdown + Thẻ phòng"] --> End2((◉))
```

---

### 3.4 Biểu đồ tuần tự (Sequence Diagrams)

#### 3.4.1 Biểu đồ tuần tự: Tư vấn phòng trọ qua Chatbot AI RAG Proxy

Trình tự trao đổi thông điệp theo thời gian giữa giao diện người dùng, Cloud Firestore, dịch vụ RAG, Backend Proxy và Google Gemini API được trình bày tại Hình 3.7.

```mermaid
sequenceDiagram
    actor U as Người dùng
    participant App as AiChatSheet /<br/>AiService
    participant FS as Cloud<br/>Firestore
    participant RAG as RagChat<br/>Service
    participant Server as Render<br/>AI Proxy
    participant AI as Google<br/>Gemini API

    U->>+App: Nhập câu hỏi & bấm Gửi
    App->>+FS: checkAndIncrement(api_limits)
    FS-->>-App: Hợp lệ (count <= 50)
    App->>+FS: Lưu chat_histories & tin user
    deactivate FS
    App->>+RAG: executeRagChat(userMessage)
    RAG->>RAG: B1: SmartSearchUtils.parse() (Cục bộ — không gọi LLM)
    RAG->>+FS: B2: Query 40/120 phòng (cache 5 phút)
    FS-->>-RAG: Danh sách phòng available
    RAG->>RAG: Lọc cứng ngân sách (< / <=) & Xếp hạng Top 5
    RAG->>+Server: POST /aiChatProxy (IdToken + Prompt + Top 5)
    Server->>Server: Verify IdToken, check quota & đọc GEMINI_API_KEY
    alt Proxy / Gemini API phản hồi thành công
        Server->>+AI: generateContent() (Model Failover)
        AI-->>-Server: Markdown + [ROOM_ID]
        Server-->>-RAG: JSON { text, modelUsed }
    else Lỗi mạng / Quá tải Proxy hoặc API
        RAG->>RAG: buildOfflineResponse() — Sinh trả lời từ Top 5 phòng & FAQ cục bộ
    end
    RAG->>RAG: Đối chiếu ROOM_ID hợp lệ & xóa tag thô
    RAG-->>-App: RagChatResult (text + suggestedRooms)
    App->>+FS: Lưu tin model & cập nhật session
    deactivate FS
    App-->>-U: Hiển thị Rich Markdown + Thẻ phòng thật
```

#### 3.4.2 Biểu đồ tuần tự: Thanh toán Gói VIP MoMo Sandbox & IPN Webhook

Trình tự phối hợp giữa ứng dụng khách, Payment Server, cổng MoMo v2 Sandbox và cơ sở dữ liệu Firestore trong giao dịch mua gói VIP được mô tả tại Hình 3.8.

```mermaid
sequenceDiagram
    actor L as Chủ trọ
    participant App as PackageService<br/>(Flutter Client)
    participant Server as Render Payment<br/>Server (Express)
    participant MoMo as MoMo v2<br/>Sandbox
    participant DB as Cloud<br/>Firestore

    L->>+App: Chọn phòng & Gói VIP -> Bấm Thanh toán
    App->>+Server: POST /createMoMoPayment (IdToken, roomId, packageId)
    Server->>+DB: Xác minh chủ phòng & đọc giá từ package_plans
    deactivate DB
    Server->>Server: Tạo orderId & ký HMAC-SHA256
    Server->>+DB: Lưu package_orders (status: pending)
    deactivate DB
    alt Nhánh chính: Cổng MoMo v2 Sandbox phản hồi bình thường
        Server->>+MoMo: POST Tạo giao dịch AIO v2
        MoMo-->>-Server: Trả về payUrl
        Server-->>-App: { orderId, payUrl }
        App-->>-L: Mở payUrl MoMo Sandbox
        L->>+MoMo: Xác nhận thanh toán thử nghiệm
        MoMo->>+Server: Callback IPN: POST /momoIpnWebhook (resultCode=0, signature)
        deactivate MoMo
        deactivate Server
    else Nhánh dự phòng UAT: MoMo WAF chặn IP (HTTP 403/5xx)
        Server-->>+App: { orderId, sandboxFallback: true } (payUrl: /momoSandboxCheckout)
        App-->>-L: Mở trang Sandbox Checkout mô phỏng nội bộ
        L->>+Server: POST /momoSandboxConfirm (Xác nhận + token HMAC)
        Server->>Server: Ký & xác thực chữ ký HMAC-SHA256 giao dịch UAT
    end
    Server->>Server: Verify HMAC (timingSafeEqual) & kiểm tra Idempotency
    Server->>+DB: WriteBatch đồng bộ 5 collection (rooms, promotions, orders, trans, notifs)
    deactivate DB
    deactivate Server
    App->>+Server: Polling POST /checkPaymentStatus
    Server-->>-App: { status: "completed" }
    App-->>L: Hiển thị PaymentResultScreen (Kích hoạt gói VIP thành công)
```

#### 3.4.3 Biểu đồ tuần tự: Chat trực tiếp 1-1 Người thuê ↔ Chủ trọ

Trình tự khởi tạo kênh hội thoại theo ngữ cảnh phòng, đồng bộ luồng tin nhắn thời gian thực và đặt lại số tin chưa đọc được thể hiện tại Hình 3.9.

```mermaid
sequenceDiagram
    actor T as Người thuê
    participant ChatUI as RoomDetail /<br/>ChatScreen
    participant Service as DirectChat<br/>Service
    participant FS as Cloud<br/>Firestore
    actor L as Chủ trọ

    T->>+ChatUI: Bấm "Nhắn tin" tại trang phòng
    ChatUI->>+Service: getOrCreateConversation(room, tenant)
    Service->>+FS: get(direct_chats/{chatId})
    opt Chưa có cuộc trò chuyện
        Service->>FS: set(direct_chats, participants[2])
    end
    deactivate FS
    Service-->>-ChatUI: Trả về DirectChatConversation
    deactivate ChatUI
    T->>+ChatUI: Gửi tin văn bản / Emoji / Ảnh nén
    ChatUI->>+Service: sendMessage(chatId, text / imageUrl)
    deactivate ChatUI
    Service->>+FS: WriteBatch thêm messages & tăng unreadCounts
    deactivate Service
    FS-->>-L: Real-time Stream cập nhật tin mới
    L->>+ChatUI: Mở ChatDetailScreen
    ChatUI->>+Service: markAsRead(chatId, ownerId)
    deactivate ChatUI
    Service->>+FS: Cập nhật unreadCounts[ownerId] = 0
    deactivate Service
    deactivate FS
    opt Xóa tin nhắn hoặc Xóa hội thoại riêng tư
        T->>+Service: deleteMessageForEveryone() / deleteMessageForMe()
        Service->>+FS: Xóa doc (của mình) / cập nhật deletedFor[]
        T->>Service: deleteConversationForMe(chatId, uid)
        Service->>FS: Cập nhật hiddenFor[] & clearedAt[uid]
        deactivate FS
        deactivate Service
    end
```

---

### 3.5 Thiết kế kiến trúc tổng thể hệ thống
Hệ thống **Trọ Tốt** được tổ chức theo mô hình phân lớp (*Layered Architecture*) kết hợp *Hybrid Serverless* nhằm tách biệt rõ tầng giao diện, tầng nghiệp vụ, tầng dữ liệu và biên bảo mật máy chủ như minh họa tại Hình 3.10:

```mermaid
flowchart LR
    subgraph ClientTier ["1. Flutter Client (Web & Android)"]
        direction TB
        UI["Presentation UI\n(Home, Tìm kiếm 15 tỉnh, Maps,\nChat 1-1, AiChat, Admin 7 Tab)"]
        Guard["Core, Search & Guards\n(SmartSearchUtils, AuthGuard,\nAdminGuard, URL Routing)"]
        Data["Data Services (11) & Domain Models (14)\n(Cache TTL 5p + Persistence, RAG 3 bước)"]
        UI --> Guard --> Data
    end

    subgraph FirebaseTier ["2. Hạ tầng Firebase (Gói Spark miễn phí)"]
        direction TB
        Hosting["Firebase Hosting (CDN + SSL)\nphongtro-ai.web.app"]
        Auth["Firebase Auth\n(Email/Pass, JWT, oobCode 4 bước)"]
        Rules["Firestore Security Rules\n(497 dòng bảo vệ)"]
        Firestore["Cloud Firestore\n(16 Collections + 2 Subcollections,\n10 Composite Indexes)"]
        Auth --> Rules --> Firestore
    end

    subgraph BackendTier ["3. Backend Tin cậy (Node/TS)"]
        direction TB
        Shared["backend-shared/\n(Lõi dùng chung: MoMo, Gemini, Firestore Ops)"]
        Render["payment-server/ (Express)\n[Đang vận hành trên Render]\nAI Proxy • MoMo • Rating"]
        Functions["functions/ (Cloud Functions v2)\n[Sẵn sàng Blaze — chưa bật]\nAuto-moderation • Cron VIP"]
        Shared --> Render
        Shared -.-> Functions
    end

    subgraph ExternalTier ["4. Dịch vụ Ngoài"]
        direction TB
        Gemini["Google Gemini API\n(gemini-flash-latest + Model Failover)"]
        MoMo["MoMo Gateway v2 Sandbox\n(+ Sandbox UAT)"]
        GMaps["Google Maps\n(Embed bản đồ & Chỉ đường vị trí)"]
    end

    Data -- "Firebase SDK (Realtime & Auth)" --> Auth
    Data -- "Firebase SDK (Realtime & Auth)" --> Rules
    Data -- "HTTPS + IdToken" --> Render
    Render -- "Admin SDK (Live)" --> Firestore
    Functions -. "Admin SDK (Sẵn sàng Blaze — chưa kích hoạt)" .-> Firestore
    Data -- "URL / Iframe Google Maps" --> GMaps
    Render --> Gemini
    Render --> MoMo
```

---

### 3.6 Thiết kế cơ sở dữ liệu NoSQL trên Cloud Firestore

#### 3.6.1 Sơ đồ quan hệ dữ liệu mức khái niệm (ER Diagram)

Sơ đồ quan hệ dữ liệu logic tổng thể (mô hình NoSQL Cloud Firestore sử dụng `DocID` và `Ref` tham chiếu logic giữa các Collection, không phải khóa ngoại vật lý SQL) phản ánh đầy đủ 16 Collections cấp cao nhất (bao gồm collection trung gian `favorites`, 2 collection cấu hình độc lập `system_settings` / `system_secrets`) và 2 Subcollections tin nhắn được thể hiện tại Hình 3.11.

```mermaid
erDiagram
    %% Mô hình NoSQL Cloud Firestore: quan hệ logic qua DocID & Ref (không phải SQL FK vật lý)
    USERS ||--o{ ROOMS : "owns"
    USERS ||--o{ FAVORITES : "saves"
    ROOMS ||--o{ FAVORITES : "saved_in"
    USERS ||--o{ BOOKINGS : "books"
    ROOMS ||--o{ BOOKINGS : "has"
    USERS ||--o{ REVIEWS : "writes"
    ROOMS ||--o{ REVIEWS : "receives"
    USERS ||--o{ REPORTS : "submits"
    ROOMS ||--o{ REPORTS : "reported"
    USERS ||--o{ NOTIFICATIONS : "notifies"
    USERS ||--o{ CHAT_HISTORIES : "asks"
    CHAT_HISTORIES ||--o{ CHAT_MESSAGES_SUB : "contains (Sub)"
    USERS ||--o{ DIRECT_CHATS : "chats"
    ROOMS ||--o{ DIRECT_CHATS : "topic"
    DIRECT_CHATS ||--o{ DIRECT_MESSAGES_SUB : "contains (Sub)"
    USERS ||--o| API_LIMITS : "quota"
    ROOMS ||--o{ PACKAGE_ORDERS : "promotes"
    USERS ||--o{ PACKAGE_ORDERS : "orders"
    PACKAGE_PLANS ||--o{ PACKAGE_ORDERS : "plan"
    PACKAGE_PLANS ||--o{ ROOM_PROMOTIONS : "applies"
    PACKAGE_ORDERS ||--o{ PAYMENT_TRANSACTIONS : "pays"
    PACKAGE_ORDERS ||--o| ROOM_PROMOTIONS : "activates"
    ROOMS ||--o| ROOM_PROMOTIONS : "active"

    SYSTEM_SETTINGS {
        string docId "DocID: ai_knowledge (public config + FAQs)"
        string modelName
    }
    SYSTEM_SECRETS {
        string docId "DocID: ai_config (allow read: false)"
        string apiKey "GEMINI_API_KEY"
    }

    USERS {
        string uid "DocID"
        string role
    }
    ROOMS {
        string roomId "DocID"
        string ownerId "Ref -> users"
        string packageType
    }
    BOOKINGS {
        string bookingId "DocID"
        string roomId "Ref -> rooms"
        string status
    }
    PACKAGE_ORDERS {
        string orderId "DocID"
        string roomId "Ref -> rooms"
        string status
    }
```

#### 3.6.2 Đặc tả chi tiết 16 Collections cấp cao nhất & 2 Subcollection trên Cloud Firestore

Hệ thống tổ chức dữ liệu theo mô hình NoSQL hướng tài liệu với **16 collection cấp cao nhất** (liên kết logic qua Document ID và Reference ID, không phải khóa ngoại vật lý SQL) và **2 subcollection** tin nhắn (`chat_histories/{sessionId}/messages`, `direct_chats/{chatId}/messages`). Toàn bộ cấu trúc khóa tài liệu, trường thuộc tính và mục đích tham chiếu của 16 collection theo chuẩn Cloud Firestore [4] được tổng hợp tại Bảng 3.12:

*Bảng 3.12 Đặc tả chi tiết 16 Collections cấp cao nhất và 2 Subcollection trên Cloud Firestore*

| STT | Tên Collection | Document ID | Các trường dữ liệu chính | Tham chiếu & Mục đích |
|---:|---|---|---|---|
| 1 | `users` | `{uid}` (Auth UID) | `uid`, `email`, `fullName`, `phoneNumber`, `avatarUrl`, `role` (`user`/`admin`), `status` (`active`/`blocked`), `createdAt`, `updatedAt` | Lưu hồ sơ người dùng & phân quyền |
| 2 | `rooms` | Auto-ID / `room_real_XXX` | `ownerId`, `title`, `description`, `price`, `area`, `address`, `province`, `district`, `ward`, `street`, `deposit`, `electricityPrice`, `waterPrice`, `averageRating`, `totalReviews`, `images`, `amenities`, `roomType`, `status` (`pending_approval`/`available`/`rented`/`hidden`/`rejected`), `packageType`, `priority`, `packageStartAt`, `packageExpiresAt`, `createdAt`, `expiredAt` | Kho tin đăng phòng trọ (`ownerId` → `users/{uid}`) |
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

#### 3.6.3 Quy tắc toàn vẹn tham chiếu, Vòng đời xóa dữ liệu & Composite Indexes
- **Kiểm tra tham chiếu trước khi ghi:** Xác minh `users/{ownerId}` tồn tại và không bị `blocked` trước khi tạo `rooms`; xác minh `rooms/{roomId}` tồn tại và `status == 'available'` trước khi tạo `bookings`; chặn tự đặt lịch hoặc tự đánh giá phòng của chính mình; chuẩn hóa `favorites` theo Document ID xác định `{userId}_{roomId}` chống trùng lặp.
- **Vòng đời xóa & vô hiệu hóa dữ liệu:**
  - *Khi xóa `Room` (`RoomService.deleteRoom` & trigger `onRoomDeletedCleanup`):* Tự động xóa `favorites` tham chiếu `roomId`, hủy các `bookings` đang `'pending'`/`'confirmed'` (vẫn giữ lịch sử đã hoàn tất), chuyển `room_promotions` đang `'active'` sang `'cancelled'`, và bảo toàn nguyên vẹn `package_orders`, `payment_transactions`, `reports`, `reviews` phục vụ kiểm toán.
  - *Khi khóa `User` (`AdminService.toggleUserBlock`):* Chuyển `users/{uid}.status = 'blocked'`, tự động ẩn các phòng `'available'` của chủ trọ đó (`hiddenByAccountBlock: true`, khôi phục lại khi mở khóa) và chặn mọi thao tác ghi qua hàm `isNotBlocked()` trong `firestore.rules`.
  - *Khi xóa `User` (`deleteUserAccount` Cloud Function):* Bảo vệ không xóa Quản trị viên cuối cùng, dọn `favorites`, `api_limits/{uid}`, thông báo cá nhân, `chat_histories` kèm subcollection `messages`, xóa/thu dọn `rooms`, hủy `bookings` mở, giữ lại lịch sử tài chính (`package_orders`, `payment_transactions`, `reports`) và xóa tài khoản Firebase Authentication.
- **Composite Indexes (`firestore.indexes.json`):** Khai báo 10 chỉ mục kết hợp cho `favorites` (`userId, roomId`), `bookings` (`userId, roomId, status`; `ownerId, appointmentDate`), `reviews` (`userId, roomId`; `roomId, createdAt`), `package_orders` (`userId, createdAt`; `status, createdAt`), `room_promotions` (`status, expiresAt`; `ownerId, status`) và `notifications` (`recipientId, createdAt`).

---

### 3.7 Thiết kế cơ chế bảo mật và ma trận phân quyền

Hệ thống áp dụng cơ chế phòng thủ đa lớp thông qua `firestore.rules` [4] (tích hợp hàm `isNotBlocked()` và kiểm tra `exists(...)` đối với tài liệu tham chiếu) kết hợp Backend Admin SDK; chi tiết ma trận phân quyền theo 3 vai trò được trình bày trong Bảng 3.13:

*Bảng 3.13 Ma trận phân quyền bảo mật theo vai trò (Guest / User / Admin)*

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
## CHƯƠNG 4 XÂY DỰNG VÀ TRIỂN KHAI HỆ THỐNG

### 4.1 Môi trường phát triển và cấu trúc thư mục dự án

#### 4.1.1 Công cụ và phiên bản sử dụng
- **Flutter SDK:** `3.47.x` (Channel `stable`) — **Dart SDK:** `^3.13.4`
- **Các thư viện Flutter chính (`pubspec.yaml`):** `firebase_core (^4.15.0)`, `firebase_auth (^6.7.0)`, `cloud_firestore (^6.10.0)`, `http (^1.6.0)`, `intl (^0.20.3)`, `image_picker (^1.1.2)`, `url_launcher (^6.3.3)`, `cupertino_icons (^1.0.8)`, `web (^1.1.1)`.
- **Backend & Hạ tầng:** Node.js 18, TypeScript, Express (triển khai trên Render), Firebase Cloud Functions v2, Firebase Authentication, Cloud Firestore, Firebase Hosting (`phongtro-ai.web.app`).

#### 4.1.2 Cấu trúc tổ chức mã nguồn dự án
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
│   ├── main.dart                       # Khởi tạo Firebase, URL-based routing (onGenerateInitialRoutes / onGenerateRoute)
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── guards/                     # AuthGuard (Guest Mode + returnTo), AdminGuard (chờ authStateChanges)
│   │   ├── navigation/                 # AppRouteCodec (mã hóa URL) & WebSessionStorage (sessionStorage + History API)
│   │   ├── search/                     # SmartSearchUtils (NLP/Fuzzy Levenshtein) & SearchHistoryService
│   │   └── utils/app_validator.dart    # Kiểm tra hợp lệ biểu mẫu
│   ├── domain/models/                  # 14 Domain Models (Room, RoomSearchCriteria, AppUser, Booking, Review, DirectChat...)
│   ├── data/                           # 11 Services & 41 phòng mẫu (mock_data.dart)
│   └── presentation/
│       ├── auth/                       # SplashScreen, LoginScreen (toàn khung + returnTo), RegisterScreen, ForgotPasswordScreen
│       ├── home/                       # HomeScreen (lịch sử tab), HomeTab, FavoritesTab, DesktopHeader (đồng bộ), AiChatSheet (nổi góc phải)
│       ├── search/                     # SearchResultsScreen (/search?... + khôi phục trang/cuộn), AreaPickerDialog, SearchRoomListItem, SearchRightSidebar
│       ├── room/                       # RoomDetailScreen (/room-detail/:roomId + Firestore fetch), RoomSellerSidebarCard, CreateRoomScreen
│       ├── chat/                       # ChatListScreen (Split-view Web + DesktopHeader), ChatDetailScreen (Emoji + Ảnh)
│       ├── package/                    # PackagesScreen (+ DesktopHeader), OrderConfirmationScreen, PaymentProcessing/Result
│       ├── profile/                    # ProfileTab, GuestProfileTab, EditProfileSheet
│       ├── info/                       # InfoPageScreen & InfoPageData (6 trang Footer hoàn chỉnh)
│       ├── admin/                      # AdminDashboardScreen + 7 tabs quản trị tối ưu Sliver & phân trang
│       └── widgets/                    # RoomCard, RoomGoogleMapCard, SearchSuggestionsAnchor, AppBackButton, AppButtonStyle, AppImage (LRU Cache), AppLogo
├── backend-shared/                     # Lõi TypeScript dùng chung (momo_config, momo_crypto, gemini_proxy, firestore_ops)
├── payment-server/                     # Server Express Node.js/TS chạy trên Render (AI Proxy + MoMo Sandbox)
├── functions/                          # Firebase Cloud Functions v2 & Triggers (onRoomDeletedCleanup, deleteUserAccount...)
└── test/                               # 26 tệp kiểm thử tự động (198 test cases)
```

---

### 4.2 Triển khai các phân hệ chính trên Flutter Client

#### 4.2.1 Phân hệ Xác thực, Giao diện Đăng nhập tối giản, Chế độ Khách (Guest Mode) & Hồ sơ
- **Trang Đăng nhập (`LoginScreen`):** Thiết kế theo phong cách tối giản chuyên nghiệp với ảnh nền thương hiệu toàn khung (`assets/images/login_bg.jpg`), loại bỏ các chi tiết và icon trang trí dư thừa, đặt thẻ form nổi bật bên phải trên nền chuyển sắc dịu (Desktop/Web) và bố cục responsive phủ tối dịu (Mobile), kèm các liên kết chính sách hoạt động trực tiếp tới `/info/privacy`, `/info/terms`, `/info/regulations`.
- `AuthService` đóng gói thao tác Firebase Authentication và đồng bộ tài liệu người dùng trên `users/{uid}`. Ngay sau khi đăng nhập thành công, ứng dụng kiểm tra trường `status`; nếu tài khoản đang ở trạng thái `'blocked'`, phiên bị thu hồi tức thì để bảo vệ hệ thống.
- `AuthGuard.requireLogin(context, featureName: ...)` cho phép người dùng chưa đăng nhập vẫn trải nghiệm mượt mà Trang chủ, tìm kiếm, lọc khu vực và xem chi tiết phòng (`GuestProfileTab`), đồng thời hiển thị hộp thoại nhắc đăng nhập lịch sự khi chạm vào các tính năng cần định danh (Lưu phòng, Đặt lịch, Chat 1-1, Chatbot AI, Đăng tin, Báo cáo). Đặc biệt, toàn bộ nút **Đăng tin** trên Header, Trang chủ, Trang kết quả `/search` và ngay trong màn hình `CreateRoomScreen` đều được bọc kiểm tra `AuthGuard`, ngăn tuyệt đối khách vãng lai đăng phòng khi chưa đăng nhập. Giao diện màn hình đăng nhập thực tế trên trình duyệt Web Desktop được minh họa tại Hình 4.1.

![Hình 4.1 Giao diện Đăng nhập hệ thống Trọ Tốt trên Web Desktop](report_images/phu_luc_b/hinh_B39.jpg)

#### 4.2.2 Phân hệ Trang chủ, Trang Kết quả Tìm kiếm (/search), Điều hướng Web & Tối ưu hiệu năng
- **Trang chủ & Thanh Header đồng bộ (`HomeTab`, `DesktopHeader`):** Header Web Desktop được thiết kế lại theo bố cục **1 hàng tinh gọn, phẳng cạnh dưới**, giữ nguyên nền thương hiệu `header_bg.png` và logo tròn `AppLogo`, gồm 3 mục điều hướng (`Trang chủ`, `Đã lưu` kèm badge, `Gói VIP`), thanh tìm kiếm dạng pill tích hợp icon tìm kiếm màu cam ở giữa, cụm icon Thông báo (sổ xuống kiểu Facebook hỗ trợ lọc *Chưa đọc*, *Đánh dấu đã đọc* và *Xóa từng thông báo*), Tin nhắn, Lịch hẹn, pill Tài khoản và nút **`ĐĂNG TIN` 3D nổi bật**. Cỡ chữ trên Desktop Web được chuẩn hóa (`TextScaler.linear(0.92)`) để tối ưu không gian hiển thị; đồng thời `DesktopHeader` được ghim đồng bộ trên toàn bộ các trang chính (`/home`, `/search`, `/room-detail`, `/packages`, `/my-bookings`, `/my-rooms`, `/create-room`, `/chats`). Giao diện Trang chủ hiển thị **Hero Banner Carousel** (bấm banner gói VIP điều hướng trực tiếp tới `/packages`), dải **Danh mục cho thuê**, mục **Phòng trọ nổi bật**, lưới **8 tỉnh/thành phố trọng điểm toàn quốc** (TP. Hồ Chí Minh, Hà Nội, Đà Nẵng, Thừa Thiên Huế, Nghệ An, Hải Phòng, Cần Thơ, Bình Dương) và **Khoảng giá nhanh**. Nút nổi mở **Trợ lý Trọ Tốt (`AnimatedAiChatFab`)** được ghim ở cả Trang chủ lẫn Trang tìm kiếm `/search`.
- **Trang Kết quả Tìm kiếm & Bộ máy Tìm kiếm Thông minh (`SearchResultsScreen`, `RoomSearchCriteria`, `SmartSearchUtils`, `SearchSuggestionsAnchor`):** Tích hợp bộ chuẩn hóa tiếng Việt không dấu, từ điển viết tắt nhận diện ngữ cảnh (`pt`, `cc`, `nt`, `đh` phân biệt điều hòa/đại học, `vs`/khép kín, `tr`), chuẩn hóa giá thuê (`3tr`, `2tr5`, `2500k`, khoảng giá `2tr - 3tr5`) kèm so sánh nghiêm ngặt không nới lỏng (`<` với *dưới*, `<=` với *không quá*, `>` với *trên*, `>=` với *từ*), Fuzzy Search theo khoảng cách Levenshtein (tự nhận diện khi độ tương đồng ≥ 0,78 như `ha dng` → Hà Đông và chỉ gợi ý *Có phải bạn muốn tìm* khi độ tương đồng trung bình), bảng gợi ý cục bộ có debounce 200ms kèm lịch sử tìm kiếm gần đây (`SearchHistoryService`) và chỉ thực thi lọc khi nhấn Enter/bấm nút Tìm kiếm trên toàn bộ các trang (`HomeTab`, `DesktopHeader`, `TopSearchHeader`, `RoomDetailScreen`). Giao diện kết quả hiển thị Breadcrumb toàn quốc, tiêu đề động theo tỉnh thành/khu vực/từ khoá và nút *Lưu tìm kiếm*; dải bộ lọc ngang gọn gàng (`Lọc`, `Khu vực`, `Loại phòng`, `Khoảng giá`, `Diện tích`, `Tiện ích`, `Xoá lọc` — đã loại bỏ dải icon chọn loại phòng trùng lặp bên dưới); hộp thoại **Tìm theo khu vực 3 cấp (`AreaPickerDialog`: Tỉnh/Thành phố → Quận/Huyện → Phường/Xã)**; sắp xếp (*Liên quan trước*, *Tin mới nhất*, *Giá thấp trước*, *Giá cao trước*); chuyển đổi chế độ **Danh sách ngang (`SearchRoomListItem`) / Lưới (`RoomCard`)** và cột phải gợi ý lọc nhanh (`SearchRightSidebar`) bổ sung nhóm **Tỉnh / Thành phố nổi bật**. Chức năng Lưu tin / Yêu thích đã được vá lỗi phân quyền `favorites` (`allow get` hỗ trợ `resource == null` và `allow list` trong `firestore.rules`) kèm cơ chế hoàn tác UI nếu có lỗi mạng.
- **Hệ thống Điều hướng URL-based & Khôi phục ngữ cảnh giống YouTube (`AppRouteCodec`, `WebSessionStorage`):** Nâng cấp `MaterialApp` sử dụng `onGenerateInitialRoutes` và `_generateRoute` để mọi trang đều có URL độc lập và khôi phục được khi nhấn **F5 / Back / Forward** hoặc mở trong tab mới:
  - Trang tìm kiếm đồng bộ toàn bộ tham số (`keyword`, `rawQuery`, `province`, `district`, `ward`, `nearby`, `roomType`, `minPrice`, `maxPrice`, `strictMin`, `strictMax`, `minArea`, `maxArea`, `amenities`, `sort`, `page`, `tab=vip`, `view=grid`) lên URL thông qua `window.history.replaceState` mà không sinh lịch sử trùng lặp.
  - Trạng thái tạm thời của phiên (`scrollOffset`, `anchorRoomId`, `anchorIndex`, `page`, `onlyVip`, `isGridView`) được lưu vào `window.sessionStorage` theo từng URL tìm kiếm; khi quay lại từ chi tiết phòng hoặc F5, danh sách chờ tải xong dữ liệu Firestore và layout mới khôi phục đúng số trang và vị trí cuộn.
  - `AdminGuard` chờ `FirebaseAuth.instance.authStateChanges()` hoàn tất khi F5 trên `/admin`; `AuthGuard` và `LoginScreen` lưu `returnTo` an toàn (`sanitizeReturnTo`) để đưa người dùng trở về đúng trang ban đầu sau khi đăng nhập; `HomeScreen` lưu lịch sử chuyển tab và tương thích nút Back trình duyệt Web.
- **Hệ sinh thái dữ liệu thực nghiệm toàn quốc (300 tài khoản & 1.500 tin mô phỏng):** Ngoài bộ **41 phòng mẫu chuẩn hóa (`mock_data.dart`)** phục vụ kiểm thử tự động, cơ sở dữ liệu triển khai trên Firebase Authentication và Cloud Firestore gồm **300 tài khoản người dùng** (`100` tài khoản giai đoạn 1 tại Hà Nội + `200` tài khoản giai đoạn 2 mở rộng toàn quốc) đồng bộ đầy đủ hồ sơ (`users/{uid}`) và **1.500 tin đăng thường (`normal`)** phân bổ đều **5 phòng/tài khoản**. Mỗi phòng sử dụng **5 ảnh ngẫu nhiên kích thước ngang `1200×800`** vừa khung xem trước chi tiết phòng cùng địa chỉ tổng hợp theo danh mục hành chính thực tế (chưa định vị Geocoding từng số nhà) tại **15 tỉnh/thành phố** (Hà Nội, TP. Hồ Chí Minh, Đà Nẵng, Thừa Thiên Huế, Nghệ An, Hải Phòng, Cần Thơ, Bình Dương, Đồng Nai, Khánh Hòa, Lâm Đồng, Quảng Ninh, Thanh Hóa, Bắc Ninh, Thái Nguyên) phục vụ kiểm thử lọc địa lý và Google Maps. *(Lưu ý: Các ảnh chụp Admin Dashboard tại Hình 4.10 và Hình B.9 ghi nhận tại thời điểm kiểm thử trước đó hiển thị 273 tin đăng).*
- **Tối ưu hiệu năng Web & Admin:** Áp dụng bộ nhớ đệm TTL 5 phút kết hợp lưu đệm cục bộ Firestore (IndexedDB/SQLite qua F5), giới hạn truy vấn phòng tương tự theo quận và khử trùng lặp request đồng thời trong `RoomService`, truy vấn đếm phía máy chủ `.count().get()` trong `AdminService`, nạp lười tab (`AdminDashboardScreen`), `CustomScrollView` + `SliverGrid`/`SliverList` phân trang 24 mục (`AdminRoomsTab`), bộ nhớ đệm LRU giải mã Base64 (`AppImage`), đồng bộ màn hình chờ khởi động trên `web/index.html` (bỏ qua `SplashScreen` lặp lại trên Web) và cấu hình `Cache-Control` bất biến trong `firebase.json`.
- **Bản đồ vị trí (`RoomGoogleMapCard`) & Footer (`InfoPageScreen`):** Chuẩn hóa địa chỉ Google Maps kèm nút *Sao chép*, *Mở Google Maps*, *Chỉ đường*; triển khai 6 trang thông tin Footer đầy đủ chức năng. Giao diện Trang chủ Web Desktop và màn hình kết quả lọc phòng ưu tiên theo hạng VIP tại khu vực Cầu Giấy được thể hiện lần lượt ở Hình 4.2 và Hình 4.3.

![Hình 4.2 Giao diện Trang chủ Web Desktop với thanh Header đồng bộ, Banner Chatbot AI và danh sách phòng trọ](report_images/phu_luc_b/hinh_B01.jpg)

![Hình 4.3 Giao diện Kết quả lọc phòng khu vực Cầu Giấy sắp xếp ưu tiên theo hạng gói VIP](report_images/phu_luc_b/hinh_B32.jpg)

#### 4.2.3 Phân hệ Chi tiết Tin đăng 2 cột, Đặt lịch, Đánh giá & Chat trực tiếp 1-1
- **Trang Chi tiết Tin đăng 2 cột (`RoomDetailScreen`, `RoomSellerSidebarCard`, `SimilarRoomsSection`):** Sử dụng URL `/#/room-detail/:roomId?returnTo=...` cho phép F5 hoặc mở trực tiếp ở tab mới (tự động truy vấn Firestore `getRoomById(roomId)` nếu không có `Room` argument, hiển thị cảnh báo rõ ràng nếu tin bị ẩn/xóa và khôi phục trạng thái yêu thích theo Auth). Trên màn hình Desktop, phía trên ghim cố định `DesktopHeader` đồng bộ (bỏ `AppBar` cũ), các nút **Lưu tin**, **Chia sẻ** và **Báo cáo** được bố trí cạnh nhau gọn gàng trong phần thân trang; phía dưới hiển thị Breadcrumb điều hướng, cột trái chứa bộ sưu tập ảnh, thông số, bản đồ Google Maps, chi phí điện nước, tiện ích, mô tả và đánh giá; **cột phải** bố trí thẻ thông tin chủ phòng (Avatar, tên, trạng thái hoạt động, số tin đăng, hiện/sao chép SĐT, nút **`Chat với chủ phòng`**, **`Đặt lịch xem phòng`** và dải **`Chat nhanh:`**). Khi bấm Back, hệ thống ưu tiên quay về đúng `returnTo` (ví dụ danh sách `/search?...` trước đó kèm trang và vị trí cuộn). Cuối trang bổ sung khối **`Tin đăng tương tự`** kèm nút **`Xem thêm`**.
- **Hiển thị thời gian đăng & hạng tin đồng bộ:** `Room` chuẩn hóa hiển thị `postedTimeAgo`, hạn hiển thị 10 ngày và đồng bộ 4 hạng tin duy nhất (`Thường`, `Đồng`, `Bạc`, `Vàng`).
- **`MyRoomsScreen`, `CreateRoomScreen` (2 cột + Xem trước trực tiếp) & `AdminRoomsTab`:** Cả `MyRoomsScreen` và `CreateRoomScreen` đều đã ghim `DesktopHeader` đồng bộ ở đầu trang trên Web Desktop. Trang Đăng tin sử dụng bố cục 2 cột gọn gàng (hỗ trợ URL `/create-room/:roomId` khi F5 lúc sửa tin) với thẻ **Xem trước thẻ tin (`CreateRoomPreviewCard`)** cập nhật trực tiếp theo từng thao tác nhập và chọn chuẩn **Tỉnh/Thành phố – Quận/Huyện – Phường/Xã toàn quốc** từ `VietnamAreaCatalog`; đồng thời `MyRoomsScreen` và `AdminRoomsTab` thiết kế dạng lưới (`GridView`) trực quan giúp chủ trọ và Admin xem ảnh bìa, giá, thời gian đăng, badge gói VIP hiệu lực và thực hiện thao tác sửa/ẩn/duyệt/đẩy VIP nhanh chóng.
- **Xử lý Báo cáo vi phạm chuyên sâu (`AdminReportsTab`):** Mỗi thẻ báo cáo trong Admin Dashboard hiển thị đầy đủ thông tin của cả **Người gửi báo cáo** lẫn **Người đăng tin (Chủ phòng)** (Họ tên, Email, SĐT, UID) và tích hợp 2 nút **`Nhắn TB người gửi`** / **`Nhắn TB chủ tin`** để Admin gửi thông báo nhắc nhở/phản hồi riêng biệt tới từng người qua `NotificationService`.
- **Chat 1-1 Thời gian thực (`DirectChatService`, `ChatListScreen`, `ChatDetailScreen`):** Dùng khóa xác định `roomId_tenantId_ownerId`, cập nhật `unreadCounts` bằng `FieldValue.increment(1)` trong `WriteBatch`, ghim `DesktopHeader` đồng bộ ở trên cùng, hiển thị dạng 2 cột trên Web Desktop và ghim thẻ thông tin phòng ở đầu cuộc trò chuyện (hỗ trợ giữ đúng cuộc trò chuyện qua URL `/chat-detail/:chatId`). Khung soạn tin hỗ trợ **bảng chọn biểu tượng cảm xúc (emoji)** và **gửi ảnh từ thiết bị** (tự động nén đa mức qua `AppImage.compressImage`). Các giao diện thực tế của trang Chi tiết phòng trọ tích hợp Google Maps (Hình 4.4), biểu mẫu Đăng phòng cho thuê chuẩn hóa địa chỉ (Hình 4.5) và màn hình Tin nhắn trực tiếp 1-1 bố cục 2 cột (Hình 4.6) được minh họa lần lượt dưới đây.

![Hình 4.4 Giao diện Chi tiết phòng trọ tích hợp bản đồ Google Maps và bảng chi phí minh bạch](report_images/phu_luc_b/hinh_B03.jpg)

![Hình 4.5 Giao diện Đăng phòng cho thuê chuẩn hóa chi phí và địa chỉ chi tiết](report_images/phu_luc_b/hinh_B30.png)

![Hình 4.6 Giao diện Tin nhắn trực tiếp 1-1 Người thuê ↔ Chủ trọ bố cục 2 cột trên Web Desktop](report_images/phu_luc_b/hinh_B09.png)

#### 4.2.4 Phân hệ Chatbot AI RAG 3 bước & Hiển thị Rich Markdown
- **`AiRateLimitService`:** Dùng `runTransaction` bảo đảm kiểm soát atomic 50 lượt/ngày/người dùng trong `api_limits/{userId}`. Khi sang ngày mới (`shouldResetQuota` kiểm tra `resetAt`), bộ đếm tự động reset về `1` phù hợp với quy tắc cập nhật trong `firestore.rules`.
- **`AiService`:** Chỉ tạo document `chat_histories/{sessionId}` sau khi vượt qua kiểm tra hạn mức nhằm tránh sinh session rỗng khi gặp lỗi; đồng thời `AiChatSheet` cache stream hội thoại, xử lý rõ trạng thái lỗi/thử lại và cho phép xóa nhanh phiên trống.
- **`RagChatService`:** Tái sử dụng lõi phân tích ngôn ngữ tự nhiên cục bộ `SmartSearchUtils` (dùng chung với thanh tìm kiếm để tránh trùng lặp mã, hỗ trợ không dấu, viết tắt ngữ cảnh, ánh xạ trường đại học lớn như ĐH Thủy Lợi → Đống Đa, ĐH Bách Khoa → Hai Bà Trưng, ĐHQG → Cầu Giấy... và tách riêng câu hỏi chi phí sinh hoạt như *"100k tiền nước"*, *"phí vệ sinh"* để không gợi ý nhầm phòng), lọc cứng ngân sách (`<` và `<=`) chấm điểm lấy **Top 5 phòng**, chèn ngữ cảnh gửi qua `/aiChatProxy` và làm sạch tag `[ROOM_ID: ...]` sau khi dựng thẻ gợi ý.
- **`ChatMarkdownContent`:** Phân tích và định dạng **in đậm**, *in nghiêng*, `code`, danh sách đánh số (`1.`, `2.`), gạch đầu dòng đa cấp (`•`, `◦`), khung callout *Mẹo nhỏ / Lưu ý* nền xanh nhạt, hỗ trợ chọn văn bản (`SelectionArea`) và nút **Sao chép** văn bản sạch. Để minh họa nguyên lý xếp hạng ngữ cảnh của Bước 2 trong quy trình RAG 3 bước, đoạn mã giả dưới đây trình bày thuật toán chấm điểm đa tiêu chí (`rankRoomsForIntent`) nhằm lọc ra tối đa **Top 5 phòng phù hợp nhất** từ tập ứng viên khả dụng:

```text
Thuật toán: Chấm điểm và xếp hạng Top-K (K = 5) phòng trọ cho RAG
Đầu vào: Danh sách phòng khả dụng R, ý định trích xuất I = (district, maxPrice, amenities, roomType)
Đầu ra: Top 5 phòng có điểm tương đồng cao nhất

1. Nếu I.isRoomSearchQuery == false hoặc R rỗng -> Trả về []
2. Với mỗi phòng r trong R:
     score <- 0
     a) Điểm khu vực (tối đa 40): +40 nếu r.district khớp I.district; +30 nếu r.address chứa từ khóa; +15 nếu không chỉ định quận.
     b) Điểm ngân sách (tối đa 30): Lọc cứng loại mọi phòng vượt ngân sách (r.price >= I.maxPrice nếu "dưới", r.price > I.maxPrice nếu "không quá"); cộng +30 cho phòng đạt điều kiện, +10 nếu không chỉ định giá.
     c) Điểm tiện ích (tối đa 20): +20 * (số tiện ích khớp / tổng tiện ích yêu cầu); +10 nếu không yêu cầu.
     d) Điểm loại hình (tối đa 10): +10 nếu r.roomType khớp I.roomType.
     e) Điểm uy tín (tối đa 5): +5 * (r.averageRating / 5.0).
     Lưu (r, score) vào danh sách kết quả.
3. Sắp xếp danh sách theo score giảm dần và trả về 5 phần tử đầu tiên.
```

Minh họa kết quả Chatbot AI **Trợ lý Trọ Tốt** dạng khung nổi góc dưới bên phải tư vấn phòng trọ tại khu vực Hà Đông kèm thẻ phòng trích xuất trực tiếp từ Firestore được trình bày tại Hình 4.7.

![Hình 4.7 Giao diện Chatbot AI Trợ lý Trọ Tốt tư vấn phòng khu vực Hà Đông kèm thẻ phòng thực tế](report_images/phu_luc_b/hinh_B06.jpg)

#### 4.2.5 Phân hệ Gói VIP & Thanh toán MoMo Sandbox
- Hỗ trợ 3 gói: **Gói Đồng (15.000đ / 7 ngày – Priority 1)**, **Gói Bạc (39.000đ / 15 ngày – Priority 2)**, **Gói Vàng (69.000đ / 30 ngày – Priority 3)**.
- Giao diện `PackagesScreen` được ghim `DesktopHeader` đồng bộ ở trên cùng (Desktop), thiết kế với **Hero Banner** giới thiệu quyền lợi, **3 thẻ gói VIP cân đối** (làm nổi bật Gói Vàng với nhãn `★ Phổ biến`, đơn giá theo ngày và nút chọn riêng), kết hợp khối **Thứ tự hiển thị tin đăng 4 bậc** và mục **Lưu ý** rõ ràng; sau đó kết nối chuỗi màn hình `OrderConfirmationScreen` → `PaymentProcessingScreen` (mở trang MoMo/Sandbox Checkout & polling trạng thái mỗi 3 giây) → `PaymentResultScreen`, cùng `MyPackagesScreen` theo dõi lịch sử giao dịch.
- Ngoài ra, `BackendWarmupService` tự động gửi yêu cầu giữ ấm nhẹ `GET /health` khi khởi động và định kỳ mỗi 12 phút để giảm tối đa độ trễ *cold-start* của Render Free Tier. Giao diện Bảng giá 3 gói VIP và màn hình xác nhận thanh toán trên cổng MoMo Wallet Sandbox được thể hiện tại Hình 4.8 và Hình 4.9.

![Hình 4.8 Giao diện Bảng giá Gói đăng tin VIP (Gói Đồng, Gói Bạc, Gói Vàng)](report_images/phu_luc_b/hinh_B10.jpg)

![Hình 4.9 Giao diện Cổng thanh toán thử nghiệm MoMo Wallet Sandbox xác nhận giao dịch Gói Vàng](report_images/phu_luc_b/hinh_B13.jpg)

#### 4.2.6 Phân hệ Quản trị viên (AdminDashboardScreen – 7 tab)
1. **Tổng quan:** Thống kê người dùng, tổng phòng, phòng trống/chờ duyệt/đã thuê, báo cáo chờ xử lý, tổng doanh thu VIP.
2. **Quản lý tin đăng:** Lọc theo trạng thái (`pending_approval`, `available`, `rented`, `rejected`, `hidden`), duyệt/từ chối kèm lý do, ẩn/khôi phục tin.
3. **Quản lý người dùng:** Tìm kiếm, khóa/mở khóa tài khoản, chuyển đổi vai trò `user`/`admin`.
4. **Báo cáo vi phạm:** Xem danh sách báo cáo phòng & phiếu tranh chấp từ Footer, xử lý khôi phục hoặc khóa tin.
5. **Gửi thông báo:** Gửi thông báo broadcast tới toàn hệ thống hoặc cá nhân.
6. **Trợ lý AI & Tri thức:** Cấu hình `botName`, `modelName`, `temperature`, `systemPrompt`, danh sách `faqs`, kiểm tra trạng thái key (`getServerAiKeyStatus`) và kiểm thử kết nối Gemini Proxy (`testGeminiConnection`).
7. **Gói VIP & Doanh thu:** Quản lý cấu hình `package_plans`, thống kê đơn hàng `package_orders` và đối soát giao dịch `payment_transactions`.

Giao diện tổng quan của Bảng điều khiển Quản trị viên gồm 7 phân hệ và các thẻ chỉ số thời gian thực được minh họa tại Hình 4.10; các màn hình quản trị chi tiết còn lại được trình bày đầy đủ tại Phụ lục B.

![Hình 4.10 Giao diện Admin Dashboard – Tổng quan hệ thống với 7 phân hệ quản trị thời gian thực](report_images/phu_luc_b/hinh_B15.png)

#### 4.2.7 Giao diện đa nền tảng trên thiết bị di động (Android)

Nhờ kiến trúc đáp ứng (*Responsive Design*) của Flutter, toàn bộ hệ thống tự động thích ứng mượt mà trên màn hình điện thoại Android (chuyển thanh điều hướng sang `NavigationBar` dưới đáy, thu gọn thẻ phòng thành 1–2 cột và tối ưu thao tác chạm). Hai cụm giao diện di động cốt lõi gồm luồng khám phá/xem phòng và luồng trợ lý AI/nhắn tin 1-1 được bố trí minh họa lần lượt tại Hình 4.11 và Hình 4.12.

*Hình 4.11 Giao diện ứng dụng Mobile Android (Trang chủ, Tìm kiếm và Chi tiết phòng)*

*Hình 4.12 Giao diện ứng dụng Mobile Android (Chatbot AI RAG và Chat trực tiếp 1-1)*

---

### 4.3 Triển khai Backend Proxy (payment-server), functions và backend-shared

Bảng 4.1 liệt kê toàn bộ các endpoint HTTP và Cloud Functions Triggers [5] đã triển khai trong `payment-server/src/server.ts` và `functions/src/index.ts` trên nền module dùng chung `backend-shared/`:

*Bảng 4.1 Danh sách các HTTP Routes và Cloud Functions Triggers*

| Thành phần | Tên Route / Trigger | Phương thức / Sự kiện | Chức năng chính & Bảo mật |
|---|---|---|---|
| **Health Check** | `/`, `/health` | `GET` | Kiểm tra trạng thái sống của Backend Server trên Render |
| **MoMo Payment** | `/createMoMoPayment` | `POST` (Auth) | Xác minh IdToken & chủ phòng; đọc giá từ `package_plans`; ký HMAC-SHA256 tạo `payUrl` |
| **MoMo IPN** | `/momoIpnWebhook` | `POST` (Webhook) | Xác thực chữ ký `verifyMoMoSignature`, kiểm tra idempotency, gọi `activatePromotionForOrder` |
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

Để bảo đảm an toàn tuyệt đối cho giao dịch tài chính và tránh kích hoạt trùng lặp gói VIP khi MoMo gửi lặp thông báo IPN, endpoint `/momoIpnWebhook` áp dụng quy trình xác thực chữ ký điện tử **HMAC-SHA256** kết hợp kiểm tra **Idempotency** như đoạn mã giả dưới đây:

```text
Thuật toán: Xác thực chữ ký HMAC-SHA256 & Kiểm tra Idempotency cho MoMo IPN
Đầu vào: Payload JSON từ MoMo (partnerCode, orderId, requestId, amount, transId, resultCode, signature...)

1. Dựng chuỗi rawSignature theo thứ tự alphabet của các tham số chuẩn MoMo v2.
2. Tính expectedSig <- HMAC_SHA256(secretKey = MOMO_SECRET_KEY, data = rawSignature).
3. So sánh an toàn theo thời gian hằng (timingSafeEqual): nếu signature != expectedSig -> Trả HTTP 400 (Invalid Signature).
4. Truy vấn đơn hàng orderRef = db.collection('package_orders').doc(orderId).
5. Nếu không tồn tại -> Trả HTTP 404 (Order Not Found).
6. Kiểm tra Idempotency: Nếu orderData.status == 'completed' -> Trả ngay HTTP 204 (bỏ qua xử lý lặp).
7. Đối chiếu số tiền: Nếu Number(orderData.amount) != Number(amount) -> Đánh dấu 'failed' và trả HTTP 400.
8. Nếu resultCode == 0 -> Ghi nhận payment_transactions và chạy WriteBatch kích hoạt VIP đồng bộ 5 collection.
   Ngược lại -> Cập nhật trạng thái đơn hàng 'failed'.
```

---

### 4.4 Thiết lập quy trình tự động hóa CI/CD và triển khai thực tế
Quy trình CI/CD trên **GitHub Actions** [13] tại tệp `.github/workflows/ci_cd.yml` tự động kích hoạt khi có sự kiện `push` vào nhánh `main`/`develop` hoặc `pull_request` vào `main`, gồm 5 job tuần tự và song song:
1. **`flutter_analyze_and_test`:** Cài đặt Flutter `3.47.x`, chạy `flutter pub get`, `flutter analyze` và toàn bộ `flutter test`.
2. **`functions_build` & `payment_server_build`:** Chạy song song trên Node.js 18, thực thi `npm ci` và `npm run build` để kiểm tra biên dịch TypeScript cho cả hai backend.
3. **`build_android_apk`:** Chạy sau khi 3 job kiểm tra trên thành công trên nhánh `main`; thiết lập Java 17 + Flutter, cấu hình bộ nhớ đệm Gradle kết hợp máy chủ gương Google Maven Central GCS (`maven-central.storage-download.googleapis.com`) và cơ chế thử lại tự động (tối đa 3 lần) để tránh lỗi giới hạn tốc độ `HTTP 429` khi build `flutter build apk --release`, sau đó xuất artifact `trotot-release-apk` (lưu 14 ngày).
4. **`build_web`:** Build `flutter build web --release`, lưu artifact `trotot-web-build` và triển khai tự động lên **Firebase Hosting (Live Channel)** tại địa chỉ `https://phongtro-ai.web.app` bằng `FirebaseExtended/action-hosting-deploy@v0`.

---

## CHƯƠNG 5 KIỂM THỬ VÀ ĐÁNH GIÁ KẾT QUẢ

### 5.1 Chiến lược và môi trường kiểm thử
Quá trình kiểm thử được thực hiện kết hợp giữa kiểm thử tự động cục bộ/CI và kiểm thử nghiệm thu thực tế trên trình duyệt Web (`https://phongtro-ai.web.app`) với 4 cấp độ:
- **Static Analysis (`flutter analyze`):** Quét toàn bộ mã nguồn Dart tìm lỗi cú pháp, kiểu dữ liệu, async `BuildContext` và quy ước lint (`flutter_lints`).
- **Unit Test & Model Resilience Test:** Kiểm tra logic tính hạn gói VIP, chuẩn hóa dữ liệu cũ (`diamond` → `gold`), parse dữ liệu lỗi/thiếu trường, tính toán thời gian đăng, thuật toán reset quota `AiRateLimitService`, làm sạch Markdown, bộ máy tìm kiếm thông minh `SmartSearchUtils` (không dấu, viết tắt, giá chặt, Fuzzy Levenshtein) và logic chuẩn hóa địa chỉ Google Maps.
- **Widget & Evaluation Test:** Kiểm thử giao diện `RoomCard`, `HomeBannerCarousel`, `RoomGoogleMapCard`, `SearchSuggestionsAnchor`, `SearchResultsScreen`, điều hướng trang `InfoPageScreen`, `ChatListScreen`, `ChatMarkdownContent`, `Header` độ tương phản cao, và 7 bài đánh giá RAG chống ảo giác (`chatbot_evaluation_test.dart`).
- **HTTP Integration Test:** Mô phỏng các request HTTP tới Proxy AI và MoMo Payment Server bằng `http.testing.MockClient` để kiểm tra xử lý phản hồi thành công, lỗi mạng và chữ ký xác thực.

### 5.2 Kết quả kiểm thử tự động
Kết quả chạy kiểm thử toàn hệ thống sau lần chỉnh sửa cuối cùng đạt **0 lỗi phân tích tĩnh (`No issues found!`)** và **198/198 test cases passed (tỉ lệ đạt 100%, 0 fail, 0 skip)** phân bổ trên 26 tệp kiểm thử như tổng hợp chi tiết tại Bảng 5.1:

*Bảng 5.1 Kết quả chạy 198 ca kiểm thử tự động trên 26 tệp kiểm thử*

| STT | Tệp kiểm thử (`test/`) | Số test | Nội dung trọng tâm đã kiểm chứng | Kết quả |
|---:|---|---:|---|---|
| 1 | `smart_search_utils_test.dart` | 18 | Tìm kiếm thông minh `SmartSearchUtils` (không dấu, viết tắt ngữ cảnh, giá chặt `<`/`<=`/`>`/`>=`, Fuzzy Levenshtein, lịch sử/gợi ý), URL `strictMax` và widget test `SearchSuggestionsAnchor`/`SearchResultsScreen` | **Pass (18/18)** |
| 2 | `room_model_and_criteria_test.dart` | 16 | Model `Room`, `VietnamAreaCatalog` toàn quốc và lọc/sắp xếp đa tiêu chí `RoomSearchCriteria` | **Pass (16/16)** |
| 3 | `app_validator_test.dart` | 15 | Kiểm tra hợp lệ Email (`@gmail.com`), độ mạnh mật khẩu, xác nhận mật khẩu, họ tên và SĐT Việt Nam | **Pass (15/15)** |
| 4 | `rag_intent_and_district_matching_test.dart` | 15 | Trích xuất `UserSearchIntent` cục bộ (không gọi LLM), lọc cứng ngân sách (`dưới` vs `không quá`) và chuẩn hóa model Gemini | **Pass (15/15)** |
| 5 | `booking_and_review_model_test.dart` | 12 | Model `Booking`, `Review` (clamp 1–5 sao), `ChatMessage` và `ChatSession` (Timestamp/ISO) | **Pass (12/12)** |
| 6 | `admin_models_test.dart` | 11 | Model `AppUser`, `Report`, `AppNotification` và logic duyệt/ẩn tin, khóa tài khoản | **Pass (11/11)** |
| 7 | `database_relationships_test.dart` | 10 | Kiểm chứng 23 kịch bản quan hệ 16 collections, khóa tham chiếu và xóa liên hoàn | **Pass (10/10)** |
| 8 | `package_system_test.dart` | 10 | Gói Đồng/Bạc/Vàng, `isPromotedActive`, chuẩn hóa hạng cũ và hiển thị bảng giá VIP | **Pass (10/10)** |
| 9 | `navigation_restoration_test.dart` | 10 | Điều hướng URL-based routing, Browser History, khôi phục bộ lọc/phân trang và vị trí cuộn qua F5/Back/Forward | **Pass (10/10)** |
| 10 | `ai_service_test.dart` | 9 | Chuẩn hóa tên model Gemini (`flash`, `pro`), trích xuất `SearchIntent` và xử lý fallback | **Pass (9/9)** |
| 11 | `room_detail_widgets_test.dart` | 8 | Widget `RoomUtilityCostsCard`, `RoomPostMetadataCard` (VIP Vàng/Bạc/Đồng) và `RoomOwnerCard` | **Pass (8/8)** |
| 12 | `chatbot_evaluation_test.dart` | 7 | 7 ca đánh giá RAG (tập kịch bản nội bộ 27 truy vấn mẫu), đối chiếu mã `ROOM_ID` | **Pass (7/7)** |
| 13 | `e2e_user_journey_test.dart` | 7 | Hành trình người dùng đầu – cuối từ Guest Mode, lọc phòng, lưu tin đến đặt lịch | **Pass (7/7)** |
| 14 | `direct_chat_test.dart` | 6 | Parse `DirectChat` & `DirectChatMessage`, khóa hội thoại xác định và bộ đếm `unreadCounts` | **Pass (6/6)** |
| 15 | `http_proxy_integration_test.dart` | 5 | Kiểm thử tích hợp HTTP với `MockClient` (giả lập request/response `/aiChatProxy` và MoMo Sandbox, không gọi cổng thanh toán thật) | **Pass (5/5)** |
| 16 | `home_widgets_test.dart` | 5 | Thanh phân trang `HomePaginationBar`, khối địa điểm toàn quốc `LocationBentoSection` và `AppLogo` | **Pass (5/5)** |
| 17 | `guest_and_auth_ui_test.dart` | 5 | Màn hình Khách (`GuestProfileTab`), thẻ phòng `RoomCard` (huy hiệu VIP/yêu thích) và `AppBackButton` | **Pass (5/5)** |
| 18 | `search_and_detail_layout_test.dart` | 4 | Logic lọc/sắp xếp `RoomSearchCriteria`, bố cục Desktop 2 cột và phòng tương tự | **Pass (4/4)** |
| 19 | `header_ui_test.dart` | 4 | Thanh Header thống nhất, nút Đăng tin 3D, ô tìm kiếm tích hợp và menu tài khoản | **Pass (4/4)** |
| 20 | `admin_widgets_test.dart` | 4 | Thẻ KPI `AdminStatCard` và mục danh sách người dùng `AdminUserListItem` (Desktop/Mobile) | **Pass (4/4)** |
| 21 | `footer_info_pages_test.dart` | 3 | Điều hướng 6 trang Footer tới `InfoPageScreen` và hiển thị quy trình giải quyết tranh chấp | **Pass (3/3)** |
| 22 | `room_google_map_card_test.dart` | 3 | Khử trùng lặp địa chỉ `P.`/`Q.`/`Phường`/`Quận` và tạo URL nhúng/chỉ đường Google Maps | **Pass (3/3)** |
| 23 | `home_banner_carousel_test.dart` | 3 | Hiển thị banner carousel Desktop/Mobile và điều hướng trực tiếp tới trang Gói VIP | **Pass (3/3)** |
| 24 | `performance_cache_test.dart` | 3 | Kiểm thử giải mã Base64 qua LRU Cache và bộ nhớ đệm TTL 5 phút tránh đọc lặp | **Pass (3/3)** |
| 25 | `widget_test.dart` | 3 | Tính toán nhãn thời gian `postedTimeAgo`, định dạng tiền tệ VNĐ và hiển thị `RoomCard` | **Pass (3/3)** |
| 26 | `chat_markdown_content_test.dart` | 2 | Loại bỏ ký tự `**` thô, tách tag `[ROOM_ID:...]` và hiển thị Rich Markdown + thẻ phòng | **Pass (2/2)** |
| | **Tổng cộng** | **198** | **Toàn bộ mã nguồn & kiểm thử đạt `flutter analyze: No issues found!`** | **198/198 Pass (100%)** |

### 5.3 Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT)

Bên cạnh bộ kiểm thử tự động, hệ thống đã được kiểm thử nghiệm thu thực tế trên môi trường Web Production (`https://phongtro-ai.web.app`). Năm kịch bản nghiệm thu đầu – cuối đại diện và kết quả đối chiếu thực tế được trình bày trong Bảng 5.2.

*Bảng 5.2 Kịch bản kiểm thử chức năng nghiệp vụ đầu – cuối (UAT-01 đến UAT-05)*

| Mã kịch bản | Kịch bản kiểm thử thực tế | Kết quả mong đợi & Ghi nhận | Trạng thái |
|---|---|---|---|
| **UAT-01** | Truy cập Web chưa đăng nhập → Lọc quận Cầu Giấy → Bấm xem chi tiết phòng → Xem Google Maps → Bấm Lưu phòng | Hiển thị phòng đúng bộ lọc; bản đồ Google Maps định vị đúng địa chỉ Hà Nội; bấm Lưu hiện hộp thoại `AuthGuard` mời đăng nhập | **Đạt** |
| **UAT-02** | Đăng ký / Đăng nhập tài khoản Người thuê → Lưu phòng → Nhắn tin 1-1 cho chủ trọ | Danh sách Yêu thích đồng bộ tức thời; tạo hội thoại `direct_chats` thành công ngay lần đầu mở; chủ trọ thấy badge tin chưa đọc tăng lên 1 | **Đạt** |
| **UAT-03** | Mở Chatbot AI → Hỏi câu khẩu ngữ tự nhiên `"họ thu 100k tiền nước hàng tháng có hợp lý không"` và hỏi tìm phòng Đống Đa | Trả lời sạch đẹp theo Rich Markdown không dính `**`; câu hỏi tiền nước không bị gợi ý nhầm phòng; câu tìm phòng kèm thẻ `RoomCard` khớp DB; mở lại lịch sử chat cũ ổn định | **Đạt** |
| **UAT-04** | Chủ trọ đăng tin mới → Admin duyệt tin → Chủ trọ mua Gói Vàng MoMo Sandbox | Tin từ `pending_approval` sang `available`; thanh toán cập nhật đồng bộ `GÓI VÀNG` (Priority 3) lên đầu Trang chủ và ghi doanh thu vào Admin Tab 7. *(Ghi chú: Giao dịch minh họa tại Hình 4.9 và Hình B.22 được thực hiện qua nhánh Sandbox Checkout mô phỏng nội bộ do môi trường kiểm thử gặp hạn chế kết nối tới cổng MoMo Sandbox; hệ thống vẫn thực hiện xác thực chữ ký, ghi nhận giao dịch và kích hoạt gói VIP trên Firestore).* | **Đạt** |
| **UAT-05** | Người dùng gửi báo cáo vi phạm cho 1 phòng (kiểm tra chống trùng lặp), Admin xử lý ẩn tin trên Tab Báo cáo; đồng thời đối chiếu Trigger `onReportCreatedAutoModerate` (≥ 5 tài khoản duy nhất) | Trên Web Production (gói Spark): ghi nhận báo cáo vào `reports`, chặn gửi trùng khi đang `pending` và Admin ẩn tin thành công sang `status = 'hidden'`. *(Ghi chú: Trigger tự động `onReportCreatedAutoModerate` yêu cầu ≥ 5 `reporterId` duy nhất đã hoàn thiện và biên dịch xanh trong `functions/`, sẵn sàng chạy tự động khi nâng cấp gói Firebase Blaze).* | **Đạt (Web) / Sẵn sàng Blaze (Trigger)** |

### 5.4 Đánh giá hiệu năng Chatbot AI RAG và khả năng chống ảo giác
1. **Giảm thiểu Token & Độ trễ:** Với kiến trúc RAG 3 bước, thay vì truyền toàn bộ danh sách phòng trong cơ sở dữ liệu vào prompt (hàng chục nghìn tokens), hệ thống xử lý trích xuất ý định cục bộ (không gọi LLM ở bước rõ ý định) và chọn lọc **Top 5 phòng phù hợp nhất (ước lượng ~620 tokens)** để đưa vào System Instruction, giúp tốc độ phản hồi nhanh và giảm chi phí API.
2. **Đảm bảo tính xác thực dữ liệu (Anti-Hallucination):** Mọi mã phòng được gợi ý đều được đối chiếu qua tag `[ROOM_ID: ...]` trích xuất từ 5 phòng thực tế truy xuất trên Firestore (`Eval 5` trong `chatbot_evaluation_test.dart`). Khi không có phòng nào thỏa mãn yêu cầu (ví dụ *"Tìm phòng Sóc Sơn 500k"*), hệ thống không ghi nhận tình trạng bịa mã phòng trên kịch bản kiểm thử `Eval 6`.
3. **Ổn định vận hành (Graceful Degradation):** Đã xử lý triệt để lỗi quyền ghi khi reset quota ngày (`api_limits`), ngăn tạo phiên rỗng trước khi xác thực quota, và duy trì **Offline Fallback** để trợ lý ảo luôn phản hồi hữu ích ngay cả khi Backend Proxy đang khởi động lại hoặc mất kết nối tới Gemini API.

Dựa trên các tiêu chí đánh giá hệ thống RAG trong kỷ nguyên mô hình ngôn ngữ lớn [10], [11], Bảng 5.3 tổng hợp kết quả đo đạc trên **Bộ kịch bản kiểm thử đánh giá tự động (Automated Evaluation Suite)** gồm 7 nhóm ca kiểm thử với tổng cộng **27 câu truy vấn tiếng Việt đa dạng** (bao quát 15 câu tìm phòng/ánh xạ các trường đại học Hà Nội và 12 câu chào hỏi/FAQ chi phí điện nước, đặt cọc, hợp đồng).

*Bảng 5.3 Kết quả đánh giá định lượng hiệu năng và độ chính xác của Chatbot AI RAG trên bộ kiểm thử tự động*

| Chỉ số đánh giá (Automated Evaluation Suite) | Phương pháp Full-Context (Baseline) | Kiến trúc RAG 3 bước (Trọ Tốt) | Mức cải thiện / Ghi nhận |
|---|---|---|---|
| **Kích thước ngữ cảnh phòng/lượt hỏi** | ~16.400 tokens (41 phòng) | **~620 tokens (Top 5 phòng)** | **Giảm 96,2% chi phí token** |
| **Độ trễ trích xuất ý định (Bước 1)** | 800 – 1.500 ms (gọi LLM phụ) | **Xử lý cục bộ theo bộ quy tắc (không gọi LLM, 0 token)** | **Tức thì, có LLM fallback** |
| **Độ chính xác trích xuất & ánh xạ ĐH** | Phụ thuộc hoàn toàn vào prompt | **100% (15/15 câu tìm phòng mẫu)** | **Ánh xạ chuẩn các ĐH lớn Hà Nội** |
| **Phân tách câu hỏi FAQ / chào hỏi** | Dễ gán nhầm làm giá thuê phòng | **100% (12/12 câu không tìm phòng)** | **Không gợi ý nhầm thẻ phòng** |
| **Tỉ lệ ảo giác mã phòng (`ROOM_ID`)** | Có rủi ro tự sinh mã phòng giả | Trong 7 nhóm kiểm thử đánh giá RAG, hệ thống không tạo ra mã `ROOM_ID` ngoài tập phòng được truy xuất trong các kịch bản kiểm thử. | Khi nhận phản hồi từ LLM, hệ thống tiếp tục đối chiếu mã phòng với danh sách phòng hợp lệ trước khi tạo thẻ đề xuất. |
| **Kiểm soát quota & Chịu lỗi mất mạng** | Dừng hội thoại khi lỗi kết nối | Giới hạn 50 lượt/ngày/user và có cơ chế sinh phản hồi dự phòng cục bộ khi Backend Proxy/Gemini API gặp sự cố. | Khả năng đề xuất phòng phụ thuộc dữ liệu đã truy xuất hoặc cache. |

---

## CHƯƠNG 6 KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN

### 6.1 Các kết quả đạt được
Sau quá trình nghiên cứu và triển khai nghiêm túc, đồ án đã hoàn thành toàn bộ các mục tiêu đề ra và cho ra sản phẩm hoàn chỉnh ở mức có thể vận hành và trình diễn thực tế:
1. Xây dựng hoàn chỉnh ứng dụng **Trọ Tốt** đa nền tảng (Flutter Web đã triển khai trực tiếp tại `https://phongtro-ai.web.app` và Android Release APK) với giao diện hiện đại, tương phản rõ nét và tương thích tốt cả màn hình máy tính lẫn điện thoại.
2. Hoàn thiện đầy đủ hệ sinh thái nghiệp vụ cho 4 vai trò (**Guest**, **Người thuê**, **Chủ trọ**, **Admin**): tìm kiếm & lọc địa lý **toàn quốc** (15 tỉnh/thành phố) trên tập dữ liệu thực nghiệm gồm **300 tài khoản** và hơn **1.500 tin đăng mô phỏng theo cấu trúc hành chính thực tế** kèm bản đồ Google Maps; đặt lịch xem phòng; đánh giá sao; chat 1-1 thời gian thực; đăng tin & kiểm duyệt; auto-moderation; Footer thông tin & gửi phiếu hỗ trợ tranh chấp; Admin Dashboard 7 phân hệ.
3. Tích hợp thành công **Chatbot AI RAG 3 bước**, hạn chế lộ lọt API Key thông qua cơ chế Backend Proxy và quản lý biến môi trường, kiểm soát hạn mức 50 lượt/ngày, hiển thị Rich Markdown chuyên nghiệp, lưu lịch sử ổn định và lọc cứng theo khu vực/ngân sách.
4. Tích hợp đầy đủ quy trình thanh toán **MoMo Gateway v2 (Sandbox)** với chữ ký **HMAC-SHA256**, IPN Webhook và đối soát idempotency cho 3 gói VIP **Đồng – Bạc – Vàng**.
5. Thiết lập quy trình **GitHub Actions CI/CD** tự động kiểm tra chất lượng mã (`flutter analyze`: 0 lỗi), chạy **198/198 ca kiểm thử tự động** trên 26 tệp, biên dịch Backend TypeScript, đóng gói APK và triển khai Web Hosting tự động.

### 6.2 Những hạn chế còn tồn tại
Bên cạnh những kết quả đạt được, hệ thống vẫn còn một số điểm giới hạn mang tính kỹ thuật và phạm vi học thuật:
- **Lưu trữ ảnh trên gói miễn phí:** Do sử dụng gói Firebase Spark miễn phí chưa kích hoạt Firebase Cloud Storage (yêu cầu gói Blaze), ảnh tải lên từ thiết bị được nén và lưu dạng chuỗi Base64 (hoặc URL ngoài), do đó phải giới hạn số lượng/dung lượng ảnh để không vượt ngưỡng 1 MiB/document của Firestore.
- **Cổng thanh toán & Xác thực mở rộng:** Cổng MoMo hiện vận hành ở môi trường Sandbox phục vụ mô phỏng và kiểm thử; đăng nhập bên thứ ba (Google Sign-In / Số điện thoại OTP) chưa được bật đồng thời trên màn hình đăng nhập.
- **Chi phí vận hành Free Tier:** Server Proxy trên Render Free Tier có hiện tượng ngủ đông (*cold start*) sau thời gian dài không có truy cập, làm yêu cầu đầu tiên chậm hơn vài giây.

### 6.3 Hướng phát triển trong tương lai
Trong các phiên bản nâng cấp tiếp theo để đưa sản phẩm vào thương mại hóa thực tế, hệ thống có thể mở rộng theo 6 hướng chính:
1. **Nâng cấp lưu trữ & hạ tầng Cloud:** Chuyển sang Firebase Cloud Storage / Cloudinary để lưu ảnh/video 360° không giới hạn kích thước document và chạy toàn bộ Backend trên Cloud Functions v2 chính thức.
2. **Bản đồ tương tác bán kính GPS:** Cho phép người dùng kéo chọn vị trí trực tiếp trên bản đồ để tìm phòng theo bán kính (1km, 3km, 5km) quanh trường học hoặc nơi làm việc.
3. **Chatbot AI đa phương thức:** Hỗ trợ nhập liệu bằng giọng nói tiếng Việt (*Speech-to-Text*) và gợi ý cá nhân hóa dựa trên lịch sử xem/lưu phòng của người dùng.
4. **Hợp đồng thuê trọ điện tử & Thanh toán đa kênh:** Bổ sung biểu mẫu tạo hợp đồng điện tử, chữ ký số và tích hợp thêm VNPay, VietQR bên cạnh MoMo Production.
5. **Xác thực đa phương thức & eKYC chủ trọ:** Bổ sung Google Sign-In, xác thực OTP số điện thoại và huy hiệu "Chủ trọ đã xác minh CCCD" để tăng độ tin cậy.
6. **Thông báo đẩy (Push Notifications):** Tích hợp Firebase Cloud Messaging (FCM) để gửi thông báo ngay lập tức ra màn hình khóa điện thoại khi có tin nhắn chat 1-1 hoặc lịch hẹn mới.

---

## TÀI LIỆU THAM KHẢO

[1] Google, *Flutter Documentation & Architecture Overview*, 2026. [Online]. Available: https://docs.flutter.dev

[2] Google, *Dart Language Specification*, 2026. [Online]. Available: https://dart.dev/guides

[3] Google Firebase, *Firebase Authentication Documentation*, 2026. [Online]. Available: https://firebase.google.com/docs/auth

[4] Google Firebase, *Cloud Firestore & Security Rules Documentation*, 2026. [Online]. Available: https://firebase.google.com/docs/firestore

[5] Google Firebase, *Cloud Functions for Firebase (2nd gen)*, 2026. [Online]. Available: https://firebase.google.com/docs/functions

[6] Google AI for Developers, *Gemini API Documentation*, 2026. [Online]. Available: https://ai.google.dev/gemini-api/docs

[7] MoMo Developers, *MoMo Payment Gateway v2 – All-In-One (AIO) & IPN Specification*, 2026. [Online]. Available: https://developers.momo.vn

[8] Z. Li, Z. Wang, W. Wang, K. Hung, H. Xie, and F. L. Wang, "Retrieval-augmented generation for educational application: A systematic survey," *Computers and Education: Artificial Intelligence*, vol. 8, Art. no. 100417, 2025.

[9] W. Zhang, J. Jiang et al., "Retrieval-Augmented Generation for AI-Generated Content: A Survey," *Data Science and Engineering*, 2025.

[10] B. Ni, Z. Liu, L. Wang et al., "Towards Trustworthy Retrieval Augmented Generation for Large Language Models: A Survey," *arXiv preprint*, 2025.

[11] A. Gan, H. Yu, K. Zhang et al., "Retrieval Augmented Generation Evaluation in the Era of Large Language Models: A Comprehensive Survey," *arXiv preprint*, 2025.

[12] P. Lewis et al., "Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks," in *Advances in Neural Information Processing Systems (NeurIPS)*, vol. 33, pp. 9459–9474, 2020.

[13] GitHub, *GitHub Actions Documentation – Automating CI/CD Workflows*, 2026. [Online]. Available: https://docs.github.com/actions

[14] Trường Đại học Thủy Lợi, *Hướng dẫn trình bày Đồ án tốt nghiệp, Khóa luận tốt nghiệp cho sinh viên Trường Đại học Thủy Lợi*, Hà Nội, 03/02/2020.

---

## PHỤ LỤC

### Phụ lục A: Hướng dẫn cài đặt, chạy và kiểm thử hệ thống từ mã nguồn

```powershell
# 1. Sao chép kho mã nguồn dự án và cài đặt phụ thuộc Flutter
git clone https://github.com/tranducco/room_finder_app.git
cd room_finder_app
flutter pub get
flutter analyze
flutter test

# 2. Chạy ứng dụng trên trình duyệt Chrome (hoặc biên dịch bản Release Web)
flutter run -d chrome
flutter build web --release

# 3. Đóng gói tệp cài đặt Android Release APK
flutter build apk --release

# 4. Triển khai quy tắc bảo mật và chỉ mục Cloud Firestore
firebase deploy --only firestore:rules,firestore:indexes --project phongtro-ai

# 5. Biên dịch mã nguồn TypeScript cho hai dịch vụ Backend
cd functions
npm install
npm run build

cd ../payment-server
npm install
npm run build
```

### Phụ lục B: Bộ ảnh chụp giao diện thực tế bổ trợ của hệ thống Trọ Tốt

Bên cạnh 13 hình minh họa cốt lõi đã trình bày trực tiếp từ Hình 4.1 đến Hình 4.13 tại Chương 4, Phụ lục B tổng hợp 32 màn hình thực tế bổ trợ (từ Hình B.1 đến Hình B.32 trong bản Word/PDF chính thức) nhằm minh chứng đầy đủ toàn bộ luồng chức năng của hệ thống **Trọ Tốt**.

#### B.1 Các phần giao diện bổ trợ của trang Chi tiết phòng trọ

Phần đầu và phần cuối của trang Chi tiết phòng trọ hiển thị bộ sưu tập ảnh, huy hiệu gói VIP, tiện ích và khu vực đánh giá của người thuê được thể hiện tại Hình B.1 và Hình B.2.

![Hình B.1 Giao diện Chi tiết phòng trọ (phần đầu): Bộ sưu tập ảnh, nhãn loại phòng và trạng thái gói VIP Bạc](report_images/phu_luc_b/hinh_B02.jpg)

![Hình B.2 Giao diện Chi tiết phòng trọ (phần cuối): Thẻ thông tin bài đăng VIP Vàng, tiện ích và đánh giá](report_images/phu_luc_b/hinh_B04.png)

#### B.2 Giao diện khởi tạo, tư vấn FAQ và lịch sử phiên Chatbot AI

Các màn hình khởi tạo lời chào gợi ý câu hỏi nhanh, tư vấn chi phí điện nước bằng định dạng Rich Markdown và quản lý lịch sử hội thoại Chatbot AI được minh họa dưới đây.

![Hình B.3 Giao diện khởi tạo Chatbot AI Trợ lý Trọ Tốt kèm lời chào và các câu hỏi gợi ý nhanh](report_images/phu_luc_b/hinh_B05.png)

![Hình B.4 Chatbot AI Trợ lý Trọ Tốt tư vấn chi phí điện nước nhà trọ bằng định dạng Rich Markdown và hộp Mẹo nhỏ](report_images/phu_luc_b/hinh_B07.jpg)

![Hình B.5 Giao diện Lịch sử các phiên hội thoại Chatbot AI hỗ trợ xem lại hoặc xóa phiên cũ](report_images/phu_luc_b/hinh_B08.png)

#### B.3 Các bước xác nhận đơn hàng, chờ thanh toán và kết quả kích hoạt Gói VIP

Chuỗi màn hình xác nhận đơn hàng (Hình B.6), đếm ngược chờ đối soát MoMo (Hình B.7) và thông báo kích hoạt thành công gói VIP (Hình B.8) được trình bày dưới đây.

![Hình B.6 Giao diện Xác nhận đơn hàng nâng cấp Gói VIP và chọn phương thức Ví điện tử MoMo Sandbox](report_images/phu_luc_b/hinh_B11.png)

![Hình B.7 Giao diện Đang chờ thanh toán MoMo hiển thị mã đơn hàng và đồng hồ đếm ngược 15 phút](report_images/phu_luc_b/hinh_B12.png)

![Hình B.8 Giao diện Kích hoạt gói thành công hiển thị mã giao dịch MoMo Sandbox và thời hạn hiệu lực](report_images/phu_luc_b/hinh_B14.png)

#### B.4 Các phân hệ quản trị chuyên sâu trên Admin Dashboard

Bảy màn hình quản trị chuyên sâu tiếp theo trên Admin Dashboard gồm kiểm duyệt tin đăng (Hình B.9), quản lý người dùng (Hình B.10), xử lý báo cáo vi phạm (Hình B.11), gửi thông báo hệ thống (Hình B.12), cấu hình tham số mô hình AI (Hình B.13), quản lý khóa Gemini API Key & FAQ (Hình B.14) và đối soát doanh thu MoMo IPN (Hình B.15) được thể hiện lần lượt dưới đây.

![Hình B.9 Admin Dashboard – Quản lý & Kiểm duyệt tin đăng dạng lưới kèm bộ lọc trạng thái](report_images/phu_luc_b/hinh_B16.jpg)

![Hình B.10 Admin Dashboard – Quản lý Người dùng & Trạng thái tài khoản (khóa/mở khóa, phân quyền)](report_images/phu_luc_b/hinh_B17.png)

![Hình B.11 Admin Dashboard – Tiếp nhận & Xử lý Báo cáo vi phạm (bổ sung thông tin Người gửi & Chủ tin + nút gửi thông báo riêng)](report_images/phu_luc_b/hinh_B18.png)

![Hình B.12 Admin Dashboard – Gửi thông báo Broadcast toàn hệ thống hoặc theo UID/Email](report_images/phu_luc_b/hinh_B19.png)

![Hình B.13 Admin Dashboard – Cấu hình Trợ lý AI Chatbot (mô hình LLM, Temperature và System Prompt)](report_images/phu_luc_b/hinh_B20.jpg)

![Hình B.14 Admin Dashboard – Cập nhật khóa Gemini API Key bảo mật và Kho Tri thức / FAQ](report_images/phu_luc_b/hinh_B21.jpg)

![Hình B.15 Admin Dashboard – Quản lý Gói VIP & Đối soát doanh thu giao dịch MoMo IPN](report_images/phu_luc_b/hinh_B22.jpg)

#### B.5 Giao diện Chân trang (Footer) và các trang thông tin chính sách

Thanh phân trang danh sách phòng kèm Chân trang Footer (Hình B.16), trang quy trình giải quyết tranh chấp (Hình B.17) và trang giới thiệu nền tảng (Hình B.18) được minh họa dưới đây.

![Hình B.16 Giao diện thanh phân trang danh sách phòng và Chân trang (Footer) nền tảng Trọ Tốt](report_images/phu_luc_b/hinh_B23.jpg)

![Hình B.17 Trang thông tin Quy trình tiếp nhận & Giải quyết tranh chấp (4 bước xử lý khiếu nại)](report_images/phu_luc_b/hinh_B24.jpg)

![Hình B.18 Trang thông tin Về nền tảng Trọ Tốt và đơn vị phát triển Khoa CNTT – ĐH Thủy Lợi](report_images/phu_luc_b/hinh_B25.jpg)

#### B.6 Giao diện Phòng đã lưu, Lịch hẹn xem phòng và Hộp thoại Thông báo

Các chức năng theo dõi phòng yêu thích đã lưu, quản lý lịch hẹn xem phòng hai chiều, dropdown thông báo kiểu Facebook tab Hoạt động và tab Tin tức hệ thống được trình bày dưới đây.

![Hình B.19 Giao diện Phòng đã lưu hiển thị danh sách yêu thích kèm huy hiệu gói VIP](report_images/phu_luc_b/hinh_B26.jpg)

![Hình B.20 Giao diện Lịch hẹn xem phòng phân tách 2 tab (Lịch tôi đặt / Khách đặt phòng tôi)](report_images/phu_luc_b/hinh_B27.png)

![Hình B.21 Dropdown Thông báo kiểu Facebook – Tab Hoạt động cập nhật kết quả kích hoạt Gói VIP và đánh giá mới](report_images/phu_luc_b/hinh_B28.jpg)

![Hình B.22 Dropdown Thông báo kiểu Facebook – Tab Tin tức / Hệ thống hiển thị khuyến cáo an toàn thuê phòng](report_images/phu_luc_b/hinh_B29.jpg)

#### B.7 Bộ lọc nâng cao, Quản lý hồ sơ cá nhân, Tin đăng chủ trọ và Xác thực

Các màn hình hộp thoại bộ lọc nâng cao (Hình B.23), trang cá nhân phần đầu (Hình B.24) và phần dưới (Hình B.25), quản lý tin đăng của chủ trọ (Hình B.26), quản lý gói đăng tin (Hình B.27), chỉnh sửa hồ sơ (Hình B.28), menu tài khoản trên Header (Hình B.29), đăng ký tài khoản mới (Hình B.30) và khôi phục mật khẩu (Hình B.31) được thể hiện lần lượt dưới đây.

![Hình B.23 Hộp thoại Bộ lọc nâng cao theo khoảng giá, diện tích, loại phòng và tiện ích bắt buộc](report_images/phu_luc_b/hinh_B31.jpg)

![Hình B.24 Trang cá nhân người dùng (phần đầu) hiển thị thống kê Tin đăng, Yêu thích và Lịch hẹn](report_images/phu_luc_b/hinh_B33.jpg)

![Hình B.25 Trang cá nhân người dùng (phần dưới) gồm nhóm Hoạt động của bạn và quản lý Tài khoản](report_images/phu_luc_b/hinh_B34.jpg)

![Hình B.26 Giao diện Quản lý tin đăng của chủ trọ kèm bộ lọc trạng thái và thao tác Gia hạn VIP/Sửa/Xóa](report_images/phu_luc_b/hinh_B35.png)

![Hình B.27 Giao diện Quản lý Gói đăng tin (Gói đang áp dụng & Lịch sử mua gói)](report_images/phu_luc_b/hinh_B36.png)

![Hình B.28 Hộp thoại Chỉnh sửa hồ sơ cá nhân (ảnh đại diện, họ tên, số điện thoại)](report_images/phu_luc_b/hinh_B37.jpg)

![Hình B.29 Menu thả xuống tài khoản trên thanh Header Web Desktop hỗ trợ điều hướng nhanh](report_images/phu_luc_b/hinh_B38.jpg)

![Hình B.30 Giao diện Tạo tài khoản mới kèm kiểm tra độ mạnh mật khẩu](report_images/phu_luc_b/hinh_B40.png)

![Hình B.31 Giao diện Quên mật khẩu gửi liên kết khôi phục qua Email (Firebase Authentication)](report_images/phu_luc_b/hinh_B41.png)
