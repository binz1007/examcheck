import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/app_header.dart';
import 'screens/dashboard_screen.dart';
import 'screens/ai_grading_screen.dart';
import 'screens/ai_exam_creator_screen.dart';
import 'screens/attendance_screen.dart';
import 'screens/student_management_screen.dart';
import 'screens/tuition_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/student_exam_room_screen.dart';
import 'screens/educational_chat_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExamCheckApp());
}

class ExamCheckApp extends StatelessWidget {
  const ExamCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXAMCHECK AI • Hệ Thống Chấm Bài Tự Động & Quản Lý Lớp Học',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainLayoutScreen(),
    );
  }
}

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _currentIndex = 0;
  bool _isSidebarCollapsed = false;

  final List<String> _pageTitles = [
    'Tổng Quan Studio Giảng Dạy',
    'AI Chấm Bài Tự Động (OMR & Tự Luận)',
    'Soạn Đề 1-Click & Thư Viện Đề Thi',
    'Điểm Danh Thông Minh & Báo Zalo',
    'Quản Lý Học Sinh & Sổ Liên Lạc',
    'Sổ Thu Học Phí & Mã VietQR Tự Động',
    'Phân Tích Phổ Điểm & Báo Cáo Sư Phạm',
    'Cài Đặt Hệ Thống & Tích Hợp AI Engine',
    'Cổng Học Sinh Làm Bài Thi Online',
    'EduBot AI • Trợ Lý Giáo Dục & Ôn Thi (Chỉ Kiến Thức Học Đường)',
  ];

  final List<String> _pageSubtitles = [
    'Studio 1 Chạm — Quản lý lớp học và chấm bài trên một màn hình',
    'Nhận diện phiếu tô OMR 0.3s & Chấm bài tự luận đối chiếu barem điểm',
    'Ngân hàng đề thi chuẩn ma trận BGD và trợ lý AI sinh đề trắc nghiệm',
    'Điểm danh 1 chạm, quét QR code động và nhận diện khuôn mặt Face AI',
    'Hồ sơ học bạ điện tử, theo dõi tiến độ và đánh giá năng lực học sinh',
    'Tự động tính học phí theo buổi học thực tế và tạo mã chuyển khoản VietQR',
    'Phổ điểm chuẩn Bell Curve, phát hiện câu hỏi bẫy và tối ưu chất lượng',
    'Cấu hình mô hình Gemini Pro Vision, OpenAI, Zalo OA và bảo mật thi',
    'Phòng thi trực tuyến thời gian thực, đồng hồ đếm ngược và nhận kết quả AI tức thì',
    'Giải bài tập, công thức môn học, định hướng đại học • Khiên an toàn nghiêm cấm chính trị, tôn giáo, giới tính',
  ];

  void _onNavigate(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _handleQuickAction() {
    if (_currentIndex == 1) {
      // Already on AI grading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚡ Đang ở Studio Chấm Bài AI! Bấm nút "Quét & Chấm Thử AI" để trải nghiệm.')),
      );
    } else {
      setState(() => _currentIndex = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          backgroundColor: AppColors.background,
          drawer: isDesktop
              ? null
              : Drawer(
                  backgroundColor: AppColors.canvas,
                  child: AppSidebar(
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (idx) {
                      Navigator.pop(context);
                      _onNavigate(idx);
                    },
                    isCollapsed: false,
                  ),
                ),
          body: Row(
            children: [
              // Desktop Sidebar
              if (isDesktop)
                AppSidebar(
                  selectedIndex: _currentIndex,
                  isCollapsed: _isSidebarCollapsed,
                  onDestinationSelected: _onNavigate,
                ),

              // Main Application View Area
              Expanded(
                child: Column(
                  children: [
                    // Top App Header
                    AppHeader(
                      title: _pageTitles[_currentIndex],
                      subtitle: _pageSubtitles[_currentIndex],
                      onQuickAction: _handleQuickAction,
                      quickActionLabel: _currentIndex == 1 ? 'Quét Phiếu Mới' : '⚡ Chấm Bài AI',
                      onNavigateToStudentPortal: () => _onNavigate(8),
                      onNavigateToTeacherStudio: () => _onNavigate(0),
                      isStudentPortalActive: _currentIndex == 8,
                    ),

                    // Active Screen with IndexedStack or Animated Switcher
                    Expanded(
                      child: IndexedStack(
                        index: _currentIndex,
                        children: [
                          DashboardScreen(onNavigateTab: _onNavigate),
                          const AiGradingScreen(),
                          AiExamCreatorScreen(onNavigateTab: _onNavigate),
                          const AttendanceScreen(),
                          const StudentManagementScreen(),
                          const TuitionScreen(),
                          const AnalyticsScreen(),
                          const SettingsScreen(),
                          StudentExamRoomScreen(onBackToTeacherStudio: () => _onNavigate(0)),
                          const EducationalChatScreen(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: _currentIndex == 9
              ? null
              : FloatingActionButton.extended(
                  onPressed: () {
                    EducationalChatScreen.showAsDialog(context);
                  },
                  backgroundColor: AppColors.mossAccent,
                  foregroundColor: AppColors.background,
                  elevation: 6,
                  icon: const Icon(Icons.school_rounded, size: 20),
                  label: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'AI Học Tập',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                      SizedBox(width: 5),
                      Text(
                        '🛡️',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
          // Mobile Bottom Bar if not on desktop
          bottomNavigationBar: isDesktop
              ? null
              : Container(
                  decoration: const BoxDecoration(
                    color: AppColors.canvas,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: BottomNavigationBar(
                    currentIndex: _currentIndex.clamp(0, 4),
                    onTap: _onNavigate,
                    backgroundColor: AppColors.canvas,
                    selectedItemColor: AppColors.mossAccent,
                    unselectedItemColor: AppColors.textMuted,
                    type: BottomNavigationBarType.fixed,
                    selectedFontSize: 11,
                    unselectedFontSize: 10,
                    items: const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.dashboard_outlined),
                        activeIcon: Icon(Icons.dashboard_rounded),
                        label: 'Tổng quan',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.document_scanner_outlined),
                        activeIcon: Icon(Icons.document_scanner_rounded),
                        label: 'Chấm AI',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.auto_stories_outlined),
                        activeIcon: Icon(Icons.auto_stories_rounded),
                        label: 'Kho đề',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.how_to_reg_outlined),
                        activeIcon: Icon(Icons.how_to_reg_rounded),
                        label: 'Điểm danh',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.groups_outlined),
                        activeIcon: Icon(Icons.groups_rounded),
                        label: 'Học sinh',
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
