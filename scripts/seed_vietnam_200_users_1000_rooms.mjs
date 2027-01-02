#!/usr/bin/env node
/**
 * Script tạo 200 user mới (Firebase Auth + Firestore users) theo cấu trúc CSV cũ
 * và tạo 1.000 phòng tin thường (5 phòng/user) trải dài toàn Việt Nam
 * (TP. Hồ Chí Minh, Huế, Nghệ An, Đà Nẵng, Hải Phòng, Cần Thơ, Bình Dương, ...).
 *
 * Cách chạy:
 *   node scripts/seed_vietnam_200_users_1000_rooms.mjs
 */

import fs from "fs";
import path from "path";
import process from "process";
import { createRequire } from "module";

const require = createRequire(import.meta.url);
let admin;
try {
  admin = require("../functions/node_modules/firebase-admin");
} catch {
  admin = require("firebase-admin");
}

const DEFAULT_CRED_PATH =
  "C:\\Users\\trand\\Downloads\\phongtro-ai-firebase-adminsdk-fbsvc-4a5e06eecc.json";
const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS || DEFAULT_CRED_PATH;

if (!fs.existsSync(credPath)) {
  console.error(`[ERROR] Không tìm thấy file credential tại: ${credPath}`);
  process.exit(1);
}

const serviceAccount = JSON.parse(fs.readFileSync(credPath, "utf8"));

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
}

const auth = admin.auth();
const db = admin.firestore();

// 25+ ảnh phòng nội thất chất lượng cao, tỉ lệ ngang 1200x800 (3:2) vừa khung chi tiết phòng
const ROOM_PHOTOS_WIDE = [
  "https://images.unsplash.com/photo-1615874694520-474822394e73?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1616046229478-9901c5536a45?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1617806118233-18e1de247200?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1556911220-e15b29be8c8f?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1567496898669-ee935f5f647a?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1507652313519-d4e9174996dd?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1544457070-4cd773b4d71e?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1615873968403-89e068629265?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1560185007-cde436f6a4d0?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1560448075-bb485b067938?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1578683010236-d716f9a3f461?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1600573472591-ee6b68d14c68?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1600585152220-90363fe7e115?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&h=800&q=80",
  "https://images.unsplash.com/photo-1615874959474-d609969a20ed?auto=format&fit=crop&w=1200&h=800&q=80",
];

// Danh sách địa điểm có thật trên Google Maps tại nhiều tỉnh thành Việt Nam
const VIETNAM_LOCATIONS = [
  // TP. Hồ Chí Minh
  { province: "TP. Hồ Chí Minh", district: "Quận 1", ward: "Đa Kao", street: "Nguyễn Đình Chiểu", landmark: "Công viên Lê Văn Tám" },
  { province: "TP. Hồ Chí Minh", district: "Quận 3", ward: "Võ Thị Sáu", street: "Nam Kỳ Khởi Nghĩa", landmark: "Chợ Tân Định" },
  { province: "TP. Hồ Chí Minh", district: "Quận 7", ward: "Tân Phong", street: "Nguyễn Thị Thập", landmark: "ĐH Tôn Đức Thắng" },
  { province: "TP. Hồ Chí Minh", district: "Quận 7", ward: "Tân Hưng", street: "Lê Văn Lương", landmark: "Lotte Mart Quận 7" },
  { province: "TP. Hồ Chí Minh", district: "Bình Thạnh", ward: "Phường 25", street: "Điện Biên Phủ", landmark: "ĐH HUTECH" },
  { province: "TP. Hồ Chí Minh", district: "Bình Thạnh", ward: "Phường 19", street: "Nguyễn Hữu Cảnh", landmark: "Landmark 81" },
  { province: "TP. Hồ Chí Minh", district: "Gò Vấp", ward: "Phường 5", street: "Nguyễn Thái Sơn", landmark: "ĐH Công Nghiệp TP.HCM" },
  { province: "TP. Hồ Chí Minh", district: "Tân Bình", ward: "Phường 12", street: "Cộng Hòa", landmark: "Etown Cộng Hòa" },
  { province: "TP. Hồ Chí Minh", district: "Phú Nhuận", ward: "Phường 9", street: "Phan Xích Long", landmark: "Khu Phan Xích Long" },
  { province: "TP. Hồ Chí Minh", district: "TP. Thủ Đức", ward: "Linh Trung", street: "Võ Văn Ngân", landmark: "ĐH Sư Phạm Kỹ Thuật" },
  { province: "TP. Hồ Chí Minh", district: "Quận 10", ward: "Phường 14", street: "Lý Thường Kiệt", landmark: "ĐH Bách Khoa TP.HCM" },

  // Đà Nẵng
  { province: "Đà Nẵng", district: "Hải Châu", ward: "Thạch Thang", street: "Lê Duẩn", landmark: "Cầu Sông Hàn" },
  { province: "Đà Nẵng", district: "Hải Châu", ward: "Hải Châu 1", street: "Nguyễn Văn Linh", landmark: "Cầu Rồng" },
  { province: "Đà Nẵng", district: "Sơn Trà", ward: "An Hải Bắc", street: "Ngô Quyền", landmark: "Vincom Đà Nẵng" },
  { province: "Đà Nẵng", district: "Sơn Trà", ward: "Phước Mỹ", street: "Võ Nguyên Giáp", landmark: "Bãi biển Mỹ Khê" },
  { province: "Đà Nẵng", district: "Ngũ Hành Sơn", ward: "Mỹ An", street: "Ngũ Hành Sơn", landmark: "ĐH Kinh Tế Đà Nẵng" },
  { province: "Đà Nẵng", district: "Liên Chiểu", ward: "Hòa Khánh Bắc", street: "Nguyễn Lương Bằng", landmark: "ĐH Bách Khoa Đà Nẵng" },
  { province: "Đà Nẵng", district: "Thanh Khê", ward: "Xuân Hà", street: "Điện Biên Phủ", landmark: "Công viên 29/3" },

  // Thừa Thiên Huế
  { province: "Thừa Thiên Huế", district: "TP. Huế", ward: "Phú Hội", street: "Hùng Vương", landmark: "Vincom Plaza Huế" },
  { province: "Thừa Thiên Huế", district: "TP. Huế", ward: "Vĩnh Ninh", street: "Lê Lợi", landmark: "ĐH Sư Phạm Huế" },
  { province: "Thừa Thiên Huế", district: "TP. Huế", ward: "Phú Nhuận", street: "Nguyễn Huệ", landmark: "ĐH Khoa Học Huế" },
  { province: "Thừa Thiên Huế", district: "TP. Huế", ward: "Xuân Phú", street: "Tố Hữu", landmark: "KĐT An Cựu City" },
  { province: "Thừa Thiên Huế", district: "TP. Huế", ward: "An Đông", street: "An Dương Vương", landmark: "Bến xe phía Nam Huế" },
  { province: "Thừa Thiên Huế", district: "Hương Thủy", ward: "Thủy Dương", street: "Quốc lộ 1A", landmark: "ĐH Ngoại Ngữ Huế" },

  // Nghệ An
  { province: "Nghệ An", district: "TP. Vinh", ward: "Bến Thủy", street: "Lê Duẩn", landmark: "ĐH Vinh" },
  { province: "Nghệ An", district: "TP. Vinh", ward: "Trường Thi", street: "An Dương Vương", landmark: "Quảng trường Hồ Chí Minh" },
  { province: "Nghệ An", district: "TP. Vinh", ward: "Lê Lợi", street: "Quang Trung", landmark: "Ga Vinh" },
  { province: "Nghệ An", district: "TP. Vinh", ward: "Hưng Bình", street: "Nguyễn Văn Cừ", landmark: "Trung tâm TP. Vinh" },
  { province: "Nghệ An", district: "TP. Vinh", ward: "Hà Huy Tập", street: "Hà Huy Tập", landmark: "ĐH Kinh tế Nghệ An" },
  { province: "Nghệ An", district: "TX. Cửa Lò", ward: "Nghi Hương", street: "Bình Minh", landmark: "Biển Cửa Lò" },

  // Hải Phòng
  { province: "Hải Phòng", district: "Ngô Quyền", ward: "Lạch Tray", street: "Lạch Tray", landmark: "ĐH Hàng Hải Việt Nam" },
  { province: "Hải Phòng", district: "Lê Chân", ward: "Kênh Dương", street: "Võ Nguyên Giáp", landmark: "Aeon Mall Hải Phòng" },
  { province: "Hải Phòng", district: "Hồng Bàng", ward: "Hoàng Văn Thụ", street: "Điện Biên Phủ", landmark: "Nhà hát lớn Hải Phòng" },
  { province: "Hải Phòng", district: "Hải An", ward: "Đằng Hải", street: "Lê Hồng Phong", landmark: "Sân bay Cát Bi" },

  // Cần Thơ
  { province: "Cần Thơ", district: "Ninh Kiều", ward: "Xuân Khánh", street: "3 Tháng 2", landmark: "ĐH Cần Thơ" },
  { province: "Cần Thơ", district: "Ninh Kiều", ward: "An Khánh", street: "Nguyễn Văn Cừ", landmark: "ĐH Y Dược Cần Thơ" },
  { province: "Cần Thơ", district: "Ninh Kiều", ward: "Cái Khế", street: "Trần Phú", landmark: "Bến Ninh Kiều" },
  { province: "Cần Thơ", district: "Cái Răng", ward: "Hưng Phú", street: "Quang Trung", landmark: "Cầu Cần Thơ" },

  // Bình Dương
  { province: "Bình Dương", district: "Thủ Dầu Một", ward: "Phú Hòa", street: "Trần Văn Ơn", landmark: "ĐH Thủ Dầu Một" },
  { province: "Bình Dương", district: "Dĩ An", ward: "Đông Hòa", street: "Quốc lộ 1K", landmark: "Làng Đại học Thủ Đức" },
  { province: "Bình Dương", district: "Thuận An", ward: "Thuận Giao", street: "Đại lộ Bình Dương", landmark: "Aeon Mall Bình Dương" },

  // Đồng Nai
  { province: "Đồng Nai", district: "Biên Hòa", ward: "Tân Hiệp", street: "Phạm Văn Thuận", landmark: "Vincom Biên Hòa" },
  { province: "Đồng Nai", district: "Biên Hòa", ward: "Bửu Long", street: "Huỳnh Văn Nghệ", landmark: "ĐH Lạc Hồng" },

  // Khánh Hòa
  { province: "Khánh Hòa", district: "Nha Trang", ward: "Vĩnh Hải", street: "Nguyễn Đình Chiểu", landmark: "ĐH Nha Trang" },
  { province: "Khánh Hòa", district: "Nha Trang", ward: "Lộc Thọ", street: "Trần Phú", landmark: "Quảng trường 2/4" },

  // Lâm Đồng
  { province: "Lâm Đồng", district: "Đà Lạt", ward: "Phường 8", street: "Phù Đổng Thiên Vương", landmark: "ĐH Đà Lạt" },
  { province: "Lâm Đồng", district: "Đà Lạt", ward: "Phường 2", street: "Bùi Thị Xuân", landmark: "Hồ Xuân Hương" },

  // Quảng Ninh
  { province: "Quảng Ninh", district: "Hạ Long", ward: "Bãi Cháy", street: "Hạ Long", landmark: "Sun World Hạ Long" },
  { province: "Quảng Ninh", district: "Hạ Long", ward: "Hồng Hải", street: "Nguyễn Văn Cừ", landmark: "Bảo tàng Quảng Ninh" },

  // Thanh Hóa
  { province: "Thanh Hóa", district: "TP. Thanh Hóa", ward: "Đông Vệ", street: "Quang Trung", landmark: "ĐH Hồng Đức" },
  { province: "Thanh Hóa", district: "TP. Thanh Hóa", ward: "Lam Sơn", street: "Lê Lợi", landmark: "Vincom Thanh Hóa" },

  // Bắc Ninh
  { province: "Bắc Ninh", district: "TP. Bắc Ninh", ward: "Suối Hoa", street: "Lý Thái Tổ", landmark: "Ngã 6 Bắc Ninh" },
  { province: "Bắc Ninh", district: "Từ Sơn", ward: "Đình Bảng", street: "Trần Phú", landmark: "KCN VSIP Bắc Ninh" },

  // Thái Nguyên
  { province: "Thái Nguyên", district: "TP. Thái Nguyên", ward: "Tân Thịnh", street: "Z115", landmark: "ĐH CNTT & TT Thái Nguyên" },
  { province: "Thái Nguyên", district: "TP. Thái Nguyên", ward: "Quang Trung", street: "Lương Ngọc Quyến", landmark: "ĐH Sư Phạm Thái Nguyên" },

  // Hà Nội (thêm một số khu vực)
  { province: "Hà Nội", district: "Cầu Giấy", ward: "Dịch Vọng Hậu", street: "Xuân Thủy", landmark: "ĐH Quốc Gia Hà Nội" },
  { province: "Hà Nội", district: "Đống Đa", ward: "Láng Thượng", street: "Chùa Láng", landmark: "ĐH Ngoại Thương" },
  { province: "Hà Nội", district: "Thanh Xuân", ward: "Thanh Xuân Trung", street: "Nguyễn Trãi", landmark: "ĐH Khoa học Tự nhiên" },
];

const ROOM_TEMPLATES = [
  {
    roomType: "Phòng khép kín",
    basePrice: 2400000,
    baseArea: 22,
    amenities: ["Điều hòa", "Nóng lạnh", "Wifi tốc độ cao", "Chỗ để xe", "Giờ giấc tự do"],
    titlePrefix: "Phòng khép kín sạch đẹp, thoáng mát",
  },
  {
    roomType: "Chung cư mini",
    basePrice: 3600000,
    baseArea: 28,
    amenities: ["Điều hòa", "Nóng lạnh", "Thang máy", "Tủ lạnh", "Khóa vân tay", "Ban công"],
    titlePrefix: "Chung cư mini mới tinh có ban công",
  },
  {
    roomType: "Studio",
    basePrice: 4300000,
    baseArea: 32,
    amenities: ["Điều hòa", "Nóng lạnh", "Thang máy", "Bếp riêng", "Tủ lạnh", "Wifi tốc độ cao"],
    titlePrefix: "Phòng Studio full nội thất hiện đại",
  },
  {
    roomType: "Gác lửng",
    basePrice: 2900000,
    baseArea: 25,
    amenities: ["Điều hòa", "Nóng lạnh", "Gác lửng", "Máy giặt", "Bếp riêng", "Camera an ninh"],
    titlePrefix: "Phòng trọ gác lửng cao rộng tách bếp",
  },
  {
    roomType: "Căn hộ dịch vụ",
    basePrice: 5200000,
    baseArea: 40,
    amenities: ["Điều hòa", "Nóng lạnh", "Thang máy", "Máy giặt", "Tủ lạnh", "Ban công", "Khóa vân tay"],
    titlePrefix: "Căn hộ dịch vụ full đồ trung tâm",
  },
];

const FIRST_NAMES = [
  "Nguyễn", "Trần", "Lê", "Phạm", "Hoàng", "Vũ", "Đặng", "Bùi", "Đỗ", "Ngô",
  "Dương", "Lý", "Trịnh", "Phan", "Võ", "Huỳnh", "Đinh", "Tô", "Hà", "Mai",
];
const MIDDLE_NAMES = [
  "Minh", "Hoàng", "Quang", "Thành", "Đức", "Ngọc", "Thảo", "Phương", "Khánh", "Gia",
  "Thanh", "Tuấn", "Anh", "Hải", "Bảo", "Nhật", "Trung", "Xuân", "Thu", "Hồng",
];
const LAST_NAMES = [
  "An", "Bình", "Châu", "Dũng", "Duy", "Giang", "Hà", "Hải", "Hân", "Hiếu",
  "Hòa", "Hùng", "Huy", "Huyền", "Khang", "Khánh", "Khoa", "Kiên", "Lâm", "Lan",
  "Linh", "Long", "Mai", "Minh", "My", "Nam", "Ngân", "Nghĩa", "Ngọc", "Nhi",
  "Nhung", "Oanh", "Phát", "Phong", "Phúc", "Phương", "Quân", "Quang", "Quyên", "Sơn",
  "Tâm", "Tân", "Thắng", "Thảo", "Thịnh", "Thư", "Thủy", "Tiến", "Trang", "Trí",
  "Trinh", "Trung", "Tú", "Tuấn", "Tùng", "Uyên", "Vân", "Việt", "Vinh", "Vy",
];

function stripAccents(str) {
  return str
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/đ/g, "d")
    .replace(/Đ/g, "D");
}

function capitalizeFirst(str) {
  if (!str) return str;
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function pickRandom5Images(seedIndex) {
  const result = [];
  const used = new Set();
  for (let k = 0; k < 5; k++) {
    let idx = (seedIndex * 7 + k * 5 + Math.floor(Math.random() * ROOM_PHOTOS_WIDE.length)) % ROOM_PHOTOS_WIDE.length;
    while (used.has(idx)) {
      idx = (idx + 1) % ROOM_PHOTOS_WIDE.length;
    }
    used.add(idx);
    result.push(ROOM_PHOTOS_WIDE[idx]);
  }
  return result;
}

async function listAllExistingEmails() {
  const existing = new Set();
  let pageToken;
  do {
    const res = await auth.listUsers(1000, pageToken);
    for (const u of res.users) {
      if (u.email) existing.add(u.email.toLowerCase());
    }
    pageToken = res.pageToken;
  } while (pageToken);
  return existing;
}

function generate200Users(existingEmails) {
  const users = [];
  const usedEmails = new Set(existingEmails);
  let i = 0;
  let suffix = 2;

  while (users.length < 200) {
    const ho = FIRST_NAMES[i % FIRST_NAMES.length];
    const dem = MIDDLE_NAMES[(i * 3 + Math.floor(i / 7)) % MIDDLE_NAMES.length];
    const ten = LAST_NAMES[(i * 7 + Math.floor(i / 3)) % LAST_NAMES.length];
    i++;
    if (dem === ten) continue;

    const fullName = `${ho} ${dem} ${ten}`;
    const baseSlug = stripAccents(`${dem}${ten}`).toLowerCase().replace(/[^a-z0-9]/g, "");
    let slug = baseSlug;
    if (usedEmails.has(`${slug}@gmail.com`)) {
      slug = stripAccents(`${ho}${dem}${ten}`).toLowerCase().replace(/[^a-z0-9]/g, "");
    }
    while (usedEmails.has(`${slug}@gmail.com`)) {
      slug = `${baseSlug}${suffix}`;
      suffix++;
    }

    const email = `${slug}@gmail.com`;
    const password = `${capitalizeFirst(slug)}123@`;
    usedEmails.add(email);

    const phoneTail = String(10000000 + ((users.length * 13791) % 89999999)).padStart(8, "0");
    users.push({
      stt: users.length + 1,
      fullName,
      email,
      password,
      phoneNumber: `09${phoneTail}`,
    });
  }
  return users;
}

async function run() {
  console.log("1. Đang kiểm tra email đã tồn tại trên Firebase Authentication...");
  const existingEmails = await listAllExistingEmails();
  console.log(`   Hiện có ${existingEmails.size} tài khoản trên Firebase Auth.`);

  const targetUsers = generate200Users(existingEmails);
  console.log(`2. Đang tạo ${targetUsers.length} tài khoản mới lên Auth & Firestore...`);

  const createdUsers = [];
  const BATCH_AUTH = 10;
  for (let start = 0; start < targetUsers.length; start += BATCH_AUTH) {
    const chunk = targetUsers.slice(start, start + BATCH_AUTH);
    const results = await Promise.all(
      chunk.map(async (u) => {
        try {
          const userRecord = await auth.createUser({
            email: u.email,
            password: u.password,
            displayName: u.fullName,
          });
          return { ...u, uid: userRecord.uid, status: "OK" };
        } catch (err) {
          console.error(`   [WARN] Lỗi tạo ${u.email}: ${err.message}`);
          return { ...u, uid: "", status: `ERR:${err.code || err.message}` };
        }
      })
    );
    createdUsers.push(...results);
    process.stdout.write(`   Auth: ${createdUsers.length}/${targetUsers.length}\r`);
  }
  console.log(`\n   Đã xử lý Auth: ${createdUsers.filter((u) => u.uid).length} thành công.`);

  // Ghi Firestore users theo batch 400
  const okUsers = createdUsers.filter((u) => u.uid);
  const nowTs = admin.firestore.FieldValue.serverTimestamp();
  const userBatch = db.batch();
  for (const u of okUsers) {
    const ref = db.collection("users").doc(u.uid);
    userBatch.set(ref, {
      uid: u.uid,
      email: u.email,
      fullName: u.fullName,
      phoneNumber: u.phoneNumber,
      avatarUrl: "",
      role: "user",
      status: "active",
      createdAt: nowTs,
      updatedAt: nowTs,
    });
  }
  await userBatch.commit();
  console.log(`   Đã ghi ${okUsers.length} hồ sơ vào Firestore collection 'users'.`);

  // Xuất file CSV theo cấu trúc cũ
  const csvPath = path.resolve("scripts/seeded_users_200_vietnam.csv");
  const csvLines = ["STT,FullName,Email,Password,UID,Status"];
  for (const u of createdUsers) {
    csvLines.push(`${u.stt},${u.fullName},${u.email},${u.password},${u.uid},${u.status}`);
  }
  fs.writeFileSync(csvPath, csvLines.join("\n"), "utf8");
  console.log(`   Đã lưu danh sách CSV tại: ${csvPath}`);

  // Tạo 5 phòng tin thường cho mỗi user mới (200 * 5 = 1000 phòng)
  console.log("3. Đang tạo 1.000 phòng tin thường (5 phòng/user) khắp Việt Nam...");
  const roomsToWrite = [];
  const nowMs = Date.now();

  for (let uIdx = 0; uIdx < okUsers.length; uIdx++) {
    const u = okUsers[uIdx];
    for (let rIdx = 0; rIdx < 5; rIdx++) {
      const globalIdx = uIdx * 5 + rIdx;
      const loc = VIETNAM_LOCATIONS[globalIdx % VIETNAM_LOCATIONS.length];
      const tpl = ROOM_TEMPLATES[(uIdx + rIdx) % ROOM_TEMPLATES.length];
      const houseNo = 12 + ((globalIdx * 17) % 280);
      const priceOffset = ((globalIdx % 5) - 2) * 200000;
      const price = Math.max(1500000, tpl.basePrice + priceOffset);
      const area = tpl.baseArea + ((globalIdx % 4) * 3);
      const wardLabel = /^phường\s+/i.test(loc.ward) ? loc.ward : `Phường ${loc.ward}`;
      const fullAddress = `Số ${houseNo} ${loc.street}, ${wardLabel}, ${loc.district}, ${loc.province}`;
      const images = pickRandom5Images(globalIdx);
      const createdDate = new Date(nowMs - (globalIdx % 25) * 3600 * 1000);
      const expiredDate = new Date(createdDate.getTime() + 10 * 24 * 3600 * 1000);

      roomsToWrite.push({
        ownerId: u.uid,
        title: `${tpl.titlePrefix} gần ${loc.landmark}, ${loc.district}`,
        description:
          `${tpl.titlePrefix} tại ${fullAddress}. ` +
          `Vị trí thuận tiện di chuyển gần ${loc.landmark}, khu dân cư an ninh, đường rộng thoáng. ` +
          `Diện tích ${area}m², đầy đủ tiện nghi cơ bản: ${tpl.amenities.join(", ")}. ` +
          `Liên hệ trực tiếp ${u.fullName} (${u.phoneNumber}) để xem phòng.`,
        price,
        area,
        address: fullAddress,
        province: loc.province,
        district: loc.district,
        ward: loc.ward,
        street: `Số ${houseNo} ${loc.street}`,
        deposit: price,
        electricityPrice: 3500,
        waterPrice: 20000,
        averageRating: 0,
        totalReviews: 0,
        images,
        amenities: tpl.amenities,
        roomType: tpl.roomType,
        status: "available",
        vipType: "normal",
        packageType: "normal",
        priority: 0,
        packageStartAt: null,
        packageExpiresAt: null,
        createdAt: admin.firestore.Timestamp.fromDate(createdDate),
        expiredAt: admin.firestore.Timestamp.fromDate(expiredDate),
      });
    }
  }

  let writtenRooms = 0;
  const BATCH_FIRESTORE = 400;
  for (let start = 0; start < roomsToWrite.length; start += BATCH_FIRESTORE) {
    const chunk = roomsToWrite.slice(start, start + BATCH_FIRESTORE);
    const batch = db.batch();
    for (const roomData of chunk) {
      const ref = db.collection("rooms").doc();
      batch.set(ref, { roomId: ref.id, ...roomData });
    }
    await batch.commit();
    writtenRooms += chunk.length;
    console.log(`   Firestore rooms: ${writtenRooms}/${roomsToWrite.length}`);
  }

  console.log("✅ HOÀN TẤT SEED 200 USER VÀ 1.000 PHÒNG TRÊN TOÀN VIỆT NAM!");
  process.exit(0);
}

run().catch((err) => {
  console.error("[FATAL]", err);
  process.exit(1);
});
