import '../config/cloud_config.dart';
import 'cloud_api.dart';
import 'data_service.dart';

/// Ai đang dùng web: học sinh chỉ thấy phần học tập, không thấy công cụ của giáo viên.
class AppRole {
  /// Trang học sinh được mở: điểm danh (3), cài đặt (7), cổng thi (8), EduBot (9),
  /// lớp học trực tuyến (10). Chấm bài, soạn đề, học sinh, học phí, phân tích là của giáo viên.
  static const Set<int> studentPages = {3, 7, 8, 9, 10};

  /// Có máy chủ thì theo vai trò của tài khoản thật,
  /// bản dùng thử thì theo lần đăng nhập gần nhất (giáo viên hay học sinh).
  static bool get isStudent {
    if (CloudConfig.isConfigured) {
      final api = CloudApi();
      return api.isSignedIn && !api.isTeacher;
    }
    return DataService().isStudentMode;
  }

  static bool canOpen(int index) => !isStudent || studentPages.contains(index);

  /// Trang đầu tiên của học sinh: lớp học thật nếu có máy chủ, không thì cổng thi.
  static int get studentHome => CloudConfig.isConfigured ? 10 : 8;
}
