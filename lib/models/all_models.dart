import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ----------------- EXAM & QUESTION MODELS -----------------

enum QuestionDifficulty {
  nhanBiet('Nhận biết'),
  thongHieu('Thông hiểu'),
  vanDung('Vận dụng'),
  vanDungCao('Vận dụng cao');

  final String label;
  const QuestionDifficulty(this.label);

  // Getter để màu đổi theo nền sáng/tối
  Color get color => switch (this) {
        QuestionDifficulty.nhanBiet => AppColors.easy,
        QuestionDifficulty.thongHieu => AppColors.positive,
        QuestionDifficulty.vanDung => AppColors.warning,
        QuestionDifficulty.vanDungCao => AppColors.danger,
      };
}

class ExamQuestion {
  final int number;
  final String content;
  final List<String> options; // [A, B, C, D]
  final int correctIndex; // 0 for A, 1 for B...
  final String explanation;
  final QuestionDifficulty difficulty;
  final double points;

  const ExamQuestion({
    required this.number,
    required this.content,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.difficulty = QuestionDifficulty.thongHieu,
    this.points = 0.25,
  });

  String get correctLetter => ['A', 'B', 'C', 'D'][correctIndex];
}

class ExamPaper {
  final String id;
  final String title;
  final String subject;
  final String grade;
  final int durationMinutes;
  final String examCode;
  final List<ExamQuestion> questions;
  final DateTime createdAt;
  final String className;
  final bool isPublished;

  const ExamPaper({
    required this.id,
    required this.title,
    required this.subject,
    required this.grade,
    required this.durationMinutes,
    required this.examCode,
    required this.questions,
    required this.createdAt,
    required this.className,
    this.isPublished = true,
  });

  int get totalQuestions => questions.length;
  double get totalScore => questions.fold(0.0, (sum, q) => sum + q.points);
}

// ----------------- AI GRADING MODELS -----------------

class BubbleDetection {
  final int questionNumber;
  final String chosenOption;
  final bool isCorrect;
  final double confidence; // e.g. 0.98
  final String status; // 'ok', 'multiple', 'faint'
  final String? correctOption; // đáp án đúng, để đánh dấu khi học sinh tô sai

  const BubbleDetection({
    required this.questionNumber,
    required this.chosenOption,
    required this.isCorrect,
    required this.confidence,
    this.status = 'ok',
    this.correctOption,
  });
}

class OmrGradingResult {
  final String id;
  final String studentName;
  final String studentCode;
  final String className;
  final String examTitle;
  final String examCode;
  final double score;
  final double maxScore;
  final int correctCount;
  final int totalCount;
  final DateTime scannedAt;
  final double processingSeconds;
  final List<BubbleDetection> bubbles;
  final String aiFeedback;

  const OmrGradingResult({
    required this.id,
    required this.studentName,
    required this.studentCode,
    required this.className,
    required this.examTitle,
    required this.examCode,
    required this.score,
    required this.maxScore,
    required this.correctCount,
    required this.totalCount,
    required this.scannedAt,
    required this.processingSeconds,
    required this.bubbles,
    required this.aiFeedback,
  });

  double get accuracyRate => totalCount > 0 ? (correctCount / totalCount) * 100 : 0;
}

class EssayCriteriaScore {
  final String name;
  final double maxScore;
  final double awardedScore;
  final String comment;

  const EssayCriteriaScore({
    required this.name,
    required this.maxScore,
    required this.awardedScore,
    required this.comment,
  });
}

class EssayGradingResult {
  final String id;
  final String studentName;
  final String examTitle;
  final String topic;
  final String studentText;
  final List<EssayCriteriaScore> criteria;
  final double totalScore;
  final double maxScore;
  final double originalityPercentage;
  final String summaryFeedback;
  final List<String> strengths;
  final List<String> improvements;

  const EssayGradingResult({
    required this.id,
    required this.studentName,
    required this.examTitle,
    required this.topic,
    required this.studentText,
    required this.criteria,
    required this.totalScore,
    required this.maxScore,
    required this.originalityPercentage,
    required this.summaryFeedback,
    required this.strengths,
    required this.improvements,
  });
}

// ----------------- STUDENT & CLASS MODELS -----------------

class Student {
  final String id;
  final String code;
  final String name;
  final String className;
  final String gender;
  final String parentName;
  final String parentPhone;
  final double gpa;
  final int attendedSessions;
  final int totalSessions;
  final String tuitionStatus; // 'paid', 'pending', 'overdue'

  const Student({
    required this.id,
    required this.code,
    required this.name,
    required this.className,
    required this.gender,
    required this.parentName,
    required this.parentPhone,
    required this.gpa,
    required this.attendedSessions,
    required this.totalSessions,
    required this.tuitionStatus,
  });

  double get attendanceRate =>
      totalSessions > 0 ? (attendedSessions / totalSessions) * 100 : 100;
}

// ----------------- ATTENDANCE MODEL -----------------

enum AttendanceStatus {
  present('Có mặt'),
  late('Đi trễ'),
  excused('Vắng có phép'),
  unexcused('Vắng không phép');

  final String label;
  const AttendanceStatus(this.label);

  Color get color => switch (this) {
        AttendanceStatus.present => AppColors.positive,
        AttendanceStatus.late => AppColors.warning,
        AttendanceStatus.excused => AppColors.textMuted,
        AttendanceStatus.unexcused => AppColors.danger,
      };
}

class AttendanceItem {
  final String studentId;
  final String studentName;
  final String className;
  AttendanceStatus status;
  String? note;
  bool zaloSent;
  String? checkInTime;

  AttendanceItem({
    required this.studentId,
    required this.studentName,
    required this.className,
    this.status = AttendanceStatus.present,
    this.note,
    this.zaloSent = false,
    this.checkInTime,
  });
}

// ----------------- TUITION MODEL -----------------

class TuitionItem {
  final String id;
  final String studentName;
  final String className;
  final int sessionsCount;
  final int feePerSession;
  final int discount;
  bool isPaid;
  DateTime? paidDate;

  TuitionItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.sessionsCount,
    required this.feePerSession,
    this.discount = 0,
    this.isPaid = false,
    this.paidDate,
  });

  int get totalFee => (sessionsCount * feePerSession) - discount;
}

// ----------------- LIBRARY ITEM MODEL -----------------

class LibraryItem {
  final String id;
  final String title;
  final String subject;
  final String grade;
  final int questionsCount;
  final String author;
  final int downloads;
  final double rating;
  final List<String> tags;
  final bool isVip;
  final String fileFormat;

  const LibraryItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.grade,
    required this.questionsCount,
    required this.author,
    required this.downloads,
    required this.rating,
    required this.tags,
    this.isVip = false,
    this.fileFormat = 'DOCX / PDF',
  });
}

// ----------------- TEACHER PROFILE MODEL -----------------

class TeacherProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String schoolName;
  final String subject;
  final String role;
  final bool isVip;
  final DateTime joinedDate;

  TeacherProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.schoolName,
    required this.subject,
    this.role = 'Giáo Viên Bộ Môn',
    this.isVip = true,
    DateTime? joinedDate,
  }) : joinedDate = joinedDate ?? DateTime.now();
}

// ----------------- STUDENT EXAM SUBMISSION MODEL -----------------

class StudentExamSubmission {
  final String id;
  final String examId;
  final String examTitle;
  final String studentName;
  final String studentCode;
  final String className;
  final Map<int, int> selectedAnswers; // questionIndex -> chosenOptionIndex
  final double score;
  final int correctCount;
  final int totalCount;
  final DateTime submittedAt;
  final int tabSwitchCount;

  StudentExamSubmission({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.studentName,
    required this.studentCode,
    required this.className,
    required this.selectedAnswers,
    required this.score,
    required this.correctCount,
    required this.totalCount,
    required this.submittedAt,
    this.tabSwitchCount = 0,
  });
}

// ----------------- STUDENT ACCOUNT MODEL -----------------

class StudentAccount {
  final String id;
  final String name;
  final String code;
  final String className;
  final String schoolName;
  final String phone;
  final String email;
  final String password;
  final DateTime createdAt;

  StudentAccount({
    required this.id,
    required this.name,
    required this.code,
    required this.className,
    required this.schoolName,
    required this.phone,
    this.email = '',
    required this.password,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

// ----------------- ASSIGNMENT (BÀI TẬP VỀ NHÀ) MODEL -----------------

class AssignmentItem {
  final String id;
  final String title;
  final String subject;
  final String className;
  final String deadline;
  final int questionCount;
  final int durationMinutes;
  bool isCompleted;
  double? score;
  final String description;

  AssignmentItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    required this.deadline,
    required this.questionCount,
    required this.durationMinutes,
    this.isCompleted = false,
    this.score,
    this.description = 'Bài tập rèn luyện kỹ năng và chuẩn bị bài kiểm tra định kỳ.',
  });
}


