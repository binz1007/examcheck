import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
import 'widgets/press_effect.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Chờ font trước khi vẽ: chip và nút đo kích thước một lần, font tới trễ sẽ cắt chữ.
  // Mạng chậm hoặc mất mạng thì tối đa 3 giây rồi vẫn mở app.
  try {
    await GoogleFonts.pendingFonts([
      GoogleFonts.beVietnamPro(),
      GoogleFonts.beVietnamPro(fontWeight: FontWeight.w500),
      GoogleFonts.beVietnamPro(fontWeight: FontWeight.w600),
      GoogleFonts.jetBrainsMono(),
    ]).timeout(const Duration(seconds: 3));
  } catch (_) {}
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
          title: 'ExamCheck · Chấm bài và quản lý lớp học',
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
  bool _wasDark = AppColors.isDark;

  // Draggable Chatbox Button state (Tự do kéo thả dọc theo mép ngoài cùng bên phải)
  double _chatButtonY = double.infinity; // mặc định nằm sát đáy, không che nội dung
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
    if (!mounted) return;
    setState(() {});
    // AppColors là biến tĩnh nên widget const không tự biết nền vừa đổi.
    // Vẽ lại cả cây thay vì đổi key: đổi key sẽ xoá bài thi và đề đang soạn dở.
    if (_wasDark != service.isDarkMode) {
      _wasDark = service.isDarkMode;
      (context as Element).visitChildren(_repaint);
    }
  }

  static void _repaint(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_repaint);
  }

  final List<String> _pageTitles = [
    'Tổng quan',
    'Chấm bài',
    'Soạn đề và thư viện',
    'Điểm danh',
    'Học sinh và lớp học',
    'Học phí',
    'Phân tích phổ điểm',
    'Cài đặt',
    'Cổng học sinh thi',
    'EduBot',
  ];

  final List<String> _pageSubtitles = [
    'Lớp học, bài chấm và học phí trên một màn hình',
    'Phiếu trắc nghiệm OMR và bài tự luận đối chiếu barem',
    'Đề theo ma trận của Bộ GD&ĐT, soạn nhanh bằng AI',
    'Điểm danh bằng QR động hoặc nhận diện khuôn mặt',
    'Học bạ điện tử, tiến độ và năng lực từng học sinh',
    'Tính theo buổi học thực tế, thu qua mã VietQR',
    'Phân bố điểm, câu hỏi gây nhầm lẫn và chất lượng đề',
    'Mô hình AI, Zalo OA và bảo mật phòng thi',
    'Phòng thi trực tuyến có đồng hồ đếm ngược và kết quả ngay sau khi nộp',
    'Trợ lý học tập, chỉ trả lời kiến thức học đường',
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
        const SnackBar(content: Text('Bạn đang ở màn Chấm bài. Bấm "Quét và chấm thử" để bắt đầu')),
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
                          quickActionLabel: _currentIndex == 1 ? 'Quét phiếu mới' : 'Chấm bài',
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

              // ===============================================================
              // DRAGGABLE CHATBOX BUTTON ANCHORED AT THE RIGHT EDGE
              // ===============================================================
              // Ẩn ở EduBot và ở phòng thi (nút che nút chuyển câu)
              if (_currentIndex != 9 && _currentIndex != 8)
                Positioned(
                  top: _chatButtonY.clamp(75.0, (constraints.maxHeight - (isDesktop ? 85.0 : 136.0)).clamp(75.0, double.infinity)),
                  right: _chatButtonRight,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: PressEffect(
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
                              (constraints.maxHeight - (isDesktop ? 85.0 : 136.0)).clamp(75.0, double.infinity),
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
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeOutCubic,
                          height: isDesktop ? 40 : 44,
                          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 12 : 13),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _isDraggingChatButton ? AppColors.mossAccent : AppColors.border,
                            ),
                            boxShadow: const [
                              BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.forum_outlined, size: 16, color: AppColors.mossAccent),
                              // Điện thoại chỉ hiện icon để không che nội dung
                              if (isDesktop) ...[
                                const SizedBox(width: 8),
                                Text(
                                  'Hỏi EduBot',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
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
