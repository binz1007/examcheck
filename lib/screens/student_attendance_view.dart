import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/all_models.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/press_effect.dart';

/// Điểm danh của học sinh: nhập mã 6 số giáo viên đang chiếu, xem trạng thái hôm nay.
class StudentAttendanceView extends StatefulWidget {
  const StudentAttendanceView({super.key});

  @override
  State<StudentAttendanceView> createState() => _StudentAttendanceViewState();
}

class _StudentAttendanceViewState extends State<StudentAttendanceView> {
  final service = DataService();
  final _codeController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    final error = service.checkInWithCode(_codeController.text);
    setState(() => _error = error);
    if (error == null) {
      _codeController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã điểm danh: có mặt')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = service.currentStudent;
    final mine = service.myAttendance;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hôm nay',
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            me == null ? 'Chưa đăng nhập' : '${me.name} · ${me.className}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _statusChip(mine),
                      ],
                    ),
                    if (mine?.checkInTime != null &&
                        (mine!.status == AttendanceStatus.present || mine.status == AttendanceStatus.late)) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Điểm danh lúc ${mine.checkInTime}',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                    if (mine?.note != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        mine!.note!,
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nhập mã điểm danh',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mã 6 số hiện dưới mã QR trên màn hình của giáo viên, đổi sau mỗi phút',
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      textAlign: TextAlign.center,
                      style: AppTheme.withFont(TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 6,
                        color: AppColors.textPrimary,
                      )),
                      decoration: InputDecoration(
                        hintText: '000000',
                        errorText: _error,
                        errorMaxLines: 3,
                      ),
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 44,
                      child: PressEffect(
                        child: ElevatedButton(
                          onPressed: me == null ? null : _submit,
                          child: const Text('Điểm danh'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(AttendanceItem? item) {
    final label = item?.status.label ?? 'Chưa điểm danh';
    final color = item?.status.color ?? AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
