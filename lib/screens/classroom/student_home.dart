import 'package:flutter/material.dart';
import '../../services/classroom.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import 'classroom_widgets.dart';
import 'exam_room.dart';

class _StudentData {
  final Map<Classroom, List<ClassExam>> classes;
  final Map<String, Attempt> attempts;
  const _StudentData(this.classes, this.attempts);
}

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  final _service = ClassroomService();
  final _joinCode = TextEditingController();
  final _studentCode = TextEditingController();

  @override
  void dispose() {
    _joinCode.dispose();
    _studentCode.dispose();
    super.dispose();
  }

  Future<_StudentData> _load() async {
    final classes = await _service.classes();
    final exams = await Future.wait([for (final item in classes) _service.exams(item.id)]);
    final attempts = await _service.myAttempts();
    return _StudentData(
      {for (var i = 0; i < classes.length; i++) classes[i]: exams[i]},
      {for (final attempt in attempts) attempt.examId: attempt},
    );
  }

  @override
  Widget build(BuildContext context) {
    return CloudLoader<_StudentData>(
      load: _load,
      builder: (context, data, reload) => ClassroomPage(
        children: [
          for (final entry in data.classes.entries) ...[
            SectionTitle(entry.key.name, note: entry.value.isEmpty ? 'Giáo viên chưa giao đề nào' : null),
            for (final exam in entry.value) _examCard(exam, data.attempts[exam.id], reload),
            const SizedBox(height: 8),
          ],
          if (data.classes.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: ActionButton(label: 'Tải lại danh sách', outlined: true, onPressed: reload),
            ),
          const SizedBox(height: 16),
          ClassroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Vào lớp', note: 'Nhập mã 8 ký tự giáo viên đưa cho em.'),
                TextField(
                  controller: _joinCode,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Mã lớp'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _studentCode,
                  maxLength: 30,
                  decoration: const InputDecoration(labelText: 'Số báo danh (nếu có)', counterText: ''),
                ),
                const SizedBox(height: 16),
                ActionButton(
                  label: 'Vào lớp',
                  onPressed: () async {
                    if (_joinCode.text.trim().isEmpty) throw const CloudException('Em nhập mã lớp nhé.');
                    await _service.joinClass(_joinCode.text.trim(), _studentCode.text.trim());
                    _joinCode.clear();
                    await reload();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _examCard(ClassExam exam, Attempt? attempt, Future<void> Function() reload) {
    final submitted = attempt?.isSubmitted ?? false;
    final String status;
    if (submitted) {
      status = 'Đã nộp · ${attempt!.correctCount}/${exam.questionCount} câu đúng';
    } else if (attempt != null) {
      status = 'Đang làm dở';
    } else {
      status = exam.isOpen ? 'Chưa làm' : 'Đã đóng';
    }

    return ClassroomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  exam.title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                ),
              ),
              if (submitted)
                Text(
                  formatScore(attempt!.score),
                  style: AppColors.mono(size: 20, color: AppColors.mossAccent, weight: FontWeight.w500),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${exam.questionCount} câu · ${exam.minutes} phút · $status',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: _examAction(exam, attempt, reload),
          ),
        ],
      ),
    );
  }

  Widget _examAction(ClassExam exam, Attempt? attempt, Future<void> Function() reload) {
    if (attempt?.isSubmitted ?? false) {
      if (!exam.answersVisible) {
        return Text(
          'Đáp án sẽ hiện khi giáo viên công bố',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        );
      }
      return OutlinedButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ExamReview(exam: exam)),
        ),
        child: const Text('Xem đáp án'),
      );
    }
    if (attempt == null && !exam.isOpen) return const SizedBox.shrink();

    return ActionButton(
      label: attempt == null ? 'Bắt đầu làm bài' : 'Làm tiếp',
      onPressed: () async {
        if (attempt == null) {
          final agreed = await confirm(
            context,
            title: 'Bắt đầu làm bài?',
            body: 'Em có ${exam.minutes} phút và chỉ được làm một lần. Đồng hồ vẫn chạy khi em tắt trang. '
                'Số lần em rời trang sẽ được báo cho giáo viên.',
            action: 'Bắt đầu',
          );
          if (!agreed || !mounted) return;
        }
        final session = await _service.startExam(exam.id);
        if (!mounted) return;
        if (session.isSubmitted) {
          showMessage(context, 'Bài này đã hết giờ và đã được chấm');
        } else {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => ExamRoom(exam: exam, session: session)),
          );
        }
        await reload();
      },
    );
  }
}
