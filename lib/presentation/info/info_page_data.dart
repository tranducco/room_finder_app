import 'package:flutter/material.dart';

enum InfoPageType {
  about,
  regulations,
  privacy,
  dispute,
  terms,
  downloadApp,
}

class InfoSection {
  final String heading;
  final String body;
  final List<String> bullets;

  const InfoSection({
    required this.heading,
    this.body = '',
    this.bullets = const [],
  });
}

class InfoPageContent {
  final InfoPageType type;
  final String route;
  final String navTitle;
  final String pageTitle;
  final String subtitle;
  final String effectiveDate;
  final IconData icon;
  final List<InfoSection> sections;

  const InfoPageContent({
    required this.type,
    required this.route,
    required this.navTitle,
    required this.pageTitle,
    required this.subtitle,
    required this.effectiveDate,
    required this.icon,
    required this.sections,
  });
}

const List<InfoPageContent> kTroTotInfoPages = [
  InfoPageContent(
    type: InfoPageType.about,
    route: '/info/about',
    navTitle: 'Về chúng tôi',
    pageTitle: 'Về nền tảng Trọ Tốt',
    subtitle:
        'Nền tảng kết nối người thuê và chủ trọ tại 15 tỉnh/thành phố trên toàn quốc với Trợ lý AI tìm phòng thông minh, bản đồ trực quan và chat 1-1 theo thời gian thực.',
    effectiveDate: 'Phiên bản đồ án 2026 • Đại học Thủy lợi',
    icon: Icons.apartment_rounded,
    sections: [
      InfoSection(
        heading: '1. Sứ mệnh & Câu chuyện phát triển',
        body:
            'Trọ Tốt được xây dựng từ bài toán thực tế của sinh viên và người đi làm tại các đô thị lớn trên toàn quốc: mất nhiều ngày đi xem phòng nhưng gặp tin ảo, giá điện nước mập mờ hoặc tin đã cho thuê chưa gỡ. Hệ thống tập trung minh bạch hóa thông tin giá thuê, tiền cọc, chi phí sinh hoạt và cung cấp kênh liên hệ trực tiếp với chủ trọ.',
      ),
      InfoSection(
        heading: '2. Công nghệ cốt lõi đang vận hành',
        bullets: [
          'Tìm kiếm & Lọc đa tiêu chí theo Tỉnh/Thành phố – Quận/Huyện – Phường/Xã tại 15 tỉnh thành trên toàn quốc cùng khu vực các trường Đại học lớn.',
          'Trợ lý AI Trọ Tốt thông minh: phân tích nhu cầu ngân sách/khu vực và gợi ý đúng tin đăng còn trống trực tiếp từ hệ thống dữ liệu thật, hạn chế tối đa thông tin sai lệch.',
          'Bản đồ Google Maps trực quan ngay trên từng phòng trọ kèm nút mở chỉ đường nhanh chóng.',
          'Chat trực tiếp 1-1 thời gian thực giữa Người thuê và Chủ trọ cùng hệ thống Đặt lịch xem phòng và Đánh giá công khai.',
          'Kiểm duyệt 2 lớp: trang Quản trị 7 phân hệ kết hợp cơ chế tự động tạm ẩn tin khi nhận đủ 5 báo cáo vi phạm từ người dùng khác nhau.',
        ],
      ),
      InfoSection(
        heading: '3. Thông tin đơn vị phát triển',
        bullets: [
          'Đơn vị học thuật: Khoa Công nghệ Thông tin – Trường Đại học Thủy lợi.',
          'Địa chỉ học thuật: 175 Tây Sơn, Đống Đa, Hà Nội.',
          'Email hỗ trợ: trotot@gmail.com (dự án Đồ án tốt nghiệp phục vụ học tập & trình diễn).',
        ],
      ),
    ],
  ),
  InfoPageContent(
    type: InfoPageType.regulations,
    route: '/info/regulations',
    navTitle: 'Quy chế hoạt động',
    pageTitle: 'Quy chế hoạt động sàn giao dịch Trọ Tốt',
    subtitle:
        'Quy định minh bạch về đăng tin, kiểm duyệt nội dung, gắn nhãn trạng thái phòng và sử dụng gói quảng bá VIP trên hệ thống.',
    effectiveDate: 'Cập nhật lần cuối: 01/12/2026',
    icon: Icons.gavel_rounded,
    sections: [
      InfoSection(
        heading: '1. Quy trình kiểm duyệt & hiển thị tin đăng',
        body:
            'Mọi tin đăng mới của chủ nhà đều khởi tạo ở trạng thái "Chờ duyệt" (pending_approval) và chỉ hiển thị công khai sau khi Quản trị viên xác nhận nội dung hợp lệ.',
        bullets: [
          'Tiêu đề và mô tả phải phản ánh đúng diện tích, giá thuê hàng tháng, tiền cọc, giá điện/nước và địa chỉ chính xác.',
          'Hình ảnh phải là ảnh chụp thực tế căn phòng; nghiêm cấm sử dụng ảnh sai lệch, chèn số điện thoại nhạy cảm hoặc nội dung vi phạm pháp luật.',
          'Chủ trọ có trách nhiệm chuyển trạng thái sang "Đã cho thuê" hoặc "Tạm ẩn" ngay khi phòng có người ở.',
        ],
      ),
      InfoSection(
        heading: '2. Cơ chế tự động ẩn tin vi phạm (Auto-moderation)',
        body:
            'Khi người dùng phát hiện tin có dấu hiệu sai giá, hết phòng nhưng không cập nhật hoặc lừa đảo tiền cọc, tính năng Báo cáo vi phạm cho phép gửi phản ánh trực tiếp tới Ban quản trị.',
        bullets: [
          'Tin đăng nhận từ 5 báo cáo vi phạm trở lên sẽ được hệ thống tự động chuyển về trạng thái tạm ẩn để bảo vệ người thuê cho tới khi Admin rà soát lại.',
          'Tài khoản cố tình spam hoặc đăng tin lừa đảo sẽ bị khóa quyền hoạt động vĩnh viễn.',
        ],
      ),
      InfoSection(
        heading: '3. Chính sách Gói đẩy tin VIP & Thanh toán MoMo',
        body:
            'Trọ Tốt cung cấp 3 gói quảng bá giúp tin đăng tăng mức ưu tiên hiển thị trên trang chủ. Toàn bộ giao dịch thanh toán được xác thực chữ ký HMAC-SHA256 và đối soát trạng thái tự động từ máy chủ MoMo:',
      ),
    ],
  ),
  InfoPageContent(
    type: InfoPageType.privacy,
    route: '/info/privacy',
    navTitle: 'Chính sách bảo mật',
    pageTitle: 'Chính sách bảo vệ dữ liệu cá nhân',
    subtitle:
        'Cam kết thu thập, lưu trữ và bảo vệ thông tin tài khoản, lịch sử trò chuyện và giao dịch thanh toán theo Nghị định 13/2023/NĐ-CP.',
    effectiveDate: 'Hiệu lực từ: 01/12/2026',
    icon: Icons.verified_user_outlined,
    sections: [
      InfoSection(
        heading: '1. Dữ liệu hệ thống thu thập',
        bullets: [
          'Thông tin định danh tài khoản: họ tên, địa chỉ email, số điện thoại liên hệ và ảnh đại diện do người dùng cung cấp khi đăng ký/cập nhật hồ sơ.',
          'Dữ liệu nghiệp vụ: tin đăng phòng trọ, danh sách yêu thích, lịch hẹn xem phòng, đánh giá phòng, tin nhắn trao đổi trực tiếp 1-1 và lịch sử truy vấn Trợ lý AI.',
          'Dữ liệu thanh toán VIP: mã đơn hàng (orderId), mã giao dịch MoMo (transId), thời điểm kích hoạt và hết hạn gói — hệ thống KHÔNG lưu mật khẩu ví MoMo hoặc số thẻ ngân hàng của bạn.',
        ],
      ),
      InfoSection(
        heading: '2. Cơ chế bảo vệ & Phân quyền truy cập (Firestore Rules)',
        bullets: [
          'Mật khẩu đăng nhập được mã hóa và quản lý hoàn toàn bởi Firebase Authentication.',
          'Mỗi cuộc hội thoại Chat 1-1 (direct_chats) chỉ cho phép đúng 2 người tham gia trong danh sách participants (người thuê và chủ trọ) hoặc Quản trị viên đọc và gửi tin nhắn.',
          'Các khóa bí mật API (GEMINI_API_KEY, khóa MoMo) được tách hoàn toàn về Backend Server và collection bảo mật, chặn đọc tuyệt đối từ trình duyệt/ứng dụng.',
        ],
      ),
      InfoSection(
        heading: '3. Quyền kiểm soát dữ liệu của người dùng',
        body:
            'Người dùng có quyền xem, chỉnh sửa hồ sơ cá nhân, ẩn hoặc xóa bài đăng của mình bất kỳ lúc nào. Mọi yêu cầu hỗ trợ trích xuất hoặc xóa vĩnh viễn dữ liệu tài khoản xin gửi về email trotot@gmail.com để được xử lý trong vòng 48 giờ làm việc.',
      ),
    ],
  ),
  InfoPageContent(
    type: InfoPageType.dispute,
    route: '/info/dispute',
    navTitle: 'Giải quyết tranh chấp',
    pageTitle: 'Quy trình tiếp nhận & Giải quyết tranh chấp',
    subtitle:
        'Hướng dẫn phòng tránh lừa đảo cọc trọ và quy trình 4 bước xử lý khiếu nại giữa Người thuê – Chủ trọ – Hệ thống thanh toán.',
    effectiveDate: 'Hỗ trợ 08:00 – 22:00 hàng ngày',
    icon: Icons.support_agent_rounded,
    sections: [
      InfoSection(
        heading: '1. Quy trình giải quyết khiếu nại (4 bước)',
        bullets: [
          'Bước 1 — Tiếp nhận phản ánh: Người dùng bấm nút "Báo cáo" ngay trên trang chi tiết phòng hoặc gửi yêu cầu qua biểu mẫu hỗ trợ bên dưới (kèm mã tin/mã đơn hàng và bằng chứng chụp màn hình).',
          'Bước 2 — Tạm khóa hiển thị: Trong vòng 2 giờ (hoặc tự động ngay khi đủ 5 báo cáo), hệ thống rà soát và tạm ẩn tin đăng có dấu hiệu sai phạm.',
          'Bước 3 — Đối soát 3 bên: Ban quản trị liên hệ với người thuê, chủ trọ qua Chat/SĐT/Email hoặc đối soát mã giao dịch MoMo trên hệ thống đối với các khiếu nại gói VIP.',
          'Bước 4 — Kết luận & Khắc phục: Gỡ tin vĩnh viễn, khóa tài khoản vi phạm hoặc kích hoạt bù thời hạn gói VIP nếu lỗi thuộc về hạ tầng hệ thống.',
        ],
      ),
      InfoSection(
        heading: '2. Thời hạn xử lý cam kết',
        bullets: [
          'Sự cố thanh toán gói VIP (đã trừ tiền MoMo nhưng chưa kích hoạt gói): xử lý đối soát lại ngay qua nút "Kiểm tra lại" hoặc hoàn tất trong vòng 24 giờ.',
          'Phản ánh tin giả mạo, sai giá hoặc dấu hiệu lừa đảo: xác minh và phản hồi trong 2–12 giờ làm việc.',
        ],
      ),
    ],
  ),
  InfoPageContent(
    type: InfoPageType.terms,
    route: '/info/terms',
    navTitle: 'Điều khoản sử dụng',
    pageTitle: 'Điều khoản sử dụng dịch vụ Trọ Tốt',
    subtitle:
        'Quyền, nghĩa vụ và các hành vi bị nghiêm cấm khi sử dụng nền tảng tìm kiếm và đăng tin cho thuê phòng trọ Trọ Tốt.',
    effectiveDate: 'Phiên bản hiệu lực: 01/12/2026',
    icon: Icons.description_outlined,
    sections: [
      InfoSection(
        heading: '1. Chấp thuận điều khoản & Vai trò nền tảng',
        body:
            'Khi truy cập ở chế độ Khách (Guest) hoặc đăng ký tài khoản trên Trọ Tốt, bạn đồng ý tuân thủ các quy định dưới đây. Trọ Tốt đóng vai trò nền tảng công nghệ kết nối thông tin giữa Người tìm phòng và Chủ trọ, không trực tiếp đứng ra ký hợp đồng thuê nhà hay thu tiền cọc thuê phòng thay chủ nhà.',
      ),
      InfoSection(
        heading: '2. Hành vi bị nghiêm cấm',
        bullets: [
          'Đăng tin trùng lặp hàng loạt, đăng giá "câu view" thấp hơn thực tế hoặc dùng ảnh không đúng với căn phòng cho thuê.',
          'Thu tiền giữ chỗ/đặt cọc qua tin nhắn khi chưa cho khách xem phòng hoặc cung cấp giấy tờ chứng minh quyền cho thuê.',
          'Lợi dụng Trợ lý AI để spam yêu cầu tự động vượt hạn mức (50 lượt/ngày/tài khoản) hoặc cố tình khai thác lỗ hổng hệ thống.',
          'Xúc phạm, quấy rối hoặc phát tán mã độc qua hộp thư Chat 1-1.',
        ],
      ),
      InfoSection(
        heading: '3. Miễn trừ & Giới hạn trách nhiệm',
        body:
            'Trọ Tốt nỗ lực kiểm duyệt thông tin và đối soát thanh toán gói quảng bá chính xác; tuy nhiên, người thuê cần trực tiếp kiểm tra tình trạng phòng, đồng hồ điện nước và đọc kỹ hợp đồng dân sự trước khi đặt cọc. Trọ Tốt không chịu trách nhiệm đối với các thỏa thuận tiền mặt phát sinh ngoài hệ thống.',
      ),
    ],
  ),
  InfoPageContent(
    type: InfoPageType.downloadApp,
    route: '/info/download-app',
    navTitle: 'Tải ứng dụng',
    pageTitle: 'Tải ứng dụng Trọ Tốt cho di động & máy tính',
    subtitle:
        'Trải nghiệm tìm phòng nhanh chóng trên Android APK, cài đặt Web App (PWA) trực tiếp trên Chrome/Safari mà không cần qua kho ứng dụng.',
    effectiveDate: 'Bản phát hành mới nhất: v1.0.0',
    icon: Icons.install_mobile_rounded,
    sections: [
      InfoSection(
        heading: 'Hướng dẫn sử dụng đa nền tảng',
        body:
            'Toàn bộ tài khoản, tin đăng đã lưu, lịch hẹn xem phòng và hộp thư Chat 1-1 đều đồng bộ thời gian thực giữa bản Web (phongtro-ai.web.app) và ứng dụng Android.',
      ),
    ],
  ),
];

InfoPageContent getInfoPageContent(InfoPageType type) {
  return kTroTotInfoPages.firstWhere(
    (p) => p.type == type,
    orElse: () => kTroTotInfoPages.first,
  );
}
