import '../config/cloud_config.dart';
import 'cloud_api.dart';
import 'data_service.dart';

/// Ai đang dùng web: học sinh chỉ thấy phần học tập, không thấy công cụ của giáo viên.
class AppRole {
  /// Trang 0–7 (tổng quan, chấm bài, soạn đề, điểm danh, học sinh, học phí,
  /// phân tích, cài đặt) chỉ dành cho giáo viên.
  static const int firstStudentPage = 8;

  /// Có máy chủ thì theo vai trò của tài khoản thật,
  /// bản dùng thử thì theo lần đăng nhập gần nhất (giáo viên hay học sinh).
  static bool get isStudent {
    if (CloudConfig.isConfigured) {
      final api = CloudApi();
      return api.isSignedIn && !api.isTeacher;
    }
    return DataService().isStudentMode;
  }

  static bool canOpen(int index) => !isStudent || index >= firstStudentPage;

  /// Trang đầu tiên của học sinh: lớp học thật nếu có máy chủ, không thì cổng thi.
  static int get studentHome => CloudConfig.isConfigured ? 10 : 8;
}
