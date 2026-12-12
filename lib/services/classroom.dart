import '../utils/question_parser.dart';
import 'cloud_api.dart';

class Classroom {
  final String id;
  final String name;
  final String joinCode;
  const Classroom({required this.id, required this.name, required this.joinCode});

  factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
        id: json['id'] as String,
        name: json['name'] as String,
        joinCode: json['join_code'] as String,
      );
}

class ClassExam {
  final String id;
  final String title;
  final int minutes;
  final int questionCount;
  final bool isOpen;
  final bool answersVisible;
  const ClassExam({
    required this.id,
    required this.title,
    required this.minutes,
    required this.questionCount,
    required this.isOpen,
    required this.answersVisible,
  });

  factory ClassExam.fromJson(Map<String, dynamic> json) => ClassExam(
        id: json['id'] as String,
        title: json['title'] as String,
        minutes: json['duration_minutes'] as int,
        questionCount: json['question_count'] as int,
        isOpen: json['is_open'] as bool,
        answersVisible: json['answers_visible'] as bool,
      );
}

class ClassMember {
  final String studentId;
  final String name;
  final String code;
  const ClassMember({required this.studentId, required this.name, required this.code});

  factory ClassMember.fromJson(Map<String, dynamic> json) => ClassMember(
        studentId: json['student_id'] as String,
        name: (json['profiles'] as Map<String, dynamic>?)?['full_name'] as String? ?? 'Không rõ tên',
        code: json['student_code'] as String,
      );
}

class Attempt {
  final String examId;
  final String studentId;
  final bool isSubmitted;
  final int correctCount;
  final double score;
  final int tabSwitches;
  const Attempt({
    required this.examId,
    required this.studentId,
    required this.isSubmitted,
    required this.correctCount,
    required this.score,
    required this.tabSwitches,
  });

  factory Attempt.fromJson(Map<String, dynamic> json) => Attempt(
        examId: json['exam_id'] as String,
        studentId: json['student_id'] as String,
        isSubmitted: json['submitted_at'] != null,
        correctCount: json['correct_count'] as int? ?? 0,
        score: (json['score'] as num?)?.toDouble() ?? 0,
        tabSwitches: json['tab_switches'] as int? ?? 0,
      );
}

/// Câu hỏi học sinh nhìn thấy. Đáp án chỉ có khi giáo viên đã công bố.
class PaperQuestion {
  final int number;
  final String content;
  final List<String> options;
  final int? correctIndex;
  final int? chosenIndex;
  final String explanation;
  const PaperQuestion({
    required this.number,
    required this.content,
    required this.options,
    this.correctIndex,
    this.chosenIndex,
    this.explanation = '',
  });

  factory PaperQuestion.fromJson(Map<String, dynamic> json) => PaperQuestion(
        number: json['number'] as int,
        content: json['content'] as String,
        options: [for (final option in json['options'] as List) '$option'],
        correctIndex: json['correct_index'] as int?,
        chosenIndex: json['chosen_index'] as int?,
        explanation: json['explanation'] as String? ?? '',
      );
}

class ExamSession {
  /// Bài đã nộp hoặc đã hết giờ, không làm tiếp được.
  final bool isSubmitted;
  final int remainingSeconds;
  final List<PaperQuestion> questions;

  /// Số câu -> thứ tự lựa chọn.
  final Map<int, int> answers;
  const ExamSession({
    required this.isSubmitted,
    this.remainingSeconds = 0,
    this.questions = const [],
    this.answers = const {},
  });

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    if (json['submitted'] == true) return const ExamSession(isSubmitted: true);
    return ExamSession(
      isSubmitted: false,
      remainingSeconds: json['remaining_seconds'] as int,
      questions: _questions(json['questions']),
      answers: {
        for (final entry in (json['answers'] as Map<String, dynamic>).entries)
          int.parse(entry.key): entry.value as int,
      },
    );
  }
}

List<PaperQuestion> _questions(dynamic json) =>
    [for (final row in json as List) PaperQuestion.fromJson(row as Map<String, dynamic>)];

/// Các thao tác của lớp học. Quyền do máy chủ kiểm tra, không dựa vào giao diện.
class ClassroomService {
  final CloudApi _api = CloudApi();

  Future<List<T>> _list<T>(String path, T Function(Map<String, dynamic>) parse) async =>
      [for (final row in await _api.get(path) as List) parse(row as Map<String, dynamic>)];

  Future<List<Classroom>> classes() =>
      _list('classes?select=id,name,join_code&order=created_at.desc', Classroom.fromJson);

  Future<List<ClassExam>> exams(String classId) => _list(
      'exams?select=id,title,duration_minutes,question_count,is_open,answers_visible'
      '&class_id=eq.$classId&order=created_at.desc',
      ClassExam.fromJson);

  // Giáo viên
  Future<void> createClass(String name) => _api.insert('classes', {'name': name});
  Future<void> deleteClass(String id) => _api.delete('classes?id=eq.$id');

  Future<List<ClassMember>> members(String classId) => _list(
      'class_members?select=student_id,student_code,profiles(full_name)&class_id=eq.$classId&order=joined_at',
      ClassMember.fromJson);

  Future<void> removeMember(String classId, String studentId) =>
      _api.delete('class_members?class_id=eq.$classId&student_id=eq.$studentId');

  Future<void> createExam({
    required String classId,
    required String title,
    required int minutes,
    required List<QuestionDraft> questions,
  }) =>
      _api.rpc('create_exam', {
        'p_class': classId,
        'p_title': title,
        'p_duration': minutes,
        'p_questions': [for (final question in questions) question.toJson()],
      });

  Future<void> setExamOpen(String id, bool isOpen) => _api.update('exams?id=eq.$id', {'is_open': isOpen});
  Future<void> setAnswersVisible(String id, bool visible) =>
      _api.update('exams?id=eq.$id', {'answers_visible': visible});
  Future<void> deleteExam(String id) => _api.delete('exams?id=eq.$id');

  Future<List<Attempt>> results(String examId) async {
    await _api.rpc('finish_expired', {'p_exam': examId});
    return _list('attempts?select=*&exam_id=eq.$examId', Attempt.fromJson);
  }

  Future<void> allowRetake(String examId, String studentId) =>
      _api.delete('attempts?exam_id=eq.$examId&student_id=eq.$studentId');

  // Học sinh
  Future<void> joinClass(String code, String studentCode) =>
      _api.rpc('join_class', {'p_code': code, 'p_student_code': studentCode});

  Future<List<Attempt>> myAttempts() =>
      _list('attempts?select=*&student_id=eq.${_api.userId}', Attempt.fromJson);

  Future<ExamSession> startExam(String examId) async =>
      ExamSession.fromJson(await _api.rpc('start_exam', {'p_exam': examId}) as Map<String, dynamic>);

  Future<void> saveAnswers(String examId, Map<int, int> answers, int tabSwitches) =>
      _api.rpc('save_answers', _answerArgs(examId, answers, tabSwitches));

  Future<double> submitExam(String examId, Map<int, int> answers, int tabSwitches) async {
    final result = await _api.rpc('submit_exam', _answerArgs(examId, answers, tabSwitches));
    return ((result as Map<String, dynamic>)['score'] as num).toDouble();
  }

  Future<List<PaperQuestion>> review(String examId) async =>
      _questions(await _api.rpc('review_exam', {'p_exam': examId}));

  Map<String, dynamic> _answerArgs(String examId, Map<int, int> answers, int tabSwitches) => {
        'p_exam': examId,
        'p_answers': {for (final entry in answers.entries) '${entry.key}': entry.value},
        'p_tab_switches': tabSwitches,
      };
}
