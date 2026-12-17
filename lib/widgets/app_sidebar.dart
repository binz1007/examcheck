import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../config/cloud_config.dart';
import '../services/cloud_api.dart';
import '../services/data_service.dart';
import '../services/app_role.dart';
import '../screens/teacher_auth_screen.dart';
import 'bubble_mark.dart';
import 'press_effect.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final bool isCollapsed;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.isCollapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isCollapsed ? 72 : 256,
      decoration: BoxDecoration(
        color: AppColors.canvas,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Logo: tên sản phẩm và một ô tô chì làm dấu
          Container(
            height: 64,
            padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 12 : 20),
            alignment: isCollapsed ? Alignment.center : Alignment.centerLeft,
            child: Row(
              mainAxisAlignment:
                  isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                const BubbleMark(size: 16, filled: true),
                if (!isCollapsed) ...[
                  const SizedBox(width: 10),
                  Text(
                    'ExamCheck',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          Divider(height: 1, color: AppColors.border),

          Expanded(
            child: ListenableBuilder(
              listenable: CloudApi(),
              builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              children: AppRole.isStudent ? _studentItems() : [
                if (CloudConfig.isConfigured) ...[
                  _navGroupLabel('Lớp thật'),
                  _navItem(
                    index: 10,
                    icon: Icons.cloud_done_outlined,
                    title: 'Lớp học trực tuyến',
                  ),
                ],
                _navGroupLabel(CloudConfig.isConfigured ? 'Giảng dạy (dữ liệu mẫu)' : 'Giảng dạy'),
                _navItem(
                  index: 0,
                  icon: Icons.space_dashboard_outlined,
                  title: 'Tổng quan',
                ),
                _navItem(
                  index: 1,
                  icon: Icons.document_scanner_outlined,
                  title: 'Chấm bài',
                ),
                _navItem(
                  index: 2,
                  icon: Icons.edit_note_outlined,
                  title: 'Soạn đề và thư viện',
                ),
                _navItem(
                  index: 3,
                  icon: Icons.how_to_reg_outlined,
                  title: 'Điểm danh',
                ),

                _navGroupLabel('Quản lý'),
                _navItem(
                  index: 4,
                  icon: Icons.groups_outlined,
                  title: 'Học sinh và lớp học',
                ),
                _navItem(
                  index: 5,
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Học phí',
                ),
                _navItem(
                  index: 6,
                  icon: Icons.insights_outlined,
                  title: 'Phân tích phổ điểm',
                ),
                _navItem(
                  index: 7,
                  icon: Icons.tune_outlined,
                  title: 'Cài đặt',
                ),

                _navGroupLabel('Học sinh'),
                if (!CloudConfig.isConfigured) _navItem(
                  index: 8,
                  icon: Icons.school_outlined,
                  title: 'Cổng học sinh thi',
                ),
                _navItem(
                  index: 9,
                  icon: Icons.forum_outlined,
                  title: 'EduBot',
                ),
              ],
            ),
            ),
          ),

          // Tài khoản
          ListenableBuilder(
            listenable: CloudApi(),
            builder: (context, _) => _accountCard(context),
          ),
        ],
      ),
    );
  }

  /// Học sinh chỉ thấy phần của mình: chấm bài, soạn đề, học phí... là việc của giáo viên.
  List<Widget> _studentItems() {
    return [
      _navGroupLabel('Học tập'),
      if (CloudConfig.isConfigured)
        _navItem(index: 10, icon: Icons.cloud_done_outlined, title: 'Lớp học trực tuyến')
      else
        _navItem(index: 8, icon: Icons.school_outlined, title: 'Cổng học sinh thi'),
      _navItem(index: 3, icon: Icons.how_to_reg_outlined, title: 'Điểm danh'),
      _navItem(index: 9, icon: Icons.forum_outlined, title: 'EduBot'),
      _navItem(index: 7, icon: Icons.tune_outlined, title: 'Cài đặt'),
    ];
  }

  /// Có máy chủ thì hiện tài khoản thật, không hiện giáo viên mẫu.
  Widget _accountCard(BuildContext context) {
    final String name;
    final String detail;
    if (CloudConfig.isConfigured) {
      final api = CloudApi();
      name = api.isSignedIn ? api.fullName : 'Chưa đăng nhập';
      detail = api.isSignedIn ? (api.isTeacher ? 'Giáo viên' : 'Học sinh') : 'Mở lớp học để đăng nhập';
    } else {
      final service = DataService();
      final student = service.currentStudent;
      if (service.isStudentMode && student != null) {
        name = student.name;
        detail = 'Học sinh · ${student.className}';
      } else {
        final teacher = service.currentTeacher;
        name = teacher?.name ?? 'Tài khoản giáo viên';
        detail = '${teacher?.subject ?? 'Môn học'} · ${teacher?.schoolName ?? 'Trường'}';
      }
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Material(
        color: Colors.transparent,
        child: PressEffect(
          child: InkWell(
            onTap: () => _openTeacherAccountDialog(context),
            borderRadius: BorderRadius.circular(8),
            hoverColor: AppColors.cardHover,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: isCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  _avatar(name, 32),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.unfold_more, color: AppColors.textMuted, size: 16),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar(String name, double size) {
    final parts = name.trim().split(' ');
    final initial = parts.isEmpty || parts.last.isEmpty ? 'G' : parts.last[0];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.elevated,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
          fontSize: size * 0.4,
        ),
      ),
    );
  }

  void _openTeacherAccountDialog(BuildContext context) {
    if (CloudConfig.isConfigured) {
      onDestinationSelected(10);
      return;
    }
    final service = DataService();
    final teacher = service.currentTeacher;

    // Học sinh không xem thông tin giáo viên: mở thẳng hộp đăng nhập/đổi tài khoản
    if (service.isStudentMode) {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          child: TeacherAuthScreen(
            initialIsRegister: false,
            initialIsStudent: true,
            onOpenStudentRoom: () => onDestinationSelected(8),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.border),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _avatar(teacher?.name ?? 'GV', 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            teacher?.name ?? 'Chưa đăng nhập',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if ((teacher?.email ?? '').isNotEmpty)
                            Text(
                              teacher!.email,
                              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                    ),
                    PressEffect(
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, size: 18, color: AppColors.textMuted),
                        tooltip: 'Đóng',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _infoRow('Điện thoại (Zalo)', teacher?.phone ?? 'Chưa cập nhật'),
                      _infoRow('Trường', teacher?.schoolName ?? 'THPT Chuyên'),
                      _infoRow('Môn dạy', teacher?.subject ?? 'Toán học'),
                      _infoRow('Vai trò', teacher?.role ?? 'Giáo viên bộ môn'),
                      _infoRow('Gói', 'Studio Pro'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: PressEffect(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (_) => Dialog(
                            backgroundColor: Colors.transparent,
                            child: TeacherAuthScreen(
                              initialIsRegister: true,
                              onOpenStudentRoom: () => onDestinationSelected(8),
                            ),
                          ),
                        );
                      },
                      child: const Text('Tạo tài khoản mới'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: PressEffect(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (_) => Dialog(
                            backgroundColor: Colors.transparent,
                            child: TeacherAuthScreen(
                              initialIsRegister: false,
                              onOpenStudentRoom: () => onDestinationSelected(8),
                            ),
                          ),
                        );
                      },
                      child: const Text('Đăng nhập tài khoản khác'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // Nhãn nhóm: gần các mục của nó (8) hơn nhóm phía trên (24)
  Widget _navGroupLabel(String label) {
    if (isCollapsed) return const SizedBox(height: 16);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required String title,
  }) {
    final isSelected = selectedIndex == index;

    final row = Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: PressEffect(
          child: InkWell(
            onTap: () => onDestinationSelected(index),
            borderRadius: BorderRadius.circular(8),
            hoverColor: AppColors.cardHover,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              height: 36,
              padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.elevated : AppColors.elevated.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment:
                    isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 20,
                    child: Icon(
                      icon,
                      color: isSelected ? AppColors.mossAccent : AppColors.textMuted,
                      size: 18,
                    ),
                  ),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return isCollapsed ? Tooltip(message: title, child: row) : row;
  }
}
