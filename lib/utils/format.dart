import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final NumberFormat _scoreFormat = NumberFormat('0.0#', 'vi_VN');

/// Điểm theo kiểu Việt Nam: 9 -> "9,0", 8.75 -> "8,75".
String formatScore(num score) => _scoreFormat.format(score);

final RegExp _bold = RegExp(r'\*\*(.+?)\*\*', dotAll: true);

/// Đổi **chữ đậm** kiểu Markdown thành TextSpan, bỏ dấu # đầu dòng và dấu *
/// bọc cả câu, để tin nhắn của EduBot không lộ ký hiệu thô.
List<TextSpan> messageSpans(String text) {
  final source = text
      .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
      .replaceAll(RegExp(r'^-{3,}\s*$', multiLine: true), '')
      .replaceAllMapped(
        RegExp(r'^\*(?![\*\s])(.+[^\*])\*$', multiLine: true),
        (m) => m[1]!,
      );

  final spans = <TextSpan>[];
  var start = 0;
  for (final match in _bold.allMatches(source)) {
    if (match.start > start) {
      spans.add(TextSpan(text: source.substring(start, match.start)));
    }
    spans.add(TextSpan(
      text: match[1],
      style: const TextStyle(fontWeight: FontWeight.w600),
    ));
    start = match.end;
  }
  if (start < source.length) spans.add(TextSpan(text: source.substring(start)));
  return spans;
}
