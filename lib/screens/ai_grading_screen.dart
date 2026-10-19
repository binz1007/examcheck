import 'dart:math';
import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';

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
    _tabController = TabController(length: 3, vsync: this);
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
            side: const BorderSide(color: AppColors.mossAccent),
          ),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.mossAccent, size: 20),
              const SizedBox(width: 10),
              Text(
                '✓ AI đã quét & chấm xong bài ${newResult.studentName} • Điểm: ${newResult.score}/10 (0.32s)',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                  icon: Icon(Icons.document_scanner, size: 18),
                  text: 'Chấm Trắc Nghiệm OMR AI (Phiếu Tô)',
                ),
                Tab(
                  icon: Icon(Icons.draw, size: 18),
                  text: 'Chấm Tự Luận AI Vision (Chữ Viết Tay & Barem)',
                ),
                Tab(
                  icon: Icon(Icons.shield_outlined, size: 18),
                  text: 'Chấm Online & Giám Sát Chống Gian Lận',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Content of Selected Tab
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              if (_tabController.index == 0) {
                return _buildOmrScannerTab();
              } else if (_tabController.index == 1) {
                return _buildEssayGradingTab();
              } else {
                return _buildOnlineProctoringTab();
              }
            },
          ),
        ],
      ),
    );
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
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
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
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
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
                              style: const TextStyle(
                                color: AppColors.mossAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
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
                            const Text(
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
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.mossAccent,
                                  fontWeight: FontWeight.bold,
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
                      ElevatedButton.icon(
                        onPressed: () => _openLiveCameraScannerModal(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mossAccent,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          elevation: 3,
                        ),
                        icon: const Icon(Icons.camera_alt_rounded, size: 16),
                        label: const Text(
                          '📸 Quét Camera (Điện Thoại)',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('📂 Đã mở hộp thoại chọn tệp ảnh phiếu tô hoặc PDF (batch)...'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.upload_file, size: 16),
                        label: const Text('Tải ảnh phiếu tô'),
                      ),
                      ElevatedButton.icon(
                        onPressed: service.isScanning ? null : _runAiScanSimulation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.mossAccent,
                          side: const BorderSide(color: AppColors.mossAccent),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                        icon: service.isScanning
                            ? const SizedBox(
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
                              : '⚡ Quét & Chấm Thử AI',
                          style: const TextStyle(fontWeight: FontWeight.w800),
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
            gradient: LinearGradient(
              colors: [
                AppColors.mossPrimary.withOpacity(0.35),
                AppColors.card,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: AppColors.mossAccent.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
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
                        child: const Icon(Icons.document_scanner_rounded, color: AppColors.mossAccent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Chấm Bằng Camera Điện Thoại',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.mossAccent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'LIVE AI',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.background,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Đưa camera quét phiếu trắc nghiệm — lập tức hiện Tên học sinh và Điểm số sau 0.3s',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isCompact) const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _openLiveCameraScannerModal(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossAccent,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 2,
                    ),
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text(
                      'Bật Khung Quét Camera',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 15,
            offset: Offset(0, 4),
          ),
        ],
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
                child: const Icon(Icons.qr_code_scanner, color: AppColors.mossAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PHIẾU TRẢ LỜI TRẮC NGHIỆM AI • ${result.studentName}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mã đề nhận diện: ${result.examCode} • SBD: ${result.studentCode} • Tốc độ: ${result.processingSeconds}s',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.mossAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.mossAccent),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, size: 14, color: AppColors.mossAccent),
                    const SizedBox(width: 4),
                    Text(
                      'Độ tin cậy: ${(result.bubbles.first.confidence * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mossAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24, color: AppColors.border),

          // Legend
          Row(
            children: [
              _legendItem(const Color(0xFF22C55E), 'Tô ĐÚNG'),
              const SizedBox(width: 14),
              _legendItem(const Color(0xFFEF4444), 'Tô SAI (đáp án chuẩn bên cạnh)'),
              const SizedBox(width: 14),
              _legendItem(const Color(0xFFFBBF24), 'Tô mờ / Nghi vấn'),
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
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: bubble.isCorrect
                ? Colors.transparent
                : const Color(0xFF3B1515).withOpacity(0.4),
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
                    fontWeight: FontWeight.bold,
                    color: bubble.isCorrect
                        ? AppColors.textMuted
                        : const Color(0xFFEF4444),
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
                    bgColor = const Color(0xFF22C55E);
                    borderColor = const Color(0xFF22C55E);
                    textColor = Colors.white;
                  } else {
                    bgColor = const Color(0xFFEF4444);
                    borderColor = const Color(0xFFEF4444);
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
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isChosen ? FontWeight.w900 : FontWeight.w500,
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Báo Cáo Điểm Số AI',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Đã Khóa Điểm',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.mossAccent,
                    fontWeight: FontWeight.bold,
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
                  boxShadow: const [
                    BoxShadow(color: AppColors.mossGlow, blurRadius: 12),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '${result.score}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                    const Text(
                      'THANG ĐIỂM 10',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.mossLight,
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
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tỷ lệ chính xác: ${result.accuracyRate.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 12, color: AppColors.mossAccent),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Thời gian nhận diện: ${result.processingSeconds} giây',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
                const Icon(Icons.psychology, color: AppColors.mossAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.aiFeedback,
                    style: const TextStyle(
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
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('📲 Đã gửi tin nhắn thông báo điểm qua Zalo cho Phụ Huynh!')),
                    );
                  },
                  icon: const Icon(Icons.share, size: 14),
                  label: const Text('Gửi Zalo PH', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✓ Đã cập nhật điểm vào Sổ Điểm Học Bạ của lớp!')),
                    );
                  },
                  icon: const Icon(Icons.save, size: 14),
                  label: const Text('Lưu Sổ Điểm', style: TextStyle(fontSize: 12)),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Danh Sách Bài Đã Chấm (${service.omrResults.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Icon(Icons.filter_list, size: 16, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: service.omrResults.length,
            separatorBuilder: (_, __) => const Divider(color: AppColors.border, height: 12),
            itemBuilder: (context, index) {
              final item = service.omrResults[index];
              final isSelected = _selectedOmr?.id == item.id;
              return InkWell(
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
                        backgroundColor: AppColors.mossDark,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.mossLight,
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
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${item.studentCode} · ${item.examCode}',
                              style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${item.score}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: item.score >= 8.5 ? AppColors.mossAccent : AppColors.gold,
                        ),
                      ),
                    ],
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
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mossDeep,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
                ),
                child: const Icon(Icons.history_edu, color: AppColors.mossAccent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      essay.examTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Đề bài: "${essay.topic}"',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.mossLight),
                    ),
                  ],
                ),
              ),
              // Switch Student Essay
              Container(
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
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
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
            ],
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
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Bài Làm Của Thí Sinh (Đã OCR Văn Bản)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.mossDeep,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Độ Nguyên Bản: ${essay.originalityPercentage}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.mossAccent,
                                  fontWeight: FontWeight.bold,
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
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.7,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Nhận Xét Sư Phạm Toàn Diện:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.mossAccent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          essay.summaryFeedback,
                          style: const TextStyle(
                            fontSize: 12.5,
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
                                  const Text(
                                    '✓ Điểm Mạnh Nổi Bật:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF22C55E),
                                    ),
                                  ),
                                  ...essay.strengths.map((s) => Text(
                                        '• $s',
                                        style: const TextStyle(
                                            fontSize: 11.5, color: AppColors.textMuted),
                                      )),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '⚠ Điểm Cần Cải Thiện:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                  ...essay.improvements.map((im) => Text(
                                        '• $im',
                                        style: const TextStyle(
                                            fontSize: 11.5, color: AppColors.textMuted),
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
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Barem Điểm Chi Tiết (Rubric)',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${essay.totalScore} / ${essay.maxScore}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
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
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${c.awardedScore}/${c.maxScore}đ',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.mossLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                LinearProgressIndicator(
                                  value: pct,
                                  backgroundColor: AppColors.card,
                                  color: AppColors.mossAccent,
                                  minHeight: 4,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  c.comment,
                                  style: const TextStyle(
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
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✓ Giáo viên đã phê duyệt điểm tự luận & lưu vào học bạ!'),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mossAccent,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            icon: const Icon(Icons.verified, size: 18),
                            label: const Text(
                              'Phê Duyệt & Khóa Điểm Tự Luận',
                              style: TextStyle(fontWeight: FontWeight.w800),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giám Sát Bài Thi Trực Tuyến & Cảnh Báo Bất Thường',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF22C55E)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.fiber_manual_record, color: Color(0xFF22C55E), size: 10),
                    SizedBox(width: 6),
                    Text(
                      'Hệ Thống Đang Trực Tiếp',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF22C55E),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Table(
            border: TableBorder.all(color: AppColors.border, width: 1, borderRadius: BorderRadius.circular(10)),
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
                decoration: const BoxDecoration(color: AppColors.canvas),
                children: [
                  _tableHead('Họ Tên Thí Sinh'),
                  _tableHead('Thời Gian Bắt Đầu'),
                  _tableHead('Tiến Độ Nộp'),
                  _tableHead('Cảnh Báo Chuyển Tab'),
                  _tableHead('Điểm AI Tạm Tính'),
                  _tableHead('Hành Động'),
                ],
              ),
              _proctorRow('Nguyễn Minh An', '08:00:15', '40/40 câu', '0 lần (An toàn)', '9.0 đ', false),
              _proctorRow('Trần Bảo Châu', '08:00:10', '40/40 câu', '0 lần (An toàn)', '9.5 đ', false),
              _proctorRow('Lê Quốc Dũng', '08:03:40', '32/40 câu', '3 lần rời màn hình', '7.25 đ', true),
              _proctorRow('Phạm Gia Hân', '08:00:05', '40/40 câu', '0 lần (An toàn)', '9.75 đ', false),
              _proctorRow('Vũ Hoàng Long', '08:01:20', '38/40 câu', '1 lần chuyển tab (12s)', '8.0 đ', true),
            ],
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
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: AppColors.mossLight,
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
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(time, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(progress, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            warning,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isSuspect ? FontWeight.w800 : FontWeight.w600,
              color: isSuspect ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            score,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.mossAccent,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
            ),
            child: const Text('Xem log', style: TextStyle(fontSize: 11)),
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
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.mossAccent.withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.mossAccent.withOpacity(0.12),
              blurRadius: 30,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // TOP HEADER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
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
                    child: const Icon(Icons.camera_alt_rounded, color: AppColors.mossAccent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quét Camera Chấm Phiếu Trắc Nghiệm',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Mã đề: ${widget.selectedExamCode} • Tự nhận diện và hiện điểm ngay',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                    tooltip: 'Đóng',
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.mossAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.mossAccent),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.mossAccent, size: 18),
                SizedBox(width: 8),
                Text(
                  '✓ ĐÃ QUÉT & CHẤM XONG BẰNG AI',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.mossAccent,
                    letterSpacing: 0.5,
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
              gradient: LinearGradient(
                colors: [
                  AppColors.mossPrimary.withOpacity(0.4),
                  AppColors.card,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.mossAccent.withOpacity(0.5), width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.mossAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.school_rounded, color: AppColors.background, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'HỌC SINH ĐƯỢC CHẤM:',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            res.studentName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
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
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.mossAccent.withOpacity(0.3)),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.mossGlow,
                  blurRadius: 20,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'KẾT QUẢ ĐIỂM SỐ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      res.score.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: AppColors.mossAccent,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '/ 10.0',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isGood ? const Color(0xFF16A34A).withOpacity(0.2) : const Color(0xFFEAB308).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isGood ? const Color(0xFF22C55E) : const Color(0xFFEAB308),
                    ),
                  ),
                  child: Text(
                    isGood ? '🌟 XẾP LOẠI: XUẤT SẮC' : '👍 XẾP LOẠI: ĐẠT YÊU CẦU',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isGood ? const Color(0xFF4ADE80) : const Color(0xFFFACC15),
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
                  color: const Color(0xFF22C55E),
                  title: 'Số câu đúng',
                  value: '${res.correctCount}/${res.totalCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStatTile(
                  icon: Icons.cancel_outlined,
                  color: const Color(0xFFEF4444),
                  title: 'Số câu sai',
                  value: '${res.totalCount - res.correctCount}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildResultStatTile(
                  icon: Icons.speed_rounded,
                  color: AppColors.mossAccent,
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
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.remove_red_eye_outlined, size: 18),
                  label: const Text('Xem Chi Tiết & Lưu', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _resetForNextScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossAccent,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Quét Tiếp Bài Khác ➔', style: TextStyle(fontWeight: FontWeight.w800)),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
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
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Camera dark background
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: const Color(0xFF040705),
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
                            'PHIẾU TRẮC NGHIỆM',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Colors.white.withOpacity(0.3),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Căn 4 góc giấy thi vào 4 góc xanh',
                            style: TextStyle(
                              fontSize: 10.5,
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
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mossAccent.withOpacity(0.9),
                                blurRadius: 10,
                                spreadRadius: 3,
                              ),
                            ],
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
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 4, backgroundColor: Colors.redAccent),
                              SizedBox(width: 6),
                              Text(
                                'LIVE CAMERA',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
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
                            const SizedBox(
                              width: 46,
                              height: 46,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.5,
                                color: AppColors.mossAccent,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'AI ĐANG NHẬN DIỆN VÀ CHẤM BÀI...',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppColors.mossAccent,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Đọc ô tô trắc nghiệm (0.3s)',
                              style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.7)),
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
                const Icon(Icons.person_search_rounded, color: AppColors.mossAccent, size: 20),
                const SizedBox(width: 10),
                const Text(
                  'Học sinh quét:',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textMuted),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStudentCode,
                      dropdownColor: AppColors.card,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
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
          ElevatedButton.icon(
            onPressed: _isScanning ? null : _triggerScan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mossAccent,
              foregroundColor: AppColors.background,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 4,
            ),
            icon: const Icon(Icons.center_focus_strong_rounded, size: 22),
            label: const Text(
              '⚡ BẤM QUÉT & CHẤM NGAY (0.3S)',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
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
