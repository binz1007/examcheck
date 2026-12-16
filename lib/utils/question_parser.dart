/// Một câu hỏi đọc được từ văn bản giáo viên dán vào.
class QuestionDraft {
  final String content;
  final List<String> options;
  final int? correctIndex;
  final String explanation;

  const QuestionDraft({
    required this.content,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  /// Lý do câu này chưa dùng được, hoặc null nếu ổn.
  String? get problem {
    if (content.isEmpty) return 'Thiếu nội dung câu hỏi';
    if (options.length < 2) return 'Cần ít nhất lựa chọn A và B';
    if (options.any((o) => o.isEmpty)) return 'Có lựa chọn đang trống';
    if (correctIndex == null) return 'Thiếu đáp án đúng';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'content': content,
        'options': options,
        'correct_index': correctIndex,
        'explanation': explanation,
      };
}

const String _letters = 'ABCDEF';

final RegExp _questionStart =
    RegExp(r'^[ \t]*(?:câu|question|bài)\s*\d+\s*[:.)]', caseSensitive: false, multiLine: true);
final RegExp _answerLine =
    RegExp(r'^[ \t]*(?:đáp án(?: đúng)?(?: là)?|answer|key)[ \t]*[:.]?[ \t]*([A-F])(?![\p{L}\d]).*$',
        caseSensitive: false, multiLine: true, unicode: true);
final RegExp _explanationStart =
    RegExp(r'^[ \t]*(?:lời giải|giải thích|explanation)\s*[:.]', caseSensitive: false, multiLine: true);

/// Đọc đề dạng "Câu 1: ... A. ... B. ... Đáp án: A". Đáp án đúng cũng có thể
/// đánh dấu * ngay trước chữ cái. Câu thiếu đáp án vẫn được trả về để báo cho giáo viên,
/// không tự đoán là A.
List<QuestionDraft> parseQuestions(String text) {
  final source = text.replaceAll('\r\n', '\n').replaceAll(' ', ' ');
  final starts = _questionStart.allMatches(source).toList();
  if (starts.isEmpty) return const [];
  return [
    for (var i = 0; i < starts.length; i++)
      _parseBlock(source.substring(
        starts[i].end,
        i + 1 < starts.length ? starts[i + 1].start : source.length,
      )),
  ];
}

QuestionDraft _parseBlock(String block) {
  var body = block;
  var explanation = '';
  int? correct;

  final answer = _answerLine.firstMatch(body);
  if (answer != null) {
    correct = _letters.indexOf(answer[1]!.toUpperCase());
    body = body.replaceRange(answer.start, answer.end, '');
  }
  final explained = _explanationStart.firstMatch(body);
  if (explained != null) {
    explanation = body.substring(explained.end).trim();
    body = body.substring(0, explained.start);
  }

  // Tìm lần lượt A, B, C... Lựa chọn có thể nằm riêng dòng hoặc chung một dòng.
  final markers = <Match>[];
  var from = 0;
  for (var i = 0; i < _letters.length; i++) {
    final marker = _findMarker(body, _letters[i], from, lineStartFirst: i == 0);
    if (marker == null) break;
    if (marker[1] == '*') correct = i;
    markers.add(marker);
    from = marker.end;
  }

  final options = <String>[
    for (var i = 0; i < markers.length; i++)
      _clean(body.substring(markers[i].end, i + 1 < markers.length ? markers[i + 1].start : body.length)),
  ];
  return QuestionDraft(
    content: (markers.isEmpty ? body : body.substring(0, markers.first.start)).trim(),
    options: options,
    correctIndex: correct != null && correct < options.length ? correct : null,
    explanation: explanation,
  );
}

Match? _findMarker(String text, String letter, int from, {required bool lineStartFirst}) {
  final atLineStart = RegExp('^[ \\t]*(\\*?)$letter[.)]\\s*', multiLine: true);
  final anywhere = RegExp('(?:^|\\s)(\\*?)$letter[.)]\\s*', multiLine: true);
  if (lineStartFirst) {
    for (final match in atLineStart.allMatches(text, from)) {
      return match;
    }
  }
  for (final match in anywhere.allMatches(text, from)) {
    return match;
  }
  return null;
}

String _clean(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();
