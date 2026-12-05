import '../domain/models/room.dart';

// 210 dữ liệu phòng trọ mẫu có thật tại 12 quận nội thành Hà Nội.
// Mỗi địa chỉ ghép chuẩn: Số nhà + Đường/Phố + Phường + Quận + Hà Nội để Google Maps định vị chính xác.
// Tất cả phòng mẫu để ở trạng thái tin thường ('normal') để không ảnh hưởng thống kê doanh thu Admin.
// Mỗi phòng dùng ảnh riêng từ kho 41 ảnh nội thất đã xác thực, không trùng lặp giữa các thẻ đầu trang.

class _RealHanoiLocation {
  final String district;
  final String ward;
  final String street;
  final String houseNumber;
  final String landmark;

  const _RealHanoiLocation({
    required this.district,
    required this.ward,
    required this.street,
    required this.houseNumber,
    required this.landmark,
  });

  String get fullAddress =>
      'Số $houseNumber $street, Phường $ward, Quận $district, Hà Nội';
}

const List<_RealHanoiLocation> _realHanoiLocations = [
  // ─── 1. CẦU GIẤY (18 địa chỉ thật) ────────────────────────────────────────
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Xuân Thủy', houseNumber: '144', landmark: 'ĐH Quốc Gia Hà Nội'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Xuân Thủy', houseNumber: '136', landmark: 'ĐH Sư Phạm Hà Nội'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Xuân Thủy', houseNumber: '36', landmark: 'Học viện Báo chí & Tuyên truyền'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Trần Quốc Vượng', houseNumber: '68', landmark: 'Chợ Xanh Sinh Viên'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Duy Tân', houseNumber: '24', landmark: 'Khu văn phòng Duy Tân'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng Hậu', street: 'Phạm Hùng', houseNumber: '15', landmark: 'Bến xe Mỹ Đình'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng', street: 'Cầu Giấy', houseNumber: '165', landmark: 'Bưu điện Cầu Giấy'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng', street: 'Trần Thái Tông', houseNumber: '79', landmark: 'Công viên Cầu Giấy'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng', street: 'Thành Thái', houseNumber: '38', landmark: 'Công viên Cầu Giấy'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Dịch Vọng', street: 'Khúc Thừa Dụ', houseNumber: '52', landmark: 'Ngã tư Trần Thái Tông'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Quan Hoa', street: 'Nguyễn Khánh Toàn', houseNumber: '98', landmark: 'Công viên Nghĩa Đô'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Quan Hoa', street: 'Cầu Giấy', houseNumber: '268', landmark: 'Ga Metro Chùa Hà'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Quan Hoa', street: 'Nguyễn Văn Huyên', houseNumber: '76', landmark: 'Bảo tàng Dân tộc học'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Nghĩa Tân', street: 'Tô Hiệu', houseNumber: '106', landmark: 'Chợ Nghĩa Tân'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Nghĩa Đô', street: 'Hoàng Quốc Việt', houseNumber: '12', landmark: 'Học viện Kỹ thuật Quân sự'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Mai Dịch', street: 'Hồ Tùng Mậu', houseNumber: '79', landmark: 'ĐH Thương Mại'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Trung Hòa', street: 'Trung Kính', houseNumber: '125', landmark: 'ĐH Phương Đông'),
  _RealHanoiLocation(district: 'Cầu Giấy', ward: 'Yên Hòa', street: 'Nguyễn Khang', houseNumber: '68', landmark: 'Cầu Cót - Yên Hòa'),

  // ─── 2. ĐỐNG ĐA (18 địa chỉ thật) ─────────────────────────────────────────
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Trung Liệt', street: 'Tây Sơn', houseNumber: '175', landmark: 'ĐH Thủy Lợi'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Quang Trung', street: 'Tây Sơn', houseNumber: '169', landmark: 'ĐH Công Đoàn'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Quang Trung', street: 'Chùa Bộc', houseNumber: '12', landmark: 'Học viện Ngân Hàng'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Thượng', street: 'Chùa Láng', houseNumber: '91', landmark: 'ĐH Ngoại Thương'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Thượng', street: 'Chùa Láng', houseNumber: '69', landmark: 'Học viện Ngoại Giao'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Thượng', street: 'Nguyễn Chí Thanh', houseNumber: '87', landmark: 'ĐH Luật Hà Nội'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Thượng', street: 'Pháo Đài Láng', houseNumber: '108', landmark: 'Bệnh viện Nhi Trung Ương'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Hạ', street: 'Láng Hạ', houseNumber: '88', landmark: 'Rạp Chiếu phim Quốc Gia'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Láng Hạ', street: 'Đường Láng', houseNumber: '185', landmark: 'Ngã Tư Sở'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Trung Liệt', street: 'Thái Hà', houseNumber: '65', landmark: 'Gò Đống Đa'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Thịnh Quang', street: 'Thái Thịnh', houseNumber: '98', landmark: 'Bệnh viện Châm cứu Trung Ương'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Kim Liên', street: 'Tôn Thất Tùng', houseNumber: '1', landmark: 'ĐH Y Hà Nội'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Trung Tự', street: 'Phạm Ngọc Thạch', houseNumber: '102', landmark: 'Vincom Phạm Ngọc Thạch'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Nam Đồng', street: 'Xã Đàn', houseNumber: '215', landmark: 'Hồ Đắc Di'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Ô Chợ Dừa', street: 'Hoàng Cầu', houseNumber: '54', landmark: 'Hồ Hoàng Cầu'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Ô Chợ Dừa', street: 'Hào Nam', houseNumber: '38', landmark: 'Ga Metro Cát Linh'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Thổ Quan', street: 'Khâm Thiên', houseNumber: '125', landmark: 'Công viên Thống Nhất'),
  _RealHanoiLocation(district: 'Đống Đa', ward: 'Trung Liệt', street: 'Đặng Tiến Đông', houseNumber: '48', landmark: 'Hồ Đống Đa'),

  // ─── 3. THANH XUÂN (18 địa chỉ thật) ──────────────────────────────────────
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Trung', street: 'Nguyễn Trãi', houseNumber: '334', landmark: 'ĐH Khoa học Tự nhiên'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Trung', street: 'Nguyễn Trãi', houseNumber: '336', landmark: 'ĐH Khoa học Xã hội & Nhân văn'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thượng Đình', street: 'Nguyễn Trãi', houseNumber: '72', landmark: 'KĐT Royal City'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Hạ Đình', street: 'Khương Đình', houseNumber: '45', landmark: 'Cầu Khương Đình'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Trung', street: 'Vũ Trọng Phụng', houseNumber: '82', landmark: 'Tổ hợp Hapulico'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Trung', street: 'Nguyễn Tuân', houseNumber: '109', landmark: 'Ngã tư Lê Văn Lương'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Nhân Chính', street: 'Ngụy Như Kon Tum', houseNumber: '18', landmark: 'Công viên Thanh Xuân'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Nhân Chính', street: 'Lê Văn Lương', houseNumber: '65', landmark: 'KĐT Trung Hòa - Nhân Chính'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Nhân Chính', street: 'Hoàng Đạo Thúy', houseNumber: '120', landmark: 'Phố Hoàng Đạo Thúy'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Nhân Chính', street: 'Khuất Duy Tiến', houseNumber: '85', landmark: 'Công viên Thanh Xuân'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Khương Trung', street: 'Vương Thừa Vũ', houseNumber: '142', landmark: 'Ngã Tư Sở'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Khương Đình', street: 'Bùi Xương Trạch', houseNumber: '95', landmark: 'Hồ Đầm Hồng'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Khương Mai', street: 'Cù Chính Lan', houseNumber: '56', landmark: 'Phố Trường Chinh'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Khương Mai', street: 'Trường Chinh', houseNumber: '218', landmark: 'Bệnh viện Bạch Mai'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Nam', street: 'Triều Khúc', houseNumber: '54', landmark: 'ĐH Công nghệ Giao thông Vận tải'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Thanh Xuân Nam', street: 'Nguyễn Trãi', houseNumber: '490', landmark: 'Học viện Kỹ thuật Mật mã'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Phương Liệt', street: 'Định Công', houseNumber: '102', landmark: 'Cầu vượt Ngã Tư Vọng'),
  _RealHanoiLocation(district: 'Thanh Xuân', ward: 'Khương Mai', street: 'Hoàng Văn Thái', houseNumber: '88', landmark: 'Khu dân cư Khương Mai'),

  // ─── 4. HAI BÀ TRƯNG (18 địa chỉ thật) ────────────────────────────────────
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Bách Khoa', street: 'Đại Cồ Việt', houseNumber: '1', landmark: 'ĐH Bách Khoa Hà Nội'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Bách Khoa', street: 'Tạ Quang Bửu', houseNumber: '42', landmark: 'Sân vận động Bách Khoa'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Đồng Tâm', street: 'Giải Phóng', houseNumber: '207', landmark: 'ĐH Kinh tế Quốc dân'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Đồng Tâm', street: 'Giải Phóng', houseNumber: '55', landmark: 'ĐH Xây dựng Hà Nội'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Đồng Tâm', street: 'Trần Đại Nghĩa', houseNumber: '118', landmark: 'Ký túc xá Bách Khoa'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Bách Khoa', street: 'Lê Thanh Nghị', houseNumber: '75', landmark: 'Chợ Mơ'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Vĩnh Tuy', street: 'Minh Khai', houseNumber: '458', landmark: 'KĐT Times City'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Vĩnh Tuy', street: 'Lạc Trung', houseNumber: '29', landmark: 'Ngã tư Kim Ngưu - Lạc Trung'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Cầu Dền', street: 'Bạch Mai', houseNumber: '125', landmark: 'Ngã tư Bạch Mai - Minh Khai'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Thanh Nhàn', street: 'Thanh Nhàn', houseNumber: '88', landmark: 'Công viên Tuổi Trẻ'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Trương Định', street: 'Trương Định', houseNumber: '156', landmark: 'Chợ Mơ - Bạch Mai'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Thanh Lương', street: 'Kim Ngưu', houseNumber: '68', landmark: 'Bệnh viện Thanh Nhàn'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Lê Đại Hành', street: 'Bà Triệu', houseNumber: '191', landmark: 'Vincom Center Bà Triệu'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Ngô Thì Nhậm', street: 'Phố Huế', houseNumber: '52', landmark: 'Chợ Hôm - Đức Viên'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Phạm Đình Hổ', street: 'Lò Đúc', houseNumber: '74', landmark: 'Viện Vệ sinh Dịch tễ Trung Ương'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Bạch Đằng', street: 'Nguyễn Khoái', houseNumber: '35', landmark: 'Bệnh viện Trung Ương 108'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Quỳnh Mai', street: 'Quỳnh Mai', houseNumber: '62', landmark: 'Công viên Tuổi Trẻ'),
  _RealHanoiLocation(district: 'Hai Bà Trưng', ward: 'Trương Định', street: 'Đại La', houseNumber: '95', landmark: 'Ngã Tư Vọng'),

  // ─── 5. BA ĐÌNH (18 địa chỉ thật) ─────────────────────────────────────────
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Cống Vị', street: 'Liễu Giai', houseNumber: '54', landmark: 'Lotte Center Hà Nội'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Kim Mã', street: 'Kim Mã', houseNumber: '112', landmark: 'Công viên Thủ Lệ'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Ngọc Khánh', street: 'Nguyễn Chí Thanh', houseNumber: '25', landmark: 'Hồ Ngọc Khánh'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Cống Vị', street: 'Đào Tấn', houseNumber: '48', landmark: 'Công viên Thủ Lệ'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Ngọc Hà', street: 'Đội Cấn', houseNumber: '185', landmark: 'Bảo tàng Hồ Chí Minh'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Ngọc Hà', street: 'Hoàng Hoa Thám', houseNumber: '75', landmark: 'Công viên Bách Thảo'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Đội Cấn', street: 'Giang Văn Minh', houseNumber: '62', landmark: 'Quảng trường Ba Đình'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Thành Công', street: 'Thành Công', houseNumber: '38', landmark: 'Hồ Thành Công'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Thành Công', street: 'Láng Hạ', houseNumber: '96', landmark: 'Công viên Indira Gandhi'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Giảng Võ', street: 'Giảng Võ', houseNumber: '105', landmark: 'Hồ Giảng Võ'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Giảng Võ', street: 'Ngọc Khánh', houseNumber: '84', landmark: 'Đài Truyền hình Việt Nam'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Điện Biên', street: 'Nguyễn Thái Học', houseNumber: '128', landmark: 'Văn Miếu - Quốc Tử Giám'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Quán Thánh', street: 'Quán Thánh', houseNumber: '45', landmark: 'Hồ Trúc Bạch'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Quán Thánh', street: 'Phan Đình Phùng', houseNumber: '28', landmark: 'Hoàng Thành Thăng Long'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Phúc Xá', street: 'Phúc Xá', houseNumber: '76', landmark: 'Chợ Long Biên'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Vĩnh Phúc', street: 'Vĩnh Phúc', houseNumber: '65', landmark: 'Bệnh viện 354'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Vĩnh Phúc', street: 'Đường Bưởi', houseNumber: '92', landmark: 'Nút giao Bưởi - Hoàng Quốc Việt'),
  _RealHanoiLocation(district: 'Ba Đình', ward: 'Điện Biên', street: 'Trần Phú', houseNumber: '34', landmark: 'Cột cờ Hà Nội'),

  // ─── 6. NAM TỪ LIÊM (18 địa chỉ thật) ─────────────────────────────────────
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mỹ Đình 2', street: 'Lê Đức Thọ', houseNumber: '18', landmark: 'Sân vận động Quốc gia Mỹ Đình'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mỹ Đình 2', street: 'Nguyễn Hoàng', houseNumber: '62', landmark: 'Bến xe Mỹ Đình'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Cầu Diễn', street: 'Hàm Nghi', houseNumber: '125', landmark: 'KĐT Vinhomes Gardenia'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Cầu Diễn', street: 'Hồ Tùng Mậu', houseNumber: '36', landmark: 'Ga Metro Cầu Diễn'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mỹ Đình 2', street: 'Trần Bình', houseNumber: '88', landmark: 'Bệnh viện 19-8'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mỹ Đình 1', street: 'Đình Thôn', houseNumber: '52', landmark: 'KĐT The Manor'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mễ Trì', street: 'Mễ Trì', houseNumber: '45', landmark: 'Keangnam Landmark 72'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mễ Trì', street: 'Đỗ Đức Dục', houseNumber: '78', landmark: 'Trung tâm Hội nghị Quốc gia'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Trung Văn', street: 'Phùng Khoang', houseNumber: '112', landmark: 'ĐH Hà Nội'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Trung Văn', street: 'Tố Hữu', houseNumber: '64', landmark: 'KĐT Trung Văn'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Trung Văn', street: 'Lương Thế Vinh', houseNumber: '92', landmark: 'Chợ Phùng Khoang'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Phú Đô', street: 'Châu Văn Liêm', houseNumber: '38', landmark: 'Sân vận động Mỹ Đình'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Tây Mỗ', street: 'Đại lộ Thăng Long', houseNumber: '56', landmark: 'Vinhomes Smart City'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Xuân Phương', street: 'Xuân Phương', houseNumber: '75', landmark: 'ĐH Công nghệ Đông Á'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Phương Canh', street: 'Trịnh Văn Bô', houseNumber: '28', landmark: 'Cao đẳng FPT Polytechnic'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Đại Mỗ', street: 'Đại Mỗ', houseNumber: '44', landmark: 'Aeon Mall Hà Đông'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Mỹ Đình 2', street: 'Dương Khuê', houseNumber: '19', landmark: 'ĐH Thương Mại'),
  _RealHanoiLocation(district: 'Nam Từ Liêm', ward: 'Cầu Diễn', street: 'Nguyễn Cơ Thạch', houseNumber: '68', landmark: 'KĐT Mỹ Đình'),

  // ─── 7. BẮC TỪ LIÊM (17 địa chỉ thật) ─────────────────────────────────────
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Cổ Nhuế 1', street: 'Hoàng Quốc Việt', houseNumber: '235', landmark: 'ĐH Điện Lực'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Cổ Nhuế 1', street: 'Hoàng Quốc Việt', houseNumber: '236', landmark: 'Học viện Kỹ thuật Quân sự'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Cổ Nhuế 1', street: 'Trần Cung', houseNumber: '48', landmark: 'Bệnh viện E'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Đức Thắng', street: 'Phố Viên', houseNumber: '18', landmark: 'ĐH Mỏ - Địa chất'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Đức Thắng', street: 'Lê Văn Hiến', houseNumber: '58', landmark: 'Học viện Tài chính'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Minh Khai', street: 'Cầu Diễn', houseNumber: '298', landmark: 'ĐH Công nghiệp Hà Nội'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Tây Tựu', street: 'Tây Tựu', houseNumber: '125', landmark: 'Ga Metro Nhổn'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Minh Khai', street: 'Văn Tiến Dũng', houseNumber: '65', landmark: 'KĐT Goldmark City'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Xuân Đỉnh', street: 'Phạm Văn Đồng', houseNumber: '108', landmark: 'Công viên Hòa Bình'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Xuân Đỉnh', street: 'Xuân Đỉnh', houseNumber: '74', landmark: 'KĐT Ngoại Giao Đoàn'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Xuân Tảo', street: 'Xuân La', houseNumber: '82', landmark: 'KĐT Starlake Tây Hồ Tây'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Cổ Nhuế 2', street: 'Cổ Nhuế', houseNumber: '54', landmark: 'Mega Market Thăng Long'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Phúc Diễn', street: 'Kiều Mai', houseNumber: '92', landmark: 'Đường Cầu Diễn'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Phú Diễn', street: 'Phú Diễn', houseNumber: '45', landmark: 'ĐH Tài nguyên & Môi trường'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Thụy Phương', street: 'Thụy Phương', houseNumber: '38', landmark: 'Học viện Cảnh sát Nhân dân'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Đông Ngạc', street: 'Đông Ngạc', houseNumber: '64', landmark: 'Cầu Thăng Long'),
  _RealHanoiLocation(district: 'Bắc Từ Liêm', ward: 'Thượng Cát', street: 'Thượng Cát', houseNumber: '78', landmark: 'Khu Công nghệ Cao Sinh học'),

  // ─── 8. HOÀNG MAI (17 địa chỉ thật) ───────────────────────────────────────
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Giáp Bát', street: 'Giải Phóng', houseNumber: '785', landmark: 'Bến xe Giáp Bát'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Định Công', street: 'Định Công', houseNumber: '112', landmark: 'KĐT Định Công'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Tương Mai', street: 'Nguyễn An Ninh', houseNumber: '45', landmark: 'Ngã Tư Vọng'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Tân Mai', street: 'Trương Định', houseNumber: '88', landmark: 'Hồ Đền Lừ'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Tân Mai', street: 'Tân Mai', houseNumber: '65', landmark: 'Công viên Hồ Đền Lừ'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Vĩnh Hưng', street: 'Lĩnh Nam', houseNumber: '156', landmark: 'ĐH Kinh tế - Kỹ thuật Công nghiệp'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Vĩnh Hưng', street: 'Vĩnh Hưng', houseNumber: '215', landmark: 'ĐH Kinh doanh & Công nghệ Hà Nội'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Mai Động', street: 'Tam Trinh', houseNumber: '102', landmark: 'Cầu Mai Động'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Mai Động', street: 'Mai Động', houseNumber: '58', landmark: 'KĐT Times City'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Đại Kim', street: 'Kim Giang', houseNumber: '74', landmark: 'Cầu Dậu - Linh Đàm'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Đại Kim', street: 'Nguyễn Xiển', houseNumber: '42', landmark: 'KĐT Kim Văn - Kim Lũ'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Hoàng Liệt', street: 'Nguyễn Hữu Thọ', houseNumber: '28', landmark: 'Bán đảo Linh Đàm'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Hoàng Liệt', street: 'Ngọc Hồi', houseNumber: '142', landmark: 'Bến xe Nước Ngầm'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Thịnh Liệt', street: 'Thịnh Liệt', houseNumber: '64', landmark: 'Công viên Yên Sở'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Yên Sở', street: 'Yên Sở', houseNumber: '96', landmark: 'Công viên Yên Sở'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Lĩnh Nam', street: 'Nam Dư', houseNumber: '52', landmark: 'Cầu Thanh Trì'),
  _RealHanoiLocation(district: 'Hoàng Mai', ward: 'Hoàng Liệt', street: 'Bùi Huy Bích', houseNumber: '84', landmark: 'KĐT Pháp Vân - Tứ Hiệp'),

  // ─── 9. HÀ ĐÔNG (17 địa chỉ thật) ─────────────────────────────────────────
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Mộ Lao', street: 'Trần Phú', houseNumber: '102', landmark: 'ĐH Kiến trúc Hà Nội'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Mộ Lao', street: 'Trần Phú', houseNumber: '96', landmark: 'Học viện Bưu chính Viễn thông PTIT'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Mộ Lao', street: 'Nguyễn Văn Lộc', houseNumber: '28', landmark: 'Làng Việt Kiều Châu Âu'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Mộ Lao', street: 'Ao Sen', houseNumber: '75', landmark: 'ĐH Kiến trúc Hà Nội'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Văn Quán', street: 'Chiến Thắng', houseNumber: '54', landmark: 'Học viện Kỹ thuật Mật mã'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Phúc La', street: 'Phùng Hưng', houseNumber: '112', landmark: 'Học viện Quân Y'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Quang Trung', street: 'Quang Trung', houseNumber: '145', landmark: 'Chợ Hà Đông'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Vạn Phúc', street: 'Vạn Phúc', houseNumber: '68', landmark: 'Làng Lụa Vạn Phúc'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Vạn Phúc', street: 'Tố Hữu', houseNumber: '85', landmark: 'KĐT Dương Nội'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'La Khê', street: 'Lê Trọng Tấn', houseNumber: '42', landmark: 'KĐT ParkCity Hà Nội'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Văn Quán', street: 'Nguyễn Khuyến', houseNumber: '108', landmark: 'Hồ Văn Quán'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Hà Cầu', street: 'Tô Hiệu', houseNumber: '64', landmark: 'Mega Market Hà Đông'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Nguyễn Trãi', street: 'Bà Triệu', houseNumber: '92', landmark: 'Cầu Trắng Hà Đông'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Phúc La', street: 'Xa La', houseNumber: '56', landmark: 'Bệnh viện K Tân Triều'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Quang Trung', street: 'Trần Đăng Ninh', houseNumber: '118', landmark: 'Ga Metro Hà Đông'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Yên Nghĩa', street: 'Quốc lộ 6', houseNumber: '48', landmark: 'Bến xe Yên Nghĩa'),
  _RealHanoiLocation(district: 'Hà Đông', ward: 'Dương Nội', street: 'Lê Quang Đạo kéo dài', houseNumber: '74', landmark: 'Aeon Mall Hà Đông'),

  // ─── 10. TÂY HỒ (17 địa chỉ thật) ─────────────────────────────────────────
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Thụy Khuê', street: 'Thụy Khuê', houseNumber: '285', landmark: 'Công viên Bách Thảo'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Thụy Khuê', street: 'Hoàng Hoa Thám', houseNumber: '156', landmark: 'Hồ Tây'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Bưởi', street: 'Trích Sài', houseNumber: '68', landmark: 'Đường Ven Hồ Tây'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Bưởi', street: 'Lạc Long Quân', houseNumber: '112', landmark: 'Nút giao Bưởi'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Xuân La', street: 'Võ Chí Công', houseNumber: '84', landmark: 'Lotte Mall West Lake'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Xuân La', street: 'Xuân La', houseNumber: '52', landmark: 'Công viên Nước Hồ Tây'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Quảng An', street: 'Quảng An', houseNumber: '95', landmark: 'Phủ Tây Hồ'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Quảng An', street: 'Xuân Diệu', houseNumber: '38', landmark: 'Hồ Tây'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Quảng An', street: 'Tô Ngọc Vân', houseNumber: '64', landmark: 'Chợ Quảng An'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Yên Phụ', street: 'Nghi Tàm', houseNumber: '75', landmark: 'Chợ Hoa Quảng An'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Yên Phụ', street: 'Yên Phụ', houseNumber: '108', landmark: 'Đường Thanh Niên'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Nhật Tân', street: 'Nhật Chiêu', houseNumber: '46', landmark: 'Phố đi bộ Trịnh Công Sơn'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Phú Thượng', street: 'An Dương Vương', houseNumber: '82', landmark: 'Cầu Nhật Tân'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Nhật Tân', street: 'Lạc Long Quân', houseNumber: '518', landmark: 'KĐT Ciputra'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Tứ Liên', street: 'Tứ Liên', houseNumber: '58', landmark: 'Cụm vườn hoa Tứ Liên'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Tứ Liên', street: 'Âu Cơ', houseNumber: '42', landmark: 'Chợ Hoa Quảng Bá'),
  _RealHanoiLocation(district: 'Tây Hồ', ward: 'Xuân La', street: 'Vệ Hồ', houseNumber: '76', landmark: 'Vườn hoa Lạc Long Quân'),

  // ─── 11. LONG BIÊN (17 địa chỉ thật) ──────────────────────────────────────
  _RealHanoiLocation(district: 'Long Biên', ward: 'Bồ Đề', street: 'Nguyễn Văn Cừ', houseNumber: '142', landmark: 'Cầu Chương Dương'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Bồ Đề', street: 'Lâm Du', houseNumber: '68', landmark: 'Bệnh viện Đa khoa Tâm Anh'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Ngọc Lâm', street: 'Ngọc Lâm', houseNumber: '95', landmark: 'Chợ Ngọc Lâm'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Ngọc Lâm', street: 'Long Biên 1', houseNumber: '52', landmark: 'Cầu Long Biên'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Long Biên', street: 'Cổ Linh', houseNumber: '108', landmark: 'Aeon Mall Long Biên'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Long Biên', street: 'Tư Đình', houseNumber: '74', landmark: 'Cầu Vĩnh Tuy'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Ngọc Thụy', street: 'Ngọc Thụy', houseNumber: '115', landmark: 'Công viên Ngọc Thụy'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Đức Giang', street: 'Ngô Gia Tự', houseNumber: '64', landmark: 'Bệnh viện Đa khoa Đức Giang'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Sài Đồng', street: 'Nguyễn Văn Linh', houseNumber: '88', landmark: 'Big C Long Biên'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Sài Đồng', street: 'Sài Đồng', houseNumber: '45', landmark: 'KĐT Vinhomes Riverside'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Thạch Bàn', street: 'Thạch Bàn', houseNumber: '125', landmark: 'KĐT Hà Nội Garden City'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Cự Khối', street: 'Bát Khối', houseNumber: '56', landmark: 'Cầu Thanh Trì'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Phúc Đồng', street: 'Chu Huy Mân', houseNumber: '78', landmark: 'Vincom Plaza Long Biên'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Việt Hưng', street: 'Việt Hưng', houseNumber: '92', landmark: 'KĐT Việt Hưng'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Việt Hưng', street: 'Hoa Lâm', houseNumber: '48', landmark: 'Công viên Việt Hưng'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Giang Biên', street: 'Giang Biên', houseNumber: '62', landmark: 'KĐT Vinhomes Riverside'),
  _RealHanoiLocation(district: 'Long Biên', ward: 'Việt Hưng', street: 'Đoàn Khuê', houseNumber: '104', landmark: 'UBND Quận Long Biên'),

  // ─── 12. HOÀN KIẾM (17 địa chỉ thật) ──────────────────────────────────────
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Trần Hưng Đạo', street: 'Lý Thường Kiệt', houseNumber: '56', landmark: 'Ga Hà Nội'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Bài', street: 'Trần Hưng Đạo', houseNumber: '42', landmark: 'Bệnh viện Trung Ương 108'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Tràng Tiền', street: 'Hai Bà Trưng', houseNumber: '28', landmark: 'Nhà hát Lớn Hà Nội'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Bài', street: 'Hàng Bài', houseNumber: '64', landmark: 'Hồ Hoàn Kiếm'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Trống', street: 'Đinh Tiên Hoàng', houseNumber: '18', landmark: 'Hồ Gươm'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Bông', street: 'Hàng Bông', houseNumber: '35', landmark: 'Phố Cổ Hà Nội'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Gai', street: 'Hàng Gai', houseNumber: '48', landmark: 'Quảng trường Đông Kinh Nghĩa Thục'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Bạc', street: 'Hàng Bạc', houseNumber: '72', landmark: 'Phố đi bộ Hoàn Kiếm'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Mã', street: 'Hàng Mã', houseNumber: '85', landmark: 'Chợ Đồng Xuân'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Đồng Xuân', street: 'Đồng Xuân', houseNumber: '54', landmark: 'Chợ Đồng Xuân'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Phan Chu Trinh', street: 'Phan Chu Trinh', houseNumber: '92', landmark: 'ĐH Dược Hà Nội'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Phan Chu Trinh', street: 'Lê Thánh Tông', houseNumber: '19', landmark: 'ĐH Khoa học Tự nhiên - Cơ sở Lê Thánh Tông'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Lý Thái Tổ', street: 'Trần Quang Khải', houseNumber: '76', landmark: 'Bảo tàng Lịch sử Quốc gia'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Trần Hưng Đạo', street: 'Quang Trung', houseNumber: '45', landmark: 'Hồ Thiền Quang'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Hàng Trống', street: 'Phủ Doãn', houseNumber: '38', landmark: 'Bệnh viện Việt Đức'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Cửa Nam', street: 'Cửa Nam', houseNumber: '62', landmark: 'Cột cờ Hà Nội'),
  _RealHanoiLocation(district: 'Hoàn Kiếm', ward: 'Chương Dương', street: 'Chương Dương Độ', houseNumber: '88', landmark: 'Cầu Chương Dương'),
];

const List<String> _verifiedRoomPhotos = [
  'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1554995207-c18c203602cb?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600210491892-03d54c0aaf87?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600607687644-c7171b42498f?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600566752355-35792bedcfea?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1560185008-b033106af5c3?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1560185127-6ed189bf02f4?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1615874694520-474822394e73?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1616046229478-9901c5536a45?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1617806118233-18e1de247200?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1567496898669-ee935f5f647a?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1507652313519-d4e9174996dd?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1544457070-4cd773b4d71e?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1615873968403-89e068629265?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1560185007-cde436f6a4d0?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1560448075-bb485b067938?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600573472591-ee6b68d14c68?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600585152220-90363fe7e115?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1000&q=80',
  'https://images.unsplash.com/photo-1615874959474-d609969a20ed?auto=format&fit=crop&w=1000&q=80',
];

const List<({
  String roomType,
  double basePrice,
  double baseArea,
  List<String> amenities,
  List<String> highlights,
})> _roomTemplates = [
  (
    roomType: 'Phòng khép kín',
    basePrice: 3200000.0,
    baseArea: 22.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Chỗ để xe', 'Wifi tốc độ cao', 'Giờ giấc tự do', 'Khóa vân tay'],
    highlights: [
      'Phòng khép kín sạch đẹp, cửa sổ lớn đón ánh sáng',
      'Phòng trọ mới sơn sửa thoáng mát, giờ giấc tự do',
    ],
  ),
  (
    roomType: 'Chung cư mini',
    basePrice: 4400000.0,
    baseArea: 28.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Thang máy', 'Tủ lạnh', 'Khóa vân tay', 'Không chung chủ', 'Ban công'],
    highlights: [
      'Chung cư mini mới tinh, thang máy và camera 24/7',
      'Căn hộ mini có ban công rộng, khóa vân tay an toàn',
    ],
  ),
  (
    roomType: 'Studio',
    basePrice: 5200000.0,
    baseArea: 32.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Thang máy', 'Tủ lạnh', 'Bếp riêng', 'Giường nệm', 'Wifi tốc độ cao'],
    highlights: [
      'Studio full đồ nội thất hiện đại, vào ở ngay',
      'Phòng Studio thiết kế trẻ trung, tách bếp tiện nghi',
    ],
  ),
  (
    roomType: 'Gác lửng',
    basePrice: 3600000.0,
    baseArea: 25.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Gác lửng', 'Máy giặt', 'Bếp riêng', 'Chỗ để xe', 'Camera an ninh'],
    highlights: [
      'Phòng có gác lửng rộng rãi, tách biệt khu bếp',
      'Phòng trọ gác xép cao thoáng, đầy đủ máy giặt & điều hòa',
    ],
  ),
  (
    roomType: 'Căn hộ dịch vụ',
    basePrice: 6500000.0,
    baseArea: 42.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Thang máy', 'Tủ lạnh', 'Máy giặt', 'Ban công', 'Bếp riêng', 'Khóa vân tay'],
    highlights: [
      'Căn hộ dịch vụ ban công thoáng mát, dọn vệ sinh định kỳ',
      'Căn hộ dịch vụ 1 phòng ngủ sang trọng, nội thất đồng bộ',
    ],
  ),
  (
    roomType: 'Ký túc xá cao cấp',
    basePrice: 1850000.0,
    baseArea: 30.0,
    amenities: ['Điều hòa', 'Nóng lạnh', 'Chỗ để xe', 'Wifi tốc độ cao', 'Không chung chủ', 'Giờ giấc tự do'],
    highlights: [
      'Giường hộp ký túc xá cao cấp riêng tư, bao tiện ích cơ bản',
      'Ký túc xá sinh viên hiện đại, có rèm che và tủ đồ riêng',
    ],
  ),
];

List<Room> _buildRealMockRooms() {
  final now = DateTime.now();
  final total = _realHanoiLocations.length;
  final photoCount = _verifiedRoomPhotos.length;

  return List<Room>.generate(total, (i) {
    final loc = _realHanoiLocations[i];
    final tpl = _roomTemplates[i % _roomTemplates.length];

    // Hoán vị tuyến tính gcd(17, 210) == 1 giúp 41 thẻ đầu trang có 41 ảnh bìa khác nhau hoàn toàn,
    // đồng thời xen kẽ tự nhiên đủ 12 quận và 6 loại phòng ngay trên trang chủ.
    final displayRank = (i * 17) % total;
    final createdAt = now.subtract(Duration(minutes: displayRank * 95 + 45));
    final expiredAt = createdAt.add(const Duration(days: 10));

    final coverIndex = displayRank % photoCount;
    final roomImages = [
      _verifiedRoomPhotos[coverIndex],
      _verifiedRoomPhotos[(coverIndex + 13) % photoCount],
      _verifiedRoomPhotos[(coverIndex + 27) % photoCount],
    ];

    // Điều chỉnh giá linh hoạt ±300k theo vị trí để đảm bảo dải giá phong phú ở mọi quận
    final priceDelta = ((i % 4) - 1) * 150000.0;
    final computedPrice = (tpl.basePrice + priceDelta).clamp(1600000.0, 9500000.0);
    final computedArea = tpl.baseArea + (i % 3) * 2.0;

    final status = (i % 25 == 24) ? 'rented' : 'available';
    final ownerNum = ((i % 15) + 1).toString().padLeft(3, '0');
    final roomId = 'room_${(i + 1).toString().padLeft(3, '0')}';
    final highlight = tpl.highlights[(i ~/ _roomTemplates.length) % tpl.highlights.length];

    return Room(
      roomId: roomId,
      ownerId: 'owner_$ownerNum',
      title: '$highlight gần ${loc.landmark}',
      description:
          'Phòng nằm tại địa chỉ ${loc.fullAddress}, ngay gần ${loc.landmark}. '
          'Khu vực dân trí cao, đường rộng thoáng, thuận tiện đi học và đi làm quanh quận ${loc.district}. '
          'Trang bị đầy đủ ${tpl.amenities.join(", ")}. Hợp đồng rõ ràng, an ninh đảm bảo 24/7.',
      price: computedPrice,
      area: computedArea,
      address: loc.fullAddress,
      district: loc.district,
      ward: loc.ward,
      street: loc.street,
      deposit: computedPrice,
      electricityPrice: (i % 2 == 0) ? 3800.0 : 3500.0,
      waterPrice: (i % 3 == 0) ? 30000.0 : 25000.0,
      averageRating: 0.0,
      totalReviews: 0,
      images: roomImages,
      amenities: tpl.amenities,
      roomType: tpl.roomType,
      status: status,
      vipType: 'normal',
      packageType: 'normal',
      priority: 0,
      packageStartAt: null,
      packageExpiresAt: null,
      createdAt: createdAt,
      expiredAt: expiredAt,
    );
  });
}

final List<Room> additionalMockRooms = _buildRealMockRooms();

final List<Room> mockRooms = additionalMockRooms;
