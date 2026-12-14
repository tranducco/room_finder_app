# THIẾT KẾ VÀ CHUẨN HÓA QUAN HỆ CƠ SỞ DỮ LIỆU CLOUD FIRESTORE – DỰ ÁN TROTOT

> **Tài liệu Giai đoạn 1 & Giai đoạn 2** — Khảo sát mã nguồn thực tế, phân tích cấu trúc 16 collection cấp cao nhất + 2 subcollection, phát hiện lỗi quan hệ/toàn vẹn dữ liệu và đề xuất kiến trúc chuẩn hóa cho hệ thống **Trọ Tốt**.
>
> **Lưu ý nguyên tắc NoSQL:** Cloud Firestore là cơ sở dữ liệu hướng tài liệu (Document-oriented NoSQL). Mọi liên kết giữa các collection trong tài liệu này là **quan hệ logic** thông qua **Document ID** hoặc **Reference ID** (chuỗi ID lưu trong field), **không phải khóa ngoại vật lý (Foreign Key)** và **không có CASCADE DELETE tự động** như SQL.

---

## 8.1. Tổng quan cơ sở dữ liệu Cloud Firestore

- **Hệ quản trị:** Cloud Firestore (thuộc hệ sinh thái Firebase của Google).
- **Mô hình tổ chức:** Dữ liệu được tổ chức theo cấu trúc phân cấp `Collection -> Document -> Subcollection`. Mỗi Document lưu trữ các cặp `field: value` kiểu JSON/BSON mở rộng (`String`, `Number`, `Boolean`, `Timestamp`, `Array`, `Map`, `null`).
- **Phương pháp biểu diễn quan hệ trong Trọ Tốt:**
  1. **Quan hệ bằng Reference ID (1-N / N-N):** Document nguồn lưu UID/ID của Document đích dưới dạng `String` (ví dụ: `rooms.ownerId -> users/{uid}`, `bookings.roomId -> rooms/{roomId}`).
  2. **Đồng nhất Document ID (1-1 hoặc định danh duy nhất):** Sử dụng chính ID của thực thể cha làm Document ID (ví dụ: `users/{uid}`, `api_limits/{userId}`, `room_promotions/{roomId}`, `package_orders/{orderId}`).
  3. **Khóa tổ hợp xác định (Deterministic Composite ID):** Ghép nhiều ID để đảm bảo tính duy nhất ở mức Document ID (ví dụ: `direct_chats/{roomId}_{tenantId}_{ownerId}`, đề xuất áp dụng thêm cho `favorites/{userId}_{roomId}`).
  4. **Phi chuẩn hóa có kiểm soát (Controlled Denormalization):** Sao chép một phần dữ liệu ít thay đổi (`roomTitle`, `roomPrice`, `roomImage`, `userName`) vào `bookings`, `direct_chats`, `package_orders` để tối ưu tốc độ đọc trên Flutter Client và giảm số lượt đọc Firestore.

---

## 8.2. Danh sách đầy đủ 16 Collection cấp cao nhất & 2 Subcollection

### A. 16 Collection cấp cao nhất (Top-level Collections)

| STT | Collection | Document ID hiện tại | Chức năng chính |
|---:|---|---|---|
| 1 | `api_limits` | `{userId}` (= Firebase Auth UID) | Giới hạn số lượt gọi Chatbot AI theo ngày (50 lượt/ngày/user) |
| 2 | `bookings` | Auto-generated ID | Quản lý lịch hẹn xem phòng giữa người thuê và chủ phòng |
| 3 | `chat_histories` | Auto-generated ID | Lưu phiên hội thoại Chatbot AI RAG của từng người dùng |
| 4 | `direct_chats` | `{roomId}_{tenantId}_{ownerId}` | Quản lý phòng chat 1-1 giữa Người thuê và Chủ trọ |
| 5 | `favorites` | Auto-generated ID *(Đề xuất: `{userId}_{roomId}`)* | Lưu danh sách phòng yêu thích của từng người dùng |
| 6 | `notifications` | Auto-generated ID | Quản lý thông báo cá nhân (`recipientId = uid`) và toàn hệ thống (`all`, `admin`) |
| 7 | `package_orders` | `TROTOT_{timestamp}_{hex}` | Quản lý đơn hàng mua gói đẩy tin VIP của chủ trọ |
| 8 | `package_plans` | `'bronze'`, `'silver'`, `'gold'` | Cấu hình bảng giá, thời hạn và độ ưu tiên của các gói đăng tin |
| 9 | `payment_transactions` | `MOMO_{transId}` hoặc `MOMO_{orderId}` | Lưu vết giao dịch đối soát từ cổng thanh toán MoMo v2 Sandbox |
| 10 | `reports` | Auto-generated ID | Quản lý báo cáo vi phạm tin đăng và phiếu phản ánh tranh chấp |
| 11 | `reviews` | Auto-generated ID | Lưu đánh giá sao (1–5) và nhận xét phòng trọ |
| 12 | `room_promotions` | `{roomId}` | Lưu trạng thái gói VIP đang kích hoạt cho từng phòng |
| 13 | `rooms` | Auto-generated ID (hoặc `room_real_XXX` với dữ liệu mẫu) | Quản lý toàn bộ tin đăng cho thuê phòng trọ |
| 14 | `system_secrets` | `'ai_config'` | Lưu bí mật hệ thống (`apiKey` Gemini); **chặn đọc hoàn toàn từ Client** |
| 15 | `system_settings` | `'ai_knowledge'` | Lưu cấu hình công khai Chatbot AI (`botName`, `modelName`, `temperature`, `systemPrompt`, `faqs`) |
| 16 | `users` | `{uid}` (= Firebase Auth UID) | Quản lý hồ sơ, vai trò (`user`/`admin`) và trạng thái (`active`/`blocked`) tài khoản |

### B. Các Subcollection phát hiện trong mã nguồn (ghi nhận riêng)

| STT | Đường dẫn Subcollection | Document ID | Thuộc Collection cha | Mục đích |
|---:|---|---|---|---|
| S1 | `chat_histories/{sessionId}/messages` | Auto-generated ID | `chat_histories` | Lưu từng tin nhắn (`user` / `model`) và `suggestedRoomIds` trong phiên Chatbot AI |
| S2 | `direct_chats/{chatId}/messages` | Auto-generated ID | `direct_chats` | Lưu từng tin nhắn văn bản/emoji/ảnh trong cuộc trò chuyện 1-1 |

---

## 8.3. Cấu trúc chi tiết từng Collection (Đối chiếu từ Source Code)

### 1. `users` (Document ID: `{uid}` — khớp `FirebaseAuth.currentUser.uid`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `uid` | `String` | Có | Mã định danh người dùng | Khớp `FirebaseAuth.uid` |
| `email` | `String` | Có | Email đăng nhập | — |
| `fullName` | `String` | Có | Họ và tên hiển thị (mặc định `''`) | — |
| `phoneNumber` | `String` | Không | Số điện thoại liên hệ (mặc định `''`) | — |
| `avatarUrl` | `String` | Không | URL/Base64 ảnh đại diện (mặc định `''`) | — |
| `role` | `String` | Có | Vai trò: `'user'` \| `'admin'` (mặc định `'user'`) | — |
| `status` | `String` | Có | Trạng thái: `'active'` \| `'blocked'` (mặc định `'active'`) | — |
| `createdAt` | `Timestamp` | Có | Thời điểm tạo tài khoản | — |
| `updatedAt` | `Timestamp` | Không | Thời điểm cập nhật hồ sơ/trạng thái gần nhất | — |

### 2. `rooms` (Document ID: Auto-ID hoặc `room_real_XXX`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `ownerId` | `String` | Có | UID chủ sở hữu tin đăng | `users/{uid}` |
| `title` | `String` | Có | Tiêu đề tin đăng | — |
| `description` | `String` | Có | Mô tả chi tiết phòng trọ | — |
| `price` | `Number (double)` | Có | Giá thuê/tháng (VNĐ) | — |
| `area` | `Number (double)` | Có | Diện tích (m²) | — |
| `address` | `String` | Có | Địa chỉ đầy đủ | — |
| `district` | `String` | Có | Quận/Huyện tại Hà Nội | — |
| `ward` | `String` | Không | Phường/Xã (mặc định `''`) | — |
| `street` | `String` | Không | Tên đường/phố (mặc định `''`) | — |
| `deposit` | `Number (double)` | Không | Tiền đặt cọc (mặc định `0.0`) | — |
| `electricityPrice` | `Number (double)` | Không | Giá điện VNĐ/kWh (mặc định `0.0`) | — |
| `waterPrice` | `Number (double)` | Không | Giá nước VNĐ/m³ (mặc định `0.0`) | — |
| `averageRating` | `Number (double)` | Không | Điểm đánh giá trung bình `0.0–5.0` (Server cập nhật) | Tổng hợp từ `reviews` |
| `totalReviews` | `Number (int)` | Không | Tổng số đánh giá (Server cập nhật, mặc định `0`) | Tổng hợp từ `reviews` |
| `images` | `Array<String>` | Có | Danh sách URL hoặc Data URI Base64 ảnh phòng | — |
| `amenities` | `Array<String>` | Có | Danh sách tiện ích | — |
| `roomType` | `String` | Có | Loại phòng (`Phòng khép kín`, `Chung cư mini`, `Studio`...) | — |
| `status` | `String` | Có | `'pending_approval'` \| `'available'` \| `'rented'` \| `'hidden'` \| `'rejected'` | — |
| `rejectionReason` | `String?` | Không | Lý do Admin từ chối duyệt | — |
| `moderatedBy` | `String?` | Không | UID Admin đã duyệt/từ chối | `users/{uid}` |
| `moderatedAt` | `Timestamp?` | Không | Thời điểm Admin kiểm duyệt | — |
| `autoModerated` | `Boolean?` | Không | Cờ đánh dấu bị ẩn tự động khi đủ 5 báo cáo | — |
| `autoModeratedAt` | `Timestamp?` | Không | Thời điểm auto-moderation | — |
| `autoModeratedReason` | `String?` | Không | Lý do tự động ẩn | — |
| `packageType` | `String` | Không | `'normal'` \| `'bronze'` \| `'silver'` \| `'gold'` (mặc định `'normal'`) | `package_plans/{id}` |
| `priority` | `Number (int)` | Không | `0` (Thường), `1` (Đồng), `2` (Bạc), `3` (Vàng) | — |
| `packageStartAt` | `Timestamp?` | Không | Thời điểm bắt đầu gói VIP | — |
| `packageExpiresAt` | `Timestamp?` | Không | Thời điểm hết hạn gói VIP | — |
| `vipType` | `String` | Không | Trường tương thích cũ (đồng bộ với `packageType`) | — |
| `createdAt` | `Timestamp` | Có | Thời điểm đăng tin | — |
| `expiredAt` | `Timestamp?` | Không | Thời điểm hết hạn tin thường (mặc định +10 ngày) | — |

### 3. `bookings` (Document ID: Auto-ID)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `roomId` | `String` | Có | ID phòng được đặt lịch | `rooms/{roomId}` |
| `roomTitle` | `String` | Không | Tiêu đề phòng (phi chuẩn hóa) | — |
| `roomAddress` | `String` | Không | Địa chỉ phòng (phi chuẩn hóa) | — |
| `roomPrice` | `Number (double)` | Không | Giá phòng (phi chuẩn hóa) | — |
| `roomImage` | `String` | Không | Ảnh đại diện phòng (phi chuẩn hóa) | — |
| `userId` | `String` | Có | UID người thuê đặt lịch *(thực tế trong code dùng `userId`)* | `users/{uid}` |
| `userName` | `String` | Không | Tên người đặt lịch | — |
| `userPhone` | `String` | Không | SĐT người đặt (model có field, service ghi qua `phone`) | — |
| `userEmail` | `String` | Không | Email người đặt | — |
| `ownerId` | `String` | Có | UID chủ phòng | `users/{uid}` |
| `appointmentDate` | `Timestamp` | Có | Ngày giờ hẹn xem phòng | — |
| `phone` | `String` | Có | Số điện thoại liên hệ khi đặt lịch | — |
| `note` | `String` | Không | Ghi chú lịch hẹn (mặc định `''`) | — |
| `status` | `String` | Có | `'pending'` \| `'confirmed'` \| `'cancelled'` \| `'completed'` | — |
| `createdAt` | `Timestamp` | Có | Thời điểm tạo lịch hẹn | — |

### 4. `favorites` (Document ID: Auto-ID — *Đề xuất chuẩn hóa thành `{userId}_{roomId}`*)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `userId` | `String` | Có | UID người dùng yêu thích | `users/{uid}` |
| `roomId` | `String` | Có | ID phòng được lưu | `rooms/{roomId}` |
| `createdAt` | `Timestamp` | Có | Thời điểm lưu | — |

### 5. `reviews` (Document ID: Auto-ID)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `roomId` | `String` | Có | ID phòng được đánh giá | `rooms/{roomId}` |
| `userId` | `String` | Có | UID người đánh giá | `users/{uid}` |
| `userName` | `String` | Có | Tên hiển thị người đánh giá | — |
| `userAvatar` | `String` | Không | Avatar người đánh giá | — |
| `ownerId` | `String` | Có | UID chủ phòng | `users/{uid}` |
| `rating` | `Number (double)` | Có | Điểm đánh giá `1.0 – 5.0` | — |
| `comment` | `String` | Có | Nội dung nhận xét (không rỗng) | — |
| `isVerifiedRenter` | `Boolean` | Không | `true` nếu có booking `'completed'` | — |
| `createdAt` | `Timestamp` | Có | Thời điểm đánh giá | — |

### 6. `chat_histories` (Document ID: Auto-ID) & Subcollection `messages`
| Field (`chat_histories`) | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `userId` | `String` | Có | UID chủ sở hữu phiên chat AI | `users/{uid}` |
| `title` | `String` | Có | Tiêu đề rút gọn (≤ 40 ký tự) | — |
| `lastMessage` | `String` | Không | Tin nhắn cuối cùng | — |
| `createdAt` | `Timestamp` | Có | Thời điểm tạo phiên | — |
| `updatedAt` | `Timestamp` | Có | Thời điểm cập nhật gần nhất | — |

- **Subcollection `chat_histories/{sessionId}/messages/{messageId}`:** `sender` (`'user'|'model'`), `text` (`String`), `suggestedRoomIds` (`Array<String>` tham chiếu logic tới `rooms/{roomId}`), `createdAt` (`Timestamp`).

### 7. `direct_chats` (Document ID: `{roomId}_{tenantId}_{ownerId}`) & Subcollection `messages`
| Field (`direct_chats`) | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `roomId` | `String` | Có | ID phòng trọ đang trao đổi | `rooms/{roomId}` |
| `roomTitle`, `roomPrice`, `roomImage`, `roomAddress`, `roomDistrict` | `String` / `double` | Không | Thông tin phòng phi chuẩn hóa gắn đầu hội thoại | — |
| `tenantId` | `String` | Có | UID người thuê | `users/{uid}` |
| `tenantName`, `tenantAvatar` | `String` | Không | Tên & ảnh người thuê | — |
| `ownerId` | `String` | Có | UID chủ trọ | `users/{uid}` |
| `ownerName`, `ownerAvatar` | `String` | Không | Tên & ảnh chủ trọ | — |
| `participants` | `Array<String>` | Có | Mảng đúng 2 phần tử `[tenantId, ownerId]` | `users/{uid}` |
| `lastMessage` | `String` | Không | Nội dung xem trước cuối cùng | — |
| `lastSenderId` | `String` | Không | UID người gửi tin cuối | `users/{uid}` |
| `lastMessageAt` | `Timestamp?` | Không | Thời gian tin cuối | — |
| `unreadCounts` | `Map<String, int>` | Có | `{tenantId: int, ownerId: int}` | — |
| `createdAt`, `updatedAt` | `Timestamp` | Có | Thời điểm tạo và cập nhật | — |

- **Subcollection `direct_chats/{chatId}/messages/{messageId}`:** `senderId` (`String` → `users/{uid}`), `senderName` (`String`), `text` (`String`), `type` (`'text'|'image'`), `imageUrl` (`String?`), `isRead` (`Boolean`), `createdAt` (`Timestamp`).

### 8. `notifications` (Document ID: Auto-ID)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `recipientId` | `String` | Có | UID người nhận, hoặc `'all'` (broadcast), `'admin'` | `users/{uid}` (hoặc `'all'`/`'admin'`) |
| `senderId` | `String` | Không | UID người tạo (bắt buộc khi user gửi `booking`/`review`) | `users/{uid}` |
| `bookingId` | `String?` | Không | ID lịch hẹn liên quan (khi `type == 'booking'`) | `bookings/{bookingId}` |
| `reviewId` | `String?` | Không | ID đánh giá liên quan (khi `type == 'review'`) | `reviews/{reviewId}` |
| `roomId` | `String?` | Không | ID phòng liên quan (khi duyệt/ẩn/hết hạn gói) | `rooms/{roomId}` |
| `orderId` | `String?` | Không | ID đơn hàng (khi `type == 'package_activated'`) | `package_orders/{orderId}` |
| `title` | `String` | Có | Tiêu đề thông báo | — |
| `body` | `String` | Có | Nội dung thông báo | — |
| `type` | `String` | Có | `'system' \| 'booking' \| 'review' \| 'room_approved' \| 'room_rejected' \| 'system_alert' \| 'package_activated' \| 'package_expired'` | — |
| `isRead` | `Boolean` | Có | Trạng thái đã đọc (mặc định `false`) | — |
| `createdAt` | `Timestamp` | Có | Thời điểm phát sinh | — |

### 9. `package_plans` (Document ID: `'bronze'` | `'silver'` | `'gold'`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `id` | `String` | Có | `'bronze' \| 'silver' \| 'gold'` | — |
| `name` | `String` | Có | Tên gói (`Gói Đồng`, `Gói Bạc`, `Gói Vàng`) | — |
| `price` | `Number (double)` | Có | Giá tiền VNĐ (`15000`, `39000`, `69000`) | — |
| `durationDays` | `Number (int)` | Có | Thời hạn ngày (`7`, `15`, `30`) | — |
| `priority` | `Number (int)` | Có | Độ ưu tiên (`1`, `2`, `3`) | — |
| `badgeText`, `colorHex`, `description` | `String` | Có | Thông tin hiển thị huy hiệu | — |
| `benefits` | `Array<String>` | Có | Danh sách quyền lợi | — |
| `isPopular` | `Boolean` | Không | Đánh dấu gói nổi bật | — |

### 10. `package_orders` (Document ID: `TROTOT_{timestamp}_{hex}`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `orderId` | `String` | Có | Mã đơn hàng (trùng Document ID) | — |
| `userId` | `String` | Có | UID chủ phòng mua gói | `users/{uid}` |
| `userEmail`, `userPhone` | `String` | Không | Thông tin liên hệ người mua | — |
| `roomId` | `String` | Có | ID phòng được áp dụng gói | `rooms/{roomId}` |
| `roomTitle` | `String` | Có | Tên phòng tại thời điểm mua | — |
| `packageId` | `String` | Có | ID gói đã mua | `package_plans/{packageId}` |
| `packageName` | `String` | Có | Tên gói | — |
| `amount` | `Number (double)` | Có | Số tiền tính ở Backend (`PACKAGE_DEFINITIONS`) | — |
| `durationDays`, `priority` | `Number (int)` | Có | Thời hạn và độ ưu tiên | — |
| `status` | `String` | Có | `'pending' \| 'completed' \| 'failed' \| 'cancelled' \| 'expired'` | — |
| `paymentMethod` | `String` | Có | `'momo'` | — |
| `transactionId` | `String?` | Không | Mã giao dịch MoMo (`transId`) | `payment_transactions` |
| `payUrl`, `qrCodeUrl`, `deeplink` | `String?` | Không | Đường dẫn thanh toán MoMo | — |
| `paidAt`, `startAt`, `expiresAt` | `Timestamp?` | Không | Mốc thanh toán & hiệu lực gói | — |
| `note` | `String?` | Không | Ghi chú lỗi / đối soát | — |
| `createdAt`, `updatedAt` | `Timestamp` | Có | Thời điểm tạo và cập nhật | — |

### 11. `payment_transactions` (Document ID: `MOMO_{transId}` hoặc `MOMO_{orderId}`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `orderId` | `String` | Có | Mã đơn hàng tương ứng | `package_orders/{orderId}` |
| `userId` | `String` | Có | UID người thanh toán | `users/{uid}` |
| `roomId` | `String` | Có | ID phòng liên quan | `rooms/{roomId}` |
| `amount` | `Number (double)` | Có | Số tiền giao dịch thực tế | — |
| `gateway` | `String` | Có | `'momo'` | — |
| `transId` | `String` | Có | Mã giao dịch từ MoMo | — |
| `resultCode` | `Number (int)` | Có | `0` = thành công, khác `0` = lỗi/hủy | — |
| `message`, `payType` | `String` | Có | Thông điệp và hình thức ví MoMo | — |
| `rawResponse` | `Map` | Có | Dữ liệu thô từ IPN/Query để đối soát kiểm toán | — |
| `createdAt` | `Timestamp` | Có | Thời điểm ghi nhận giao dịch | — |

### 12. `room_promotions` (Document ID: `{roomId}` — 1-1 với phòng đang/từng chạy VIP)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `roomId` | `String` | Có | ID phòng (trùng Document ID) | `rooms/{roomId}` |
| `ownerId` | `String` | Có | UID chủ phòng | `users/{uid}` |
| `packageId` | `String` | Có | `'bronze' \| 'silver' \| 'gold'` | `package_plans/{packageId}` |
| `packageName` | `String` | Có | Tên gói đang áp dụng | — |
| `priority` | `Number (int)` | Có | `1 \| 2 \| 3` | — |
| `status` | `String` | Có | `'active' \| 'expired' \| 'cancelled'` | — |
| `startAt`, `expiresAt` | `Timestamp` | Có | Khoảng thời gian hiệu lực | — |
| `lastOrderId` | `String` | Có | Đơn hàng kích hoạt/gia hạn gần nhất | `package_orders/{orderId}` |
| `updatedAt` | `Timestamp` | Có | Thời điểm cập nhật | — |

### 13. `reports` (Document ID: Auto-ID)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `roomId` | `String` | Có | ID phòng bị báo cáo (hoặc chuỗi rỗng nếu tranh chấp chung từ Footer) | `rooms/{roomId}` (tùy chọn với phiếu chung) |
| `roomTitle` | `String` | Có | Tên phòng hoặc tiêu đề vụ việc | — |
| `reporterId` | `String` | Có | UID người gửi báo cáo | `users/{uid}` |
| `reporterEmail` | `String` | Có | Email người báo cáo | — |
| `reason`, `description` | `String` | Có | Lý do và mô tả chi tiết | — |
| `status` | `String` | Có | `'pending' \| 'resolved' \| 'dismissed'` | — |
| `createdAt` | `Timestamp` | Có | Thời điểm gửi báo cáo | — |
| `resolvedAt` | `Timestamp?` | Không | Thời điểm Admin xử lý | — |
| `adminNote` | `String?` | Không | Ghi chú xử lý của Admin | — |

### 14. `api_limits` (Document ID: `{userId}`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `userId` | `String` | Có | UID người dùng (trùng Document ID) | `users/{uid}` |
| `requestCount` | `Number (int)` | Có | Số lượt đã gọi AI trong ngày (`1..50`) | — |
| `resetAt` | `Timestamp` | Có | Thời điểm reset chu kỳ mới (`23:59:59.999`) | — |
| `updatedAt` | `Timestamp` | Có | Thời điểm cập nhật cuối | — |

### 15. `system_settings` (Document ID: `'ai_knowledge'`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `botName` | `String` | Có | Tên hiển thị của Trợ lý AI | — |
| `modelName` | `String` | Có | Tên model Gemini (`gemini-flash-lite-latest`, `gemini-flash-latest`...) | — |
| `temperature` | `Number (double)` | Có | Độ sáng tạo của AI (`0.0–1.0`) | — |
| `systemPrompt` | `String` | Có | Chỉ dẫn hệ thống cho AI | — |
| `faqs` | `Array<Map<String, String>>` | Không | Danh sách câu hỏi – đáp mẫu (`question`, `answer`) | — |
| `updatedAt` | `Timestamp?` | Không | Thời điểm Admin cập nhật | — |

### 16. `system_secrets` (Document ID: `'ai_config'`)
| Field | Kiểu dữ liệu | Bắt buộc | Mô tả | Tham chiếu |
|---|---|---|---|---|
| `apiKey` | `String` | Có | Google Gemini API Key (chỉ Admin ghi, chỉ Server Admin SDK đọc) | — |
| `updatedAt` | `Timestamp` | Có | Thời điểm cập nhật khóa bí mật | — |

---

## 8.4. Bảng quan hệ giữa các Collection (16 Collection + 2 Subcollection)

| Collection nguồn | Field tham chiếu | Collection đích | Quan hệ | Quy tắc nghiệp vụ & Toàn vẹn |
|---|---|---|---|---|
| `rooms` | `ownerId` | `users` | N - 1 | Mỗi phòng thuộc đúng 1 User (`ownerId == Auth.uid`); User `blocked` không được đăng/hiển thị |
| `rooms` | `moderatedBy` | `users` | N - 1 | UID Admin thực hiện duyệt/từ chối tin |
| `bookings` | `userId` | `users` | N - 1 | Người thuê đặt lịch (`userId == Auth.uid`, `userId != ownerId`) |
| `bookings` | `ownerId` | `users` | N - 1 | Chủ phòng nhận lịch hẹn (khớp `rooms/{roomId}.ownerId`) |
| `bookings` | `roomId` | `rooms` | N - 1 | Phòng phải tồn tại và ở trạng thái `'available'` khi tạo lịch |
| `favorites` | `userId` | `users` | N - 1 | Người dùng lưu yêu thích (N-N giữa `users` và `rooms`) |
| `favorites` | `roomId` | `rooms` | N - 1 | Phòng phải tồn tại; dùng ID `{userId}_{roomId}` chống trùng lặp |
| `reviews` | `userId` | `users` | N - 1 | Người đánh giá (`userId != ownerId`, mỗi người tối đa 1 review/phòng) |
| `reviews` | `ownerId` | `users` | N - 1 | Chủ phòng của tin đăng |
| `reviews` | `roomId` | `rooms` | N - 1 | Phòng phải tồn tại; Trigger cập nhật `averageRating`, `totalReviews` |
| `chat_histories` | `userId` | `users` | N - 1 | Chủ sở hữu phiên chat Chatbot AI |
| `chat_histories/messages` | `suggestedRoomIds[]` | `rooms` | N - N | Gợi ý phòng từ RAG; bỏ qua an toàn nếu phòng đã xóa |
| `direct_chats` | `tenantId`, `ownerId`, `participants[]` | `users` | N - N | Đúng 2 thành viên `[tenantId, ownerId]`, `tenantId != ownerId` |
| `direct_chats` | `roomId` | `rooms` | N - 1 | Tin đăng được trao đổi trong hội thoại 1-1 |
| `direct_chats/messages` | `senderId` | `users` | N - 1 | Bắt buộc nằm trong `direct_chats.participants` |
| `notifications` | `recipientId`, `senderId` | `users` | N - 1 | Cá nhân (`uid`) hoặc `'all'` / `'admin'` |
| `notifications` | `bookingId`, `reviewId`, `roomId`, `orderId` | `bookings`, `reviews`, `rooms`, `package_orders` | N - 1 | Tham chiếu chứng từ nghiệp vụ tương ứng (Security Rules xác thực `exists`) |
| `package_orders` | `userId` | `users` | N - 1 | Chủ phòng tạo đơn mua gói VIP |
| `package_orders` | `roomId` | `rooms` | N - 1 | Phòng phải thuộc `userId` và không bị `'rejected'` |
| `package_orders` | `packageId` | `package_plans` | N - 1 | Giá, thời hạn, priority phải đọc từ Backend/Plans |
| `payment_transactions` | `orderId` | `package_orders` | N - 1 | Lưu vết callback MoMo; kiểm tra idempotency tránh cộng gói nhiều lần |
| `payment_transactions` | `userId`, `roomId` | `users`, `rooms` | N - 1 | Đối soát lịch sử thanh toán (không xóa khi đóng tài khoản) |
| `room_promotions` | `roomId` (DocID) | `rooms` | 1 - 1 | Trạng thái gói VIP hiện hành của phòng |
| `room_promotions` | `ownerId`, `packageId`, `lastOrderId` | `users`, `package_plans`, `package_orders` | N - 1 | Chỉ kích hoạt khi `package_orders.status == 'completed'` |
| `reports` | `reporterId` | `users` | N - 1 | Người tố cáo hoặc gửi phiếu tranh chấp |
| `reports` | `roomId` | `rooms` | N - 1 | Trigger `onReportCreatedAutoModerate` ẩn phòng khi đạt >= 5 báo cáo |
| `api_limits` | `userId` (DocID) | `users` | 1 - 1 | Quota 50 lượt AI/ngày theo từng UID |
| `system_settings` | *(Độc lập)* | — | Cấu hình | Cấu hình AI công khai cho Client đã đăng nhập |
| `system_secrets` | *(Độc lập)* | — | Bảo mật | Chỉ Server Admin SDK đọc; Client bị chặn tuyệt đối |

---

## 8.5. Sơ đồ quan hệ dữ liệu tổng thể (Logical NoSQL ER Diagram)

> **Ghi chú:** Đây là sơ đồ biểu diễn **quan hệ logic** thông qua Document ID và Reference ID trên Cloud Firestore (NoSQL), không phải khóa ngoại vật lý SQL.

```mermaid
erDiagram
    USERS ||--o{ ROOMS : "ownerId (1-N)"
    USERS ||--o{ BOOKINGS : "userId / ownerId (1-N)"
    ROOMS ||--o{ BOOKINGS : "roomId (1-N)"

    USERS ||--o{ FAVORITES : "userId (1-N)"
    ROOMS ||--o{ FAVORITES : "roomId (1-N)"

    USERS ||--o{ REVIEWS : "userId / ownerId (1-N)"
    ROOMS ||--o{ REVIEWS : "roomId (1-N)"

    USERS ||--o{ CHAT_HISTORIES : "userId (1-N)"
    CHAT_HISTORIES ||--o{ CHAT_AI_MESSAGES : "subcollection messages (1-N)"

    USERS ||--o{ DIRECT_CHATS : "participants[tenantId, ownerId] (N-N)"
    ROOMS ||--o{ DIRECT_CHATS : "roomId (1-N)"
    DIRECT_CHATS ||--o{ DIRECT_MESSAGES : "subcollection messages (1-N)"

    USERS ||--o{ NOTIFICATIONS : "recipientId (1-N)"
    USERS ||--o| API_LIMITS : "DocID = userId (1-1)"
    USERS ||--o{ REPORTS : "reporterId (1-N)"
    ROOMS ||--o{ REPORTS : "roomId (1-N)"

    USERS ||--o{ PACKAGE_ORDERS : "userId (1-N)"
    ROOMS ||--o{ PACKAGE_ORDERS : "roomId (1-N)"
    PACKAGE_PLANS ||--o{ PACKAGE_ORDERS : "packageId (1-N)"
    PACKAGE_ORDERS ||--o{ PAYMENT_TRANSACTIONS : "orderId (1-N)"

    ROOMS ||--o| ROOM_PROMOTIONS : "DocID = roomId (1-1)"
    PACKAGE_PLANS ||--o{ ROOM_PROMOTIONS : "packageId (1-N)"
    PACKAGE_ORDERS ||--o| ROOM_PROMOTIONS : "lastOrderId (1-1)"

    SYSTEM_SETTINGS {
        string docId "ai_knowledge"
    }
    SYSTEM_SECRETS {
        string docId "ai_config (Server-only)"
    }
```

---

## 8.6. Các lỗi quan hệ & lỗ hổng toàn vẹn dữ liệu phát hiện ở Giai đoạn 1

Qua khảo sát toàn bộ mã nguồn (`lib/`, `functions/`, `backend-shared/`, `firestore.rules`), hệ thống đang tồn tại các vấn đề sau cần chuẩn hóa ở Giai đoạn 3:

| Mã lỗi | Nhóm vấn đề | Mô tả chi tiết từ mã nguồn hiện tại | Mức độ |
|---|---|---|---|
| **ERR-01** | Tham chiếu `bookings` | Model & Service dùng `userId` cho người thuê (không phải `tenantId`), nhưng `RoomService.createBooking` chưa kiểm tra `rooms/{roomId}` tồn tại và có `status == 'available'`, chưa chặn `userId == ownerId`, và `Booking.userPhone` chưa đồng bộ khi lưu. | **Cao** |
| **ERR-02** | Trùng lặp & mồ côi `favorites` | `RoomService.toggleFavorite` dùng auto-ID (`.add(...)`) nên dễ trùng bản ghi khi bấm nhanh; chưa kiểm tra `rooms/{roomId}` tồn tại; không dọn `favorites` khi phòng bị xóa. | **Cao** |
| **ERR-03** | Thiếu kiểm tra tồn tại khi tạo `rooms`, `reviews`, `direct_chats` | `createRoom` chưa xác minh `users/{ownerId}` tồn tại và không bị `blocked`; `addReview` chưa kiểm tra `rooms/{roomId}` tồn tại; `direct_chats` chưa kiểm tra `rooms/{roomId}` và `users/{ownerId}` tồn tại. | **Cao** |
| **ERR-04** | User bị khóa (`blocked`) vẫn ghi được dữ liệu nếu còn token | `AuthService.login` chỉ chặn lúc đăng nhập. Nếu user đang mở sẵn app mà Admin khóa tài khoản, `firestore.rules` chưa có hàm `isNotBlocked()` nên user vẫn có thể tạo/sửa `rooms`, `bookings`, `direct_chats`, `reviews`. Đồng thời tin đăng cũ của user bị khóa vẫn hiện công khai. | **Rất cao** |
| **ERR-05** | Thiếu quy trình xóa `Room` toàn vẹn (`deleteRoom`) | `RoomService.deleteRoom(roomId)` chỉ xóa 1 document `rooms/{roomId}`, để lại dữ liệu mồ côi ở `favorites`, `bookings` (`pending`/`confirmed`), `reviews`, `room_promotions`. | **Rất cao** |
| **ERR-06** | Thiếu quy trình xóa `User` (User tự xóa / Admin xóa) | Chưa có hàm xóa User (`Auth` + Firestore) kèm xử lý vòng đời: ẩn/xóa phòng, hủy lịch hẹn, xóa `favorites`, `api_limits`, `notifications`, `chat_histories` (kèm subcollection `messages`), ẩn danh hoặc bảo toàn lịch sử `package_orders`, `payment_transactions`, `reports`. | **Rất cao** |
| **ERR-07** | Rules `rooms` chặn chủ phòng đổi trạng thái `'rented'` | `firestore.rules` dòng 73 chỉ cho chủ phòng gán `status in ['pending_approval', 'hidden']`, nhưng `MyRoomsScreen` cho phép chủ phòng đánh dấu `'rented'` (chỉ hợp lệ khi phòng đang `'available'`). | **Trung bình** |
| **ERR-08** | Thiếu `firestore.indexes.json` | Dự án chưa có file `firestore.indexes.json` khai báo Composite Index cho các truy vấn nhiều điều kiện (`room_promotions`, `package_orders`, `bookings`, `reviews`, `favorites`). | **Trung bình** |
| **ERR-09** | Đồng bộ Review & `deleteReview` | `ReviewService.deleteReview` chạy Transaction sửa `rooms` trực tiếp từ Client (bị Rules chặn với user thường), trong khi Cloud Function `onReviewDeletedRecalculateRating` đã đảm nhiệm việc tính lại ở phía server. | **Trung bình** |

---

## 8.7. Quy trình xóa và vô hiệu hóa dữ liệu (Chuẩn hóa cho Giai đoạn 3)

| Đối tượng | Hình thức xử lý | Xử lý các Collection liên quan |
|---|---|---|
| **Chủ phòng / Admin xóa `Room`** | **Soft Delete (khuyên dùng) hoặc Hard Delete có dọn dẹp** | 1. Xóa toàn bộ `favorites` có `roomId == X`.<br>2. Cập nhật `bookings` đang `'pending'`/`'confirmed'` sang `'cancelled'` (kèm ghi chú phòng ngừng cho thuê) và gửi thông báo.<br>3. Cập nhật `room_promotions/{roomId}` sang `'cancelled'` nếu đang `'active'`.<br>4. **Giữ lại** `package_orders`, `payment_transactions`, `reports` để đối soát tài chính & kiểm toán.<br>5. Đánh dấu `rooms/{roomId}` là `'deleted'` (hoặc xóa document sau khi dọn dẹp). |
| **Khóa tài khoản `User` (`blocked`)** | **Disable Account** | 1. Cập nhật `users/{uid}.status = 'blocked'`.<br>2. Chặn mọi thao tác ghi ở `firestore.rules` qua `isNotBlocked()`.<br>3. Tự động chuyển các phòng đang `'available'` của user sang `'hidden'` (lưu `hiddenByAccountBlock: true` để có thể khôi phục khi mở khóa). |
| **Xóa tài khoản `User` (Admin hoặc tự xóa)** | **Cascade Cleanup + Archive** | 1. **Không** xóa tài khoản Admin cuối cùng.<br>2. **Xóa sạch** dữ liệu riêng tư: `favorites`, `api_limits/{uid}`, `notifications` (`recipientId == uid`), `chat_histories` + subcollection `messages`.<br>3. **Xử lý `rooms`**: ẩn/xóa toàn bộ tin đăng của `uid` và kích hoạt quy trình dọn dẹp phòng.<br>4. **Xử lý `bookings` & `direct_chats`**: hủy lịch hẹn còn mở; giữ log hoặc xóa theo chính sách khi cả hai bên đã rời.<br>5. **Giữ lại lịch sử** `package_orders`, `payment_transactions`, `reports`, `reviews` (ẩn danh `userName` thành `'Người dùng đã xóa'` nếu cần) để bảo toàn sổ cái kế toán.<br>6. Cuối cùng xóa `users/{uid}` và tài khoản trên Firebase Authentication (qua Cloud Function). |

---

## 8.8. Bảo mật & Phân quyền (`firestore.rules`)

1. **`users`**: Mọi user đã đăng nhập đọc được thông tin cơ bản; chỉ chính chủ sửa được `fullName`, `phoneNumber`, `avatarUrl` (cấm sửa `role`, `status`, `uid`); chỉ Admin đổi `role`/`status` hoặc xóa User.
2. **`rooms`**: Đọc công khai (chỉ hiển thị tin hợp lệ trên UI); tạo mới yêu cầu `isNotBlocked() && ownerId == auth.uid && status == 'pending_approval'`; chủ phòng chỉ sửa được phòng của mình, không đổi `ownerId`, không sửa `priority`/`package*`/`averageRating`/`totalReviews`, và chỉ được chuyển trạng thái hợp lệ (`pending_approval`, `hidden`, hoặc `rented` nếu hiện tại là `available`).
3. **`favorites`, `bookings`, `reviews`, `reports`, `direct_chats`, `chat_histories`**: Kiểm tra `isNotBlocked()`, xác thực `exists(...)` cho document tham chiếu (`rooms`, `users`) tại Rules khi có thể, và kiểm tra `userId == auth.uid`.
4. **`package_orders`, `payment_transactions`, `room_promotions`**: Client chỉ có quyền **đọc** đơn/gói của chính mình; **tuyệt đối cấm Client tự tạo hoặc tự đổi trạng thái thành công/nâng cấp VIP** — chỉ Admin SDK (Cloud Functions / Render Server) và Admin mới được ghi.
5. **`system_settings` vs `system_secrets`**: `system_settings` cho phép user đăng nhập đọc cấu hình công khai và cấm lưu `apiKey`; `system_secrets` chặn đọc hoàn toàn từ Client (`allow read: if false`).

---

## 8.9. Firestore Composite Indexes (`firestore.indexes.json` đề xuất)

Các truy vấn kết hợp nhiều điều kiện đang dùng trong mã nguồn cần được khai báo trong `firestore.indexes.json`:
1. `favorites`: `(userId ASC, roomId ASC)`
2. `bookings`: `(userId ASC, roomId ASC, status ASC)` và `(ownerId ASC, appointmentDate DESC)`
3. `reviews`: `(userId ASC, roomId ASC)` và `(roomId ASC, createdAt DESC)`
4. `package_orders`: `(userId ASC, createdAt DESC)` và `(status ASC, createdAt DESC)`
5. `room_promotions`: `(status ASC, expiresAt ASC)` và `(ownerId ASC, status ASC)`
6. `notifications`: `(recipientId ASC, createdAt DESC)`

---

## 8.10. Kế hoạch Triển khai & Migration an toàn (Giai đoạn 3 & 4)

- **Nguyên tắc:** Không xóa collection, không đổi tên field phá vỡ dữ liệu cũ, không xóa lịch sử thanh toán.
- **Quy trình Migration (hỗ trợ Dry Run):**
  1. **Backup** toàn bộ các collection trước khi chạy script (`firestore export` hoặc snapshot JSON cục bộ).
  2. **Kiểm tra & Chuẩn hóa `favorites`:** Gộp các cặp `(userId, roomId)` trùng lặp, xóa các favorite trỏ tới `roomId` không còn tồn tại trong `rooms` (khi chạy chế độ thực thi sau khi xác nhận Dry Run).
  3. **Kiểm tra dữ liệu mồ côi:** Rà soát `rooms.ownerId` không tồn tại trong `users`, `bookings.roomId` không tồn tại trong `rooms`, `room_promotions` hết hạn chưa về `normal`.
  4. **Đối chiếu số lượng document** trước và sau khi chạy script.
