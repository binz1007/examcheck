import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/data_service.dart';
import '../screens/teacher_auth_screen.dart';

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
      width: isCollapsed ? 76 : 260,
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(right: BorderSide(color: AppColors.border, width: 1.2)),
      ),
      child: Column(
        children: [
          // Brand Logo
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 12 : 20,
              vertical: 24,
            ),
            child: Row(
              mainAxisAlignment:
                  isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.mossGlow,
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                    border: Border.all(color: AppColors.mossAccent, width: 1.2),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.auto_awesome,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'EXAMCHECK',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mossAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.mossAccent.withOpacity(0.4),
                                ),
                              ),
                              child: const Text(
                                'AI',
                                style: TextStyle(
                                  color: AppColors.mossAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Hệ Thống Chấm Bài & Quản Lý',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _navGroupLabel(isCollapsed ? '' : 'STUDIO GIẢNG DẠY'),
                _navItem(
                  index: 0,
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  title: 'Tổng Quan Studio',
                  badge: null,
                ),
                _navItem(
                  index: 1,
                  icon: Icons.document_scanner_outlined,
                  activeIcon: Icons.document_scanner_rounded,
                  title: 'AI Chấm Bài Tự Động',
                  badge: 'HOT AI',
                  badgeColor: AppColors.mossAccent,
                ),
                _navItem(
                  index: 2,
                  icon: Icons.psychology_outlined,
                  activeIcon: Icons.psychology_rounded,
                  title: 'Soạn Đề & Thư Viện',
                  badge: 'KHO ĐỀ',
                  badgeColor: AppColors.gold,
                ),
                _navItem(
                  index: 3,
                  icon: Icons.how_to_reg_outlined,
                  activeIcon: Icons.how_to_reg_rounded,
                  title: 'Điểm Danh 1 Chạm',
                  badge: 'QR / Face',
                ),

                const SizedBox(height: 12),
                _navGroupLabel(isCollapsed ? '' : 'QUẢN LÝ & TIỆN ÍCH'),
                _navItem(
                  index: 4,
                  icon: Icons.groups_outlined,
                  activeIcon: Icons.groups_rounded,
                  title: 'Học Sinh & Lớp Học',
                ),
                _navItem(
                  index: 5,
                  icon: Icons.account_balance_wallet_outlined,
                  activeIcon: Icons.account_balance_wallet_rounded,
                  title: 'Học Phí & VietQR',
                  badge: 'TỰ ĐỘNG',
                ),
                _navItem(
                  index: 6,
                  icon: Icons.analytics_outlined,
                  activeIcon: Icons.analytics_rounded,
                  title: 'Phân Tích & Phổ Điểm',
                ),
                _navItem(
                  index: 7,
                  icon: Icons.tune_outlined,
                  activeIcon: Icons.tune_rounded,
                  title: 'Cài Đặt & AI Engine',
                ),

                const SizedBox(height: 12),
                _navGroupLabel(isCollapsed ? '' : 'DÀNH CHO HỌC SINH'),
                _navItem(
                  index: 8,
                  icon: Icons.school_outlined,
                  activeIcon: Icons.school_rounded,
                  title: 'Cổng Học Sinh Thi',
                  badge: 'ONLINE',
                  badgeColor: AppColors.mossAccent,
                ),

                const SizedBox(height: 12),
                _navGroupLabel(isCollapsed ? '' : 'TRỢ LÝ AI HỌC ĐƯỜNG'),
                _navItem(
                  index: 9,
                  icon: Icons.forum_outlined,
                  activeIcon: Icons.forum_rounded,
                  title: 'EduBot AI Học Tập',
                  badge: '🛡️ CHỈ GD',
                  badgeColor: AppColors.mossAccent,
                ),
              ],
            ),
          ),

          // Bottom Teacher Profile Box
          InkWell(
            onTap: () => _openTeacherAccountDialog(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: isCollapsed ? 16 : 18,
                    backgroundColor: AppColors.mossDeep,
                    child: Text(
                      (DataService().currentTeacher?.name ?? 'GV').split(' ').last[0],
                      style: const TextStyle(
                        color: AppColors.mossLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DataService().currentTeacher?.name ?? 'Tài Khoản Giáo Viên',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${DataService().currentTeacher?.subject ?? 'Môn học'} • ${DataService().currentTeacher?.schoolName ?? 'Trường'}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.mossAccent,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.settings_outlined,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTeacherAccountDialog(BuildContext context) {
    final service = DataService();
    final teacher = service.currentTeacher;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Hồ Sơ Giáo Viên',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.mossDeep,
                  child: Text(
                    (teacher?.name ?? 'GV').split(' ').last[0],
                    style: const TextStyle(
                      fontSize: 24,
                      color: AppColors.mossAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  teacher?.name ?? 'Chưa đăng nhập',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teacher?.email ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _infoRow('Số điện thoại (Zalo):', teacher?.phone ?? 'Chưa cập nhật'),
                      _infoRow('Trường / Đơn vị:', teacher?.schoolName ?? 'THPT Chuyên'),
                      _infoRow('Môn học giảng dạy:', teacher?.subject ?? 'Toán Học'),
                      _infoRow('Chức vụ / Vai trò:', teacher?.role ?? 'Giáo Viên Bộ Môn'),
                      _infoRow('Gói bản quyền:', 'Studio Pro AI (Vĩnh viễn)'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossAccent,
                      foregroundColor: AppColors.background,
                    ),
                    icon: const Icon(Icons.person_add, size: 16),
                    label: const Text(
                      '✨ Đăng Ký Tài Khoản Mới (GV & HS)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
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
                    icon: const Icon(Icons.swap_horiz, size: 16),
                    label: const Text(
                      'Chuyển Đổi / Đăng Nhập Tài Khoản Khác',
                      style: TextStyle(fontSize: 12),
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
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          Text(value, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _navGroupLabel(String label) {
    if (label.isEmpty) return const SizedBox(height: 6);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String title,
    String? badge,
    Color? badgeColor,
  }) {
    final isSelected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onDestinationSelected(index),
          borderRadius: BorderRadius.circular(12),
          hoverColor: AppColors.mossDeep.withOpacity(0.35),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 12 : 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.mossDeep.withOpacity(0.7)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.mossAccent.withOpacity(0.6)
                    : Colors.transparent,
                width: 1.2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.mossGlow.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment:
                  isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected
                      ? AppColors.mossAccent
                      : AppColors.textSecondary,
                  size: 21,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: (badgeColor ?? AppColors.mossAccent)
                            .withOpacity(0.18),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: (badgeColor ?? AppColors.mossAccent)
                              .withOpacity(0.4),
                          width: 0.9,
                        ),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          color: badgeColor ?? AppColors.mossAccent,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
