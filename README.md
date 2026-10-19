# 🌿 EXAMCHECK AI • HỆ THỐNG CHẤM BÀI TỰ ĐỘNG & QUẢN LÝ LỚP HỌC THÔNG MINH

> Nền tảng Web quản lý giảng dạy toàn diện theo mô hình **Studio 1 Chạm** (lấy cảm hứng từ [diemdanh.app](https://diemdanh.app/)), thiết kế sang trọng với tone màu chủ đạo **Đen Huyền Bí & Xanh Rêu (Obsidian & Moss Green)**, được lập trình hoàn chỉnh bằng **Flutter & Dart**.

---

## 📸 Kiến Trúc & Các Phân Hệ Tính Năng Cốt Lõi

Hệ thống được thiết kế theo cấu trúc module phong phú, trực quan và không bị đơn giản hóa:

### 1. ⚡ Studio 1 Chạm (Dashboard Tổng Quan)
- **KPI Metrics Cards**:
  - Thống kê thời gian thực số lượng bài thi đã chấm AI (+18.4% tuần).
  - Điểm trung bình cả lớp (GPA & xếp hạng khối).
  - Tỷ lệ chuyên cần học sinh (% có mặt, số học sinh vắng).
  - Tổng số học phí đã thu và số tiền còn nợ.
- **Dock Thao Tác Nhanh (Studio Mini Simulator)**:
  - Giao bài tập 1-chạm cho lớp học.
  - Điểm danh trực tiếp chạm tên học sinh đổi trạng thái và gửi Zalo phụ huynh.
  - Thu học phí 1-chạm giảm trừ công nợ ngay lập tức.
- **Bảng bài tập & đề thi được làm nhiều nhất** (Hot Exam Library).

### 2. 📝 AI Chấm Bài Tự Động (AI Auto-Grading Studio)
- **Tab 1: Chấm Trắc Nghiệm OMR AI (Phiếu Tô Chì)**:
  - Chọn mã đề hoặc để AI tự động nhận diện mã đề thi.
  - Trình trực quan hóa phiếu tô trắc nghiệm (OMR Bubble Sheet Visualizer) 40 câu hỏi.
  - Phát hiện ô tô A, B, C, D với độ tin cậy AI (Confidence Rate > 95%), đánh dấu Xanh (Đúng), Đỏ (Sai), Vàng (Nghi vấn).
  - Tốc độ chấm siêu tốc **0.28s - 0.32s / phiếu**.
  - Tự động xuất điểm, nhận xét sư phạm học sinh, gửi thông báo phụ huynh.
- **Tab 2: Chấm Tự Luận AI Vision (Handwriting & Barem)**:
  - Trích xuất chữ viết tay tiếng Việt từ ảnh chụp bài làm (OCR).
  - Đối chiếu tự động với Barem điểm chi tiết (Rubric 4 tiêu chí: Vấn đề nghị luận, Luận điểm, Dẫn chứng, Ngữ pháp/sáng tạo).
  - Kiểm tra độ nguyên bản chống đạo văn / chép bài (Originality Score).
  - Giáo viên xem và phê duyệt khóa điểm.
- **Tab 3: Chấm Online & Giám Sát Chống Gian Lận (Proctoring)**:
  - Giám sát học sinh làm bài trực tuyến theo thời gian thực.
  - Cảnh báo chuyển tab, rời khỏi màn hình full-screen, theo dõi IP bất thường.

### 3. 🧠 Soạn Đề AI 1-Click & Thư Viện Đề Thi (AI Exam Creator & Library)
- **AI Exam Generator**:
  - Nhập chủ đề hoặc dán văn bản / tải file Word (.docx) hoặc PDF.
  - Tùy chỉnh môn học, khối lớp (Lớp 6 đến Lớp 12, ĐH), số lượng câu hỏi và thời gian làm bài.
  - Phân bổ ma trận nhận thức chuẩn Bộ Giáo Dục: Nhận biết, Thông hiểu, Vận dụng, Vận dụng cao.
  - Tự động xáo trộn và sinh **4 Mã đề (101, 102, 103, 104)** kèm bảng đáp án và lời giải chi tiết.
  - Xuất file Word/PDF và tạo link làm bài online cho học sinh.
- **Kho Thư Viện Đề Thi Đa Dạng**:
  - Hơn 12+ bộ đề chuẩn các môn Toán, Lý, Hóa, Sinh, Anh, Văn, Sử, Tin...
  - Bộ lọc tìm kiếm nhanh theo môn học, khối lớp, lượt tải, đánh giá sao.

### 4. 📲 Điểm Danh Thông Minh 3 Chế Độ (Smart Attendance)
- **Chế độ 1**: Điểm danh 1-Chạm cả lớp (Có mặt, Đi trễ, Vắng có phép, Vắng không phép). Nút **Lưu & Gửi tin nhắn Zalo** cho phụ huynh có con vắng.
- **Chế độ 2**: Mã **QR Code Động** tự động đổi mã bảo mật sau mỗi 15 giây chống điểm danh hộ.
- **Chế độ 3**: Nhận diện khuôn mặt **Face ID AI** qua camera thời gian thực 0.2s.

### 5. 👥 Quản Lý Học Sinh & Sổ Liên Lạc (Students & Classroom)
- Danh sách học sinh theo từng lớp học (Lớp 12A1, 11B3, 9A...).
- Hồ sơ chi tiết (Dossier): Điểm trung bình, chuyên cần, số điện thoại phụ huynh, học lực.
- Đánh giá tiến bộ học tập tự động bằng AI và nút gửi Sổ liên lạc điện tử 1-chạm.

### 6. 💳 Quản Lý Học Phí & VietQR Tự Động (Tuition & VietQR)
- Tự động tính học phí theo số buổi học thực tế của từng học sinh.
- Bấm nút **"Tạo VietQR"**: Hiển thị popup mã VietQR thanh toán chuẩn ngân hàng kèm số tài khoản, số tiền và nội dung chuyển khoản tự động.
- Xuất báo cáo tài chính định dạng Excel (.xlsx).

### 7. 📊 Phân Tích Phổ Điểm AI (Analytics & Bell Curve)
- Biểu đồ phân phối phổ điểm hình chuông (Bell Curve Bar Chart bằng `fl_chart`).
- Biểu đồ mức độ nắm vững kiến thức theo từng chuyên đề.
- Cảnh báo câu hỏi bẫy (Trap Questions) và lời khuyên sư phạm cho giáo viên.

### 8. ⚙️ Cài Đặt & AI Engine (Settings & Config)
- Lựa chọn mô hình AI: Gemini 2.5 Pro Vision, OpenAI GPT-4o, Claude 3.5 Sonnet, OpenCV OMR.
- Cấu hình Zalo Official Account & SMS Brandname.
- Cấu hình bảo mật thi và OCR chữ viết tay.

---

## 🛠️ Hướng Dẫn Chạy & Phát Triển Ứng Dụng

### 1. Xem Web Đã Build Sẵn
Web đã được build bản release và đang phục vụ tại:
```bash
http://localhost:8080
```
*(Nếu cần khởi động lại web server: `python3 -m http.server 8080 --directory build/web`)*

### 2. Chạy Trực Tiếp Qua Flutter
```bash
# Cài đặt dependencies (nếu cần)
/Users/binzphuoc/flutter/bin/flutter pub get

# Chạy bản Web trên trình duyệt Chrome
/Users/binzphuoc/flutter/bin/flutter run -d chrome

# Hoặc build lại Web Release
/Users/binzphuoc/flutter/bin/flutter build web --release
```

---

## 🎨 Bảng Màu & Thiết Kế (Dark & Moss Green Luxury Theme)
- **Màu nền chủ đạo**: `#090D0B` (Deep Obsidian Black), `#0F1513` (Dark Charcoal Canvas)
- **Màu thẻ & bề mặt**: `#141D19`, `#1A2621` (Moss Card Slate)
- **Màu đường viền & ngăn cách**: `#22352D`, `#2F4A3F` (Deep Forest Border)
- **Màu xanh rêu điểm nhấn (Accent & Glow)**: `#2E7D56` (Moss Primary), `#4ADE80` (Vivid Moss Green Accent), `#86EFAC` (Soft Mint Glow)
- **Màu văn bản**: `#F3F7F5` (Chữ chính tương phản cao), `#9AA7A1` (Chữ phụ trang trọng)
- **Typography**: Google Fonts Plus Jakarta Sans / Outfit kết hợp bố cục thẻ bo góc mượt mà `BorderRadius.circular(16 - 24)`.
