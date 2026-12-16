import 'package:flutter/material.dart';
import '../../services/classroom.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/question_parser.dart';
import 'classroom_widgets.dart';

const String _sample = '''Câu 1: 1 + 1 bằng mấy?
A. 1
B. 2
C. 3
D. 4
Đáp án: B
Lời giải: Một thêm một là hai.

Câu 2: Số nào là số nguyên tố?
A. 4   B. 6   *C. 7   D. 9''';

/// Soạn đề bằng cách gõ hoặc dán từ Word, xem trước ngay bên dưới.
class ExamEditor extends StatefulWidget {
  final Classroom classroom;
  const ExamEditor({super.key, required this.classroom});

  @override
  State<ExamEditor> createState() => _ExamEditorState();
}

class _ExamEditorState extends State<ExamEditor> {
  final _title = TextEditingController();
  final _minutes = TextEditingController(text: '45');
  final _text = TextEditingController();
  List<QuestionDraft> _questions = const [];

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final minutes = int.tryParse(_minutes.text.trim()) ?? 0;
    if (_title.text.trim().isEmpty) throw const CloudException('Bạn nhập tên đề nhé.');
    if (minutes < 1 || minutes > 300) throw const CloudException('Thời gian làm bài từ 1 đến 300 phút.');
    if (_questions.isEmpty) throw const CloudException('Chưa đọc được câu hỏi nào.');
    for (var i = 0; i < _questions.length; i++) {
      final problem = _questions[i].problem;
      if (problem != null) throw CloudException('Câu ${i + 1}: $problem.');
    }
    await ClassroomService().createExam(
      classId: widget.classroom.id,
      title: _title.text.trim(),
      minutes: minutes,
      questions: _questions,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final broken = _questions.where((q) => q.problem != null).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text('Giao đề cho ${widget.classroom.name}', style: const TextStyle(fontSize: 16)),
      ),
      body: ClassroomPage(
        children: [
          ClassroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _title,
                  maxLength: 200,
                  decoration: const InputDecoration(labelText: 'Tên đề', counterText: ''),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Thời gian làm bài (phút)'),
                ),
                const SizedBox(height: 20),
                const SectionTitle(
                  'Câu hỏi',
                  note: 'Gõ hoặc dán từ Word. Mỗi câu bắt đầu bằng "Câu 1:", lựa chọn là A. B. C. D. '
                      'Đáp án ghi "Đáp án: B" hoặc đặt dấu * trước lựa chọn đúng.',
                ),
                TextField(
                  controller: _text,
                  minLines: 12,
                  maxLines: 24,
                  keyboardType: TextInputType.multiline,
                  onChanged: (value) => setState(() => _questions = parseQuestions(value)),
                  decoration: const InputDecoration(hintText: _sample, hintMaxLines: 12),
                ),
              ],
            ),
          ),
          SectionTitle(
            'Xem trước (${_questions.length} câu)',
            note: broken == 0 ? null : '$broken câu cần sửa trước khi giao',
          ),
          for (var i = 0; i < _questions.length; i++) _preview(i + 1, _questions[i]),
          ActionButton(label: 'Giao đề cho lớp', onPressed: _publish),
        ],
      ),
    );
  }

  Widget _preview(int number, QuestionDraft question) {
    final problem = question.problem;
    return ClassroomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (problem != null) ...[
            Text(problem, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.danger)),
            const SizedBox(height: 8),
          ],
          Text('Câu $number. ${question.content}', style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${'ABCDEF'[i]}. ${question.options[i]}${i == question.correctIndex ? '  (đáp án đúng)' : ''}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: i == question.correctIndex ? FontWeight.w600 : FontWeight.w400,
                  color: i == question.correctIndex ? AppColors.positive : AppColors.textSecondary,
                ),
              ),
            ),
          if (question.explanation.isNotEmpty)
            Text('Lời giải: ${question.explanation}', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
