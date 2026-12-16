import 'package:flutter/material.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import 'classroom_auth.dart';
import 'classroom_widgets.dart';
import 'student_home.dart';
import 'teacher_home.dart';

/// Lớp học thật: tài khoản, lớp, đề và điểm đều nằm trên máy chủ.
class ClassroomScreen extends StatelessWidget {
  const ClassroomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = CloudApi();
    return CloudLoader<void>(
      load: api.restore,
      builder: (context, _, __) => ListenableBuilder(
        listenable: api,
        builder: (context, _) {
          if (!api.isSignedIn) return const ClassroomAuth();
          return Column(
            children: [
              _AccountBar(api: api),
              Expanded(
                // Key theo tài khoản để người sau không thấy dữ liệu của người trước
                child: api.isTeacher
                    ? TeacherHome(key: ValueKey(api.userId))
                    : StudentHome(key: ValueKey(api.userId)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountBar extends StatelessWidget {
  final CloudApi api;
  const _AccountBar({required this.api});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${api.fullName} · ${api.isTeacher ? 'Giáo viên' : 'Học sinh'}',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ),
          TextButton(onPressed: api.signOut, child: const Text('Đăng xuất')),
        ],
      ),
    );
  }
}
