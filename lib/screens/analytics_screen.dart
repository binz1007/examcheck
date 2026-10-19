import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final service = DataService();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.insights, color: AppColors.mossAccent, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phân Tích Phổ Điểm & Báo Cáo Chất Lượng Học Tập AI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Phân phối điểm chuẩn (Bell Curve), cảnh báo câu hỏi bẫy và đề xuất cải thiện',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Two-Column Grid: Bell Curve Chart & Topic Mastery
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 920;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left: Score Distribution Bar Chart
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
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Phổ Điểm Toàn Lớp (Thang 10)',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Độ lệch chuẩn: 0.82 (Tốt)',
                                style: TextStyle(fontSize: 11.5, color: AppColors.mossLight),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 240,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 10,
                                barTouchData: BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        const labels = ['< 5.0', '5.0-6.4', '6.5-7.9', '8.0-8.9', '9.0-10'];
                                        final idx = val.toInt();
                                        if (idx >= 0 && idx < labels.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(
                                              labels[idx],
                                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: 2,
                                      getTitlesWidget: (v, m) => Text(
                                        '${v.toInt()}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    ),
                                  ),
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (val) => FlLine(color: AppColors.border, strokeWidth: 1),
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: [
                                  _barGroup(0, 1, const Color(0xFFEF4444)),
                                  _barGroup(1, 2, const Color(0xFFF59E0B)),
                                  _barGroup(2, 4, const Color(0xFF38BDF8)),
                                  _barGroup(3, 8, AppColors.mossPrimary),
                                  _barGroup(4, 5, AppColors.mossAccent),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (isWide) const SizedBox(width: 20),
                  if (!isWide) const SizedBox(height: 20),

                  // Right: Topic Mastery Progress Bars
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
                          const Text(
                            'Mức Độ Nắm Vững Theo Chuyên Đề',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _topicBar('Khảo Sát & Vẽ Đồ Thị Hàm Số', 0.88, AppColors.mossAccent),
                          _topicBar('Nguyên Hàm & Tích Phân Ứng Dụng', 0.74, AppColors.info),
                          _topicBar('Hình Học Không Gian & Oxyz', 0.62, AppColors.gold),
                          _topicBar('Số Phức & Cực Trị Số Phức', 0.79, AppColors.mossLight),
                          _topicBar('Mũ & Logarit Thực Tế', 0.85, AppColors.purple),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Trap Questions Warning & AI Recommendations
          Container(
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
                    Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Cảnh Báo Câu Hỏi Bẫy & Lỗi Sai Phổ Biến (Trap Questions)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _trapQuestionItem(
                  'Câu 34 (Mã 102)',
                  '58% học sinh chọn nhầm phương án B thay vì D do quên điều kiện xác định của biểu thức dưới dấu căn logarit.',
                  'Đề xuất: Dành 10 phút đầu buổi tiếp theo để nhấn mạnh bẫy tập xác định của hàm số chứa logarit.',
                ),
                const SizedBox(height: 12),
                _trapQuestionItem(
                  'Câu 39 (Mã 102)',
                  '42% học sinh bị sai số ở bước đổi biến số tích phân từng phần do nhầm dấu trừ của công thức.',
                  'Đề xuất: Giao bài tập về nhà mini 5 câu củng cố quy tắc dấu trong phương pháp tích phân từng phần.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 24,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _topicBar(String topic, double pct, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(topic, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              Text('${(pct * 100).toInt()}%', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.canvas,
            color: color,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _trapQuestionItem(String q, String detail, String advice) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(q, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.warning)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(detail, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('💡 $advice', style: const TextStyle(fontSize: 11.5, color: AppColors.mossLight, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
