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
import 'services/data_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExamCheckApp());
}

class ExamCheckApp extends StatelessWidget {
  const ExamCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DataService(),
      builder: (context, _) {
        return MaterialApp(
          title: 'EXAMCHECK AI • Hệ Thống Chấm Bài Tự Động & Quản Lý Lớp Học',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.themeData,
          home: const MainLayoutScreen(),
        );
      },
    );
  }
}

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  final service = DataService();
  int _currentIndex = 0;
  bool _isSidebarCollapsed = false;

  // Draggable Chatbox Button state (Tự do kéo thả dọc theo mép ngoài cùng bên phải)
  double _chatButtonY = 460.0;
  double _chatButtonRight = 16.0;
  bool _isDraggingChatButton = false;
  double _totalDragDistance = 0.0;

  @override
  void initState() {
    super.initState();
    service.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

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
          body: Stack(
            children: [
              Row(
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
                            key: ValueKey(service.isDarkMode),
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

              // ===============================================================
              // DRAGGABLE CHATBOX BUTTON ANCHORED AT THE RIGHT EDGE
              // ===============================================================
              if (_currentIndex != 9)
                Positioned(
                  top: _chatButtonY.clamp(75.0, (constraints.maxHeight - 85.0).clamp(75.0, double.infinity)),
                  right: _chatButtonRight,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) {
                        _totalDragDistance = 0.0;
                        setState(() {
                          _isDraggingChatButton = true;
                        });
                      },
                      onPanUpdate: (details) {
                        _totalDragDistance += details.delta.distance;
                        setState(() {
                          _chatButtonY = (_chatButtonY + details.delta.dy).clamp(
                            75.0,
                            (constraints.maxHeight - 85.0).clamp(75.0, double.infinity),
                          );
                          _chatButtonRight = (_chatButtonRight - details.delta.dx).clamp(10.0, 90.0);
                        });
                      },
                      onPanEnd: (details) {
                        final wasTap = _totalDragDistance < 8.0;
                        setState(() {
                          _isDraggingChatButton = false;
                          _chatButtonRight = 16.0;
                        });
                        if (wasTap) {
                          EducationalChatScreen.showAsDialog(context);
                        }
                      },
                      onTap: () {
                        EducationalChatScreen.showAsDialog(context);
                      },
                      child: AnimatedScale(
                        scale: _isDraggingChatButton ? 1.08 : 1.0,
                        duration: const Duration(milliseconds: 150),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isDraggingChatButton
                                  ? [AppColors.cream, AppColors.cyan]
                                  : [AppColors.cyan, AppColors.teal],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mossAccent.withOpacity(_isDraggingChatButton ? 0.6 : 0.35),
                                blurRadius: _isDraggingChatButton ? 20 : 12,
                                spreadRadius: _isDraggingChatButton ? 3 : 1,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.drag_indicator_rounded,
                                size: 16,
                                color: AppColors.background.withOpacity(0.75),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.school_rounded,
                                size: 18,
                                color: AppColors.background,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'AI Học Tập',
                                style: TextStyle(
                                  color: AppColors.background,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '🛡️',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Mobile Bottom Bar if not on desktop
          bottomNavigationBar: isDesktop
              ? null
              : Container(
                  decoration: BoxDecoration(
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
