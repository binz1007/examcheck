import 'package:flutter/material.dart';
import '../widgets/responsive_bar.dart';
import '../utils/format.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import '../widgets/press_effect.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final service = DataService();
  final _searchController = TextEditingController();
  Student? _selectedStudent;

  @override
  void initState() {
    super.initState();
    service.addListener(_onServiceUpdate);
    if (service.students.isNotEmpty) {
      _selectedStudent = service.students.first;
    }
  }

  @override
  void dispose() {
    service.removeListener(_onServiceUpdate);
    _searchController.dispose();
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filtered = service.students.where((s) {
      if (_searchController.text.isNotEmpty) {
        return s.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            s.code.toLowerCase().contains(_searchController.text.toLowerCase());
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toolbar Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ResponsiveBar(
              leading: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm học sinh theo họ tên hoặc mã định danh (HS-xxxx)...',
                      prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textMuted),
                    ),
                  ),
              trailing: PressEffect(
                child: ElevatedButton.icon(
                    onPressed: () => _showAddStudentDialog(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    ),
                    icon: const Icon(Icons.person_add, size: 17),
                    label: const Text('Thêm học sinh', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Main Layout: Table of Students & Student Detail Dossier
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 950;
              return Flex(
                direction: isDesktop ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Table
                  Expanded(
                    flex: isDesktop ? 6 : 0,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Danh sách học sinh (${filtered.length})',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                service.selectedClass,
                                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => Divider(color: AppColors.border, height: 16),
                            itemBuilder: (context, index) {
                              final student = filtered[index];
                              final isSelected = _selectedStudent?.id == student.id;

                              return PressEffect(
                                child: InkWell(
                                  onTap: () => setState(() => _selectedStudent = student),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.mossDeep.withOpacity(0.4) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected ? AppColors.mossAccent : Colors.transparent,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: AppColors.elevated,
                                          child: Text(
                                            student.name.split(' ').last[0],
                                            style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                student.name,
                                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                                              ),
                                              Text(
                                                '${student.code} • Phụ huynh: ${student.parentPhone}',
                                                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'GPA ${formatScore(student.gpa)}',
                                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                            ),
                                            Text(
                                              'Chuyên cần: ${student.attendanceRate.toInt()}%',
                                              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (isDesktop) const SizedBox(width: 20),
                  if (!isDesktop) const SizedBox(height: 20),

                  // Right Dossier / Profile
                  Expanded(
                    flex: isDesktop ? 4 : 0,
                    child: _buildStudentDossier(),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStudentDossier() {
    final s = _selectedStudent;
    if (s == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.mossDeep,
                child: Text(
                  s.name.split(' ').last[0],
                  style: TextStyle(fontSize: 20, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    Text(
                      '${s.code} • ${s.className}',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.positive.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.positive),
                ),
                child: Text('Học sinh giỏi', style: TextStyle(fontSize: 11, color: AppColors.positive, fontWeight: FontWeight.w500)),
              ),
            ],
          ),

          Divider(height: 24, color: AppColors.border),

          _dossierRow('Phụ huynh giám hộ:', s.parentName),
          _dossierRow('Số điện thoại liên lạc:', s.parentPhone),
          _dossierRow('Tỷ lệ chuyên cần:', '${s.attendanceRate.toInt()}% (${s.attendedSessions}/${s.totalSessions} buổi)'),
          _dossierRow('Tình trạng học phí:', s.tuitionStatus == 'paid' ? 'Đã hoàn thành' : 'Chưa thu'),

          const SizedBox(height: 16),

          // AI Growth Insights
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppColors.textMuted, size: 16),
                    SizedBox(width: 6),
                    Text('Đánh giá tiến bộ của AI:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Học sinh có tư duy giải toán nhanh, nắm chắc lý thuyết đạo hàm và hàm số. Cần luyện thêm kỹ năng làm nhanh các câu hỏi hình học không gian Oxyz để đạt mức 9.5+.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.45),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: PressEffect(
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã gửi Sổ Liên Lạc Điện Tử kỳ này tới phụ huynh ${s.parentName}')),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Gửi sổ liên lạc cho phụ huynh', style: TextStyle(fontWeight: FontWeight.w500)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dossierRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          Text(val, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  void _showAddStudentDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.border)),
          title: Text('Thêm học sinh mới', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: const InputDecoration(labelText: 'Họ và tên học sinh')),
              const SizedBox(height: 12),
              TextField(decoration: const InputDecoration(labelText: 'Mã số học sinh (HS-xxxx)')),
              const SizedBox(height: 12),
              TextField(decoration: const InputDecoration(labelText: 'Số điện thoại phụ huynh')),
            ],
          ),
          actions: [
            PressEffect(
              child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ),
            PressEffect(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm học sinh mới thành công')));
                },
                child: const Text('Lưu học sinh'),
              ),
            ),
          ],
        );
      },
    );
  }
}
