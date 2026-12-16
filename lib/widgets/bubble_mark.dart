import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Dấu riêng của ExamCheck: một ô tròn như trên phiếu tô trắc nghiệm.
/// Ô tô kín là "đã có / đang bật", ô rỗng là "chưa".
/// Dùng làm logo và làm dấu trạng thái thay cho badge hay emoji.
class BubbleMark extends StatelessWidget {
  final double size;
  final bool filled;
  final Color? color;

  const BubbleMark({super.key, this.size = 10, this.filled = true, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.mossAccent;
    final ring = size >= 14 ? 1.5 : 1.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c, width: ring),
      ),
      padding: EdgeInsets.all(size >= 14 ? 2.5 : 1.5),
      child: filled
          ? DecoratedBox(decoration: BoxDecoration(color: c, shape: BoxShape.circle))
          : null,
    );
  }
}

/// Nhãn trạng thái nhỏ: ô tô chì và chữ, không có nền pill.
class BubbleStatus extends StatelessWidget {
  final String label;
  final Color? color;
  final bool filled;

  const BubbleStatus(this.label, {super.key, this.color, this.filled = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BubbleMark(size: 10, filled: filled, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
