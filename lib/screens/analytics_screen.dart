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
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.insights, color: AppColors.textMuted, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phân tích phổ điểm & báo cáo chất lượng học tập AI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
                                'Phổ điểm toàn lớp (thang 10)',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Độ lệch chuẩn: 0.82 (Tốt)',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                                              style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500),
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
                                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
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
                                  _barGroup(0, 1, AppColors.chartNeutral),
                                  _barGroup(1, 2, AppColors.chartNeutral),
                                  _barGroup(2, 4, AppColors.chartNeutral),
                                  // Nhóm đông nhất mang màu nhấn, các nhóm khác trung tính
                                  _barGroup(3, 8, AppColors.mossAccent),
                                  _barGroup(4, 5, AppColors.chartNeutral),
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
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mức độ nắm vững theo chuyên đề',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _topicBar('Khảo sát & vẽ đồ thị hàm số', 0.88, AppColors.textSecondary),
                          _topicBar('Nguyên hàm & tích phân ứng dụng', 0.74, AppColors.textSecondary),
                          _topicBar('Hình học không gian & Oxyz', 0.62, AppColors.gold),
                          _topicBar('Số phức & cực trị số phức', 0.79, AppColors.textSecondary),
                          _topicBar('Mũ & logarit thực tế', 0.85, AppColors.textSecondary),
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
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Cảnh báo câu hỏi bẫy & lỗi sai phổ biến (trap questions)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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
              Text(topic, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              Text('${(pct * 100).toInt()}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(q, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.warning)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(detail, style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(advice, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
