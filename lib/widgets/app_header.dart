import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../screens/teacher_auth_screen.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onQuickAction;
  final String quickActionLabel;
  final IconData quickActionIcon;
  final VoidCallback? onNavigateToStudentPortal;
  final VoidCallback? onNavigateToTeacherStudio;
  final bool isStudentPortalActive;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onQuickAction,
    this.quickActionLabel = '⚡ Chấm Bài Mới',
    this.quickActionIcon = Icons.document_scanner,
    this.onNavigateToStudentPortal,
    this.onNavigateToTeacherStudio,
    this.isStudentPortalActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final service = DataService();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 850;

    if (isMobile) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(bottom: BorderSide(color: AppColors.border, width: 1.2)),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              // Drawer Menu Hamburger Button
              IconButton(
                icon: Icon(Icons.menu_rounded, color: AppColors.mossAccent, size: 24),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Mở danh mục chức năng',
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              const SizedBox(width: 10),

              // Title & Room info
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
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      isStudentPortalActive ? '🎓 Phòng Thi Trực Tuyến' : '👨‍🏫 ${service.selectedClass} · Studio',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: AppColors.mossLight, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // Student / Teacher Portal Switch Button
              if (isStudentPortalActive)
                IconButton(
                  icon: Icon(Icons.dashboard_rounded, color: AppColors.mossAccent, size: 22),
                  tooltip: 'Về Studio Giáo Viên',
                  onPressed: onNavigateToTeacherStudio,
                )
              else
                IconButton(
                  icon: Icon(Icons.school_rounded, color: AppColors.mossAccent, size: 22),
                  tooltip: 'Cổng Học Sinh Vào Thi',
                  onPressed: onNavigateToStudentPortal,
                ),

              // Auth / Register Icon Button
              IconButton(
                icon: Icon(Icons.account_circle_outlined, color: AppColors.mossLight, size: 24),
                tooltip: 'Đăng ký / Đăng nhập tài khoản',
                onPressed: () => _openTeacherAuthModal(context, true),
              ),

              // Theme Toggle Button (Sáng / Tối)
              IconButton(
                icon: Icon(
                  service.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: service.isDarkMode ? AppColors.cream : AppColors.teal,
                  size: 22,
                ),
                tooltip: service.isDarkMode ? 'Chuyển sang Giao diện Sáng tươi tắn' : 'Chuyển sang Giao diện Tối',
                onPressed: () {
                  service.toggleTheme();
                },
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1.2)),
      ),
      child: Row(
        children: [
          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mossDeep,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.mossAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.mossAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'AI Vision 2.5',
                            style: TextStyle(
                              color: AppColors.mossLight,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Neat & Compact Class Selector Pill (Lớp 12A1...)
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.mossAccent.withValues(alpha: 0.35),
                width: 1.1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.mossDeep,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 13,
                    color: AppColors.mossLight,
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: service.selectedClass,
                    isDense: true,
                    dropdownColor: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    icon: const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.mossAccent,
                        size: 16,
                      ),
                    ),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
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
                                fontSize: 12.5,
                                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                                color: isCurrent ? AppColors.mossAccent : AppColors.textPrimary,
                              ),
                            ),
                            if (isCurrent) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.check, size: 14, color: AppColors.mossAccent),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (newClass) {
                      if (newClass != null) {
                        service.selectClass(newClass);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Student Portal / Teacher Studio Toggle Button
          if (isStudentPortalActive)
            SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                onPressed: onNavigateToTeacherStudio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mossDeep,
                  foregroundColor: AppColors.mossLight,
                  side: BorderSide(color: AppColors.mossAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(Icons.dashboard_rounded, size: 15, color: AppColors.mossAccent),
                label: Text(
                  '🏫 Studio Giáo Viên',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
              ),
            )
          else
            SizedBox(
              height: 38,
              child: OutlinedButton.icon(
                onPressed: onNavigateToStudentPortal,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mossLight,
                  side: BorderSide(color: AppColors.mossPrimary, width: 1.1),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(Icons.school_rounded, size: 15, color: AppColors.mossAccent),
                label: Text(
                  '🎓 Cổng Học Sinh Vào Thi',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
              ),
            ),

          const SizedBox(width: 10),

          // Register / Login Button (Teacher & Student)
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: () => _openTeacherAuthModal(context, true),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.mossLight,
                side: BorderSide(color: AppColors.mossAccent.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: Icon(Icons.person_add_alt_1, size: 15, color: AppColors.mossAccent),
              label: Text(
                'Đăng Ký / Đăng Nhập',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Theme Toggle Button (Giao diện Sáng ☀️ / Tối 🌙)
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: () {
                service.toggleTheme();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: AppColors.cardHover,
                side: BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: Icon(
                service.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 16,
                color: service.isDarkMode ? AppColors.cream : AppColors.teal,
              ),
              label: Text(
                service.isDarkMode ? '☀️ Giao Diện Sáng' : '🌙 Giao Diện Tối',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Primary Quick Action Button
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              onPressed: onQuickAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mossAccent,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 3,
                shadowColor: AppColors.mossGlow,
              ),
              icon: Icon(quickActionIcon, size: 16, color: AppColors.background),
              label: Text(
                quickActionLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.background,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTeacherAuthModal(BuildContext context, bool isRegister) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: TeacherAuthScreen(
            initialIsRegister: isRegister,
            initialIsStudent: isStudentPortalActive,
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
