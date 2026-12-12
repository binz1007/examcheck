import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/all_models.dart';
import '../theme/app_theme.dart';

/// Phiếu trả lời trắc nghiệm đã chấm, vẽ lại từ kết quả nhận diện:
/// ô tô bút chì, vòng mực đỏ ở câu sai, vòng teal ở đáp án đúng.
class OmrSheet extends StatelessWidget {
  final OmrGradingResult result;

  const OmrSheet({super.key, required this.result});

  static const _options = ['A', 'B', 'C', 'D'];
  static final _scoreFormat = NumberFormat('0.0#', 'vi_VN');

  // Mực đỏ của giáo viên: chỉ dùng trong phiếu
  static const Color redInk = Color(0xFFC8372D);

  Color get _pencil => AppColors.isDark ? const Color(0xFFD9D3C7) : const Color(0xFF2B2724);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 440 ? 4 : 2;
        final perColumn = (result.totalCount / columns).ceil();
        final wrong = result.bubbles.where((b) => !b.isCorrect).map((b) => b.questionNumber).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phần đầu phiếu: thông tin học sinh và điểm bằng mực đỏ
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.studentName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'SBD ${result.studentCode} · ${result.examCode} · ${result.totalCount} câu',
                        style: AppColors.mono(size: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _scoreFormat.format(result.score),
                      style: const TextStyle(
                        fontSize: 32,
                        height: 1,
                        fontWeight: FontWeight.w500,
                        color: redInk,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${result.correctCount}/${result.totalCount} câu đúng',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 16),

            // Lưới câu trả lời
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(columns, (c) {
                final start = c * perColumn + 1;
                final end = (start + perColumn - 1).clamp(1, result.totalCount);
                return Column(
                  children: [
                    for (int q = start; q <= end; q++) _row(q),
                  ],
                );
              }),
            ),

            const SizedBox(height: 16),
            Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                _legendBubble(filled: true),
                const SizedBox(width: 6),
                Text('Học sinh tô', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(width: 16),
                _legendBubble(filled: false, ring: AppColors.mossAccent),
                const SizedBox(width: 6),
                Text('Đáp án đúng', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                const Spacer(),
                if (wrong.isNotEmpty)
                  Flexible(
                    child: Text(
                      'Sai câu ${wrong.take(6).join(', ')}${wrong.length > 6 ? '…' : ''}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: redInk),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _row(int q) {
    BubbleDetection? b;
    for (final x in result.bubbles) {
      if (x.questionNumber == q) {
        b = x;
        break;
      }
    }
    return SizedBox(
      height: 22,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$q',
              textAlign: TextAlign.right,
              style: AppColors.mono(size: 11),
            ),
          ),
          const SizedBox(width: 6),
          for (final opt in _options) ...[
            _bubble(opt, b),
            if (opt != 'D') const SizedBox(width: 3),
          ],
        ],
      ),
    );
  }

  Widget _bubble(String opt, BubbleDetection? b) {
    final chosen = b?.chosenOption == opt;
    final isWrongChoice = chosen && b?.isCorrect == false;
    final isMissedAnswer = b?.isCorrect == false && b?.correctOption == opt;
    final faint = chosen && b?.status == 'faint';

    Color ring = AppColors.border;
    double ringWidth = 1;
    if (isWrongChoice) {
      ring = redInk;
      ringWidth = 1.5;
    } else if (isMissedAnswer) {
      ring = AppColors.mossAccent;
      ringWidth = 1.5;
    }

    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: ringWidth),
      ),
      child: chosen
          ? Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _pencil.withValues(alpha: faint ? 0.35 : 0.9),
              ),
            )
          : Text(
              opt,
              style: TextStyle(
                fontSize: 8,
                height: 1,
                color: isMissedAnswer ? AppColors.mossAccent : AppColors.textMuted.withValues(alpha: 0.7),
              ),
            ),
    );
  }

  Widget _legendBubble({required bool filled, Color? ring}) {
    return Container(
      width: 12,
      height: 12,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring ?? AppColors.border, width: ring == null ? 1 : 1.5),
      ),
      child: filled
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: _pencil.withValues(alpha: 0.9)),
            )
          : null,
    );
  }
}
