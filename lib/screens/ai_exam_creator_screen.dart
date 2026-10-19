import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';

class ManualQuestionDraft {
  TextEditingController contentController;
  List<TextEditingController> optionControllers;
  int correctIndex;
  TextEditingController explanationController;
  QuestionDifficulty difficulty;
  double points;

  ManualQuestionDraft({
    String content = '',
    List<String>? options,
    this.correctIndex = 0,
    String explanation = '',
    this.difficulty = QuestionDifficulty.thongHieu,
    this.points = 0.5,
  })  : contentController = TextEditingController(text: content),
        optionControllers = (options ?? ['Phương án A', 'Phương án B', 'Phương án C', 'Phương án D'])
            .map((opt) => TextEditingController(text: opt))
            .toList(),
        explanationController = TextEditingController(text: explanation);

  void dispose() {
    contentController.dispose();
    for (final c in optionControllers) {
      c.dispose();
    }
    explanationController.dispose();
  }
}

class AiExamCreatorScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;
  const AiExamCreatorScreen({super.key, this.onNavigateTab});

  @override
  State<AiExamCreatorScreen> createState() => _AiExamCreatorScreenState();
}

class _AiExamCreatorScreenState extends State<AiExamCreatorScreen>
    with SingleTickerProviderStateMixin {
  final service = DataService();
  late TabController _tabController;

  // AI Generator Form States
  final _topicController = TextEditingController(
    text: 'Hàm số luỹ thừa, mũ và logarit - Ôn tập chuẩn cấu trúc Bộ Giáo Dục 2026',
  );
  String _selectedSubject = 'Toán Học';
  String _selectedGrade = 'Lớp 12';
  int _questionCount = 20;
  int _durationMinutes = 45;
  bool _isGenerating = false;

  // Manual Exam Builder States
  final _manualTitleController = TextEditingController(
    text: 'Đề Kiểm Tra Đại Số 12 - Khảo Sát & Vẽ Đồ Thị Hàm Số',
  );
  String _manualSubject = 'Toán Học';
  String _manualGrade = 'Lớp 12';
  int _manualDuration = 45;
  String _manualExamCode = 'Mã 101';
  String _manualClassName = 'Lớp 12A1';
  late List<ManualQuestionDraft> _manualQuestions;

  // Filters for Library
  String _libraryFilterSubject = 'Tất cả';
  final _searchController = TextEditingController();

  final List<String> subjects = [
    'Toán Học',
    'Tiếng Anh',
    'Vật Lý',
    'Hóa Học',
    'Ngữ Văn',
    'Sinh Học',
    'Lịch Sử',
    'Tin Học',
  ];

  @override
  void initState() {
    super.initState();
    _manualQuestions = [
      ManualQuestionDraft(
        content: 'Câu 1: Cho hàm số y = x³ - 3x + 2. Điểm cực tiểu của đồ thị hàm số là điểm nào sau đây?',
        options: ['M(1; 0)', 'N(-1; 4)', 'P(0; 2)', 'Q(2; 4)'],
        correctIndex: 0,
        explanation: 'Ta có y\' = 3x² - 3 = 0 <=> x = ±1. y\'\'(1) = 6 > 0 nên x = 1 là điểm cực tiểu, y(1) = 0. Vậy M(1; 0).',
        difficulty: QuestionDifficulty.nhanBiet,
        points: 0.5,
      ),
      ManualQuestionDraft(
        content: 'Câu 2: Đồ thị hàm số y = (2x + 1) / (x - 1) có phương trình đường tiệm cận đứng và tiệm cận ngang lần lượt là:',
        options: ['x = 1 và y = 2', 'x = -1 và y = 2', 'x = 2 và y = 1', 'x = 1 và y = -1'],
        correctIndex: 0,
        explanation: 'Tiệm cận đứng là x = 1 (mẫu bằng 0). Tiệm cận ngang là y = 2/1 = 2 (tỷ số hệ số bậc cao nhất).',
        difficulty: QuestionDifficulty.thongHieu,
        points: 0.5,
      ),
      ManualQuestionDraft(
        content: 'Câu 3: Tìm tất cả các giá trị thực của tham số m để hàm số y = x³ - 3mx² + 3(m² - 1)x đạt cực đại tại x = 1:',
        options: ['m = 2', 'm = 0', 'm = 1', 'm = -1'],
        correctIndex: 1,
        explanation: 'y\' = 3x² - 6mx + 3(m² - 1). y\'(1) = 0 <=> 3 - 6m + 3m² - 3 = 0 <=> 3m(m - 2) = 0 <=> m = 0 hoặc m = 2. Thử lại y\'\'(1) = 6 - 6m < 0 thỏa mãn m = 0.',
        difficulty: QuestionDifficulty.vanDung,
        points: 0.5,
      ),
    ];
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _topicController.dispose();
    _searchController.dispose();
    _manualTitleController.dispose();
    for (final q in _manualQuestions) {
      q.dispose();
    }
    super.dispose();
  }

  void _generateAiExam() async {
    setState(() => _isGenerating = true);
    await Future.delayed(const Duration(milliseconds: 1400));

    service.addCreatedExam(
      title: 'Đề Kiểm Tra $_selectedSubject - ${_topicController.text.trim()}',
      subject: _selectedSubject,
      grade: _selectedGrade,
      duration: _durationMinutes,
      questionCount: _questionCount,
      promptTopic: _topicController.text.trim(),
    );

    setState(() => _isGenerating = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.mossDeep,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.mossAccent),
          ),
          content: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.mossAccent),
              const SizedBox(width: 10),
              Text(
                '✓ AI đã sinh thành công đề thi $_questionCount câu kèm 4 mã đề & đáp án!',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Tab Switcher
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.mossPrimary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.mossGlow,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: const [
                Tab(
                  icon: Icon(Icons.auto_awesome, size: 18),
                  text: 'Trợ Lý AI Soạn Đề 1-Click (Chuẩn Ma Trận)',
                ),
                Tab(
                  icon: Icon(Icons.edit_note_rounded, size: 18),
                  text: '✍️ Tự Soạn Đề Thủ Công',
                ),
                Tab(
                  icon: Icon(Icons.local_library_outlined, size: 18),
                  text: 'Kho Đề Thi & Thư Viện Tài Liệu Công Khai',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Selected Tab Body
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              if (_tabController.index == 0) {
                return _buildAiGeneratorTab();
              } else if (_tabController.index == 1) {
                return _buildManualExamCreatorTab();
              } else {
                return _buildLibraryBankTab();
              }
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // SUB-TAB 1: AI EXAM GENERATOR
  // =========================================================================
  Widget _buildAiGeneratorTab() {
    final activeExam = service.exams.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 920;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Form
            Expanded(
              flex: isWide ? 4 : 0,
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.psychology, color: AppColors.mossAccent, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Cấu Hình Soạn Đề AI',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Prompt Topic
                    const Text('Chủ đề hoặc Nội dung bài học:',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _topicController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Nhập chủ đề kiến thức, ma trận hoặc dán văn bản cần sinh câu hỏi...',
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Subject & Grade
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Môn học:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: _selectedSubject,
                                dropdownColor: AppColors.card,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                                items: subjects.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                                onChanged: (v) => setState(() => _selectedSubject = v!),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Khối lớp:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: _selectedGrade,
                                dropdownColor: AppColors.card,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                                items: ['Lớp 9', 'Lớp 10', 'Lớp 11', 'Lớp 12', 'Đại Học']
                                    .map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 13))))
                                    .toList(),
                                onChanged: (v) => setState(() => _selectedGrade = v!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Question Count & Duration
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Số lượng câu:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<int>(
                                value: _questionCount,
                                dropdownColor: AppColors.card,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                                items: [10, 20, 30, 40, 50]
                                    .map((c) => DropdownMenuItem(value: c, child: Text('$c câu', style: const TextStyle(fontSize: 13))))
                                    .toList(),
                                onChanged: (v) => setState(() => _questionCount = v!),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Thời gian làm:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<int>(
                                value: _durationMinutes,
                                dropdownColor: AppColors.card,
                                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                                items: [15, 45, 60, 90, 120]
                                    .map((d) => DropdownMenuItem(value: d, child: Text('$d phút', style: const TextStyle(fontSize: 13))))
                                    .toList(),
                                onChanged: (v) => setState(() => _durationMinutes = v!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Cognitive Matrix Distribution
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ma trận nhận thức chuẩn BGD:',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.mossLight)),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('• Nhận biết: 40%', style: TextStyle(fontSize: 11, color: Color(0xFF38BDF8))),
                              Text('• Thông hiểu: 30%', style: TextStyle(fontSize: 11, color: Color(0xFF4ADE80))),
                              Text('• Vận dụng: 20%', style: TextStyle(fontSize: 11, color: Color(0xFFFBBF24))),
                              Text('• VD Cao: 10%', style: TextStyle(fontSize: 11, color: Color(0xFFF87171))),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Submit AI Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isGenerating ? null : _generateAiExam,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mossAccent,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: _isGenerating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.background),
                              )
                            : const Icon(Icons.bolt, size: 18),
                        label: Text(
                          _isGenerating ? 'AI đang tổng hợp & sinh đề...' : '✨ Tạo Đề Thi 1-Click Bằng AI',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (isWide) const SizedBox(width: 20),
            if (!isWide) const SizedBox(height: 20),

            // Right: Live Exam Paper & Questions Preview
            Expanded(
              flex: isWide ? 6 : 0,
              child: Container(
                padding: const EdgeInsets.all(22),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeExam.title,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${activeExam.subject} • ${activeExam.grade} • ${activeExam.durationMinutes} phút • ${activeExam.totalQuestions} câu • ${activeExam.examCode}',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.mossLight),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('✓ Đã trộn và xuất 4 mã đề (101, 102, 103, 104) kèm file Word/PDF!')),
                                );
                              },
                              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                              icon: const Icon(Icons.shuffle, size: 14),
                              label: const Text('Trộn 4 Mã Đề', style: TextStyle(fontSize: 11.5)),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showShareExamDialog(activeExam),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.mossPrimary,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              icon: const Icon(Icons.share, size: 14),
                              label: const Text('Giao Link Bài Làm', style: TextStyle(fontSize: 11.5)),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const Divider(height: 24, color: AppColors.border),

                    // Questions List
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeExam.questions.take(5).length,
                      separatorBuilder: (_, __) => const Divider(color: AppColors.border, height: 20),
                      itemBuilder: (context, index) {
                        final q = activeExam.questions[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: q.difficulty.color.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: q.difficulty.color.withOpacity(0.5)),
                                  ),
                                  child: Text(
                                    q.difficulty.label,
                                    style: TextStyle(
                                      color: q.difficulty.color,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(${q.points} điểm)',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              q.content,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Options
                            ...List.generate(q.options.length, (optIdx) {
                              final isCorrect = optIdx == q.correctIndex;
                              final letter = ['A', 'B', 'C', 'D'][optIdx];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isCorrect ? AppColors.mossDeep.withOpacity(0.4) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isCorrect ? AppColors.mossAccent : AppColors.border.withOpacity(0.5),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '$letter.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isCorrect ? AppColors.mossAccent : AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        q.options[optIdx],
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isCorrect ? AppColors.textPrimary : AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    if (isCorrect)
                                      const Icon(Icons.check_circle, size: 14, color: AppColors.mossAccent),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 4),
                            // Explanation
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '💡 Lời giải: ${q.explanation}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // SUB-TAB 2: MANUAL EXAM BUILDER (TỰ SOẠN ĐỀ THỦ CÔNG)
  // =========================================================================
  Widget _buildManualExamCreatorTab() {
    final double pointsPerQuestion = _manualQuestions.isEmpty
        ? 0.0
        : double.parse((10.0 / _manualQuestions.length).toStringAsFixed(2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. TOP CONTROL PANEL & EXAM SETTINGS
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header title + Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.mossDeep,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.5)),
                        ),
                        child: const Icon(Icons.edit_note_rounded, color: AppColors.mossAccent, size: 24),
                      ),
                      const SizedBox(width: 14),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tự Soạn & Thiết Kế Đề Thi Thủ Công',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Tự do thêm câu hỏi, chọn đáp án đúng, hoặc dán nhanh từ file Word/PDF',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Actions row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _openBulkImportDialog,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.mossLight,
                          side: const BorderSide(color: AppColors.mossAccent),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.paste, size: 16, color: AppColors.mossAccent),
                        label: const Text('Nhập Nhanh Text / Word', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      OutlinedButton.icon(
                        onPressed: _shuffleManualCodes,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.shuffle, size: 16),
                        label: const Text('Trộn 4 Mã Đề', style: TextStyle(fontSize: 12)),
                      ),
                      ElevatedButton.icon(
                        onPressed: _addNewManualQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mossDeep,
                          foregroundColor: AppColors.mossLight,
                          side: const BorderSide(color: AppColors.mossAccent),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 16, color: AppColors.mossAccent),
                        label: const Text('+ Thêm Câu Hỏi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _saveManualExam(andShare: true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mossAccent,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                          shadowColor: AppColors.mossGlow,
                        ),
                        icon: const Icon(Icons.save_rounded, size: 16),
                        label: const Text('💾 Lưu & Giao Đề Ngay', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 18),

              // Inputs for General Info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tên đề thi kiểm tra *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _manualTitleController,
                          decoration: const InputDecoration(
                            hintText: 'VD: Kiểm Tra 1 Tiết Đại Số 12 - Chương 1 Khảo Sát Hàm Số',
                            prefixIcon: Icon(Icons.title, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Môn học', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _manualSubject,
                              dropdownColor: AppColors.card,
                              isExpanded: true,
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                              items: subjects
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _manualSubject = v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Khối lớp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _manualGrade,
                              isDense: true,
                              dropdownColor: AppColors.card,
                              isExpanded: true,
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                              items: ['Lớp 12', 'Lớp 11', 'Lớp 10', 'Lớp 9', 'Lớp 8', 'Lớp 7', 'Lớp 6']
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _manualGrade = v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thời gian (phút)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _manualDuration,
                              isDense: true,
                              dropdownColor: AppColors.card,
                              isExpanded: true,
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                              items: [15, 30, 45, 60, 90, 120]
                                  .map((d) => DropdownMenuItem(value: d, child: Text('$d phút')))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _manualDuration = v);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Badges stats row
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.mossDeep,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.format_list_numbered, size: 14, color: AppColors.mossAccent),
                        const SizedBox(width: 6),
                        Text(
                          '${_manualQuestions.length} Câu hỏi trắc nghiệm',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.mossLight),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calculate_outlined, size: 14, color: AppColors.gold),
                        const SizedBox(width: 6),
                        Text(
                          'Tổng 10.0 Điểm ($pointsPerQuestion đ/câu)',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.qr_code_2, size: 14, color: AppColors.mossAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Mã đề gốc: $_manualExamCode',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.class_outlined, size: 14, color: AppColors.mossLight),
                        const SizedBox(width: 6),
                        Text(
                          'Áp dụng: $_manualClassName',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // 2. QUESTIONS LIST EDITOR
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'DANH SÁCH CÂU HỎI BIÊN SOẠN THỦ CÔNG',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              'Click vào nút tròn (A/B/C/D) để đánh dấu đáp án ĐÚNG',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.mossAccent.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _manualQuestions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, qIdx) {
            final q = _manualQuestions[qIdx];
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question Header Bar
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.mossPrimary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Câu ${qIdx + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Difficulty dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: q.difficulty.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: q.difficulty.color.withValues(alpha: 0.5)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<QuestionDifficulty>(
                            value: q.difficulty,
                            dropdownColor: AppColors.card,
                            isDense: true,
                            style: TextStyle(
                              color: q.difficulty.color,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                            items: QuestionDifficulty.values.map((d) {
                              return DropdownMenuItem(
                                value: d,
                                child: Text(d.label, style: TextStyle(color: d.color, fontWeight: FontWeight.bold)),
                              );
                            }).toList(),
                            onChanged: (newDiff) {
                              if (newDiff != null) setState(() => q.difficulty = newDiff);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),
                      Text(
                        '($pointsPerQuestion đ)',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),

                      const Spacer(),

                      // Duplicate Button
                      IconButton(
                        onPressed: () => _duplicateManualQuestion(qIdx),
                        icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.textMuted),
                        tooltip: 'Nhân bản câu này',
                      ),

                      // Delete Button
                      if (_manualQuestions.length > 1)
                        IconButton(
                          onPressed: () => _removeManualQuestion(qIdx),
                          icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                          tooltip: 'Xoá câu này',
                        ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Question Content Input
                  TextField(
                    controller: q.contentController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Nội dung câu hỏi ${qIdx + 1}',
                      labelStyle: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      hintText: 'Nhập nội dung câu hỏi, biểu thức toán học hoặc yêu cầu đề bài...',
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4 Options Editor (A, B, C, D)
                  ...List.generate(4, (optIdx) {
                    final letter = ['A', 'B', 'C', 'D'][optIdx];
                    final isCorrect = q.correctIndex == optIdx;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isCorrect ? AppColors.mossDeep.withValues(alpha: 0.35) : AppColors.canvas,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isCorrect ? AppColors.mossAccent : AppColors.border,
                          width: isCorrect ? 1.4 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Select Correct Answer Radio Button
                          InkWell(
                            onTap: () {
                              setState(() => q.correctIndex = optIdx);
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                isCorrect ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 20,
                                color: isCorrect ? AppColors.mossAccent : AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Option Letter Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isCorrect ? AppColors.mossAccent : AppColors.card,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$letter.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: isCorrect ? AppColors.background : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Option Text Input
                          Expanded(
                            child: TextField(
                              controller: q.optionControllers[optIdx],
                              style: TextStyle(
                                fontSize: 13,
                                color: isCorrect ? AppColors.textPrimary : AppColors.textSecondary,
                                fontWeight: isCorrect ? FontWeight.w700 : FontWeight.normal,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                hintText: 'Nhập nội dung phương án $letter...',
                              ),
                            ),
                          ),

                          if (isCorrect)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.mossAccent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'ĐÁP ÁN ĐÚNG',
                                style: TextStyle(
                                  color: AppColors.mossAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // Explanation Input
                  TextField(
                    controller: q.explanationController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.lightbulb_outline, size: 18, color: AppColors.gold),
                      labelText: 'Lời giải chi tiết & hướng dẫn phương pháp giải (để học sinh đối soát)',
                      labelStyle: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      hintText: 'Nhập các bước suy luận, công thức áp dụng hoặc lý giải đáp án...',
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Bottom Action Toolbar
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openBulkImportDialog,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppColors.mossAccent, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.paste, color: AppColors.mossAccent),
                label: const Text(
                  '📥 Nhập Nhanh Từ File Word / Văn Bản',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.mossLight),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _addNewManualQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mossDeep,
                  foregroundColor: AppColors.mossLight,
                  side: const BorderSide(color: AppColors.mossAccent),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.add_circle, color: AppColors.mossAccent),
                label: const Text(
                  '+ Thêm Câu Hỏi Mới',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _saveManualExam(andShare: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mossAccent,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 5,
                  shadowColor: AppColors.mossGlow,
                ),
                icon: const Icon(Icons.check_circle, size: 20),
                label: const Text(
                  '💾 HOÀN TẤT & LƯU ĐỀ THI VÀO KHO CỦA TÔI',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================================
  // HELPER METHODS FOR MANUAL EXAM BUILDER
  // =========================================================================
  void _addNewManualQuestion() {
    setState(() {
      _manualQuestions.add(
        ManualQuestionDraft(
          content: 'Câu ${_manualQuestions.length + 1}: Cho hàm số và các điều kiện tương ứng. Chọn khẳng định đúng:',
          options: ['Phương án A', 'Phương án B', 'Phương án C', 'Phương án D'],
          correctIndex: 0,
          explanation: 'Áp dụng định nghĩa và công thức chuẩn để giải bài toán.',
          difficulty: QuestionDifficulty.thongHieu,
          points: 0.5,
        ),
      );
    });
  }

  void _duplicateManualQuestion(int index) {
    final original = _manualQuestions[index];
    setState(() {
      _manualQuestions.insert(
        index + 1,
        ManualQuestionDraft(
          content: '${original.contentController.text} (Bản sao)',
          options: original.optionControllers.map((c) => c.text).toList(),
          correctIndex: original.correctIndex,
          explanation: original.explanationController.text,
          difficulty: original.difficulty,
          points: original.points,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✓ Đã nhân bản câu hỏi thành công!')),
    );
  }

  void _removeManualQuestion(int index) {
    if (_manualQuestions.length <= 1) return;
    setState(() {
      final removed = _manualQuestions.removeAt(index);
      removed.dispose();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✓ Đã xoá câu hỏi khỏi đề thi!')),
    );
  }

  void _shuffleManualCodes() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.mossDeep,
        content: Text('✓ Đã tạo thành công 4 mã đề hoán vị: Mã 101, 102, 103, 104 kèm ma trận hoán vị đáp án!'),
      ),
    );
  }

  void _saveManualExam({bool andShare = false}) {
    if (_manualTitleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên đề thi!')),
      );
      return;
    }

    if (_manualQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng thêm ít nhất 1 câu hỏi cho đề thi!')),
      );
      return;
    }

    final double pointsPerQ = double.parse((10.0 / _manualQuestions.length).toStringAsFixed(2));

    final questions = List.generate(_manualQuestions.length, (i) {
      final q = _manualQuestions[i];
      return ExamQuestion(
        number: i + 1,
        content: q.contentController.text.trim().isNotEmpty
            ? q.contentController.text.trim()
            : 'Câu ${i + 1}',
        options: q.optionControllers.map((c) => c.text.trim()).toList(),
        correctIndex: q.correctIndex,
        explanation: q.explanationController.text.trim().isNotEmpty
            ? q.explanationController.text.trim()
            : 'Đáp án ${['A', 'B', 'C', 'D'][q.correctIndex]} là đáp án chính xác.',
        difficulty: q.difficulty,
        points: pointsPerQ,
      );
    });

    final newExam = ExamPaper(
      id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
      title: _manualTitleController.text.trim(),
      subject: _manualSubject,
      grade: _manualGrade,
      durationMinutes: _manualDuration,
      examCode: _manualExamCode.isNotEmpty ? _manualExamCode : 'Mã 101',
      className: _manualClassName,
      createdAt: DateTime.now(),
      questions: questions,
    );

    service.addManualExam(newExam);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.mossAccent),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.mossAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '🎉 Đã lưu thành công đề thi "${newExam.title}" (${questions.length} câu) vào kho của bạn!',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );

    if (andShare) {
      _showShareExamDialog(newExam);
    }
  }

  void _openBulkImportDialog() {
    final bulkTextController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          width: 680,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.mossAccent, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.mossGlow,
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        ),
                        child: const Icon(Icons.paste, color: AppColors.mossAccent, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Nhập Nhanh Đề Thi Bằng Văn Bản / Word',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: AppColors.textMuted)),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Dán nội dung câu hỏi từ Word/PDF theo mẫu: "Câu 1: ... A. ... B. ... C. ... D. ... Đáp án: A". Hệ thống AI Parser sẽ tự động bóc tách từng câu!',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: bulkTextController,
                maxLines: 10,
                decoration: const InputDecoration(
                  hintText: 'Dán văn bản đề thi tại đây...\nVD:\nCâu 1: Hàm số đồng biến khi nào?\nA. y\' > 0\nB. y\' < 0\nC. y\' = 0\nD. y\' vô nghiệm\nĐáp án: A\nLời giải: Định lý dấu đạo hàm.',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      bulkTextController.text =
'''Câu 4: Giá trị lớn nhất của hàm số y = -x⁴ + 2x² + 3 trên đoạn [0; 2] là:
A. 4
B. 3
C. -5
D. 0
Đáp án: A
Lời giải: y\' = -4x³ + 4x = 0 <=> x = 0 hoặc x = 1 (trên [0; 2]). y(0) = 3, y(1) = 4, y(2) = -5. Vậy max = 4.

Câu 5: Số đường tiệm cận ngang của đồ thị hàm số y = (x - 2) / √(x² + 1) là:
A. 1
B. 2
C. 0
D. 3
Đáp án: B
Lời giải: lim khi x -> +∞ = 1 và lim khi x -> -∞ = -1, do đó có 2 tiệm cận ngang y = 1 và y = -1.''';
                    },
                    icon: const Icon(Icons.auto_fix_high, size: 16, color: AppColors.mossAccent),
                    label: const Text('Điền đề mẫu thử nghiệm', style: TextStyle(color: AppColors.mossAccent, fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      _parseAndAddBulkQuestions(bulkTextController.text);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossAccent, foregroundColor: AppColors.background),
                    icon: const Icon(Icons.bolt, size: 16),
                    label: const Text('⚡ Bóc Tách & Thêm Vào Đề', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _parseAndAddBulkQuestions(String text) {
    if (text.trim().isEmpty) return;

    final regex = RegExp(r'(?:Câu|Question)\s*(\d+)[:\.]', caseSensitive: false);
    final matches = regex.allMatches(text).toList();

    final List<ManualQuestionDraft> parsed = [];

    if (matches.isEmpty) {
      final blocks = text.split(RegExp(r'\n\s*\n'));
      for (final block in blocks) {
        if (block.trim().isNotEmpty) {
          _parseSingleBlock(block, parsed);
        }
      }
    } else {
      for (int i = 0; i < matches.length; i++) {
        final start = matches[i].start;
        final end = (i + 1 < matches.length) ? matches[i + 1].start : text.length;
        final block = text.substring(start, end).trim();
        _parseSingleBlock(block, parsed);
      }
    }

    if (parsed.isNotEmpty) {
      setState(() {
        _manualQuestions.addAll(parsed);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.mossDeep,
          content: Text('✓ Đã bóc tách thành công ${parsed.length} câu hỏi và thêm vào đề thi!'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể nhận diện định dạng câu hỏi. Vui lòng kiểm tra lại văn bản theo mẫu.'),
        ),
      );
    }
  }

  void _parseSingleBlock(String block, List<ManualQuestionDraft> list) {
    int correctIdx = 0;
    final ansMatch = RegExp(r'(?:Đáp án|Key|Answer)[:\s]*([A-D])', caseSensitive: false).firstMatch(block);
    if (ansMatch != null) {
      final letter = ansMatch.group(1)!.toUpperCase();
      correctIdx = ['A', 'B', 'C', 'D'].indexOf(letter);
      if (correctIdx == -1) correctIdx = 0;
    }

    String explanation = '';
    final expMatch = RegExp(r'(?:Lời giải|Giải thích|Explanation)[:\s]*(.*)', caseSensitive: false, dotAll: true).firstMatch(block);
    if (expMatch != null) {
      explanation = expMatch.group(1)?.trim() ?? '';
    }

    final optAMatch = RegExp(r'[A][\.\:]\s*(.*?)(?=[B][\.\:]|\n|$)', dotAll: true).firstMatch(block);
    final optBMatch = RegExp(r'[B][\.\:]\s*(.*?)(?=[C][\.\:]|\n|$)', dotAll: true).firstMatch(block);
    final optCMatch = RegExp(r'[C][\.\:]\s*(.*?)(?=[D][\.\:]|\n|$)', dotAll: true).firstMatch(block);
    final optDMatch = RegExp(r'[D][\.\:]\s*(.*?)(?=(?:Đáp án|Key|Lời giải|\n\n|$))', dotAll: true, caseSensitive: false).firstMatch(block);

    final optA = optAMatch != null ? optAMatch.group(1)!.trim() : 'Phương án A';
    final optB = optBMatch != null ? optBMatch.group(1)!.trim() : 'Phương án B';
    final optC = optCMatch != null ? optCMatch.group(1)!.trim() : 'Phương án C';
    final optD = optDMatch != null ? optDMatch.group(1)!.trim() : 'Phương án D';

    String content = block;
    final firstOpt = block.indexOf(RegExp(r'\bA[\.\:]'));
    if (firstOpt != -1) {
      content = block.substring(0, firstOpt).trim();
    }

    list.add(ManualQuestionDraft(
      content: content.isNotEmpty ? content : 'Câu hỏi mới',
      options: [optA, optB, optC, optD],
      correctIndex: correctIdx,
      explanation: explanation.isNotEmpty ? explanation : 'Xem lại lý thuyết và các công thức liên quan.',
      difficulty: QuestionDifficulty.thongHieu,
      points: 0.5,
    ));
  }

  // =========================================================================
  // SUB-TAB 3: LIBRARY QUESTION BANK
  // =========================================================================
  Widget _buildLibraryBankTab() {
    final filtered = service.libraryItems.where((item) {
      if (_libraryFilterSubject != 'Tất cả' && item.subject != _libraryFilterSubject) {
        return false;
      }
      if (_searchController.text.isNotEmpty) {
        return item.title.toLowerCase().contains(_searchController.text.toLowerCase());
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Filter Toolbar
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Tìm kiếm bộ đề, chuyên đề, đề thi thử tốt nghiệp...',
                    prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textMuted),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _libraryFilterSubject,
                    dropdownColor: AppColors.card,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                    items: ['Tất cả', ...subjects]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _libraryFilterSubject = v);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Library Cards Grid
        LayoutBuilder(
          builder: (context, constraints) {
            int cols = constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 650 ? 2 : 1);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.25,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final item = filtered[index];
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.mossDeep,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.subject} • ${item.grade}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.mossAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppColors.gold, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${item.rating}',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: item.tags.map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.canvas,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '#$tag',
                              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                            ),
                          );
                        }).toList(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.questionsCount} câu • ${item.downloads} tải',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('✓ Đã nạp "${item.title}" vào danh sách bài thi của lớp!')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mossDark,
                              foregroundColor: AppColors.mossLight,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                            ),
                            child: const Text('Giao bài ngay', style: TextStyle(fontSize: 11.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _showShareExamDialog(ExamPaper exam) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: 580,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.mossAccent, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.mossGlow,
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  decoration: const BoxDecoration(
                    color: AppColors.mossDeep,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.mossAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.share, color: AppColors.mossAccent, size: 22),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Giao Bài Thi Trực Tuyến Cho Học Sinh',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Học sinh quét mã QR hoặc nhập Mã Phòng để bắt đầu làm bài',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.mossLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),

                // Body Content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Room Code Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.mossDeep,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.mossAccent.withOpacity(0.5)),
                              ),
                              child: const Icon(Icons.qr_code_2, size: 48, color: AppColors.mossAccent),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'MÃ PHÒNG THI (ROOM CODE)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.mossAccent,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    exam.examCode.isNotEmpty ? exam.examCode : 'EXAM-102',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${exam.subject} • ${exam.durationMinutes} phút • ${exam.questions.length} câu',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Direct Web Link Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.link, size: 18, color: AppColors.mossAccent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'https://examcheck.ai/room/${exam.examCode.isNotEmpty ? exam.examCode : 'EXAM-102'}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('✓ Đã sao chép link phòng thi vào bộ nhớ tạm!')),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Text(
                                  'Copy Link',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.mossLight),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Đóng', style: TextStyle(color: AppColors.textMuted)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                widget.onNavigateTab?.call(8);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.mossAccent,
                                foregroundColor: AppColors.background,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                              ),
                              icon: const Icon(Icons.school, size: 18),
                              label: const Text(
                                '🚀 Vào Làm Thử Với Tư Cách Học Sinh',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
