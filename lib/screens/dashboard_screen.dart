import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import 'teacher_auth_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final service = DataService();
  final currencyFormat = NumberFormat('#,###', 'vi_VN');

  // Interactive Studio Mini Demo State
  int _studioTabIndex = 0; // 0: Chấm & Giao đề, 1: Điểm danh, 2: Học phí, 3: Tạo đề AI
  bool _assignedSuccess = false;
  String? _attendanceSaveToast;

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. HERO STUDIO BANNER & INTERACTIVE DEMO (Giống diemdanh.app)
          _buildHeroStudioBanner(),

          const SizedBox(height: 24),

          // 2. STATS KPI GRID
          _buildKpiMetricsGrid(),

          const SizedBox(height: 28),

          // 3. TWO COLUMN SECTION: RECENT GRADING & HOT EXAM LIBRARY
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 950) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _buildRecentGradingSection()),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: _buildHotLibrarySection()),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildRecentGradingSection(),
                    const SizedBox(height: 24),
                    _buildHotLibrarySection(),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // ----------------- HERO STUDIO BANNER -----------------
  Widget _buildHeroStudioBanner() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppColors.isDark
            ? const RadialGradient(
                center: Alignment(0.4, -0.6),
                radius: 1.2,
                colors: [
                  Color(0xFF1E382B),
                  Color(0xFF101915),
                  Color(0xFF0C1310),
                ],
              )
            : const LinearGradient(
                colors: [Color(0xFFE5F5F4), Color(0xFFFFFFFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.isDark ? AppColors.borderLight : AppColors.teal.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.isDark ? const Color(0x33000000) : const Color(0x12007979),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 880;
          return Flex(
            direction: isDesktop ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment:
                isDesktop ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              // Left Content
              Expanded(
                flex: isDesktop ? 6 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.isDark ? AppColors.mossDeep : AppColors.teal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.isDark ? AppColors.mossAccent.withOpacity(0.5) : AppColors.teal.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt, color: AppColors.isDark ? AppColors.mossAccent : AppColors.teal, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Studio 1 Chạm — Quản lý lớp học trên một màn hình',
                            style: TextStyle(
                              color: AppColors.isDark ? AppColors.mossLight : AppColors.teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Chấm Bài Tự Động Bằng AI &\nQuản Lý Giảng Dạy Thông Minh',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.isDark ? Colors.white : AppColors.teal,
                        height: 1.25,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Soạn đề trắc nghiệm chuẩn ma trận bằng AI, quét chấm bài tự luận & trắc nghiệm qua camera/ảnh trong 0.3s. Điểm danh 1 chạm gửi Zalo phụ huynh, quản lý học phí và sổ liên lạc tự động.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.isDark ? AppColors.textSecondary : const Color(0xFF2E4D4C),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => widget.onNavigateTab(1), // AI Grading
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                          ),
                          icon: const Icon(Icons.document_scanner, size: 18, color: Colors.white),
                          label: const Text(
                            'Mở AI Chấm Bài Studio',
                            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => widget.onNavigateTab(2), // AI Exam Creator
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.isDark ? Colors.white : AppColors.teal,
                            side: BorderSide(
                                color: AppColors.isDark ? AppColors.mossLight : AppColors.teal, width: 1.3),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: Icon(Icons.auto_stories,
                              size: 18, color: AppColors.isDark ? AppColors.mossLight : AppColors.teal),
                          label: const Text('Kho Đề Thi Mẫu & Tạo Đề', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => widget.onNavigateTab(8), // Student Exam Room
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.terracotta,
                            side: const BorderSide(
                                color: AppColors.terracotta, width: 1.3),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.school,
                              size: 18, color: AppColors.terracotta),
                          label: const Text('🎓 Cổng Học Sinh Vào Thi', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                                child: TeacherAuthScreen(
                                  initialIsRegister: true,
                                  onOpenStudentRoom: () => widget.onNavigateTab(8),
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.isDark ? AppColors.mossAccent : AppColors.teal,
                            side: const BorderSide(
                                color: AppColors.cyan, width: 1.3),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.person_add_alt_1,
                              size: 18, color: AppColors.cyan),
                          label: const Text('🚀 Đăng Ký Giáo Viên', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (isDesktop) const SizedBox(width: 32),
              if (!isDesktop) const SizedBox(height: 24),

              // Right Interactive Mini Studio Card (Mô phỏng Studio 1 Chạm)
              Expanded(
                flex: isDesktop ? 5 : 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.isDark ? const Color(0x40000000) : const Color(0x0E007979),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Card Top Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(19),
                            topRight: Radius.circular(19),
                          ),
                          border: Border(
                              bottom: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: Color(0xFFFBBF24),
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${service.selectedClass} · Studio Trực Tiếp',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Tabs
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Row(
                          children: [
                            _miniTab(0, 'Giao đề AI'),
                            const SizedBox(width: 6),
                            _miniTab(1, 'Điểm danh'),
                            const SizedBox(width: 6),
                            _miniTab(2, 'Học phí'),
                          ],
                        ),
                      ),

                      // Tab Panels
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildMiniStudioPane(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _miniTab(int index, String title) {
    final active = _studioTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _studioTabIndex = index),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.mossPrimary : AppColors.canvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppColors.mossAccent : AppColors.border,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStudioPane() {
    if (_studioTabIndex == 0) {
      // Pane 0: Tạo đề & Giao bài
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tạo đề & giao bài 1-Chạm',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('4 Mã đề',
                    style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.mossAccent,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.mossAccent.withOpacity(0.4),
                  style: BorderStyle.solid),
            ),
            child: Row(
              children: [
                Icon(Icons.file_present_rounded,
                    color: AppColors.mossAccent, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'De_Khao_Sat_Toan_12.docx',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary),
                      ),
                      Text(
                        '40 câu trắc nghiệm · Đáp án chi tiết sẵn sàng',
                        style: TextStyle(
                            fontSize: 10.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.check_circle, color: AppColors.mossAccent, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _assignedSuccess = true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('⚡ Giao cho toàn bộ lớp',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white)),
            ),
          ),
          if (_assignedSuccess) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mossDeep.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check, color: AppColors.mossAccent, size: 16),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '✓ Đã giao đề cho 8 học sinh! Học sinh nộp bài AI sẽ tự chấm.',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.mossLight,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => widget.onNavigateTab(8),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mossAccent,
                  side: BorderSide(color: AppColors.mossAccent),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.school, size: 16),
                label: const Text(
                  '🚀 Mở Phòng Thi Cho Học Sinh (Mã: EXAM-102)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      );
    } else if (_studioTabIndex == 1) {
      // Pane 1: Điểm danh 1-Chạm
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chạm tên để đánh vắng:',
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
              Text(
                'Có mặt: ${service.presentCount}/${service.attendanceList.length}',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mossAccent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: service.attendanceList.take(6).map((item) {
              final isPresent = item.status == AttendanceStatus.present;
              return InkWell(
                onTap: () {
                  service.toggleAttendance(item.studentId);
                  setState(() => _attendanceSaveToast = null);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: isPresent
                        ? AppColors.mossDeep.withOpacity(0.5)
                        : (AppColors.isDark ? const Color(0xFF3B1818) : const Color(0xFFFEE2E2)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isPresent
                          ? AppColors.mossAccent.withOpacity(0.6)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPresent ? Icons.check : Icons.close,
                        size: 13,
                        color: isPresent
                            ? AppColors.mossAccent
                            : const Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.studentName.split(' ').last,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isPresent
                              ? AppColors.textPrimary
                              : (AppColors.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626)),
                          decoration:
                              isPresent ? null : TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final absent = service.saveAndNotifyParents();
                setState(() {
                  _attendanceSaveToast = absent > 0
                      ? '✓ Đã lưu & gửi Zalo cho $absent phụ huynh có học sinh vắng/trễ!'
                      : '✓ Đã lưu điểm danh! Cả lớp đều có mặt đầy đủ.';
                });
              },
              icon: Icon(Icons.send_rounded, size: 15),
              label: Text('Lưu điểm danh & Báo Zalo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mossPrimary,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          if (_attendanceSaveToast != null) ...[
            const SizedBox(height: 8),
            Text(
              _attendanceSaveToast!,
              style: TextStyle(
                  fontSize: 11,
                  color: AppColors.mossLight,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ],
      );
    } else {
      // Pane 2: Học phí
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Thu học phí nhanh',
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
              Text(
                'Còn thu: ${currencyFormat.format(service.totalTuitionRemaining)}đ',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.warning),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            children: service.tuitionList.take(3).map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.studentName,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary),
                          ),
                          Text(
                            '${currencyFormat.format(item.totalFee)}đ (${item.sessionsCount} buổi)',
                            style: TextStyle(
                                fontSize: 10.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (item.isPaid)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.mossDeep,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('Đã thu ✓',
                            style: TextStyle(
                                color: AppColors.mossAccent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold)),
                      )
                    else
                      ElevatedButton(
                        onPressed: () => service.payTuition(item.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mossDark,
                          foregroundColor: AppColors.mossLight,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Thu ngay',
                            style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      );
    }
  }

  // ----------------- KPI METRICS GRID -----------------
  Widget _buildKpiMetricsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 4;
        if (constraints.maxWidth < 650) {
          crossAxisCount = 1;
        } else if (constraints.maxWidth < 950) {
          crossAxisCount = 2;
        }

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: crossAxisCount == 1 ? 3.0 : 1.7,
          children: [
            _kpiCard(
              title: 'Bài thi đã chấm AI',
              value: '${service.omrResults.length + 1420}',
              unit: 'bài',
              change: '+18.4% tuần này',
              isPositive: true,
              icon: Icons.document_scanner_rounded,
              color: AppColors.mossAccent,
            ),
            _kpiCard(
              title: 'Điểm trung bình lớp',
              value: '${service.avgExamScore}',
              unit: '/ 10',
              change: 'Top 5 toàn khối',
              isPositive: true,
              icon: Icons.insights_rounded,
              color: AppColors.gold,
            ),
            _kpiCard(
              title: 'Tỷ lệ chuyên cần',
              value: '${((service.presentCount / service.attendanceList.length) * 100).toStringAsFixed(1)}%',
              unit: 'có mặt',
              change: '${service.absentCount} học sinh vắng',
              isPositive: service.absentCount == 0,
              icon: Icons.verified_user_rounded,
              color: AppColors.info,
            ),
            _kpiCard(
              title: 'Học phí đã thu',
              value: '${currencyFormat.format(service.totalTuitionCollected)}',
              unit: 'đ',
              change: 'Còn ${currencyFormat.format(service.totalTuitionRemaining)}đ',
              isPositive: false,
              icon: Icons.account_balance_wallet_rounded,
              color: AppColors.purple,
            ),
          ],
        );
      },
    );
  }

  Widget _kpiCard({
    required String title,
    required String value,
    required String unit,
    required String change,
    required bool isPositive,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isPositive
                  ? AppColors.mossDeep.withOpacity(0.4)
                  : AppColors.canvas,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              change,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isPositive ? AppColors.mossAccent : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------- RECENT GRADING SECTION -----------------
  Widget _buildRecentGradingSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kết Quả Chấm Bài Gần Nhất (OMR & Tự Luận)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'AI tự động nhận diện phiếu tô và barem chấm điểm',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => widget.onNavigateTab(1),
                icon: Icon(Icons.arrow_forward,
                    size: 14, color: AppColors.mossAccent),
                label: Text('Xem tất cả',
                    style: TextStyle(
                        color: AppColors.mossAccent,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: service.omrResults.take(5).length,
            separatorBuilder: (_, __) =>
                Divider(color: AppColors.border, height: 16),
            itemBuilder: (context, index) {
              final item = service.omrResults[index];
              final isHigh = item.score >= 8.5;
              return Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isHigh
                        ? AppColors.mossDeep
                        : (AppColors.isDark ? const Color(0xFF28251B) : AppColors.cream),
                    child: Text(
                      item.studentName.split(' ').last[0],
                      style: TextStyle(
                        color: isHigh ? AppColors.mossLight : (AppColors.isDark ? AppColors.gold : AppColors.terracotta),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.studentName,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.studentCode} · ${item.examCode} · Quét ${item.processingSeconds}s',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${item.score} / 10',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isHigh ? AppColors.mossAccent : AppColors.gold,
                        ),
                      ),
                      Text(
                        'Đúng ${item.correctCount}/${item.totalCount} câu',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ----------------- HOT LIBRARY SECTION -----------------
  Widget _buildHotLibrarySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🔥 Đề Thi & Tài Liệu Nổi Bật',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Kho đề trắc nghiệm chuẩn Bộ GD',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => widget.onNavigateTab(2),
                child: Text('Kho đề →',
                    style: TextStyle(
                        color: AppColors.mossAccent,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: service.libraryItems.take(4).length,
            separatorBuilder: (_, __) =>
                Divider(color: AppColors.border, height: 16),
            itemBuilder: (context, index) {
              final lib = service.libraryItems[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.mossDark.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.mossAccent.withOpacity(0.3)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '#${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.mossAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lib.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${lib.subject} · ${lib.grade}',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                            const Spacer(),
                            Icon(Icons.download_rounded,
                                size: 12, color: AppColors.mossAccent),
                            const SizedBox(width: 2),
                            Text(
                              '${lib.downloads}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.mossLight,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
