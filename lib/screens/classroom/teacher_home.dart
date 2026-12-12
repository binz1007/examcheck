import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/classroom.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/press_effect.dart';
import 'classroom_widgets.dart';
import 'exam_editor.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  final _service = ClassroomService();
  final _className = TextEditingController();
  Classroom? _open;

  @override
  void dispose() {
    _className.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null) {
      return _ClassView(
        key: ValueKey(open.id),
        classroom: open,
        onClose: () => setState(() => _open = null),
      );
    }
    return CloudLoader<List<Classroom>>(
      load: _service.classes,
      builder: (context, classes, reload) => ClassroomPage(
        children: [
          ClassroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Tạo lớp', note: 'Mỗi lớp có một mã. Học sinh nhập mã này để vào lớp.'),
                TextField(
                  controller: _className,
                  maxLength: 80,
                  decoration: const InputDecoration(hintText: 'Tên lớp, ví dụ 12A1 Toán', counterText: ''),
                ),
                const SizedBox(height: 12),
                ActionButton(
                  label: 'Tạo lớp',
                  onPressed: () async {
                    final name = _className.text.trim();
                    if (name.isEmpty) throw const CloudException('Bạn nhập tên lớp nhé.');
                    await _service.createClass(name);
                    _className.clear();
                    await reload();
                  },
                ),
              ],
            ),
          ),
          SectionTitle('Lớp của bạn (${classes.length})'),
          if (classes.isEmpty)
            Text('Chưa có lớp nào', style: TextStyle(color: AppColors.textMuted)),
          for (final item in classes)
            PressEffect(
              child: InkWell(
                onTap: () => setState(() => _open = item),
                borderRadius: BorderRadius.circular(16),
                child: ClassroomCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(item.joinCode, style: AppColors.mono(size: 14, color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassData {
  final List<ClassExam> exams;
  final List<ClassMember> members;
  const _ClassData(this.exams, this.members);
}

class _ClassView extends StatelessWidget {
  final Classroom classroom;
  final VoidCallback onClose;
  const _ClassView({super.key, required this.classroom, required this.onClose});

  Future<_ClassData> _load() async {
    final service = ClassroomService();
    final exams = await service.exams(classroom.id);
    final members = await service.members(classroom.id);
    return _ClassData(exams, members);
  }

  @override
  Widget build(BuildContext context) {
    final service = ClassroomService();
    return CloudLoader<_ClassData>(
      load: _load,
      builder: (context, data, reload) => ClassroomPage(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onClose,
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Các lớp'),
            ),
          ),
          const SizedBox(height: 8),
          ClassroomCard(
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  classroom.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                SelectableText(
                  'Mã lớp: ${classroom.joinCode}',
                  style: AppColors.mono(size: 16, color: AppColors.mossAccent),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: classroom.joinCode));
                    showMessage(context, 'Đã sao chép mã lớp');
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Sao chép mã'),
                ),
              ],
            ),
          ),
          SectionTitle('Đề thi (${data.exams.length})'),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () async {
                final created = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => ExamEditor(classroom: classroom)),
                );
                if (created == true) await reload();
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Giao đề mới'),
            ),
          ),
          const SizedBox(height: 16),
          for (final exam in data.exams) _ExamCard(exam: exam, members: data.members, reload: reload),
          const SizedBox(height: 8),
          SectionTitle('Học sinh (${data.members.length})'),
          if (data.members.isEmpty)
            Text(
              'Chưa có học sinh nào. Gửi mã ${classroom.joinCode} cho lớp để các em vào.',
              style: TextStyle(color: AppColors.textMuted),
            )
          else
            ClassroomCard(
              child: Column(
                children: [
                  for (final member in data.members)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            member.code.isEmpty ? member.name : '${member.name} · ${member.code}',
                            style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Xoá khỏi lớp',
                          icon: Icon(Icons.person_remove_outlined, size: 18, color: AppColors.textMuted),
                          onPressed: () => _guard(context, () async {
                            final agreed = await confirm(
                              context,
                              title: 'Xoá ${member.name} khỏi lớp?',
                              body: 'Em sẽ không thấy đề của lớp nữa. Bài đã làm vẫn được giữ.',
                              action: 'Xoá khỏi lớp',
                            );
                            if (!agreed) return;
                            await service.removeMember(classroom.id, member.studentId);
                            await reload();
                          }),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: () => _guard(context, () async {
                final agreed = await confirm(
                  context,
                  title: 'Xoá lớp ${classroom.name}?',
                  body: 'Toàn bộ đề, bài làm và điểm của lớp sẽ mất và không lấy lại được.',
                  action: 'Xoá vĩnh viễn',
                );
                if (!agreed) return;
                await service.deleteClass(classroom.id);
                onClose();
              }),
              child: const Text('Xoá lớp này'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chạy một thao tác và hiện lỗi nếu hỏng.
Future<void> _guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) showMessage(context, errorText(error), isError: true);
  }
}

class _ExamCard extends StatefulWidget {
  final ClassExam exam;
  final List<ClassMember> members;
  final Future<void> Function() reload;
  const _ExamCard({required this.exam, required this.members, required this.reload});

  @override
  State<_ExamCard> createState() => _ExamCardState();
}

class _ExamCardState extends State<_ExamCard> {
  final _service = ClassroomService();
  bool _showResults = false;

  @override
  Widget build(BuildContext context) {
    final exam = widget.exam;
    return ClassroomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            exam.title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            '${exam.questionCount} câu · ${exam.minutes} phút · ${exam.isOpen ? 'Đang mở' : 'Đã đóng'}'
            '${exam.answersVisible ? ' · Đã công bố đáp án' : ''}',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _showResults = !_showResults),
                child: Text(_showResults ? 'Ẩn bảng điểm' : 'Xem bảng điểm'),
              ),
              ActionButton(
                outlined: true,
                label: exam.isOpen ? 'Đóng đề' : 'Mở lại đề',
                onPressed: () async {
                  await _service.setExamOpen(exam.id, !exam.isOpen);
                  await widget.reload();
                },
              ),
              ActionButton(
                outlined: true,
                label: exam.answersVisible ? 'Ẩn đáp án' : 'Công bố đáp án',
                onPressed: () async {
                  if (!exam.answersVisible) {
                    final agreed = await confirm(
                      context,
                      title: 'Công bố đáp án?',
                      body: 'Em nào nộp bài rồi sẽ xem được đáp án. Bạn nên chờ cả lớp nộp xong hoặc đóng đề trước.',
                      action: 'Công bố',
                    );
                    if (!agreed) return;
                  }
                  await _service.setAnswersVisible(exam.id, !exam.answersVisible);
                  await widget.reload();
                },
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                onPressed: () => _guard(context, () async {
                  final agreed = await confirm(
                    context,
                    title: 'Xoá đề này?',
                    body: 'Bài làm và điểm của đề cũng mất và không lấy lại được.',
                    action: 'Xoá vĩnh viễn',
                  );
                  if (!agreed) return;
                  await _service.deleteExam(exam.id);
                  await widget.reload();
                }),
                child: const Text('Xoá'),
              ),
            ],
          ),
          if (_showResults)
            CloudLoader<List<Attempt>>(
              load: () => _service.results(exam.id),
              builder: (context, attempts, reload) => _results(attempts, reload),
            ),
        ],
      ),
    );
  }

  Widget _results(List<Attempt> attempts, Future<void> Function() reload) {
    final byStudent = {for (final attempt in attempts) attempt.studentId: attempt};
    final submitted = attempts.where((a) => a.isSubmitted).toList();
    final average = submitted.isEmpty
        ? null
        : submitted.fold(0.0, (sum, a) => sum + a.score) / submitted.length;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  average == null
                      ? 'Chưa có em nào nộp bài'
                      : '${submitted.length} bài đã nộp · Trung bình ${formatScore(average)}',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ),
              IconButton(
                tooltip: 'Tải lại',
                onPressed: reload,
                icon: Icon(Icons.refresh, size: 18, color: AppColors.textMuted),
              ),
            ],
          ),
          for (final member in widget.members) ...[
            Divider(height: 1, color: AppColors.border),
            _resultRow(member, byStudent[member.studentId], reload),
          ],
        ],
      ),
    );
  }

  Widget _resultRow(ClassMember member, Attempt? attempt, Future<void> Function() reload) {
    final String status;
    if (attempt == null) {
      status = 'Chưa làm';
    } else if (!attempt.isSubmitted) {
      status = 'Đang làm';
    } else {
      status = '${attempt.correctCount}/${widget.exam.questionCount} câu đúng'
          '${attempt.tabSwitches > 0 ? ' · rời trang ${attempt.tabSwitches} lần' : ''}';
    }
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
                Text(
                  status,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (attempt != null && attempt.isSubmitted)
            Text(
              formatScore(attempt.score),
              style: AppColors.mono(size: 16, color: AppColors.textPrimary, weight: FontWeight.w500),
            ),
          if (attempt != null)
            IconButton(
              tooltip: 'Cho làm lại',
              icon: Icon(Icons.replay, size: 18, color: AppColors.textMuted),
              onPressed: () => _guard(context, () async {
                final agreed = await confirm(
                  context,
                  title: 'Cho ${member.name} làm lại?',
                  body: 'Bài làm và điểm hiện tại của em sẽ bị xoá và không lấy lại được.',
                  action: 'Xoá bài cũ',
                );
                if (!agreed) return;
                await _service.allowRetake(widget.exam.id, member.studentId);
                await reload();
              }),
            ),
        ],
      ),
    );
  }
}
