import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'educational_ai_service.dart';

/// Gemini đọc ảnh bài làm. Gemini chỉ đọc ô đã tô hoặc chữ viết;
/// với trắc nghiệm, điểm do máy tự so với đáp án để không phụ thuộc AI cộng trừ.
class GeminiGrader {
  static const String _apiRoot = 'https://generativelanguage.googleapis.com/v1beta';
  static const String _model = 'gemini-flash-latest';

  /// Ảnh gửi đi dưới dạng base64 (to thêm 1/3), giới hạn yêu cầu của Gemini là 20 MB.
  static const int maxImageBytes = 14 * 1024 * 1024;

  final EducationalAiService _ai = EducationalAiService();

  Future<bool> hasKey() async {
    await _ai.init();
    return _ai.hasGeminiApiKey;
  }

  /// Đọc phiếu trắc nghiệm rồi chấm theo [answerKey] (mỗi ký tự là đáp án một câu, A–D).
  Future<MultipleChoiceResult> gradeMultipleChoice({
    required Uint8List image,
    required String mimeType,
    required String answerKey,
  }) async {
    final key = answerKey.toUpperCase().replaceAll(RegExp(r'[^A-D]'), '');
    if (key.isEmpty) throw const GradingException('Bạn cần nhập đáp án, ví dụ ABCDA...');

    final prompt = '''Ảnh là phiếu trả lời trắc nghiệm của một học sinh Việt Nam, gồm ${key.length} câu, mỗi câu có các lựa chọn A, B, C, D.
Hãy đọc:
- Họ tên, số báo danh hoặc mã học sinh, mã đề nếu có ghi trên phiếu (không có thì để chuỗi rỗng).
- Với mỗi câu từ 1 đến ${key.length}: ô học sinh đã tô, khoanh hoặc viết (A, B, C hoặc D). Bỏ trống thì trả về chuỗi rỗng. Tô từ hai ô trở lên thì trả về "X".
- Đặt unclear = true cho câu bị mờ, bị che hoặc bạn không chắc.
Chỉ đọc đúng những gì học sinh làm trên phiếu. Không tự giải đề, không đoán đáp án đúng.
Nếu ảnh không phải phiếu trắc nghiệm, trả về answers rỗng và ghi lý do vào notes.''';

    final data = await _ask(image, mimeType, prompt, {
      'type': 'OBJECT',
      'properties': {
        'studentName': {'type': 'STRING'},
        'studentCode': {'type': 'STRING'},
        'examCode': {'type': 'STRING'},
        'answers': {
          'type': 'ARRAY',
          'items': {
            'type': 'OBJECT',
            'properties': {
              'question': {'type': 'INTEGER'},
              'choice': {'type': 'STRING'},
              'unclear': {'type': 'BOOLEAN'},
            },
            'required': ['question', 'choice'],
          },
        },
        'notes': {'type': 'STRING'},
      },
      'required': ['answers'],
    });

    final read = <int, ({String choice, bool unclear})>{};
    for (final a in (data['answers'] as List? ?? const [])) {
      final q = (a['question'] as num?)?.toInt();
      if (q == null || q < 1 || q > key.length) continue;
      final choice = (a['choice'] as String? ?? '').trim().toUpperCase();
      read[q] = (choice: RegExp(r'^[A-DX]$').hasMatch(choice) ? choice : '', unclear: a['unclear'] == true);
    }
    if (read.isEmpty) {
      final notes = (data['notes'] as String? ?? '').trim();
      throw GradingException(notes.isEmpty
          ? 'Gemini không đọc được ô tô nào trên ảnh. Bạn chụp lại rõ hơn, thẳng và đủ sáng nhé.'
          : 'Gemini không đọc được phiếu: $notes');
    }

    final answers = [
      for (var q = 1; q <= key.length; q++)
        MultipleChoiceAnswer(
          question: q,
          choice: read[q]?.choice ?? '',
          correct: key[q - 1],
          unclear: read[q]?.unclear ?? true,
        ),
    ];
    return MultipleChoiceResult(
      studentName: (data['studentName'] as String? ?? '').trim(),
      studentCode: (data['studentCode'] as String? ?? '').trim(),
      examCode: (data['examCode'] as String? ?? '').trim(),
      answers: answers,
      notes: (data['notes'] as String? ?? '').trim(),
    );
  }

  /// Đọc bài tự luận viết tay và chấm theo barem. Điểm là gợi ý, giáo viên duyệt lại.
  Future<EssayResult> gradeEssay({
    required Uint8List image,
    required String mimeType,
    required String question,
    required String rubric,
    required double maxScore,
  }) async {
    final prompt = '''Bạn là giáo viên Việt Nam chấm bài tự luận. Ảnh là bài làm viết tay của học sinh.
Đề bài: ${question.trim().isEmpty ? '(giáo viên không nhập, hãy đọc đề nếu có trong ảnh)' : question.trim()}
Barem chấm (tổng $maxScore điểm):
${rubric.trim().isEmpty ? '(không có barem chi tiết, hãy chấm theo nội dung, lập luận và trình bày)' : rubric.trim()}

Hãy:
1. Chép lại nguyên văn bài làm vào transcript (giữ lỗi chính tả của học sinh, chỗ không đọc được ghi [không rõ]).
2. Chấm từng ý theo barem vào criteria, mỗi ý có điểm đạt được và điểm tối đa.
3. Tổng điểm score không vượt quá $maxScore, làm tròn tới 0,25.
4. Nhận xét ngắn gọn, cụ thể cho học sinh vào feedback: làm tốt điều gì, thiếu gì, sửa thế nào.
Chỉ chấm những gì có trong bài làm. Nếu ảnh không phải bài làm, cho score = 0 và ghi lý do vào feedback.''';

    final data = await _ask(image, mimeType, prompt, {
      'type': 'OBJECT',
      'properties': {
        'transcript': {'type': 'STRING'},
        'score': {'type': 'NUMBER'},
        'feedback': {'type': 'STRING'},
        'criteria': {
          'type': 'ARRAY',
          'items': {
            'type': 'OBJECT',
            'properties': {
              'name': {'type': 'STRING'},
              'score': {'type': 'NUMBER'},
              'max': {'type': 'NUMBER'},
              'comment': {'type': 'STRING'},
            },
            'required': ['name', 'score', 'max'],
          },
        },
      },
      'required': ['transcript', 'score', 'feedback'],
    });

    final rawScore = (data['score'] as num?)?.toDouble() ?? 0;
    return EssayResult(
      transcript: (data['transcript'] as String? ?? '').trim(),
      score: ((rawScore.clamp(0, maxScore)) * 4).round() / 4,
      maxScore: maxScore,
      feedback: (data['feedback'] as String? ?? '').trim(),
      criteria: [
        for (final c in (data['criteria'] as List? ?? const []))
          EssayCriterion(
            name: (c['name'] as String? ?? '').trim(),
            score: (c['score'] as num?)?.toDouble() ?? 0,
            max: (c['max'] as num?)?.toDouble() ?? 0,
            comment: (c['comment'] as String? ?? '').trim(),
          ),
      ],
    );
  }

  Future<Map<String, dynamic>> _ask(
    Uint8List image,
    String mimeType,
    String prompt,
    Map<String, dynamic> schema,
  ) async {
    if (image.length > maxImageBytes) {
      throw const GradingException('Ảnh quá lớn (trên 14 MB). Bạn chụp lại với độ phân giải thấp hơn nhé.');
    }
    if (!await hasKey()) {
      throw const GradingException('Chưa có Gemini API key. Bạn nhập key ở mục Cài đặt trước nhé.');
    }

    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$_apiRoot/models/$_model:generateContent'),
            // Khoá nằm ở header, không nằm trong địa chỉ để khỏi lọt vào nhật ký
            headers: {'Content-Type': 'application/json', 'x-goog-api-key': _ai.geminiApiKey!.trim()},
            body: jsonEncode({
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    {
                      'inline_data': {'mime_type': mimeType.isEmpty ? 'image/jpeg' : mimeType, 'data': base64Encode(image)}
                    },
                    {'text': prompt},
                  ],
                }
              ],
              'generationConfig': {
                'temperature': 0,
                'responseMimeType': 'application/json',
                'responseSchema': schema,
              },
            }),
          )
          .timeout(const Duration(seconds: 90));
    } on TimeoutException {
      throw const GradingException('Gemini đọc ảnh quá lâu. Bạn thử lại nhé.');
    } catch (_) {
      throw const GradingException('Không kết nối được tới Gemini. Bạn kiểm tra mạng rồi thử lại nhé.');
    }

    if (response.statusCode != 200) throw GradingException(_explain(response));
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final parts = (body['candidates'] as List).first['content']['parts'] as List;
      final text = parts.where((p) => p['thought'] != true).map((p) => p['text'] as String? ?? '').join();
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      throw const GradingException('Gemini trả về kết quả không đọc được. Bạn thử chấm lại nhé.');
    }
  }

  String _explain(http.Response response) {
    if (response.body.contains('API_KEY_INVALID') || response.statusCode == 401) {
      return 'Gemini API key không đúng. Bạn kiểm tra lại key ở mục Cài đặt nhé.';
    }
    return switch (response.statusCode) {
      400 => 'Gemini không nhận ảnh này. Bạn thử ảnh JPG hoặc PNG khác nhé.',
      403 => 'API key này chưa được phép dùng Gemini. Bạn tạo key mới ở Google AI Studio nhé.',
      429 => 'Đã hết lượt miễn phí của Gemini. Bạn chờ một lúc rồi chấm tiếp nhé.',
      >= 500 => 'Gemini đang quá tải. Bạn thử lại sau ít phút nhé.',
      _ => 'Gemini báo lỗi ${response.statusCode}. Bạn thử lại sau nhé.',
    };
  }
}

class GradingException implements Exception {
  final String message;
  const GradingException(this.message);

  @override
  String toString() => message;
}

class MultipleChoiceAnswer {
  final int question;

  /// A–D, "X" nếu tô nhiều ô, rỗng nếu bỏ trống.
  final String choice;
  final String correct;
  final bool unclear;

  const MultipleChoiceAnswer({
    required this.question,
    required this.choice,
    required this.correct,
    required this.unclear,
  });

  bool get isCorrect => choice == correct;
}

class MultipleChoiceResult {
  final String studentName;
  final String studentCode;
  final String examCode;
  final List<MultipleChoiceAnswer> answers;
  final String notes;

  const MultipleChoiceResult({
    required this.studentName,
    required this.studentCode,
    required this.examCode,
    required this.answers,
    required this.notes,
  });

  int get correctCount => answers.where((a) => a.isCorrect).length;
  int get unclearCount => answers.where((a) => a.unclear).length;
  double get score => answers.isEmpty ? 0 : (correctCount / answers.length * 10 * 100).round() / 100;
}

class EssayCriterion {
  final String name;
  final double score;
  final double max;
  final String comment;

  const EssayCriterion({required this.name, required this.score, required this.max, required this.comment});
}

class EssayResult {
  final String transcript;
  final double score;
  final double maxScore;
  final String feedback;
  final List<EssayCriterion> criteria;

  const EssayResult({
    required this.transcript,
    required this.score,
    required this.maxScore,
    required this.feedback,
    required this.criteria,
  });
}
