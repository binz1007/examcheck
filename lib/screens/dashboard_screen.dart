import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import '../widgets/bubble_mark.dart';
import '../widgets/omr_sheet.dart';
import '../widgets/press_effect.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final service = DataService();
  final currencyFormat = NumberFormat('#,##0', 'vi_VN');
  final scoreFormat = NumberFormat('0.0#', 'vi_VN');
  final oneDecimal = NumberFormat('0.0', 'vi_VN');

  // Khối studio trực tiếp: 0 phiếu vừa chấm, 1 giao đề, 2 điểm danh, 3 học phí
  int _studioTabIndex = 0;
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = constraints.maxWidth < 650 ? 16.0 : 32.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 24, pad, 96),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(),
                  const SizedBox(height: 24),
                  _buildKpiRow(),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, c) {
                      if (c.maxWidth > 950) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildRecentGradingSection()),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildLibrarySection()),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          _buildRecentGradingSection(),
                          const SizedBox(height: 24),
                          _buildLibrarySection(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ----------------- HERO -----------------
  Widget _buildHero() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        final intro = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              service.selectedClass,
              style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            Text(
              'Chấm phiếu trắc nghiệm, bài tự luận và theo dõi cả lớp ở một nơi',
              style: TextStyle(
                fontSize: isWide ? 32 : 26,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(
                'Quét phiếu tô 40 câu trong khoảng 0,3 giây, đối chiếu bài tự luận với barem, '
                'điểm danh và báo vắng cho phụ huynh qua Zalo, thu học phí bằng mã VietQR.',
                style: TextStyle(fontSize: 16, height: 1.6, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  height: 44,
                  child: PressEffect(
                    child: ElevatedButton.icon(
                      onPressed: () => widget.onNavigateTab(1),
                      icon: const Icon(Icons.document_scanner_outlined, size: 18),
                      label: const Text('Quét phiếu'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: PressEffect(
                    child: OutlinedButton(
                      onPressed: () => widget.onNavigateTab(2),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      child: const Text('Soạn đề'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

        final studio = _buildStudioCard();

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 8), child: intro),
              const SizedBox(height: 32),
              studio,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 5, child: intro),
            const SizedBox(width: 48),
            Expanded(flex: 6, child: studio),
          ],
        );
      },
    );
  }

  Widget _buildStudioCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.isDark
            ? null
            : const [BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Thanh tab như các ngăn trong cặp hồ sơ
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                _miniTab(0, 'Phiếu vừa chấm'),
                _miniTab(1, 'Giao đề'),
                _miniTab(2, 'Điểm danh'),
                _miniTab(3, 'Học phí'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              child: KeyedSubtree(
                key: ValueKey(_studioTabIndex),
                child: _buildStudioPane(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniTab(int index, String title) {
    final active = _studioTabIndex == index;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: PressEffect(
        child: InkWell(
          onTap: () => setState(() => _studioTabIndex = index),
          borderRadius: BorderRadius.circular(6),
          hoverColor: AppColors.cardHover,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: active ? AppColors.mossAccent : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                color: active ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paneTitle(String title, {String? trailing, Color? trailingColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: AppColors.mono(size: 12, color: trailingColor ?? AppColors.textMuted),
          ),
      ],
    );
  }

  Widget _note(String text) {
    return Row(
      children: [
        BubbleMark(size: 10, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
      ],
    );
  }

  Widget _buildStudioPane() {
    switch (_studioTabIndex) {
      case 0:
        if (service.omrResults.isEmpty) {
          return SizedBox(
            height: 160,
            child: Center(
              child: Text('Chưa có phiếu nào được chấm',
                  style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
            ),
          );
        }
        return OmrSheet(result: service.omrResults.first);

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _paneTitle('Giao đề cho lớp', trailing: '4 mã đề'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.description_outlined, color: AppColors.textMuted, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('De_Khao_Sat_Toan_12.docx',
                            style: AppColors.mono(size: 13, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('40 câu trắc nghiệm, có đáp án chi tiết',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Icon(Icons.check, color: AppColors.positive, size: 16),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: PressEffect(
                child: ElevatedButton(
                  onPressed: () => setState(() => _assignedSuccess = true),
                  child: const Text('Giao cho cả lớp'),
                ),
              ),
            ),
            if (_assignedSuccess) ...[
              const SizedBox(height: 12),
              _note('Đã giao đề cho 8 học sinh. Bài nộp sẽ được chấm tự động'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: PressEffect(
                  child: OutlinedButton(
                    onPressed: () => widget.onNavigateTab(8),
                    child: const Text('Mở phòng thi EXAM-102'),
                  ),
                ),
              ),
            ],
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _paneTitle(
              'Chạm tên để đánh vắng',
              trailing: 'Có mặt ${service.presentCount}/${service.attendanceList.length}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: service.attendanceList.take(6).map((item) {
                final isPresent = item.status == AttendanceStatus.present;
                return PressEffect(
                  child: InkWell(
                    onTap: () {
                      service.toggleAttendance(item.studentId);
                      setState(() => _attendanceSaveToast = null);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: isPresent ? AppColors.card : AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isPresent ? AppColors.border : AppColors.danger.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BubbleMark(
                            size: 10,
                            filled: isPresent,
                            color: isPresent ? AppColors.positive : AppColors.danger,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.studentName.split(' ').last,
                            style: TextStyle(
                              fontSize: 13,
                              color: isPresent ? AppColors.textPrimary : AppColors.danger,
                              decoration: isPresent ? null : TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: PressEffect(
                child: ElevatedButton(
                  onPressed: () {
                    final absent = service.saveAndNotifyParents();
                    setState(() {
                      _attendanceSaveToast = absent > 0
                          ? 'Đã lưu và nhắn Zalo cho $absent phụ huynh có con vắng hoặc đi trễ'
                          : 'Đã lưu. Cả lớp có mặt đầy đủ';
                    });
                  },
                  child: const Text('Lưu và báo phụ huynh'),
                ),
              ),
            ),
            if (_attendanceSaveToast != null) ...[
              const SizedBox(height: 12),
              _note(_attendanceSaveToast!),
            ],
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _paneTitle(
              'Thu học phí',
              trailing: 'Còn ${currencyFormat.format(service.totalTuitionRemaining)} đ',
              trailingColor: AppColors.warning,
            ),
            const SizedBox(height: 12),
            ...service.tuitionList.take(3).map((item) {
              return Container(
                height: 52,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.studentName,
                              style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            '${currencyFormat.format(item.totalFee)} đ · ${item.sessionsCount} buổi',
                            style: AppColors.mono(size: 12),
                          ),
                        ],
                      ),
                    ),
                    if (item.isPaid)
                      BubbleStatus('Đã thu', color: AppColors.positive)
                    else
                      SizedBox(
                        height: 32,
                        child: PressEffect(
                          child: OutlinedButton(
                            onPressed: () => service.payTuition(item.id),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              textStyle: AppTheme.withFont(
                                const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ),
                            child: const Text('Ghi nhận đã thu'),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        );
    }
  }

  // ----------------- KPI -----------------
  Widget _buildKpiRow() {
    final total = service.attendanceList.length;
    final attendanceRate = total == 0 ? 0.0 : service.presentCount / total * 100;

    final cards = [
      _kpiCard(
        label: 'Bài đã chấm',
        value: currencyFormat.format(service.omrResults.length + 1420),
        change: '+18,4% so với tuần trước',
        tone: AppColors.success,
      ),
      _kpiCard(
        label: 'Điểm trung bình lớp',
        value: oneDecimal.format(service.avgExamScore),
        unit: '/10',
        change: 'Top 5 toàn khối',
      ),
      _kpiCard(
        label: 'Chuyên cần hôm nay',
        value: '${oneDecimal.format(attendanceRate)}%',
        change: service.absentCount == 0 ? 'Đủ cả lớp' : '${service.absentCount} học sinh vắng',
        tone: service.absentCount == 0 ? null : AppColors.warning,
      ),
      _kpiCard(
        label: 'Học phí đã thu',
        value: currencyFormat.format(service.totalTuitionCollected),
        unit: 'đ',
        change: 'Còn ${currencyFormat.format(service.totalTuitionRemaining)} đ chưa thu',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth < 600 ? 1 : (constraints.maxWidth < 950 ? 2 : 4);
        const gap = 16.0;
        final width = ((constraints.maxWidth - gap * (perRow - 1)) / perRow).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards.map((c) => SizedBox(width: width, child: c)).toList(),
        );
      },
    );
  }

  Widget _kpiCard({
    required String label,
    required String value,
    String? unit,
    required String change,
    Color? tone,
  }) {
    return Container(
      height: 128,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  height: 1,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
              ],
            ],
          ),
          Text(
            change,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: tone ?? AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  // ----------------- SECTION SHELL -----------------
  Widget _section({
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                  ],
                ),
              ),
              PressEffect(
                child: TextButton(onPressed: onAction, child: Text(actionLabel)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  // ----------------- KẾT QUẢ CHẤM GẦN NHẤT -----------------
  Widget _buildRecentGradingSection() {
    final items = service.omrResults.take(5).toList();
    return _section(
      title: 'Kết quả chấm gần nhất',
      subtitle: 'Phiếu trắc nghiệm và bài tự luận',
      actionLabel: 'Xem tất cả',
      onAction: () => widget.onNavigateTab(1),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppColors.border),
            _resultRow(items[i]),
          ],
        ],
      ),
    );
  }

  Widget _resultRow(OmrGradingResult item) {
    final low = item.score < 5;
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.elevated, shape: BoxShape.circle),
            child: Text(
              item.studentName.split(' ').last[0],
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.studentName,
                    style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  '${item.studentCode} · ${item.examCode} · ${item.processingSeconds.toStringAsFixed(2).replaceAll('.', ',')} giây',
                  style: AppColors.mono(size: 12),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 96,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  scoreFormat.format(item.score),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: low ? AppColors.danger : AppColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text('${item.correctCount}/${item.totalCount} câu',
                    style: AppColors.mono(size: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------- THƯ VIỆN ĐỀ -----------------
  Widget _buildLibrarySection() {
    final items = service.libraryItems.take(4).toList();
    return _section(
      title: 'Đề được tải nhiều',
      subtitle: 'Kho đề trắc nghiệm theo chuẩn Bộ GD&ĐT',
      actionLabel: 'Kho đề',
      onAction: () => widget.onNavigateTab(2),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text('${i + 1}', style: AppColors.mono(size: 13)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${items[i].subject} · ${items[i].grade}',
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ),
                            Icon(Icons.download_outlined, size: 14, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Text(currencyFormat.format(items[i].downloads),
                                style: AppColors.mono(size: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
