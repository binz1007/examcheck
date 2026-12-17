import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/all_models.dart';
import '../theme/app_theme.dart';

class DataService extends ChangeNotifier {
  // Singleton pattern for easy global state access
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal() {
    _initData();
  }

  // ----------------- STATE -----------------
  // Theme state: false = Sáng (Tươi tắn, sáng sủa, rực rỡ), true = Tối
  bool isDarkMode = false;

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    AppColors.isDark = isDarkMode;
    notifyListeners();
  }

  List<ExamPaper> exams = [];
  List<OmrGradingResult> omrResults = [];
  List<EssayGradingResult> essayResults = [];
  List<Student> students = [];
  List<AttendanceItem> attendanceList = [];
  List<TuitionItem> tuitionList = [];
  List<LibraryItem> libraryItems = [];

  // Teacher Authentication State
  TeacherProfile? currentTeacher;
  List<TeacherProfile> registeredTeachers = [];
  bool isLoggedIn = true;

  // Bank Account Configuration for VietQR (Tài khoản ngân hàng của giáo viên)
  String bankName = 'Vietcombank (Ngoại Thương)';
  String bankCode = '970436';
  // Số mẫu toàn 0: không để số giống tài khoản thật trên bản công khai
  String bankAccountNumber = '0000 0000 0000';
  String bankAccountHolder = 'TAI KHOAN MAU';
  String transferSyntax = 'HP';

  // Student Submissions State
  List<StudentExamSubmission> studentSubmissions = [];

  // Student Authentication & Assignments State
  StudentAccount? currentStudent;
  List<StudentAccount> registeredStudents = [];
  bool isStudentLoggedIn = false;
  /// Đang dùng với tư cách học sinh: ẩn các mục chỉ dành cho giáo viên.
  bool isStudentMode = false;
  List<AssignmentItem> assignments = [];

  String selectedClass = 'Lớp 12A1';
  final List<String> availableClasses = ['Lớp 12A1', 'Lớp 11B3', 'Lớp 9A', 'Lớp Ôn Thi THPT Quốc Gia'];

  bool isScanning = false;
  double scanningProgress = 0.0;

  // ----------------- INIT MOCK DATA -----------------
  void _initData() {
    // 0. Initial Teacher Profile
    final defaultTeacher = TeacherProfile(
      id: 'tch_01',
      name: 'ThS. Nguyễn Đình Hùng',
      email: 'hung.nguyen@thptchuyen.edu.vn',
      phone: '0912 345 678',
      schoolName: 'THPT Chuyên - Tổ Toán Học',
      subject: 'Toán Học',
      role: 'Tổ Trưởng Chuyên Môn',
      isVip: true,
    );
    currentTeacher = defaultTeacher;
    registeredTeachers = [defaultTeacher];

    // Initial Registered Students
    registeredStudents = [
      StudentAccount(
        id: 'stu_01',
        name: 'Nguyễn Minh An',
        code: 'HS-1201',
        className: 'Lớp 12A1',
        schoolName: 'THPT Chuyên Hà Nội - Amsterdam',
        phone: '0912 345 678',
        password: '123',
      ),
      StudentAccount(
        id: 'stu_02',
        name: 'Trần Bảo Châu',
        code: 'HS-1202',
        className: 'Lớp 12A1',
        schoolName: 'THPT Chuyên Hà Nội - Amsterdam',
        phone: '0983 112 233',
        password: '123',
      ),
    ];
    currentStudent = registeredStudents.first;
    isStudentLoggedIn = true;

    // Initial Assignments (Bài tập giáo viên giao)
    assignments = [
      AssignmentItem(
        id: 'asg_01',
        title: 'Bài Tập Về Nhà: Đạo Hàm & Khảo Sát Tính Đơn Điệu',
        subject: 'Toán Học',
        className: 'Lớp 12A1',
        deadline: '23:59 Hôm nay',
        questionCount: 15,
        durationMinutes: 30,
        isCompleted: false,
        description: 'Luyện tập các dạng bài tìm cực trị, khoảng đồng biến nghịch biến của hàm bậc 3 và phân thức.',
      ),
      AssignmentItem(
        id: 'asg_02',
        title: 'Bài Tập Tự Luyện: Thì Hoàn Thành & Mệnh Đề Quan Hệ',
        subject: 'Tiếng Anh',
        className: 'Lớp 12A1',
        deadline: '20:00 Ngày mai',
        questionCount: 20,
        durationMinutes: 25,
        isCompleted: true,
        score: 9.5,
        description: 'Ôn tập ngữ pháp trọng tâm chuẩn ma trận thi tốt nghiệp THPT Quốc Gia.',
      ),
      AssignmentItem(
        id: 'asg_03',
        title: 'Phiếu Bài Tập 03: Định Luật Ôm Cho Toàn Mạch & Năng Lượng Điện',
        subject: 'Vật Lý',
        className: 'Lớp 12A1',
        deadline: 'Chủ Nhật (Tuần này)',
        questionCount: 12,
        durationMinutes: 20,
        isCompleted: false,
        description: 'Tính toán điện trở tương đương, cường độ dòng điện mạch chính và công suất mạch ngoài.',
      ),
    ];

    // 1. Initial Exams
    exams = [
      ExamPaper(
        id: 'exam_01',
        title: 'Khảo Sát Chất Lượng Toán 12 - Chuyên Đề Hàm Số & Tích Phân',
        subject: 'Toán Học',
        grade: 'Lớp 12',
        durationMinutes: 90,
        examCode: 'Mã 102',
        className: 'Lớp 12A1',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        questions: List.generate(40, (i) {
          final options = [
            'y = 2x³ - 3x² + 1 đạt cực đại tại x = 0',
            'Hàm số đồng biến trên khoảng (-∞; 2)',
            'Điểm cực tiểu của đồ thị là M(1; 0)',
            'Đồ thị hàm số có 2 đường tiệm cận đứng',
          ];
          return ExamQuestion(
            number: i + 1,
            content: 'Câu ${i + 1}: Cho hàm số f(x) liên tục trên ℝ. Khẳng định nào sau đây là khẳng định ĐÚNG đối với tính đơn điệu và cực trị của hàm số?',
            options: options,
            correctIndex: (i * 3 + 1) % 4,
            points: 0.25,
            difficulty: i < 15
                ? QuestionDifficulty.nhanBiet
                : i < 28
                    ? QuestionDifficulty.thongHieu
                    : i < 36
                        ? QuestionDifficulty.vanDung
                        : QuestionDifficulty.vanDungCao,
            explanation: 'Áp dụng quy tắc đạo hàm cấp 1 f\'(x)=0 tìm nghiệm và xét dấu trên các khoảng đơn điệu. Kết luận phương án ${['A', 'B', 'C', 'D'][(i * 3 + 1) % 4]} là đáp án chính xác.',
          );
        }),
      ),
      ExamPaper(
        id: 'exam_02',
        title: 'Đề Thi Thử Tốt Nghiệp THPT Tiếng Anh - Đề Chuẩn Cấu Trúc BGD',
        subject: 'Tiếng Anh',
        grade: 'Lớp 12',
        durationMinutes: 60,
        examCode: 'Mã 204',
        className: 'Lớp 12A1',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        questions: List.generate(30, (i) {
          return ExamQuestion(
            number: i + 1,
            content: 'Question ${i + 1}: If she had prepared thoroughly for the interview, she _____ the prestigious scholarship.',
            options: [
              'would be offered',
              'would have been offered',
              'will be offered',
              'had been offered',
            ],
            correctIndex: 1,
            points: 0.33,
            difficulty: QuestionDifficulty.vanDung,
            explanation: 'Conditional sentence Type 3: If + S + had + P.P, S + would/could + have + P.P (passive voice: would have been offered).',
          );
        }),
      ),
      ExamPaper(
        id: 'exam_03',
        title: 'Kiểm Tra 1 Tiết Vật Lý 11 - Định Luật Ohm & Dòng Điện Không Đổi',
        subject: 'Vật Lý',
        grade: 'Lớp 11',
        durationMinutes: 45,
        examCode: 'Mã 301',
        className: 'Lớp 11B3',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        questions: List.generate(20, (i) {
          return ExamQuestion(
            number: i + 1,
            content: 'Câu ${i + 1}: Công suất tỏa nhiệt của đoạn mạch có điện trở R khi có dòng điện cường độ I chạy qua được tính bằng công thức:',
            options: ['P = R.I²', 'P = U / I', 'P = R² / I', 'P = U².R'],
            correctIndex: 0,
            points: 0.5,
            difficulty: QuestionDifficulty.nhanBiet,
            explanation: 'Theo định luật Jun - Len-xơ, công suất tỏa nhiệt P = R.I² = U.I = U²/R.',
          );
        }),
      ),
    ];

    // 2. Initial OMR Graded Papers
    omrResults = [
      _createMockOmrResult('STU01', 'Nguyễn Minh An', 'Lớp 12A1', 'Mã 102', 36, 40, 9.0, 0.28),
      _createMockOmrResult('STU02', 'Trần Bảo Châu', 'Lớp 12A1', 'Mã 102', 38, 40, 9.5, 0.31),
      _createMockOmrResult('STU03', 'Lê Quốc Dũng', 'Lớp 12A1', 'Mã 102', 29, 40, 7.25, 0.35),
      _createMockOmrResult('STU04', 'Phạm Gia Hân', 'Lớp 12A1', 'Mã 102', 39, 40, 9.75, 0.25),
      _createMockOmrResult('STU05', 'Vũ Hoàng Long', 'Lớp 12A1', 'Mã 102', 32, 40, 8.0, 0.40),
      _createMockOmrResult('STU06', 'Đặng Thùy Linh', 'Lớp 12A1', 'Mã 102', 34, 40, 8.5, 0.29),
      _createMockOmrResult('STU07', 'Ngô Kiến Huy', 'Lớp 12A1', 'Mã 102', 25, 40, 6.25, 0.32),
      _createMockOmrResult('STU08', 'Bùi Phương Nga', 'Lớp 12A1', 'Mã 102', 37, 40, 9.25, 0.27),
    ];

    // 3. Initial Essay Results
    essayResults = [
      EssayGradingResult(
        id: 'essay_01',
        studentName: 'Trần Bảo Châu',
        examTitle: 'Bài Viết Số 3 - Nghị Luận Xã Hội Về Khát Vọng Tuổi Trẻ',
        topic: 'Suy nghĩ về tinh thần trách nhiệm và lòng kiên định của thế hệ Gen Z trong kỷ nguyên số.',
        studentText:
            'Thế hệ trẻ ngày nay không chỉ sống trong dòng chảy công nghệ mà còn là những ngọn hải đăng soi chiếu những giá trị nhân văn mới. Trách nhiệm không nằm ở những khẩu hiệu sáo rỗng mà bắt nguồn từ hành động thực tiễn nhỏ nhất...',
        totalScore: 9.0,
        maxScore: 10.0,
        originalityPercentage: 97.4,
        summaryFeedback:
            'Bài viết lập luận sắc bén, luận điểm sáng rõ. Vận dụng linh hoạt dẫn chứng thực tế về các dự án thanh niên khởi nghiệp công nghệ. Giọng văn truyền cảm, không mắc lỗi chính tả.',
        criteria: [
          const EssayCriteriaScore(name: 'Xác định đúng vấn đề nghị luận', maxScore: 1.0, awardedScore: 1.0, comment: 'Đạt điểm tối đa.'),
          const EssayCriteriaScore(name: 'Hệ thống luận điểm & Lập luận', maxScore: 4.0, awardedScore: 3.75, comment: 'Luận điểm 2 cần đào sâu thêm phản biện xã hội.'),
          const EssayCriteriaScore(name: 'Dẫn chứng thực tiễn & Cảm xúc', maxScore: 2.5, awardedScore: 2.5, comment: 'Dẫn chứng sắc bén, thuyết phục.'),
          const EssayCriteriaScore(name: 'Ngữ pháp, từ vựng & Sáng tạo', maxScore: 2.5, awardedScore: 1.75, comment: 'Hành văn lôi cuốn, một vài câu ghép hơi dài.'),
        ],
        strengths: ['Tư duy phản biện tốt', 'Dẫn chứng thời sự phong phú', 'Chữ viết rõ ràng dễ nhận diện OCR'],
        improvements: ['Ngắt câu gãy gọn hơn ở đoạn kết', 'Mở rộng liên hệ bản thân thực chất hơn'],
      ),
      EssayGradingResult(
        id: 'essay_02',
        studentName: 'Lê Quốc Dũng',
        examTitle: 'Bài Viết Số 3 - Nghị Luận Xã Hội Về Khát Vọng Tuổi Trẻ',
        topic: 'Suy nghĩ về tinh thần trách nhiệm và lòng kiên định của thế hệ Gen Z trong kỷ nguyên số.',
        studentText:
            'Trong thời đại ngày nay, ai cũng muốn thành công nhanh. Nhưng nếu không có sự kiên trì thì mọi thứ sẽ sụp đổ. Tuổi trẻ cần phải rèn luyện không ngừng nghỉ...',
        totalScore: 7.25,
        maxScore: 10.0,
        originalityPercentage: 92.1,
        summaryFeedback:
            'Bố cục 3 phần rõ ràng, ý tứ chân thật. Tuy nhiên dẫn chứng còn mang tính chung chung, chưa làm nổi bật được nét đặc thù của "Kỷ nguyên số".',
        criteria: [
          const EssayCriteriaScore(name: 'Xác định đúng vấn đề nghị luận', maxScore: 1.0, awardedScore: 1.0, comment: 'Hiểu đúng yêu cầu đề bài.'),
          const EssayCriteriaScore(name: 'Hệ thống luận điểm & Lập luận', maxScore: 4.0, awardedScore: 3.0, comment: 'Lập luận đôi chỗ lặp ý giữa đoạn 2 và 3.'),
          const EssayCriteriaScore(name: 'Dẫn chứng thực tiễn & Cảm xúc', maxScore: 2.5, awardedScore: 1.5, comment: 'Cần bổ sung ví dụ người thật việc thật.'),
          const EssayCriteriaScore(name: 'Ngữ pháp, từ vựng & Sáng tạo', maxScore: 2.5, awardedScore: 1.75, comment: 'Hành văn mạch lạc, từ ngữ tương đối cơ bản.'),
        ],
        strengths: ['Bố cục mạch lạc', 'Thái độ tiếp cận tích cực'],
        improvements: ['Bổ sung dẫn chứng cụ thể', 'Tăng tính liên kết giữa các luận điểm'],
      ),
    ];

    // 4. Initial Students
    students = [
      const Student(
        id: 's01',
        code: 'HS-1201',
        name: 'Nguyễn Minh An',
        className: 'Lớp 12A1',
        gender: 'Nam',
        parentName: 'Nguyễn Văn Hùng',
        parentPhone: '0912 345 678',
        gpa: 8.8,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ),
      const Student(
        id: 's02',
        code: 'HS-1202',
        name: 'Trần Bảo Châu',
        className: 'Lớp 12A1',
        gender: 'Nữ',
        parentName: 'Lê Thị Thu',
        parentPhone: '0983 112 233',
        gpa: 9.6,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ),
      const Student(
        id: 's03',
        code: 'HS-1203',
        name: 'Lê Quốc Dũng',
        className: 'Lớp 12A1',
        gender: 'Nam',
        parentName: 'Lê Văn Nam',
        parentPhone: '0977 445 566',
        gpa: 7.4,
        attendedSessions: 21,
        totalSessions: 24,
        tuitionStatus: 'pending',
      ),
      const Student(
        id: 's04',
        code: 'HS-1204',
        name: 'Phạm Gia Hân',
        className: 'Lớp 12A1',
        gender: 'Nữ',
        parentName: 'Phạm Đức Trí',
        parentPhone: '0903 889 900',
        gpa: 9.8,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ),
      const Student(
        id: 's05',
        code: 'HS-1205',
        name: 'Vũ Hoàng Long',
        className: 'Lớp 12A1',
        gender: 'Nam',
        parentName: 'Vũ Quốc Khánh',
        parentPhone: '0934 667 889',
        gpa: 8.2,
        attendedSessions: 23,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ),
      const Student(
        id: 's06',
        code: 'HS-1206',
        name: 'Đặng Thùy Linh',
        className: 'Lớp 12A1',
        gender: 'Nữ',
        parentName: 'Đặng Tiến Đạt',
        parentPhone: '0918 223 344',
        gpa: 8.7,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'pending',
      ),
      const Student(
        id: 's07',
        code: 'HS-1207',
        name: 'Ngô Kiến Huy',
        className: 'Lớp 12A1',
        gender: 'Nam',
        parentName: 'Ngô Văn Tự',
        parentPhone: '0945 990 011',
        gpa: 6.9,
        attendedSessions: 19,
        totalSessions: 24,
        tuitionStatus: 'overdue',
      ),
      const Student(
        id: 's08',
        code: 'HS-1208',
        name: 'Bùi Phương Nga',
        className: 'Lớp 12A1',
        gender: 'Nữ',
        parentName: 'Bùi Thế Hải',
        parentPhone: '0966 332 211',
        gpa: 9.2,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ),
    ];

    // 5. Initial Attendance
    attendanceList = students.map((s) {
      if (s.name == 'Lê Quốc Dũng') {
        return AttendanceItem(
          studentId: s.id,
          studentName: s.name,
          className: s.className,
          status: AttendanceStatus.late,
          note: 'Trễ 10 phút (kẹt xe)',
          checkInTime: '07:40',
        );
      } else if (s.name == 'Ngô Kiến Huy') {
        return AttendanceItem(
          studentId: s.id,
          studentName: s.name,
          className: s.className,
          status: AttendanceStatus.excused,
          note: 'Gia đình xin phép đi khám bệnh',
          checkInTime: null,
        );
      }
      return AttendanceItem(
        studentId: s.id,
        studentName: s.name,
        className: s.className,
        status: AttendanceStatus.present,
        checkInTime: '07:25',
      );
    }).toList();

    // 6. Initial Tuition
    tuitionList = [
      TuitionItem(id: 't01', studentName: 'Nguyễn Minh An', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: true, paidDate: DateTime.now().subtract(const Duration(days: 3))),
      TuitionItem(id: 't02', studentName: 'Trần Bảo Châu', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: true, paidDate: DateTime.now().subtract(const Duration(days: 2))),
      TuitionItem(id: 't03', studentName: 'Lê Quốc Dũng', className: 'Lớp 12A1', sessionsCount: 11, feePerSession: 80000, isPaid: false),
      TuitionItem(id: 't04', studentName: 'Phạm Gia Hân', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: true, paidDate: DateTime.now().subtract(const Duration(days: 5))),
      TuitionItem(id: 't05', studentName: 'Vũ Hoàng Long', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: true, paidDate: DateTime.now().subtract(const Duration(days: 1))),
      TuitionItem(id: 't06', studentName: 'Đặng Thùy Linh', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: false),
      TuitionItem(id: 't07', studentName: 'Ngô Kiến Huy', className: 'Lớp 12A1', sessionsCount: 10, feePerSession: 80000, isPaid: false),
      TuitionItem(id: 't08', studentName: 'Bùi Phương Nga', className: 'Lớp 12A1', sessionsCount: 12, feePerSession: 80000, isPaid: true, paidDate: DateTime.now().subtract(const Duration(days: 4))),
    ];

    // 7. Initial Question Bank / Library
    libraryItems = [
      const LibraryItem(
        id: 'lib_01',
        title: 'Bộ 50 Đề Trắc Nghiệm Môn Toán Khảo Sát Tốt Nghiệp THPT (Chuẩn 2026)',
        subject: 'Toán Học',
        grade: 'Lớp 12',
        questionsCount: 2500,
        author: 'ThS. Nguyễn Đình Hùng',
        downloads: 1420,
        rating: 4.9,
        tags: ['Hàm Số', 'Tích Phân', 'Oxyz', 'Đề Bộ GD'],
        isVip: true,
      ),
      const LibraryItem(
        id: 'lib_02',
        title: 'Trọn Bộ Ngữ Pháp & 1000 Câu Trắc Nghiệm Tiếng Anh Ôn Thi THPT Quốc Gia',
        subject: 'Tiếng Anh',
        grade: 'Lớp 12',
        questionsCount: 1000,
        author: 'Cô Mai Phương (VNU)',
        downloads: 3890,
        rating: 5.0,
        tags: ['Ngữ Pháp', 'Đọc Hiểu', 'Điền Khuyết', 'Giải Thích Chi Tiết'],
      ),
      const LibraryItem(
        id: 'lib_03',
        title: 'Ngân Hàng 400 Câu Trắc Nghiệm Vật Lý 11: Quang Hình Học & Dòng Điện Không Đổi',
        subject: 'Vật Lý',
        grade: 'Lớp 11',
        questionsCount: 400,
        author: 'Tổ Chuyên Môn KHTN',
        downloads: 870,
        rating: 4.8,
        tags: ['Vật Lý 11', 'Quang Học', 'Định Luật Ohm'],
      ),
      const LibraryItem(
        id: 'lib_04',
        title: 'Đề Cương & Bài Tập Hóa Học 12: Este - Lipit & Hợp Chất Chứa Nitơ',
        subject: 'Hóa Học',
        grade: 'Lớp 12',
        questionsCount: 600,
        author: 'TS. Phạm Minh Tuấn',
        downloads: 1120,
        rating: 4.85,
        tags: ['Este Lipit', 'Amin Amino Axit', 'Peptit'],
      ),
      const LibraryItem(
        id: 'lib_05',
        title: 'Tổng Hợp 30 Đề Ôn Thi Vào Lớp 10 Môn Ngữ Văn Kèm Barem Chấm Điểm AI',
        subject: 'Ngữ Văn',
        grade: 'Lớp 9',
        questionsCount: 150,
        author: 'Ban Học Thuật TDE',
        downloads: 2450,
        rating: 4.95,
        tags: ['Thi Vào 10', 'Nghị Luận Văn Học', 'Barem Chi Tiết'],
      ),
      const LibraryItem(
        id: 'lib_06',
        title: 'Bộ Đề Trắc Nghiệm Lịch Sử 12 - Ôn Tập Theo Từng Giai Đoạn 1919 - 2000',
        subject: 'Lịch Sử',
        grade: 'Lớp 12',
        questionsCount: 800,
        author: 'Thầy Trần Quốc Toản',
        downloads: 640,
        rating: 4.7,
        tags: ['Lịch Sử VN', 'Kháng Chiến Chống Mỹ', 'Sơ Đồ Tư Duy'],
      ),
    ];
  }

  // ----------------- HELPER CREATORS -----------------
  static OmrGradingResult _createMockOmrResult(
    String studentCode,
    String studentName,
    String className,
    String examCode,
    int correctCount,
    int totalCount,
    double score,
    double timeSec,
  ) {
    // Câu sai rải rác theo từng học sinh, nghiêng về các câu vận dụng cao ở cuối đề
    final seed = studentCode.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0xFFFFFF);
    int weight(int q) => (q * 7919 + seed) % 97 + q * 2;
    final order = List<int>.generate(totalCount, (k) => k + 1)
      ..sort((a, b) => weight(a).compareTo(weight(b)));
    final wrongQuestions = order.reversed.take(totalCount - correctCount).toSet();

    final bubbles = <BubbleDetection>[];
    for (int i = 1; i <= totalCount; i++) {
      final isCorrect = !wrongQuestions.contains(i);
      final correctOpt = ['A', 'B', 'C', 'D'][(i * 3 + 1) % 4];
      final chosen = isCorrect ? correctOpt : ['A', 'B', 'C', 'D'][(i * 3 + 2 + seed % 2) % 4];
      bubbles.add(BubbleDetection(
        questionNumber: i,
        chosenOption: chosen,
        isCorrect: isCorrect,
        confidence: 0.94 + (Random().nextDouble() * 0.05),
        status: (i == 17 && !isCorrect) ? 'faint' : 'ok',
        correctOption: correctOpt,
      ));
    }

    String feedback = score >= 9.0
        ? 'Xuất sắc! Khả năng tư duy logic và nắm vững chuyên đề nâng cao rất tốt.'
        : score >= 8.0
            ? 'Khá giỏi! Cần chú ý cẩn thận ở các câu phân loại vận dụng cao (câu 35-40).'
            : 'Cần ôn tập lại các dạng toán tiệm cận và cực trị ở mức độ thông hiểu.';

    return OmrGradingResult(
      id: 'omr_${Random().nextInt(99999)}',
      studentName: studentName,
      studentCode: studentCode,
      className: className,
      examTitle: 'Khảo Sát Chất Lượng Toán 12 - Chuyên Đề Hàm Số & Tích Phân',
      examCode: examCode,
      score: score,
      maxScore: 10.0,
      correctCount: correctCount,
      totalCount: totalCount,
      scannedAt: DateTime.now().subtract(Duration(minutes: Random().nextInt(180))),
      processingSeconds: timeSec,
      bubbles: bubbles,
      aiFeedback: feedback,
    );
  }

  // ----------------- ACTIONS -----------------

  // 1. Simulate AI Scan & Grade a new sheet
  Future<OmrGradingResult> simulateScanOmr({
    required String studentName,
    required String studentCode,
    required String examCode,
  }) async {
    isScanning = true;
    scanningProgress = 0.0;
    notifyListeners();

    for (int step = 1; step <= 5; step++) {
      await Future.delayed(const Duration(milliseconds: 150));
      scanningProgress = step / 5;
      notifyListeners();
    }

    final correctCount = 33 + Random().nextInt(8); // 33 to 40
    final score = double.parse(((correctCount / 40.0) * 10.0).toStringAsFixed(2));
    final newResult = _createMockOmrResult(
      studentCode,
      studentName,
      selectedClass,
      examCode,
      correctCount,
      40,
      score,
      0.32,
    );

    omrResults.insert(0, newResult);
    isScanning = false;
    scanningProgress = 1.0;
    notifyListeners();
    return newResult;
  }

  // 2. Add AI Created Exam Paper
  void addCreatedExam({
    required String title,
    required String subject,
    required String grade,
    required int duration,
    required int questionCount,
    required String promptTopic,
  }) {
    final questions = List.generate(questionCount, (i) {
      final opts = [
        'Lựa chọn chính xác được AI tổng hợp từ lý thuyết chuẩn của $promptTopic',
        'Phương án đánh lạc hướng mức độ thông hiểu',
        'Phương án nhiễu mức độ vận dụng cơ bản',
        'Khẳng định chưa chính xác theo định nghĩa chuẩn',
      ];
      return ExamQuestion(
        number: i + 1,
        content: 'Câu ${i + 1} ($promptTopic): Cho hệ thống dữ liệu thực nghiệm liên quan đến $promptTopic. Chọn kết luận ĐÚNG nhất:',
        options: opts,
        correctIndex: 0,
        explanation: 'AI Giải thích: Dựa trên bản chất lý thuyết của $promptTopic, phương án A là chính xác nhất theo chuẩn giáo khoa.',
        difficulty: (i % 4 == 0)
            ? QuestionDifficulty.vanDungCao
            : (i % 3 == 0)
                ? QuestionDifficulty.vanDung
                : (i % 2 == 0)
                    ? QuestionDifficulty.thongHieu
                    : QuestionDifficulty.nhanBiet,
        points: double.parse((10.0 / questionCount).toStringAsFixed(2)),
      );
    });

    final newExam = ExamPaper(
      id: 'exam_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subject: subject,
      grade: grade,
      durationMinutes: duration,
      examCode: 'Mã ${101 + Random().nextInt(4)}',
      questions: questions,
      createdAt: DateTime.now(),
      className: selectedClass,
    );

    exams.insert(0, newExam);
    notifyListeners();
  }

  void addManualExam(ExamPaper exam) {
    exams.insert(0, exam);
    notifyListeners();
  }

  // 3. Toggle Attendance Status
  void toggleAttendance(String studentId) {
    final index = attendanceList.indexWhere((a) => a.studentId == studentId);
    if (index != -1) {
      final cur = attendanceList[index].status;
      if (cur == AttendanceStatus.present) {
        attendanceList[index].status = AttendanceStatus.unexcused;
        attendanceList[index].note = 'Vắng mặt';
      } else if (cur == AttendanceStatus.unexcused) {
        attendanceList[index].status = AttendanceStatus.excused;
        attendanceList[index].note = 'Phụ huynh có xin phép';
      } else if (cur == AttendanceStatus.excused) {
        attendanceList[index].status = AttendanceStatus.late;
        attendanceList[index].note = 'Đi trễ';
      } else {
        attendanceList[index].status = AttendanceStatus.present;
        attendanceList[index].note = null;
        attendanceList[index].checkInTime = '07:30';
      }
      notifyListeners();
    }
  }

  // Mark all present
  void markAllPresent() {
    for (var item in attendanceList) {
      item.status = AttendanceStatus.present;
      item.note = null;
      item.checkInTime = '07:30';
    }
    notifyListeners();
  }

  // Save attendance & simulate Zalo sending
  int saveAndNotifyParents() {
    int absentCount = 0;
    for (var item in attendanceList) {
      if (item.status != AttendanceStatus.present) {
        item.zaloSent = true;
        absentCount++;
      }
    }
    notifyListeners();
    return absentCount;
  }

  // Manual Attendance Update with Custom Notes (Lý do khám bệnh, đi trễ, kẹt xe...)
  void updateAttendanceManual({
    required String studentId,
    required AttendanceStatus status,
    String? note,
    String? checkInTime,
    bool notifyZalo = false,
  }) {
    final index = attendanceList.indexWhere((a) => a.studentId == studentId);
    if (index != -1) {
      attendanceList[index].status = status;
      attendanceList[index].note = (note != null && note.trim().isNotEmpty) ? note.trim() : null;
      if (status == AttendanceStatus.present || status == AttendanceStatus.late) {
        attendanceList[index].checkInTime = (checkInTime != null && checkInTime.trim().isNotEmpty)
            ? checkInTime.trim()
            : (attendanceList[index].checkInTime ?? '07:30');
      } else {
        attendanceList[index].checkInTime = null;
      }
      if (notifyZalo) {
        attendanceList[index].zaloSent = true;
      }
      notifyListeners();
    }
  }

  // Add a new student directly into attendance list
  void addStudentToAttendance({
    required String studentName,
    required String className,
    AttendanceStatus status = AttendanceStatus.present,
    String? note,
    String? checkInTime,
  }) {
    final newId = 'STU_${DateTime.now().millisecondsSinceEpoch}';
    final newItem = AttendanceItem(
      studentId: newId,
      studentName: studentName.trim(),
      className: className.trim(),
      status: status,
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : null,
      checkInTime: (status == AttendanceStatus.present || status == AttendanceStatus.late)
          ? (checkInTime ?? '07:30')
          : null,
    );
    attendanceList.add(newItem);
    notifyListeners();
  }

  // 4. Pay Tuition
  void payTuition(String tuitionId) {
    final index = tuitionList.indexWhere((t) => t.id == tuitionId);
    if (index != -1) {
      tuitionList[index].isPaid = true;
      tuitionList[index].paidDate = DateTime.now();
      notifyListeners();
    }
  }

  // 5. Change Class
  void selectClass(String className) {
    selectedClass = className;
    notifyListeners();
  }

  // ----------------- HỌC SINH TỰ ĐIỂM DANH -----------------
  /// Mã 6 số đổi cùng mã QR mỗi phút: giáo viên chiếu lên, học sinh nhập để tự điểm danh.
  String attendanceCode = '';
  String _previousAttendanceCode = '';
  DateTime? attendanceCodeIssuedAt;

  void setAttendanceCode(String code) {
    _previousAttendanceCode = attendanceCode;
    attendanceCode = code;
    attendanceCodeIssuedAt = DateTime.now();
  }

  /// Nhận mã đang hiện, và mã vừa đổi trong 15 giây đầu để ai đang gõ dở không bị từ chối.
  bool _attendanceCodeMatches(String typed) {
    if (attendanceCode.isNotEmpty && typed == attendanceCode) return true;
    final issued = attendanceCodeIssuedAt;
    return _previousAttendanceCode.isNotEmpty &&
        typed == _previousAttendanceCode &&
        issued != null &&
        DateTime.now().difference(issued) < const Duration(seconds: 15);
  }

  /// Dòng điểm danh hôm nay của học sinh đang đăng nhập (theo mã học sinh, không có thì theo tên).
  AttendanceItem? get myAttendance {
    final me = currentStudent;
    if (me == null) return null;
    final inClass = students.where((s) => s.code.toLowerCase() == me.code.toLowerCase());
    final classId = inClass.isEmpty ? null : inClass.first.id;
    for (final item in attendanceList) {
      if (item.studentId == classId) return item;
    }
    for (final item in attendanceList) {
      if (item.studentName.toLowerCase() == me.name.toLowerCase()) return item;
    }
    return null;
  }

  /// Trả về null khi điểm danh được, còn không thì trả về lý do để hiện cho học sinh.
  String? checkInWithCode(String code) {
    final me = currentStudent;
    if (me == null) return 'Bạn cần đăng nhập tài khoản học sinh trước';
    final typed = code.replaceAll(' ', '');
    if (!_attendanceCodeMatches(typed)) {
      return 'Mã không đúng hoặc đã hết hạn. Nhập mã mới đang hiện trên màn hình của giáo viên';
    }
    final now = DateTime.now();
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final mine = myAttendance;
    if (mine == null) {
      attendanceList.add(AttendanceItem(
        studentId: 'STU_${now.millisecondsSinceEpoch}',
        studentName: me.name,
        className: me.className,
        status: AttendanceStatus.present,
        checkInTime: time,
      ));
    } else {
      mine.status = AttendanceStatus.present;
      mine.note = null;
      mine.checkInTime = time;
    }
    notifyListeners();
    return null;
  }

  // ----------------- GETTERS & STATS -----------------
  int get presentCount => attendanceList.where((a) => a.status == AttendanceStatus.present).length;
  int get lateCount => attendanceList.where((a) => a.status == AttendanceStatus.late).length;
  int get absentCount => attendanceList.where((a) => a.status == AttendanceStatus.unexcused || a.status == AttendanceStatus.excused).length;

  int get totalTuitionCollected => tuitionList.where((t) => t.isPaid).fold(0, (sum, t) => sum + t.totalFee);
  int get totalTuitionRemaining => tuitionList.where((t) => !t.isPaid).fold(0, (sum, t) => sum + t.totalFee);

  double get avgExamScore {
    if (omrResults.isEmpty) return 0.0;
    final total = omrResults.fold(0.0, (sum, r) => sum + r.score);
    return double.parse((total / omrResults.length).toStringAsFixed(1));
  }

  // ----------------- TEACHER AUTHENTICATION METHODS -----------------
  bool registerTeacher({
    required String name,
    required String email,
    required String phone,
    required String schoolName,
    required String subject,
    required String password,
  }) {
    final newTeacher = TeacherProfile(
      id: 'tch_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      schoolName: schoolName,
      subject: subject,
      role: 'Giáo Viên Bộ Môn',
      isVip: true,
    );
    registeredTeachers.insert(0, newTeacher);
    currentTeacher = newTeacher;
    isLoggedIn = true;
    isStudentMode = false;
    notifyListeners();
    return true;
  }

  bool loginTeacher({required String emailOrPhone, required String password}) {
    final found = registeredTeachers.firstWhere(
      (t) => t.email.toLowerCase() == emailOrPhone.toLowerCase() || t.phone == emailOrPhone,
      orElse: () => registeredTeachers.first,
    );
    currentTeacher = found;
    isLoggedIn = true;
    isStudentMode = false;
    notifyListeners();
    return true;
  }

  void logoutTeacher() {
    isLoggedIn = false;
    notifyListeners();
  }

  void switchTeacher(TeacherProfile teacher) {
    currentTeacher = teacher;
    bankAccountHolder = teacher.name.toUpperCase();
    isLoggedIn = true;
    isStudentMode = false;
    notifyListeners();
  }

  void updateBankAccount({
    required String bankName,
    required String bankCode,
    required String accountNumber,
    required String accountHolder,
    required String transferSyntax,
  }) {
    this.bankName = bankName;
    this.bankCode = bankCode;
    bankAccountNumber = accountNumber.trim();
    bankAccountHolder = accountHolder.trim().toUpperCase();
    this.transferSyntax = transferSyntax.trim().toUpperCase();
    notifyListeners();
  }

  // ----------------- STUDENT AUTHENTICATION METHODS -----------------
  bool registerStudent({
    required String name,
    required String code,
    required String className,
    required String schoolName,
    required String phone,
    String email = '',
    required String password,
  }) {
    final newStudent = StudentAccount(
      id: 'stu_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      code: code,
      className: className,
      schoolName: schoolName.isNotEmpty ? schoolName : 'THPT',
      phone: phone,
      email: email,
      password: password,
    );
    registeredStudents.insert(0, newStudent);
    currentStudent = newStudent;
    isStudentLoggedIn = true;
    isStudentMode = true;

    // Tự động bổ sung vào danh sách học sinh của giáo viên nếu chưa có
    final existsInClass = students.any((s) => s.code == code || s.name.toLowerCase() == name.toLowerCase());
    if (!existsInClass) {
      students.add(Student(
        id: 's_${DateTime.now().millisecondsSinceEpoch}',
        code: code,
        name: name,
        className: className,
        gender: 'Nam',
        parentName: 'Phụ huynh $name',
        parentPhone: phone,
        gpa: 8.5,
        attendedSessions: 24,
        totalSessions: 24,
        tuitionStatus: 'paid',
      ));
    }

    notifyListeners();
    return true;
  }

  bool loginStudent({required String codeOrPhone, required String password}) {
    final found = registeredStudents.firstWhere(
      (s) => s.code.toLowerCase() == codeOrPhone.toLowerCase() || s.phone == codeOrPhone,
      orElse: () => registeredStudents.first,
    );
    currentStudent = found;
    isStudentLoggedIn = true;
    isStudentMode = true;
    notifyListeners();
    return true;
  }

  void logoutStudent() {
    isStudentLoggedIn = false;
    isStudentMode = false;
    currentStudent = null;
    notifyListeners();
  }

  void completeAssignment(String assignmentId, double score) {
    final index = assignments.indexWhere((a) => a.id == assignmentId);
    if (index != -1) {
      assignments[index].isCompleted = true;
      assignments[index].score = score;
      notifyListeners();
    }
  }

  // ----------------- STUDENT EXAM SUBMISSION -----------------
  StudentExamSubmission submitStudentExam({
    required String examId,
    required String examTitle,
    required String studentName,
    required String studentCode,
    required String className,
    required Map<int, int> selectedAnswers,
    int tabSwitchCount = 0,
  }) {
    final exam = exams.firstWhere(
      (e) => e.id == examId,
      orElse: () => exams.first,
    );

    int correct = 0;
    final bubbles = <BubbleDetection>[];

    for (int i = 0; i < exam.questions.length; i++) {
      final q = exam.questions[i];
      final chosenIdx = selectedAnswers[i];
      final isCorrect = chosenIdx == q.correctIndex;
      if (isCorrect) correct++;

      final chosenLetter = chosenIdx != null ? ['A', 'B', 'C', 'D'][chosenIdx] : 'Chưa chọn';
      bubbles.add(BubbleDetection(
        questionNumber: i + 1,
        chosenOption: chosenLetter,
        isCorrect: isCorrect,
        confidence: 1.0,
        correctOption: ['A', 'B', 'C', 'D'][q.correctIndex],
      ));
    }

    final score = double.parse(((correct / exam.questions.length) * 10.0).toStringAsFixed(2));

    final submission = StudentExamSubmission(
      id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
      examId: exam.id,
      examTitle: exam.title,
      studentName: studentName,
      studentCode: studentCode,
      className: className,
      selectedAnswers: selectedAnswers,
      score: score,
      correctCount: correct,
      totalCount: exam.questions.length,
      submittedAt: DateTime.now(),
      tabSwitchCount: tabSwitchCount,
    );

    studentSubmissions.insert(0, submission);

    // Đồng bộ ngay sang danh sách bài đã chấm của Giáo Viên
    final omrResult = OmrGradingResult(
      id: 'omr_online_${DateTime.now().millisecondsSinceEpoch}',
      studentName: studentName,
      studentCode: studentCode,
      className: className,
      examTitle: exam.title,
      examCode: exam.examCode,
      score: score,
      maxScore: 10.0,
      correctCount: correct,
      totalCount: exam.questions.length,
      scannedAt: DateTime.now(),
      processingSeconds: 0.1,
      bubbles: bubbles,
      aiFeedback: score >= 8.5
          ? 'Bài thi trực tuyến xuất sắc! Khả năng nắm bắt kiến thức toàn diện.'
          : 'Đã hoàn thành bài kiểm tra online. Cần xem lại các câu sai để củng cố kiến thức.',
    );

    omrResults.insert(0, omrResult);
    notifyListeners();
    return submission;
  }
}



