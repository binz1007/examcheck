import 'package:flutter/material.dart';
import '../models/all_models.dart';
import '../services/data_service.dart';
import '../services/gemini_grader.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/image_picker.dart';
import '../widgets/press_effect.dart';

enum _Mode { multipleChoice, essay }

/// Chấm bài thật từ ảnh bằng Gemini: phiếu trắc nghiệm hoặc bài tự luận viết tay.
class GeminiGradingPanel extends StatefulWidget {
  const GeminiGradingPanel({super.key});

  @override
  State<GeminiGradingPanel> createState() => _GeminiGradingPanelState();
}

class _GeminiGradingPanelState extends State<GeminiGradingPanel> {
  final _grader = GeminiGrader();
  final _service = DataService();

  _Mode _mode = _Mode.multipleChoice;
  bool? _hasKey;

  final _answerKeyController = TextEditingController();
  String? _examId;

  final _questionController = TextEditingController();
  final _rubricController = TextEditingController();
  final _maxScoreController = TextEditingController(text: '10');

  PickedImage? _image;
  bool _grading = false;
  String? _error;
  MultipleChoiceResult? _mcResult;
  EssayResult? _essayResult;

  @override
  void initState() {
    super.initState();
    _grader.hasKey().then((v) {
      if (mounted) setState(() => _hasKey = v);
    });
  }

  @override
  void dispose() {
    _answerKeyController.dispose();
    _questionController.dispose();
    _rubricController.dispose();
    _maxScoreController.dispose();
    super.dispose();
  }

  List<ExamPaper> get _examsWithQuestions => _service.exams.where((e) => e.questions.isNotEmpty).toList();

  void _useExam(String? id) {
    final exam = _examsWithQuestions.where((e) => e.id == id).firstOrNull;
    setState(() => _examId = id);
    if (exam == null) return;
    const letters = 'ABCD';
    _answerKeyController.text = exam.questions
        .map((q) => q.correctIndex >= 0 && q.correctIndex < 4 ? letters[q.correctIndex] : 'A')
        .join();
  }

  Future<void> _pick() async {
    final image = await pickImage();
    if (image == null || !mounted) return;
    if (!image.mimeType.startsWith('image/')) {
      setState(() => _error = 'Tệp này không phải ảnh. Bạn chọn ảnh JPG hoặc PNG nhé.');
      return;
    }
    setState(() {
      _image = image;
      _error = null;
      _mcResult = null;
      _essayResult = null;
    });
  }

  Future<void> _grade() async {
    final image = _image;
    if (image == null) return;
    setState(() {
      _grading = true;
      _error = null;
      _mcResult = null;
      _essayResult = null;
    });
    try {
      if (_mode == _Mode.multipleChoice) {
        final result = await _grader.gradeMultipleChoice(
          image: image.bytes,
          mimeType: image.mimeType,
          answerKey: _answerKeyController.text,
        );
        if (mounted) setState(() => _mcResult = result);
      } else {
        final maxScore = double.tryParse(_maxScoreController.text.replaceAll(',', '.')) ?? 10;
        final result = await _grader.gradeEssay(
          image: image.bytes,
          mimeType: image.mimeType,
          question: _questionController.text,
          rubric: _rubricController.text,
          maxScore: maxScore <= 0 ? 10 : maxScore,
        );
        if (mounted) setState(() => _essayResult = result);
      }
    } on GradingException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _grading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasKey == false) ...[
          _notice(
            icon: Icons.key_outlined,
            text: 'Chưa có Gemini API key. Lấy key miễn phí ở Google AI Studio (aistudio.google.com) rồi dán vào mục Cài đặt.',
          ),
          const SizedBox(height: 16),
        ],
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<_Mode>(
                segments: const [
                  ButtonSegment(value: _Mode.multipleChoice, icon: Icon(Icons.grid_on_outlined, size: 16), label: Text('Trắc nghiệm')),
                  ButtonSegment(value: _Mode.essay, icon: Icon(Icons.edit_note_outlined, size: 16), label: Text('Tự luận')),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() {
                  _mode = s.first;
                  _mcResult = null;
                  _essayResult = null;
                  _error = null;
                }),
              ),
              const SizedBox(height: 20),
              if (_mode == _Mode.multipleChoice) ..._multipleChoiceInputs() else ..._essayInputs(),
              const SizedBox(height: 20),
              _imageRow(),
              const SizedBox(height: 12),
              Text(
                'Ảnh được gửi tới Google Gemini để đọc. Hãy xem lại các câu đánh dấu ? trước khi ghi điểm.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          _notice(icon: Icons.error_outline, text: _error!, color: AppColors.danger),
        ],
        if (_mcResult != null) ...[
          const SizedBox(height: 16),
          _multipleChoiceResult(_mcResult!),
        ],
        if (_essayResult != null) ...[
          const SizedBox(height: 16),
          _essayResultCard(_essayResult!),
        ],
      ],
    );
  }

  List<Widget> _multipleChoiceInputs() {
    final exams = _examsWithQuestions;
    return [
      if (exams.isNotEmpty) ...[
        DropdownButtonFormField<String>(
          initialValue: _examId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Lấy đáp án từ đề có sẵn'),
          items: [
            for (final e in exams)
              DropdownMenuItem(
                value: e.id,
                child: Text('${e.title} · ${e.totalQuestions} câu', overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: _useExam,
        ),
        const SizedBox(height: 12),
      ],
      TextField(
        controller: _answerKeyController,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
          labelText: 'Đáp án',
          hintText: 'Mỗi chữ một câu, ví dụ ABCDDACB...',
          helperText: 'Số chữ cái là số câu Gemini sẽ đọc trên phiếu',
        ),
        onChanged: (_) => setState(() {}),
      ),
    ];
  }

  List<Widget> _essayInputs() {
    return [
      TextField(
        controller: _questionController,
        maxLines: 2,
        decoration: const InputDecoration(labelText: 'Đề bài (không bắt buộc nếu đề có trong ảnh)'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _rubricController,
        minLines: 3,
        maxLines: 8,
        decoration: const InputDecoration(
          labelText: 'Barem chấm',
          hintText: 'Ví dụ:\nMở bài giới thiệu vấn đề: 1 điểm\nThân bài có 2 luận điểm, dẫn chứng: 6 điểm\nKết bài: 1 điểm\nChính tả, diễn đạt: 2 điểm',
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: 160,
        child: TextField(
          controller: _maxScoreController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Thang điểm'),
        ),
      ),
    ];
  }

  Widget _imageRow() {
    final image = _image;
    final canGrade = image != null &&
        !_grading &&
        (_mode == _Mode.essay || _answerKeyController.text.toUpperCase().contains(RegExp('[A-D]')));
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(image.bytes, width: 72, height: 96, fit: BoxFit.cover),
          ),
        PressEffect(
          child: OutlinedButton.icon(
            onPressed: _grading ? null : _pick,
            icon: const Icon(Icons.photo_camera_outlined, size: 16),
            label: Text(image == null ? 'Chụp hoặc chọn ảnh bài' : 'Đổi ảnh'),
          ),
        ),
        PressEffect(
          child: ElevatedButton.icon(
            onPressed: canGrade ? _grade : null,
            icon: _grading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome_outlined, size: 16),
            label: Text(_grading ? 'Gemini đang đọc bài...' : 'Chấm bằng Gemini'),
          ),
        ),
        if (image != null)
          Text(
            '${image.name} · ${(image.bytes.length / 1024 / 1024).toStringAsFixed(1)} MB',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
      ],
    );
  }

  Widget _multipleChoiceResult(MultipleChoiceResult r) {
    final who = [r.studentName, r.studentCode].where((s) => s.isNotEmpty).join(' · ');
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      who.isEmpty ? 'Không đọc được tên trên phiếu' : who,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    if (r.examCode.isNotEmpty)
                      Text('Mã đề ${r.examCode}', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    const SizedBox(height: 4),
                    Text(
                      'Đúng ${r.correctCount}/${r.answers.length} câu',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                '${formatScore(r.score)}/10',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          if (r.unclearCount > 0) ...[
            const SizedBox(height: 12),
            _notice(
              icon: Icons.help_outline,
              text: '${r.unclearCount} câu Gemini không chắc (đánh dấu ?). Bạn đối chiếu với phiếu trước khi ghi điểm.',
              color: AppColors.warning,
            ),
          ],
          if (r.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Ghi chú của Gemini: ${r.notes}', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final a in r.answers) _answerChip(a)],
          ),
        ],
      ),
    );
  }

  Widget _answerChip(MultipleChoiceAnswer a) {
    final color = a.unclear
        ? AppColors.warning
        : a.isCorrect
            ? AppColors.positive
            : AppColors.danger;
    final shown = a.choice.isEmpty ? '–' : a.choice;
    return Tooltip(
      message: 'Câu ${a.question}: học sinh chọn $shown, đáp án ${a.correct}${a.unclear ? ' (Gemini không chắc)' : ''}',
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Column(
          children: [
            Text('${a.question}', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            Text(
              '$shown${a.isCorrect ? '' : ' → ${a.correct}'}${a.unclear ? ' ?' : ''}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _essayResultCard(EssayResult r) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Điểm gợi ý, giáo viên duyệt lại',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ),
              Text(
                '${formatScore(r.score)}/${formatScore(r.maxScore)}',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          if (r.criteria.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final c in r.criteria)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                          if (c.comment.isNotEmpty)
                            Text(c.comment, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${formatScore(c.score)}/${formatScore(c.max)}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          Text('Nhận xét', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          SelectableText(r.feedback, style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Bài làm Gemini đọc được', style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SelectableText(
                    r.transcript.isEmpty ? '(trống)' : r.transcript,
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice({required IconData icon, required String text, Color? color}) {
    final c = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
