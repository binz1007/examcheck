import 'package:flutter/material.dart';
import '../config/cloud_config.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../screens/teacher_auth_screen.dart';
import 'press_effect.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onQuickAction;
  final String quickActionLabel;
  final IconData quickActionIcon;
  final VoidCallback? onNavigateToStudentPortal;
  final VoidCallback? onNavigateToTeacherStudio;
  final bool isStudentPortalActive;

  /// Đang ở lớp học thật: ẩn phần chọn lớp và nút chấm của dữ liệu mẫu.
  final bool isClassroomActive;

  /// Học sinh: ẩn chọn lớp, nút chấm bài và lối sang studio giáo viên.
  final bool isStudent;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onQuickAction,
    this.quickActionLabel = 'Chấm bài',
    this.quickActionIcon = Icons.document_scanner_outlined,
    this.onNavigateToStudentPortal,
    this.onNavigateToTeacherStudio,
    this.isStudentPortalActive = false,
    this.isClassroomActive = false,
    this.isStudent = false,
  });

  @override
  Widget build(BuildContext context) {
    final service = DataService();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 850;

    if (isMobile) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              _iconButton(
                icon: Icons.menu,
                tooltip: 'Menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      isClassroomActive
                          ? 'Lưu theo tài khoản'
                          : (isStudentPortalActive || isStudent ? 'Phòng thi trực tuyến' : service.selectedClass),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (!isStudent) _iconButton(
                icon: isStudentPortalActive ? Icons.space_dashboard_outlined : Icons.school_outlined,
                tooltip: isStudentPortalActive ? 'Về studio giáo viên' : 'Cổng học sinh',
                onPressed: isStudentPortalActive ? onNavigateToTeacherStudio : onNavigateToStudentPortal,
              ),
              _iconButton(
                icon: Icons.person_outline,
                tooltip: 'Tài khoản',
                onPressed: () => _openTeacherAuthModal(context, true),
              ),
              _iconButton(
                icon: service.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                tooltip: service.isDarkMode ? 'Giao diện sáng' : 'Giao diện tối',
                onPressed: service.toggleTheme,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Chọn lớp
          if (!isClassroomActive && !isStudent) Container(
            height: 36,
            padding: const EdgeInsets.only(left: 12, right: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: service.selectedClass,
                isDense: true,
                dropdownColor: AppColors.card,
                borderRadius: BorderRadius.circular(8),
                icon: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(Icons.expand_more, color: AppColors.textMuted, size: 16),
                ),
                selectedItemBuilder: (context) => service.availableClasses
                    .map((c) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            c,
                            style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                          ),
                        ))
                    .toList(),
                style: AppTheme.withFont(TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                items: service.availableClasses.map((c) {
                  final isCurrent = c == service.selectedClass;
                  return DropdownMenuItem(
                    value: c,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          c,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.check, size: 16, color: AppColors.mossAccent),
                        ],
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (newClass) {
                  if (newClass != null) service.selectClass(newClass);
                },
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Chuyển giữa studio giáo viên và cổng học sinh: liên kết chữ, không phải nút thứ hai
          if (!isClassroomActive && !isStudent) PressEffect(
            child: TextButton(
              onPressed: isStudentPortalActive ? onNavigateToTeacherStudio : onNavigateToStudentPortal,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 36),
              ),
              child: Text(CloudConfig.isConfigured
                  ? 'Lớp học trực tuyến'
                  : (isStudentPortalActive ? 'Studio giáo viên' : 'Cổng học sinh')),
            ),
          ),

          _iconButton(
            icon: Icons.person_outline,
            tooltip: 'Tài khoản',
            onPressed: () => _openTeacherAuthModal(context, true),
          ),
          _iconButton(
            icon: service.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            tooltip: service.isDarkMode ? 'Giao diện sáng' : 'Giao diện tối',
            onPressed: service.toggleTheme,
          ),

          const SizedBox(width: 8),

          if (!isClassroomActive && !isStudent) SizedBox(
            height: 36,
            child: PressEffect(
              child: ElevatedButton.icon(
                onPressed: onQuickAction,
                icon: Icon(quickActionIcon, size: 16),
                label: Text(quickActionLabel),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
    return PressEffect(
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 18, color: AppColors.textSecondary),
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          hoverColor: AppColors.cardHover,
        ),
      ),
    );
  }

  void _openTeacherAuthModal(BuildContext context, bool isRegister) {
    // Đăng nhập mẫu không kiểm tra mật khẩu: có máy chủ thì chuyển sang đăng nhập thật
    if (CloudConfig.isConfigured) {
      onNavigateToStudentPortal?.call();
      return;
    }
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: TeacherAuthScreen(
            initialIsRegister: isRegister,
            initialIsStudent: isStudentPortalActive || isStudent,
            onSuccess: () => Navigator.of(context).maybePop(),
            onOpenStudentRoom: () {
              onNavigateToStudentPortal?.call();
            },
          ),
        );
      },
    );
  }
}
