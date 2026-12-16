import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/responsive_bar.dart';
import '../utils/format.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import 'teacher_auth_screen.dart';
import '../widgets/press_effect.dart';

class StudentExamRoomScreen extends StatefulWidget {
  /// Bỏ trống khi người dùng là học sinh: không hiện lối sang studio giáo viên.
  final VoidCallback? onBackToTeacherStudio;
  final String? initialExamId;

  const StudentExamRoomScreen({
    super.key,
    this.onBackToTeacherStudio,
    this.initialExamId,
  });

  @override
  State<StudentExamRoomScreen> createState() => _StudentExamRoomScreenState();
}

class _StudentExamRoomScreenState extends State<StudentExamRoomScreen> {
  final service = DataService();

  // Screen Stages: 0: Register/Join, 1: Taking Exam, 2: Result & Review
  int _stage = 0;

  // Student Registration Controllers
  final _nameController = TextEditingController(text: 'Nguyễn Minh An');
  final _codeController = TextEditingController(text: 'HS-1201');
  final _classController = TextEditingController(text: 'Lớp 12A1');
  final _phoneController = TextEditingController(text: '0912 345 678');
  late String _selectedExamId;

  // Exam Taking State
  int _currentQuestionIndex = 0;
  final Map<int, int> _selectedAnswers = {}; // questionIndex -> chosenOptionIndex
  Timer? _timer;
  int _remainingSeconds = 45 * 60; // 45 minutes
  int _tabSwitchCount = 0;

  // Exam Result
  StudentExamSubmission? _submissionResult;

  @override
  void initState() {
    super.initState();
    _selectedExamId = widget.initialExamId ?? service.exams.first.id;
    if (service.currentStudent != null) {
      _nameController.text = service.currentStudent!.name;
      _codeController.text = service.currentStudent!.code;
      _classController.text = service.currentStudent!.className;
      _phoneController.text = service.currentStudent!.phone;
    }
  }

  void _openStudentAuthModal(bool isRegister) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: TeacherAuthScreen(
          initialIsStudent: true,
          initialIsRegister: isRegister,
          onOpenStudentRoom: () {
            setState(() {
              if (service.currentStudent != null) {
                _nameController.text = service.currentStudent!.name;
                _codeController.text = service.currentStudent!.code;
                _classController.text = service.currentStudent!.className;
                _phoneController.text = service.currentStudent!.phone;
              }
            });
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    _codeController.dispose();
    _classController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _startExamTimer(int durationMinutes) {
    _remainingSeconds = durationMinutes * 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _submitExam();
        }
      });
    });
  }

  void _submitExam() {
    _timer?.cancel();
    final exam = service.exams.firstWhere(
      (e) => e.id == _selectedExamId,
      orElse: () => service.exams.first,
    );

    final result = service.submitStudentExam(
      examId: exam.id,
      examTitle: exam.title,
      studentName: _nameController.text.trim(),
      studentCode: _codeController.text.trim(),
      className: _classController.text.trim(),
      selectedAnswers: _selectedAnswers,
      tabSwitchCount: _tabSwitchCount,
    );

    setState(() {
      _submissionResult = result;
      _stage = 2; // Move to Result Screen
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.positive),
        ),
        content: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.positive),
            const SizedBox(width: 10),
            Text(
              'Nộp bài thành công. AI đã chấm: ${formatScore(result.score)} / 10 điểm.',
              style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == 0) {
      return _buildStudentRegisterView();
    } else if (_stage == 1) {
      return _buildExamTestingRoom();
    } else {
      return _buildExamResultView();
    }
  }

  // =========================================================================
  // GIAI ĐOẠN 1: ĐĂNG KÝ HỌC SINH & THAM GIA PHÒNG THI
  // =========================================================================
  Widget _retryButton() {
    return PressEffect(
      child: ElevatedButton.icon(
        onPressed: () => setState(() => _stage = 0),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: AppColors.border),
        ),
        icon: Icon(Icons.replay, size: 16),
        label: Text('Làm bài thi khác'),
      ),
    );
  }

  Widget _buildStudentRegisterView() {
    final exam = service.exams.firstWhere(
      (e) => e.id == _selectedExamId,
      orElse: () => service.exams.first,
    );

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: isMobile ? 14 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Container(
            padding: EdgeInsets.all(isMobile ? 16 : 32),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
              border: Border.all(color: AppColors.borderLight, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.mossAccent),
                      ),
                      child: const Icon(Icons.school, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Cổng học sinh làm bài thi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.mossDeep,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.positive),
                                ),
                                child: Text('Trực Tuyến', style: TextStyle(color: AppColors.positive, fontSize: 10, fontWeight: FontWeight.w500)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Điền thông tin học sinh để vào làm bài thi và nhận kết quả tức thì',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Divider(height: 32, color: AppColors.border),

                // Card Tài Khoản Học Sinh (Student Account Badge)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: service.currentStudent != null
                          ? AppColors.textSecondary.withValues(alpha: 0.5)
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.mossDeep,
                        child: Text(
                          (service.currentStudent?.name ?? _nameController.text.trim())
                              .split(' ')
                              .last[0],
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  service.currentStudent != null
                                      ? service.currentStudent!.name
                                      : (_nameController.text.isNotEmpty
                                          ? _nameController.text
                                          : 'Khách (Chưa đăng nhập)'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.mossDeep,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    service.currentStudent?.code ?? _codeController.text,
                                    style: TextStyle(
                                      color: AppColors.mossAccent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              service.currentStudent != null
                                  ? '${service.currentStudent!.className} • ${service.currentStudent!.schoolName}'
                                  : 'Đăng ký tài khoản để tự động lưu kết quả thi & bài tập',
                              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          PressEffect(
                            child: OutlinedButton.icon(
                              onPressed: () => _openStudentAuthModal(true),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.mossAccent,
                                side: BorderSide(color: AppColors.mossAccent),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: Icon(Icons.person_add_alt_1, size: 14),
                              label: Text('Đăng Ký', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                            ),
                          ),
                          PressEffect(
                            child: OutlinedButton.icon(
                              onPressed: () => _openStudentAuthModal(false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.mossLight,
                                side: BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: Icon(Icons.login, size: 14),
                              label: Text('Đổi TK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Card Thông Tin Đề Thi Được Giao
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.assignment, color: AppColors.textMuted, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exam.title,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${exam.subject} • ${exam.grade} • ${exam.totalQuestions} câu • Thời gian: ${exam.durationMinutes} phút • ${exam.examCode}',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Chọn Bài Thi Khác (Nếu có)
                Text('Chọn bài kiểm tra cần làm:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedExamId,
                  dropdownColor: AppColors.card,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  items: service.exams.map((e) {
                    return DropdownMenuItem(
                      value: e.id,
                      child: Text(
                        '${e.title} (${e.totalQuestions} câu - ${e.durationMinutes}p)',
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (newId) {
                    if (newId != null) setState(() => _selectedExamId = newId);
                  },
                ),

                const SizedBox(height: 16),

                // Họ và tên học sinh
                Text('Họ và tên học sinh *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'VD: Nguyễn Minh An',
                    prefixIcon: Icon(Icons.person_outline, size: 18, color: AppColors.textMuted),
                  ),
                ),

                const SizedBox(height: 14),

                // SBD & Lớp
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Số báo danh / Mã HS *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _codeController,
                            decoration: InputDecoration(
                              hintText: 'VD: HS-1201',
                              prefixIcon: Icon(Icons.badge_outlined, size: 18, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lớp học *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _classController,
                            decoration: InputDecoration(
                              hintText: 'VD: Lớp 12A1',
                              prefixIcon: Icon(Icons.class_outlined, size: 18, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Số điện thoại phụ huynh
                Text('Số điện thoại phụ huynh (để nhận kết quả qua Zalo) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    hintText: '0912 345 678',
                    prefixIcon: Icon(Icons.phone_outlined, size: 18, color: AppColors.textMuted),
                  ),
                ),

                const SizedBox(height: 24),

                // Nút Bắt Đầu Làm Bài
                SizedBox(
                  width: double.infinity,
                  child: PressEffect(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (_nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Vui lòng nhập họ và tên học sinh')),
                          );
                          return;
                        }
                        setState(() {
                          _stage = 1; // Start Exam
                          _currentQuestionIndex = 0;
                          _selectedAnswers.clear();
                          _tabSwitchCount = 0;
                        });
                        _startExamTimer(exam.durationMinutes);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mossPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 20, color: Colors.white),
                      label: Text(
                        'Bắt đầu làm bài thi ngay',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Nút Quay Về Studio Giáo Viên (học sinh không thấy)
                if (widget.onBackToTeacherStudio != null) Center(
                  child: PressEffect(
                    child: TextButton.icon(
                      onPressed: widget.onBackToTeacherStudio,
                      icon: Icon(Icons.arrow_back, size: 16, color: AppColors.textMuted),
                      label: Text(
                        'Quay lại Studio giảng dạy của giáo viên',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),
                Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 24),

                // =============================================================
                // MỤC: BÀI TẬP VỀ NHÀ GIÁO VIÊN GIAO (HOMEWORK & ASSIGNMENTS)
                // =============================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.mossDeep,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.4)),
                          ),
                          child: Icon(Icons.menu_book_rounded, color: AppColors.textMuted, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bài tập về nhà giáo viên giao',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${service.assignments.length} bài tập được giao cho ${service.currentStudent?.className ?? 'Lớp 12A1'}',
                              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '${service.assignments.where((a) => !a.isCompleted).length} chưa làm',
                        style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: service.assignments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final item = service.assignments[idx];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: item.isCompleted
                              ? AppColors.positive.withValues(alpha: 0.3)
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.mossDeep,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.subject,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: item.isCompleted
                                      ? AppColors.mossDeep
                                      : (AppColors.isDark ? const Color(0xFF2E2419) : AppColors.cream),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: item.isCompleted
                                        ? AppColors.positive
                                        : AppColors.gold,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item.isCompleted ? Icons.check_circle : Icons.schedule,
                                      size: 12,
                                      color: item.isCompleted ? AppColors.positive : AppColors.gold,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.isCompleted
                                          ? 'Đã nộp • ${item.score ?? 9.5} điểm'
                                          : 'Hạn: ${item.deadline}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: item.isCompleted ? AppColors.positive : AppColors.gold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.questionCount} câu • Thời gian: ${item.durationMinutes} phút',
                                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                              PressEffect(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (_nameController.text.trim().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Vui lòng nhập họ và tên học sinh hoặc đăng nhập')),
                                      );
                                      return;
                                    }
                                    setState(() {
                                      _stage = 1;
                                      _currentQuestionIndex = 0;
                                      _selectedAnswers.clear();
                                      _tabSwitchCount = 0;
                                    });
                                    _startExamTimer(item.durationMinutes);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: item.isCompleted ? AppColors.canvas : AppColors.mossPrimary,
                                    foregroundColor: item.isCompleted ? AppColors.positive : Colors.white,
                                    side: item.isCompleted ? BorderSide(color: AppColors.positive) : BorderSide.none,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    minimumSize: Size.zero,
                                  ),
                                  icon: Icon(
                                    item.isCompleted ? Icons.refresh : Icons.play_arrow,
                                    size: 14,
                                  ),
                                  label: Text(
                                    item.isCompleted ? 'Làm lại bài' : 'Làm bài tập ngay',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // GIAI ĐOẠN 2: PHÒNG THI TRỰC TUYẾN THỜI GIAN THỰC (ACTIVE EXAM)
  // =========================================================================
  Widget _buildExamTestingRoom() {
    final exam = service.exams.firstWhere(
      (e) => e.id == _selectedExamId,
      orElse: () => service.exams.first,
    );
    final question = exam.questions[_currentQuestionIndex];

    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timerString = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final isUrgent = _remainingSeconds < 300; // less than 5 min

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 750;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24, vertical: isMobile ? 12 : 20),
      child: Column(
        children: [
          // Top Exam Header Bar (Timer, Student info, Proctoring)
          if (isMobile)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          exam.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PressEffect(
                        child: ElevatedButton.icon(
                          onPressed: _showSubmitConfirmDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.mossPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          icon: Icon(Icons.send_rounded, size: 14),
                          label: Text('Nộp bài', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Countdown Timer Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isUrgent ? AppColors.danger.withOpacity(0.08) : AppColors.canvas,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isUrgent ? AppColors.danger : AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.timer_outlined, size: 15, color: isUrgent ? AppColors.danger : AppColors.textPrimary),
                            const SizedBox(width: 6),
                            Text(
                              timerString,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isUrgent ? AppColors.danger : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Anti-Cheat Status
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _tabSwitchCount == 0 ? AppColors.mossDeep : AppColors.danger.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.shield_outlined, size: 13, color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger),
                            const SizedBox(width: 4),
                            Text(
                              _tabSwitchCount == 0 ? 'Giám sát: An toàn' : 'Out: $_tabSwitchCount lần',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.title,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Thí sinh: ${_nameController.text} (${_codeController.text}) • ${_classController.text}',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  // Anti-Cheat Status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _tabSwitchCount == 0 ? AppColors.mossDeep : AppColors.danger.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_outlined, size: 14, color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger),
                        const SizedBox(width: 6),
                        Text(
                          _tabSwitchCount == 0 ? 'Giám sát: An toàn' : 'Cảnh báo out: $_tabSwitchCount lần',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _tabSwitchCount == 0 ? AppColors.positive : AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Countdown Timer Box
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isUrgent ? AppColors.danger.withOpacity(0.08) : AppColors.canvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isUrgent ? AppColors.danger : AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 18, color: isUrgent ? AppColors.danger : AppColors.textPrimary),
                        const SizedBox(width: 8),
                        Text(
                          timerString,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isUrgent ? AppColors.danger : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Nộp Bài Nhanh
                  PressEffect(
                    child: ElevatedButton.icon(
                      onPressed: _showSubmitConfirmDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mossPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Nộp bài', style: TextStyle(fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Main Exam Body: Question View + Question Navigator Palette
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 900;
              final questionViewer = Container(
                padding: EdgeInsets.all(isDesktop ? 26 : 16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Question Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.mossDeep,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.mossAccent),
                                ),
                                child: Text(
                                  'Câu ${_currentQuestionIndex + 1} / ${exam.questions.length}',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mossAccent),
                                ),
                              ),
                              Text(
                                '${question.difficulty.label} • ${question.points} điểm',
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Question Content Text
                          Text(
                            question.content,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Options (A, B, C, D)
                          ...List.generate(question.options.length, (optIdx) {
                            final isSelected = _selectedAnswers[_currentQuestionIndex] == optIdx;
                            final letter = ['A', 'B', 'C', 'D'][optIdx];

                            return PressEffect(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedAnswers[_currentQuestionIndex] = optIdx;
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.mossDeep.withValues(alpha: 0.6) : AppColors.canvas,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? AppColors.textPrimary : AppColors.border,
                                      width: isSelected ? 1.8 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: isSelected ? AppColors.textPrimary : Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: isSelected ? AppColors.textPrimary : AppColors.borderLight),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          letter,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: isSelected ? AppColors.background : AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          question.options[optIdx],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: 20),

                          // Navigation Next / Prev buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              PressEffect(
                                child: OutlinedButton.icon(
                                  onPressed: _currentQuestionIndex > 0
                                      ? () => setState(() => _currentQuestionIndex--)
                                      : null,
                                  icon: Icon(Icons.arrow_back, size: 16),
                                  label: Text('Câu trước'),
                                ),
                              ),
                              if (_currentQuestionIndex < exam.questions.length - 1)
                                PressEffect(
                                  child: ElevatedButton.icon(
                                    onPressed: () => setState(() => _currentQuestionIndex++),
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary),
                                    icon: Icon(Icons.arrow_forward, size: 16),
                                    label: Text('Câu kế tiếp'),
                                  ),
                                )
                              else
                                PressEffect(
                                  child: ElevatedButton.icon(
                                    onPressed: _showSubmitConfirmDialog,
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary, foregroundColor: Colors.white),
                                    icon: const Icon(Icons.check, size: 18),
                                    label: const Text('Nộp bài thi', style: TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );

              final navigatorPalette = Container(
                padding: EdgeInsets.all(isDesktop ? 22 : 16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Bảng câu hỏi',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                              Text(
                                'Đã làm: ${_selectedAnswers.length}/${exam.questions.length}',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 1.1,
                            ),
                            itemCount: exam.questions.length,
                            itemBuilder: (context, idx) {
                              final isAnswered = _selectedAnswers.containsKey(idx);
                              final isCurrent = _currentQuestionIndex == idx;

                              return PressEffect(
                                child: InkWell(
                                  onTap: () => setState(() => _currentQuestionIndex = idx),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isAnswered ? AppColors.textPrimary : AppColors.canvas,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isCurrent
                                            ? AppColors.mossAccent
                                            : (isAnswered ? AppColors.textPrimary : AppColors.border),
                                        width: isCurrent ? 2.0 : 1.0,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${idx + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: isAnswered ? AppColors.background : AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: PressEffect(
                              child: ElevatedButton(
                                onPressed: _showSubmitConfirmDialog,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.mossPrimary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Hoàn thành & nộp bài', style: TextStyle(fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

              if (isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: questionViewer),
                    const SizedBox(width: 20),
                    Expanded(flex: 3, child: navigatorPalette),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    questionViewer,
                    const SizedBox(height: 20),
                    navigatorPalette,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showSubmitConfirmDialog() {
    final exam = service.exams.firstWhere(
      (e) => e.id == _selectedExamId,
      orElse: () => service.exams.first,
    );
    final answered = _selectedAnswers.length;
    final total = exam.questions.length;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.border)),
          title: const Text('Xác nhận nộp bài thi', style: TextStyle(fontWeight: FontWeight.w600)),
          content: Text(
            'Em đã trả lời $answered/$total câu hỏi. Em có chắc chắn muốn nộp bài thi để AI chấm điểm ngay lập tức?',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            PressEffect(
              child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tiếp tục làm bài')),
            ),
            PressEffect(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _submitExam();
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary, foregroundColor: Colors.white),
                child: const Text('Nộp bài ngay', style: TextStyle(fontWeight: FontWeight.w500)),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // GIAI ĐOẠN 3: KẾT QUẢ VÀ LỜI GIẢI CHI TIẾT CỦA AI (INSTANT RESULT)
  // =========================================================================
  Widget _buildExamResultView() {
    final sub = _submissionResult;
    if (sub == null) return const SizedBox.shrink();

    final exam = service.exams.firstWhere((e) => e.id == sub.examId, orElse: () => service.exams.first);
    final isHigh = sub.score >= 8.0;
    final isNarrow = MediaQuery.sizeOf(context).width < 600;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Score Banner Card
              Container(
                padding: EdgeInsets.all(isNarrow ? 16 : 28),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: isNarrow ? 16 : 24, vertical: isNarrow ? 12 : 16),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            formatScore(sub.score),
                            style: TextStyle(fontSize: isNarrow ? 28 : 42, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                          Text('Điểm / 10', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white70)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHigh ? 'Kết quả xuất sắc' : 'Đã hoàn thành bài thi',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Học sinh: ${sub.studentName} (${sub.studentCode}) • ${sub.className}',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Đúng ${sub.correctCount}/${sub.totalCount} câu hỏi (${((sub.correctCount / sub.totalCount) * 100).toStringAsFixed(1)}%) • Điểm đã được gửi về sổ điểm giáo viên',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons: học sinh chỉ có nút làm bài khác
              if (widget.onBackToTeacherStudio == null) Align(
                alignment: Alignment.centerLeft,
                child: _retryButton(),
              ) else ResponsiveBar(
                breakpoint: 560,
                leading: PressEffect(
                  child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _stage = 0; // Return to Register / Pick exam
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(color: AppColors.border),
                        ),
                        icon: Icon(Icons.replay, size: 16),
                        label: Text('Làm bài thi khác'),
                      ),
                ),
                trailing: PressEffect(
                  child: ElevatedButton.icon(
                        onPressed: widget.onBackToTeacherStudio,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary, foregroundColor: Colors.white),
                        icon: Icon(Icons.school, size: 16),
                        label: Text('Về Studio giáo viên (xem sổ điểm)', style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                ),
              ),

              const SizedBox(height: 24),

              // Detailed Solutions and Review for Each Question
              Text(
                'Lời giải chi tiết của AI cho từng câu hỏi:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: exam.questions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final q = exam.questions[idx];
                  final chosenIdx = sub.selectedAnswers[idx];
                  final isCorrect = chosenIdx == q.correctIndex;
                  final chosenLetter = chosenIdx != null ? ['A', 'B', 'C', 'D'][chosenIdx] : 'Chưa làm';

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isCorrect ? AppColors.border : AppColors.danger.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isCorrect ? AppColors.positive.withValues(alpha: 0.2) : AppColors.danger.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isCorrect ? 'Câu ${idx + 1}: Đúng' : 'Câu ${idx + 1}: Sai',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isCorrect ? AppColors.positive : AppColors.danger,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Em chọn: $chosenLetter • Đáp án đúng: ${q.correctLetter}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isCorrect ? AppColors.positive : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          q.content,
                          style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Lời giải AI: ${q.explanation}',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
