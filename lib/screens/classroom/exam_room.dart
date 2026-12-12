import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/classroom.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/press_effect.dart';
import 'classroom_widgets.dart';

/// Phòng thi: bài được lưu lên máy chủ sau mỗi lần chọn, hết giờ thì tự nộp.
class ExamRoom extends StatefulWidget {
  final ClassExam exam;
  final ExamSession session;
  const ExamRoom({super.key, required this.exam, required this.session});

  @override
  State<ExamRoom> createState() => _ExamRoomState();
}

class _ExamRoomState extends State<ExamRoom> with WidgetsBindingObserver {
  final _service = ClassroomService();
  late final Map<int, int> _answers = Map.of(widget.session.answers);
  late final DateTime _deadline = DateTime.now().add(Duration(seconds: widget.session.remainingSeconds));
  late final Timer _clock;
  Timer? _saveTimer;
  bool _saveFailed = false;
  bool _submitting = false;
  bool _timeIsUp = false;
  int _tabSwitches = 0;
  double? _score;

  int get _secondsLeft => _deadline.difference(DateTime.now()).inSeconds;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_score != null) return;
      setState(() {});
      if (_secondsLeft <= 0 && !_timeIsUp) {
        _timeIsUp = true;
        _submit();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.cancel();
    // Rời phòng thi khi còn thay đổi chưa lưu thì gửi nốt
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _service.saveAnswers(widget.exam.id, _answers, _tabSwitches).ignore();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden && _score == null) {
      _tabSwitches++;
      _scheduleSave();
    }
  }

  void _choose(int number, int option) {
    if (_submitting || _timeIsUp) return;
    setState(() => _answers[number] = option);
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), _save);
  }

  Future<void> _save() async {
    try {
      await _service.saveAnswers(widget.exam.id, _answers, _tabSwitches);
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } catch (_) {
      if (!mounted || _score != null) return;
      setState(() => _saveFailed = true);
      _saveTimer = Timer(const Duration(seconds: 5), _save);
    }
  }

  Future<void> _submit() async {
    if (_submitting || _score != null) return;
    setState(() => _submitting = true);
    _saveTimer?.cancel();
    try {
      final score = await _service.submitExam(widget.exam.id, _answers, _tabSwitches);
      if (mounted) setState(() => _score = score);
    } catch (error) {
      if (mounted) showMessage(context, '${errorText(error)} Bấm Nộp bài để gửi lại.', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _askSubmit() async {
    final missing = widget.session.questions.length - _answers.length;
    final agreed = _timeIsUp ||
        await confirm(
          context,
          title: 'Nộp bài?',
          body: missing > 0 ? 'Em còn $missing câu chưa làm. Nộp rồi không sửa được.' : 'Nộp rồi không sửa được.',
          action: 'Nộp bài',
        );
    if (agreed) await _submit();
  }

  @override
  Widget build(BuildContext context) {
    final score = _score;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(widget.exam.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
        actions: [
          if (score == null)
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Center(child: _clockText()),
            ),
        ],
      ),
      body: score == null ? _paper() : _result(score),
    );
  }

  Widget _clockText() {
    final seconds = _secondsLeft < 0 ? 0 : _secondsLeft;
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return Text(
      '$minutes:$rest',
      style: AppColors.mono(
        size: 18,
        weight: FontWeight.w500,
        color: seconds < 60 ? AppColors.danger : AppColors.textPrimary,
      ),
    );
  }

  Widget _paper() {
    return ClassroomPage(
      maxWidth: 760,
      children: [
        if (_saveFailed) ...[
          Text(
            'Mất kết nối, bài chưa được lưu. Đang thử lại, em đừng tắt trang.',
            style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
        ],
        for (final question in widget.session.questions)
          ClassroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Câu ${question.number}. ${question.content}',
                  style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < question.options.length; i++) _option(question, i),
              ],
            ),
          ),
        ActionButton(
          label: 'Nộp bài (${_answers.length}/${widget.session.questions.length} câu)',
          onPressed: _submitting ? null : _askSubmit,
        ),
      ],
    );
  }

  Widget _option(PaperQuestion question, int index) {
    final isChosen = _answers[question.number] == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isChosen,
        child: PressEffect(
          child: Material(
            color: isChosen ? AppColors.mossPrimary : AppColors.canvas,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: () => _choose(question.number, index),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  '${'ABCDEF'[index]}. ${question.options[index]}',
                  style: TextStyle(fontSize: 14, color: isChosen ? Colors.white : AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _result(double score) {
    return ClassroomPage(
      maxWidth: 440,
      children: [
        ClassroomCard(
          child: Column(
            children: [
              Text('Điểm của em', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              Text(
                formatScore(score),
                style: AppColors.mono(size: 48, weight: FontWeight.w500, color: AppColors.mossAccent),
              ),
              const SizedBox(height: 8),
              Text(
                'Bài đã nộp và lưu vào bảng điểm của giáo viên',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Về lớp học')),
            ],
          ),
        ),
      ],
    );
  }
}

/// Xem lại bài kèm đáp án, khi giáo viên đã công bố.
class ExamReview extends StatelessWidget {
  final ClassExam exam;
  const ExamReview({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(exam.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
      ),
      body: CloudLoader<List<PaperQuestion>>(
        load: () => ClassroomService().review(exam.id),
        builder: (context, questions, _) => ClassroomPage(
          maxWidth: 760,
          children: [for (final question in questions) _question(question)],
        ),
      ),
    );
  }

  Widget _question(PaperQuestion question) {
    final isCorrect = question.chosenIndex == question.correctIndex;
    final verdict = question.chosenIndex == null ? 'Chưa làm' : (isCorrect ? 'Đúng' : 'Sai');
    return ClassroomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            verdict,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isCorrect ? AppColors.positive : AppColors.danger,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Câu ${question.number}. ${question.content}',
            style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${'ABCDEF'[i]}. ${question.options[i]}${_mark(question, i)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: i == question.correctIndex ? FontWeight.w600 : FontWeight.w400,
                  color: i == question.correctIndex
                      ? AppColors.positive
                      : (i == question.chosenIndex ? AppColors.danger : AppColors.textSecondary),
                ),
              ),
            ),
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Lời giải: ${question.explanation}', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  static String _mark(PaperQuestion question, int index) {
    if (index == question.correctIndex) return '  (đáp án đúng)';
    if (index == question.chosenIndex) return '  (em chọn)';
    return '';
  }
}
