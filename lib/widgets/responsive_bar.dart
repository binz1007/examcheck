import 'package:flutter/material.dart';

/// Thanh công cụ: màn rộng xếp ngang (leading giãn, trailing sát phải),
/// màn hẹp thì trailing xuống dòng dưới để không tràn khỏi thẻ.
class ResponsiveBar extends StatelessWidget {
  final Widget leading;
  final Widget trailing;
  final double breakpoint;

  const ResponsiveBar({
    super.key,
    required this.leading,
    required this.trailing,
    this.breakpoint = 720,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [leading, const SizedBox(height: 12), trailing],
          );
        }
        return Row(
          children: [
            Expanded(child: leading),
            const SizedBox(width: 12),
            trailing,
          ],
        );
      },
    );
  }
}
