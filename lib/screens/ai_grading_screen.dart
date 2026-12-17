import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/responsive_bar.dart';
import '../utils/format.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import '../widgets/press_effect.dart';
import 'gemini_grading_panel.dart';

class AiGradingScreen extends StatefulWidget {
  const AiGradingScreen({super.key});

  @override
  State<AiGradingScreen> createState() => _AiGradingScreenState();
}

class _AiGradingScreenState extends State<AiGradingScreen>
    with SingleTickerProviderStateMixin {
  final service = DataService();
  late TabController _tabController;

  // OMR Selected State
  OmrGradingResult? _selectedOmr;
  String _selectedExamCode = 'Mã 102';
  double _confidenceThreshold = 0.85;

  // Essay Selected State
  int _selectedEssayIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    service.addListener(_onServiceUpdate);
    if (service.omrResults.isNotEmpty) {
      _selectedOmr = service.omrResults.first;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  void _runAiScanSimulation() async {
    final students = [
      {'name': 'Nguyễn Minh An', 'code': 'HS-1201'},
      {'name': 'Trần Bảo Châu', 'code': 'HS-1202'},
      {'name': 'Vũ Hoàng Long', 'code': 'HS-1205'},
      {'name': 'Bùi Phương Nga', 'code': 'HS-1208'},
    ];
    final picked = (students..shuffle()).first;

    final newResult = await service.simulateScanOmr(
      studentName: picked['name']!,
      studentCode: picked['code']!,
      examCode: _selectedExamCode,
    );

    setState(() {
      _selectedOmr = newResult;
    });

    if (mounted) {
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
              Icon(Icons.check_circle, color: AppColors.positive, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'AI đã quét & chấm xong bài ${newResult.studentName} • Điểm: ${formatScore(newResult.score)}/10 (0,32 giây)',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _openLiveCameraScannerModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return LiveCameraOmrScannerDialog(
          selectedExamCode: _selectedExamCode,
          onResultGraded: (OmrGradingResult result) {
            setState(() {
              _selectedOmr = result;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Tab Navigation Bar
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: TabBar(
                splashBorderRadius: BorderRadius.circular(10),
                controller: _tabController,
                // Màn hẹp: tab cuộn ngang để nhãn không bị cắt
                isScrollable: MediaQuery.sizeOf(context).width < 720,
                tabAlignment: MediaQuery.sizeOf(context).width < 720
                    ? TabAlignment.start
                    : TabAlignment.fill,
                indicator: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textMuted,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.auto_awesome_outlined, size: 18),
                    text: 'Chấm bằng Gemini (ảnh thật)',
                  ),
                  Tab(
                    icon: Icon(Icons.document_scanner, size: 18),
                    text: 'Phiếu tô OMR (dữ liệu mẫu)',
                  ),
                  Tab(
                    icon: Icon(Icons.draw, size: 18),
                    text: 'Tự luận (dữ liệu mẫu)',
                  ),
                  Tab(
                    icon: Icon(Icons.shield_outlined, size: 18),
                    text: 'Giám sát thi online (dữ liệu mẫu)',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Content of Selected Tab
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              // Giữ bảng Gemini trong cây khi sang tab khác để không mất ảnh và kết quả vừa chấm
              final onGemini = _tabController.index == 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Offstage(offstage: !onGemini, child: const GeminiGradingPanel()),
                  if (!onGemini) _legacyTab(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Các tab mô phỏng cũ (dữ liệu mẫu).
  Widget _legacyTab() {
    if (_tabController.index == 1) return _buildOmrScannerTab();
    if (_tabController.index == 2) return _buildEssayGradingTab();
    return _buildOnlineProctoringTab();
  }

  // =========================================================================
  // TAB 1: OMR SCANNER
  // =========================================================================
  Widget _buildOmrScannerTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                children: [
                  Expanded(
                    flex: isWide ? 6 : 0,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Exam Selection
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: service.exams.first.title,
                              dropdownColor: AppColors.card,
                              style: AppTheme.withFont(TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              )),
                              items: service.exams.map((e) {
                                return DropdownMenuItem(
                                  value: e.title,
                                  child: Text(
                                    e.title.length > 35 ? '${e.title.substring(0, 35)}...' : e.title,
                                  ),
                                );
                              }).toList(),
                              onChanged: (_) {},
                            ),
                          ),
                        ),

                        // Exam Code Selection
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedExamCode,
                              dropdownColor: AppColors.card,
                              style: AppTheme.withFont(TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              )),
                              items: ['Mã 101', 'Mã 102', 'Mã 103', 'Mã 104', 'Tự nhận diện AI']
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedExamCode = val);
                              },
                            ),
                          ),
                        ),

                        // Confidence Filter
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Độ nhạy AI:',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.mossDeep,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${(_confidenceThreshold * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (!isWide) const SizedBox(height: 14),

                  // Action Buttons
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      PressEffect(
                        child: ElevatedButton.icon(
                          onPressed: () => _openLiveCameraScannerModal(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.mossPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.camera_alt_rounded, size: 16),
                          label: const Text(
                            'Quét camera (điện thoại)',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      PressEffect(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã mở hộp thoại chọn tệp ảnh phiếu tô hoặc PDF (batch)...'),
                              ),
                            );
                          },
                          icon: Icon(Icons.upload_file, size: 16),
                          label: Text('Tải ảnh phiếu tô'),
                        ),
                      ),
                      PressEffect(
                        child: ElevatedButton.icon(
                          onPressed: service.isScanning ? null : _runAiScanSimulation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.card,
                            foregroundColor: AppColors.mossAccent,
                            side: BorderSide(color: AppColors.mossAccent),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          ),
                          icon: service.isScanning
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.mossAccent,
                                  ),
                                )
                              : const Icon(Icons.auto_fix_high, size: 16),
                          label: Text(
                            service.isScanning
                                ? 'Đang quét AI (${(service.scanningProgress * 100).toInt()}%)...'
                                : 'Quét & chấm thử AI',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // Live Camera Auto-Grading Quick Banner (Mobile / Laptop)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final isCompact = c.maxWidth < 620;
              return Flex(
                direction: isCompact ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isCompact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.mossAccent.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
                        ),
                        child: Icon(Icons.document_scanner_rounded, color: AppColors.textMuted, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Chấm bằng camera điện thoại',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Đưa camera vào phiếu trắc nghiệm, tên học sinh và điểm hiện sau khoảng 0,3 giây',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isCompact) const SizedBox(height: 12),
                  PressEffect(
                    child: ElevatedButton.icon(
                      onPressed: () => _openLiveCameraScannerModal(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mossPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.videocam_rounded, size: 18),
                      label: const Text(
                        'Bật khung quét camera',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // MAIN GRID: OMR BUBBLE VISUALIZER & RESULT SCORECARD
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 920;
            return Flex(
              direction: isDesktop ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: OMR Paper Bubble Sheet Visualizer
                Expanded(
                  flex: isDesktop ? 6 : 0,
                  child: _buildOmrSheetVisualizer(),
                ),

                if (isDesktop) const SizedBox(width: 20),
                if (!isDesktop) const SizedBox(height: 20),

                // Right: Score Breakdown & Graded Students Table
                Expanded(
                  flex: isDesktop ? 4 : 0,
                  child: Column(
                    children: [
                      _buildOmrScoreCard(),
                      const SizedBox(height: 18),
                      _buildGradedStudentsList(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildOmrSheetVisualizer() {
    final result = _selectedOmr ?? service.omrResults.first;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of Sheet
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
                ),
                child: Icon(Icons.qr_code_scanner, color: AppColors.textMuted, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phiếu trả lời trắc nghiệm AI • ${result.studentName}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mã đề nhận diện: ${result.examCode} • SBD: ${result.studentCode} • Tốc độ: ${result.processingSeconds}s',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.positive.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.positive),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 14, color: AppColors.positive),
                    const SizedBox(width: 4),
                    Text(
                      'Độ tin cậy: ${(result.bubbles.first.confidence * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.positive,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Divider(height: 24, color: AppColors.border),

          // Legend
          Row(
            children: [
              _legendItem(AppColors.positive, 'Tô ĐÚNG'),
              const SizedBox(width: 14),
              _legendItem(AppColors.danger, 'Tô SAI (đáp án chuẩn bên cạnh)'),
              const SizedBox(width: 14),
              _legendItem(AppColors.warning, 'Tô mờ / Nghi vấn'),
            ],
          ),

          const SizedBox(height: 16),

          // 4 Columns of Bubbles (1-10, 11-20, 21-30, 31-40)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 550;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildBubbleColumn(result.bubbles, 1, 10)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildBubbleColumn(result.bubbles, 11, 20)),
                    if (isWide) ...[
                      const SizedBox(width: 12),
                      Expanded(child: _buildBubbleColumn(result.bubbles, 21, 30)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildBubbleColumn(result.bubbles, 31, 40)),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildBubbleColumn(List<BubbleDetection> bubbles, int start, int end) {
    return Column(
      children: List.generate(end - start + 1, (i) {
        final qNum = start + i;
        final bubble = bubbles.firstWhere(
          (b) => b.questionNumber == qNum,
          orElse: () => BubbleDetection(
            questionNumber: qNum,
            chosenOption: 'A',
            isCorrect: true,
            confidence: 0.98,
          ),
        );

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: bubble.isCorrect
                ? Colors.transparent
                : AppColors.danger.withOpacity(0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '$qNum.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: bubble.isCorrect
                        ? AppColors.textMuted
                        : AppColors.danger,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              ...['A', 'B', 'C', 'D'].map((letter) {
                final isChosen = bubble.chosenOption == letter;
                Color bgColor = Colors.transparent;
                Color borderColor = AppColors.borderLight;
                Color textColor = AppColors.textMuted;

                if (isChosen) {
                  if (bubble.isCorrect) {
                    bgColor = const Color(0xFF1A7F43);
                    borderColor = const Color(0xFF1A7F43);
                    textColor = Colors.white;
                  } else {
                    bgColor = const Color(0xFFC9234A);
                    borderColor = const Color(0xFFC9234A);
                    textColor = Colors.white;
                  }
                }

                return Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isChosen ? FontWeight.w600 : FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildOmrScoreCard() {
    final result = _selectedOmr ?? service.omrResults.first;

    return Container(
      padding: const EdgeInsets.all(20),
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
                'Báo cáo điểm số AI',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Đã khóa điểm',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.positive,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      formatScore(result.score),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Thang điểm 10',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đúng ${result.correctCount}/${result.totalCount} câu hỏi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tỷ lệ chính xác: ${result.accuracyRate.toStringAsFixed(1)}%',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Thời gian nhận diện: ${result.processingSeconds} giây',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.psychology, color: AppColors.textMuted, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.aiFeedback,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PressEffect(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã gửi tin nhắn thông báo điểm qua Zalo cho Phụ Huynh')),
                      );
                    },
                    icon: const Icon(Icons.share, size: 14),
                    label: const Text('Gửi Zalo PH', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PressEffect(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã cập nhật điểm vào Sổ Điểm Học Bạ của lớp')),
                      );
                    },
                    icon: const Icon(Icons.save, size: 14),
                    label: const Text('Lưu sổ điểm', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradedStudentsList() {
    return Container(
      padding: const EdgeInsets.all(20),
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
                'Danh sách bài đã chấm (${service.omrResults.length})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Icon(Icons.filter_list, size: 16, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: service.omrResults.length,
            separatorBuilder: (_, __) => Divider(color: AppColors.border, height: 12),
            itemBuilder: (context, index) {
              final item = service.omrResults[index];
              final isSelected = _selectedOmr?.id == item.id;
              return PressEffect(
                child: InkWell(
                  onTap: () => setState(() => _selectedOmr = item),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.mossDeep.withOpacity(0.5) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.mossAccent : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.elevated,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.studentName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${item.studentCode} · ${item.examCode}',
                                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatScore(item.score),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: item.score >= 8.5 ? AppColors.positive : AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: ESSAY AI VISION GRADING
  // =========================================================================
  Widget _buildEssayGradingTab() {
    final essay = service.essayResults[_selectedEssayIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Topic Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: ResponsiveBar(
            leading: Row(
              children: [
                Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
                ),
                child: Icon(Icons.history_edu, color: AppColors.textMuted, size: 24),
              ),
                const SizedBox(width: 14),
                Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      essay.examTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Đề bài: "${essay.topic}"',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              ],
            ),
            trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedEssayIndex,
                    dropdownColor: AppColors.card,
                    style: AppTheme.withFont(TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    )),
                    items: List.generate(service.essayResults.length, (idx) {
                      return DropdownMenuItem(
                        value: idx,
                        child: Text(service.essayResults[idx].studentName),
                      );
                    }),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedEssayIndex = val);
                    },
                  ),
                ),
              ),
          ),
        ),

        const SizedBox(height: 20),

        // Split View: Student Essay Submission & AI Rubric Evaluation
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 900;
            return Flex(
              direction: isDesktop ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Student Paper Preview with OCR Text
                Expanded(
                  flex: isDesktop ? 6 : 0,
                  child: Container(
                    padding: const EdgeInsets.all(22),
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
                            Expanded(
                              child: Text(
                                'Bài làm của thí sinh (đã OCR)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.mossDeep,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Độ nguyên bản: ${essay.originalityPercentage}%',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.positive,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            essay.studentText,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.7,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Nhận Xét Sư Phạm Toàn Diện:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          essay.summaryFeedback,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Điểm mạnh nổi bật:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.positive,
                                    ),
                                  ),
                                  ...essay.strengths.map((s) => Text(
                                        '• $s',
                                        style: TextStyle(
                                            fontSize: 12, color: AppColors.textMuted),
                                      )),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Điểm cần cải thiện:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warning,
                                    ),
                                  ),
                                  ...essay.improvements.map((im) => Text(
                                        '• $im',
                                        style: TextStyle(
                                            fontSize: 12, color: AppColors.textMuted),
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                if (isDesktop) const SizedBox(width: 20),
                if (!isDesktop) const SizedBox(height: 20),

                // Right: Rubric Criteria & Final Score Card
                Expanded(
                  flex: isDesktop ? 4 : 0,
                  child: Container(
                    padding: const EdgeInsets.all(22),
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
                              'Barem điểm chi tiết (rubric)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${formatScore(essay.totalScore)} / ${formatScore(essay.maxScore)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mossAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...essay.criteria.map((c) {
                          final pct = c.awardedScore / c.maxScore;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.canvas,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        c.name,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${formatScore(c.awardedScore)} / ${formatScore(c.maxScore)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                LinearProgressIndicator(
                                  value: pct,
                                  backgroundColor: AppColors.card,
                                  color: AppColors.textSecondary,
                                  minHeight: 4,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  c.comment,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: PressEffect(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Giáo viên đã phê duyệt điểm tự luận & lưu vào học bạ'),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.mossPrimary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(Icons.verified, size: 18),
                              label: const Text(
                                'Phê duyệt & khóa điểm tự luận',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // =========================================================================
  // TAB 3: ONLINE PROCTORING & MONITORING
  // =========================================================================
  Widget _buildOnlineProctoringTab() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResponsiveBar(
            leading: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giám sát bài thi trực tuyến & cảnh báo bất thường',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'AI tự động phát hiện chuyển tab, rời màn hình và đối chiếu IP/vị trí',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            trailing: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.positive.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.positive),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fiber_manual_record, color: AppColors.positive, size: 10),
                    SizedBox(width: 6),
                    Text(
                      'Hệ thống đang trực tiếp',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.positive,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Màn hẹp: bảng cuộn ngang thay vì bóp cột
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: constraints.maxWidth < 760 ? 760 : constraints.maxWidth,
                child: Table(
            border: TableBorder.all(color: AppColors.border, width: 1, borderRadius: BorderRadius.circular(10)),
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FlexColumnWidth(2.5),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(2.0),
              4: FlexColumnWidth(1.5),
              5: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: AppColors.canvas),
                children: [
                  _tableHead('Họ tên thí sinh'),
                  _tableHead('Thời gian bắt đầu'),
                  _tableHead('Tiến độ nộp'),
                  _tableHead('Cảnh báo chuyển tab'),
                  _tableHead('Điểm AI tạm tính'),
                  _tableHead('Nhật ký'),
                ],
              ),
              _proctorRow('Nguyễn Minh An', '08:00:15', '40/40 câu', '0 lần (An toàn)', '9,0', false),
              _proctorRow('Trần Bảo Châu', '08:00:10', '40/40 câu', '0 lần (An toàn)', '9,5', false),
              _proctorRow('Lê Quốc Dũng', '08:03:40', '32/40 câu', '3 lần rời màn hình', '7,25', true),
              _proctorRow('Phạm Gia Hân', '08:00:05', '40/40 câu', '0 lần (An toàn)', '9,75', false),
              _proctorRow('Vũ Hoàng Long', '08:01:20', '38/40 câu', '1 lần chuyển tab (12s)', '8,0', true),
            ],
          ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHead(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  TableRow _proctorRow(String name, String time, String progress, String warning, String score, bool isSuspect) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(time, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(progress, style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            warning,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSuspect ? FontWeight.w600 : FontWeight.w500,
              color: isSuspect ? AppColors.danger : AppColors.positive,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            score,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: PressEffect(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
              ),
              child: const Text('Xem', style: TextStyle(fontSize: 11)),
            ),
          ),
        ),
      ],
    );
  }
}

// =========================================================================
// LIVE CAMERA SCANNER MODAL (FOR MOBILE & LAPTOP WEBCAM)
// =========================================================================
class LiveCameraOmrScannerDialog extends StatefulWidget {
  final String selectedExamCode;
  final Function(OmrGradingResult result) onResultGraded;

  const LiveCameraOmrScannerDialog({
    super.key,
    required this.selectedExamCode,
    required this.onResultGraded,
  });

  @override
  State<LiveCameraOmrScannerDialog> createState() => _LiveCameraOmrScannerDialogState();
}

class _LiveCameraOmrScannerDialogState extends State<LiveCameraOmrScannerDialog>
    with SingleTickerProviderStateMixin {
  final service = DataService();
  late AnimationController _laserController;
  late Animation<double> _laserAnimation;

  bool _isScanning = false;
  bool _flashOn = false;
  OmrGradingResult? _latestResult;

  final List<Map<String, String>> _sampleStudents = [
    {'name': 'Nguyễn Văn A', 'code': 'HS-1210'},
    {'name': 'Nguyễn Minh An', 'code': 'HS-1201'},
    {'name': 'Trần Bảo Châu', 'code': 'HS-1202'},
    {'name': 'Vũ Hoàng Long', 'code': 'HS-1205'},
    {'name': 'Bùi Phương Nga', 'code': 'HS-1208'},
    {'name': 'Lê Quỳnh Như', 'code': 'HS-1215'},
    {'name': 'Đặng Tấn Phát', 'code': 'HS-1220'},
  ];

  late String _selectedStudentCode;
  final TextEditingController _customNameCtrl = TextEditingController(text: 'Nguyễn Văn A');

  @override
  void initState() {
    super.initState();
    _selectedStudentCode = _sampleStudents.first['code']!;
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _laserAnimation = CurvedAnimation(
      parent: _laserController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _laserController.dispose();
    _customNameCtrl.dispose();
    super.dispose();
  }

  void _triggerScan() async {
    if (_isScanning) return;
    setState(() {
      _isScanning = true;
    });

    // Determine student name & code
    String studentName;
    String studentCode;

    if (_selectedStudentCode == 'custom') {
      studentName = _customNameCtrl.text.trim().isEmpty ? 'Học sinh' : _customNameCtrl.text.trim();
      studentCode = 'HS-${1000 + Random().nextInt(8999)}';
    } else {
      final found = _sampleStudents.firstWhere(
        (s) => s['code'] == _selectedStudentCode,
        orElse: () => _sampleStudents.first,
      );
      studentName = found['name']!;
      studentCode = found['code']!;
    }

    // Simulate AI Camera Edge Detection & Bubble Recognition
    final result = await service.simulateScanOmr(
      studentName: studentName,
      studentCode: studentCode,
      examCode: widget.selectedExamCode,
    );

    widget.onResultGraded(result);

    if (mounted) {
      setState(() {
        _latestResult = result;
        _isScanning = false;
      });
    }
  }

  void _resetForNextScan() {
    setState(() {
      _latestResult = null;
      // Cycle to next student automatically for convenience when scanning batch
      final currentIndex = _sampleStudents.indexWhere((s) => s['code'] == _selectedStudentCode);
      if (currentIndex >= 0 && currentIndex < _sampleStudents.length - 1) {
        _selectedStudentCode = _sampleStudents[currentIndex + 1]['code']!;
        _customNameCtrl.text = _sampleStudents[currentIndex + 1]['name']!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dialogWidth = min(660.0, media.size.width - 24);
    final dialogHeight = min(740.0, media.size.height - 24);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Container(
        width: dialogWidth,
        height: dialogHeight,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mossAccent.withOpacity(0.6), width: 1.5),
        ),
        child: Column(
          children: [
            // TOP HEADER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mossAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.camera_alt_rounded, color: AppColors.textMuted, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quét camera chấm phiếu trắc nghiệm',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Mã đề: ${widget.selectedExamCode} • Tự nhận diện và hiện điểm ngay',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  PressEffect(
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: AppColors.textMuted),
                      tooltip: 'Đóng',
                    ),
                  ),
                ],
              ),
            ),

            // MAIN VIEW: EITHER RESULT OVERLAY OR LIVE CAMERA VIEWFINDER
            Expanded(
              child: _latestResult != null
                  ? _buildInstantResultOverlay(context)
                  : _buildCameraViewfinder(context),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // 1. INSTANT RESULT POPUP OVERLAY (HIỆN NGAY TÊN HỌC SINH VỚI SỐ ĐIỂM)
  // =========================================================================
  Widget _buildInstantResultOverlay(BuildContext context) {
    final res = _latestResult!;
    final isGood = res.score >= 8.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          // Success Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.positive.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.positive),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.positive, size: 18),
                SizedBox(width: 8),
                Text(
                  'Đã quét & chấm xong bằng AI',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.positive,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // STUDENT IDENTITY CARD (TÊN HỌC SINH NỔI BẬT)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.mossAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.school_rounded, color: AppColors.background, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Học sinh được chấm:',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            res.studentName,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildMetaChip(Icons.badge_outlined, 'SBD: ${res.studentCode}'),
                    _buildMetaChip(Icons.class_outlined, 'Lớp: ${res.className}'),
                    _buildMetaChip(Icons.description_outlined, res.examCode),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // SCORE DISPLAY CARD (SỐ ĐIỂM TO RÕ RÀNG)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.mossAccent.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  'Kết quả điểm số',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      formatScore(res.score),
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mossAccent,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/ 10.0',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isGood ? AppColors.positive.withOpacity(0.2) : AppColors.warning.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isGood ? AppColors.positive : AppColors.warning,
                    ),
                  ),
                  child: Text(
                    isGood ? 'Xếp loại: Xuất sắc' : 'Xếp loại: Đạt yêu cầu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isGood ? AppColors.positive : AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // STATS GRID
          Row(
            children: [
              Expanded(
                child: _buildResultStatTile(
                  icon: Icons.check_circle_outline,
                  color: AppColors.positive,
                  title: 'Số câu đúng',
                  value: '${res.correctCount}/${res.totalCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStatTile(
                  icon: Icons.cancel_outlined,
                  color: AppColors.danger,
                  title: 'Số câu sai',
                  value: '${res.totalCount - res.correctCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStatTile(
                  icon: Icons.speed_rounded,
                  color: AppColors.textSecondary,
                  title: 'Tốc độ quét',
                  value: '${res.processingSeconds}s',
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ACTIONS: SCAN NEXT PAPER OR VIEW FULL DETAILS
          Row(
            children: [
              Expanded(
                child: PressEffect(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(Icons.remove_red_eye_outlined, size: 18),
                    label: Text('Xem chi tiết & lưu', style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PressEffect(
                  child: ElevatedButton.icon(
                    onPressed: _resetForNextScan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: const Text('Quét tiếp bài khác', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildResultStatTile({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 2. LIVE CAMERA VIEWFINDER (GIAO DIỆN KHUNG NGẮM CAMERA QUÉT GIẤY THI)
  // =========================================================================
  Widget _buildCameraViewfinder(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          // CAMERA SIMULATION FRAME WITH SCANNING LASER
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  // Camera dark background
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: const Color(0xFF12110F),
                  ),

                  // Paper outline guide watermark
                  Center(
                    child: Container(
                      width: 280,
                      height: 380,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.02),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                          width: 1.5,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.description_rounded, size: 48, color: Colors.white.withOpacity(0.15)),
                          const SizedBox(height: 8),
                          Text(
                            'Phiếu trắc nghiệm',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Căn 4 góc giấy thi vào 4 góc xanh',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.25),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4 Glowing Green Corner Brackets
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: CustomPaint(
                        painter: ScannerCornerPainter(
                          color: AppColors.mossAccent,
                          cornerLength: 32,
                          strokeWidth: 3.5,
                        ),
                      ),
                    ),
                  ),

                  // Animated Sweeping Laser Line
                  AnimatedBuilder(
                    animation: _laserAnimation,
                    builder: (context, child) {
                      return Positioned(
                        top: 40 + (_laserAnimation.value * 280),
                        left: 30,
                        right: 30,
                        child: Container(
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: AppColors.mossAccent,
                          ),
                        ),
                      );
                    },
                  ),

                  // Status Bar at Top of Viewfinder
                  Positioned(
                    top: 14,
                    left: 14,
                    right: 14,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.danger.withOpacity(0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 4, backgroundColor: AppColors.danger),
                              SizedBox(width: 6),
                              Text(
                                'Live camera',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            PressEffect(
                              child: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _flashOn = !_flashOn;
                                  });
                                },
                                icon: Icon(
                                  _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                                  color: _flashOn ? AppColors.mossAccent : Colors.white70,
                                  size: 20,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black.withOpacity(0.6),
                                ),
                                tooltip: 'Bật/Tắt đèn Flash',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Scanning overlay if active
                  if (_isScanning)
                    Container(
                      color: Colors.black.withOpacity(0.65),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 46,
                              height: 46,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.5,
                                color: AppColors.mossAccent,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'AI đang nhận diện và chấm bài...',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mossAccent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Đọc ô tô trắc nghiệm (0.3s)',
                              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // SELECT STUDENT OR SCAN SIMULATION CONTROLS
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.person_search_rounded, color: AppColors.textMuted, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Học sinh quét:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStudentCode,
                      dropdownColor: AppColors.card,
                      style: AppTheme.withFont(TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      )),
                      isExpanded: true,
                      items: _sampleStudents.map((s) {
                        return DropdownMenuItem(
                          value: s['code'],
                          child: Text('${s['name']} (${s['code']})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedStudentCode = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // SHUTTER SCAN BUTTON
          PressEffect(
            child: ElevatedButton.icon(
              onPressed: _isScanning ? null : _triggerScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mossPrimary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              icon: const Icon(Icons.center_focus_strong_rounded, size: 22),
              label: const Text(
                'Bấm quét & chấm ngay (0.3s)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// CUSTOM PAINTER FOR CAMERA SCANNER 4 CORNERS
// =========================================================================
class ScannerCornerPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;

  ScannerCornerPainter({
    required this.color,
    required this.cornerLength,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Top-Left Corner
    canvas.drawLine(const Offset(0, 0), Offset(cornerLength, 0), paint);
    canvas.drawLine(const Offset(0, 0), Offset(0, cornerLength), paint);

    // Top-Right Corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), paint);

    // Bottom-Left Corner
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), paint);

    // Bottom-Right Corner
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
