import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  final service = DataService();
  late TabController _tabController;

  // Search & Filter State
  String _searchQuery = '';
  final _searchController = TextEditingController();
  AttendanceStatus? _filterStatus;

  // Dynamic QR Code Timer
  Timer? _qrTimer;
  int _qrCountdown = 15;
  String _qrPayload = 'EXAMCHECK_ATTENDANCE_SESSION_882910';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    service.addListener(_onServiceUpdate);
    _startQrTimer();
  }

  void _startQrTimer() {
    _qrTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_qrCountdown > 1) {
          _qrCountdown--;
        } else {
          _qrCountdown = 15;
          _qrPayload = 'EXAMCHECK_ATTENDANCE_SESSION_${DateTime.now().millisecondsSinceEpoch}';
        }
      });
    });
  }

  @override
  void dispose() {
    _qrTimer?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Tab Switcher
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.mossPrimary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.mossGlow,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: const [
                Tab(
                  icon: Icon(Icons.touch_app, size: 18),
                  text: 'Điểm Danh 1-Chạm & Báo Zalo',
                ),
                Tab(
                  icon: Icon(Icons.qr_code_2, size: 18),
                  text: 'Quét Mã QR Động (Đổi Sau 15s)',
                ),
                Tab(
                  icon: Icon(Icons.face_retouching_natural, size: 18),
                  text: 'Nhận Diện Khuôn Mặt AI (Face ID)',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tab View Body
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, _) {
              if (_tabController.index == 0) {
                return _buildOneTapAttendance();
              } else if (_tabController.index == 1) {
                return _buildQrAttendance();
              } else {
                return _buildFaceAiAttendance();
              }
            },
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: ONE-TAP & MANUAL ATTENDANCE
  // =========================================================================
  Widget _buildOneTapAttendance() {
    // Filter attendance list by search query & status filter
    final filteredList = service.attendanceList.where((item) {
      final matchesSearch = _searchQuery.isEmpty ||
          item.studentName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (item.note?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesStatus = _filterStatus == null || item.status == _filterStatus;
      return matchesSearch && matchesStatus;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attendance Overview & Control Bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 20,
                  runSpacing: 10,
                  children: [
                    _counterBadge('Tổng số', '${service.attendanceList.length}', AppColors.textPrimary),
                    _counterBadge('Có mặt', '${service.presentCount}', const Color(0xFF22C55E)),
                    _counterBadge('Đi trễ', '${service.lateCount}', const Color(0xFFF59E0B)),
                    _counterBadge('Vắng mặt', '${service.absentCount}', const Color(0xFFEF4444)),
                  ],
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  // Button Add Student Manually
                  ElevatedButton.icon(
                    onPressed: () => _openAddStudentDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossDeep,
                      foregroundColor: AppColors.mossLight,
                      side: const BorderSide(color: AppColors.mossAccent),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    icon: const Icon(Icons.person_add_alt_1, size: 16, color: AppColors.mossAccent),
                    label: const Text('➕ Thêm HS Điểm Danh', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      service.markAllPresent();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('✓ Đã đánh dấu cả lớp Có Mặt!')),
                      );
                    },
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('Cả lớp có mặt', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final count = service.saveAndNotifyParents();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.mossDeep,
                          content: Text(
                            count > 0
                                ? '✓ Đã lưu sổ điểm danh & gửi Zalo kèm ghi chú cho $count phụ huynh!'
                                : '✓ Đã lưu sổ điểm danh! Cả lớp đều có mặt đủ.',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossAccent,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: const Text(
                      'Lưu & Gửi Zalo Phụ Huynh',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Search Bar & Filter Chips
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Search Input
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '🔍 Tìm nhanh học sinh (VD: Nguyễn Văn A, đi khám bệnh, trễ...)',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16, color: AppColors.textMuted),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Filter Chips
              Wrap(
                spacing: 6,
                children: [
                  _statusFilterChip('Tất cả', null),
                  _statusFilterChip('Có mặt', AttendanceStatus.present),
                  _statusFilterChip('Đi trễ', AttendanceStatus.late),
                  _statusFilterChip('Vắng có phép', AttendanceStatus.excused),
                  _statusFilterChip('Vắng K.phép', AttendanceStatus.unexcused),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Students Attendance Grid
        if (filteredList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text(
                  'Không tìm thấy học sinh nào phù hợp với "$_searchQuery"',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _openAddStudentDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossAccent,
                    foregroundColor: AppColors.background,
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Thêm học sinh này vào điểm danh'),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              int cols = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.2,
                ),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final item = filteredList[index];
                  return InkWell(
                    onTap: () => _openManualAttendanceDialog(context, item),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: item.status.color.withOpacity(0.55),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Avatar Icon (Click avatar for 1-click quick toggle)
                          Tooltip(
                            message: 'Bấm vào để đổi trạng thái nhanh',
                            child: InkWell(
                              onTap: () => service.toggleAttendance(item.studentId),
                              borderRadius: BorderRadius.circular(20),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: item.status.color.withOpacity(0.2),
                                child: Icon(
                                  item.status == AttendanceStatus.present
                                      ? Icons.check_circle
                                      : (item.status == AttendanceStatus.late
                                          ? Icons.access_time
                                          : Icons.cancel),
                                  color: item.status.color,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Student Details & Custom Notes
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.studentName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                if (item.note != null && item.note!.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(
                                        item.status == AttendanceStatus.excused
                                            ? Icons.medical_services_outlined
                                            : Icons.notes_rounded,
                                        size: 12,
                                        color: item.status.color,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          item.note!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: item.status.color,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  )
                                else if (item.checkInTime != null)
                                  Text(
                                    'Vào lớp: ${item.checkInTime}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                else
                                  const Text(
                                    'Chạm để sửa & nhập ghi chú',
                                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (item.zaloSent) ...[
                                  const SizedBox(height: 2),
                                  const Text(
                                    '✓ Đã gửi tin nhắn Zalo',
                                    style: TextStyle(fontSize: 9.5, color: AppColors.mossAccent, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Status Badge & Manual Edit Action
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: item.status.color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: item.status.color),
                                ),
                                child: Text(
                                  item.status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: item.status.color,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_note_rounded, size: 15, color: AppColors.mossAccent.withValues(alpha: 0.8)),
                                  const SizedBox(width: 2),
                                  const Text(
                                    'Sửa',
                                    style: TextStyle(fontSize: 10, color: AppColors.mossLight, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _statusFilterChip(String label, AttendanceStatus? status) {
    final isSelected = _filterStatus == status;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500)),
      selected: isSelected,
      onSelected: (_) => setState(() => _filterStatus = status),
      selectedColor: AppColors.mossDeep,
      backgroundColor: AppColors.canvas,
      labelStyle: TextStyle(color: isSelected ? AppColors.mossLight : AppColors.textMuted),
      side: BorderSide(color: isSelected ? AppColors.mossAccent : AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }

  // =========================================================================
  // DIALOG: MANUAL ATTENDANCE & CUSTOM NOTE (VD: Khám bệnh, Kẹt xe, Đến trễ...)
  // =========================================================================
  void _openManualAttendanceDialog(BuildContext context, AttendanceItem item) {
    AttendanceStatus selectedStatus = item.status;
    final noteController = TextEditingController(text: item.note ?? '');
    final timeController = TextEditingController(text: item.checkInTime ?? '07:30');
    bool notifyZalo = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.borderLight, width: 1.2),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.mossDeep,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.edit_calendar_rounded, color: AppColors.mossAccent, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Điểm Danh & Ghi Chú Thủ Công',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Học sinh: ${item.studentName} · ${item.className}',
                                  style: const TextStyle(fontSize: 13, color: AppColors.mossLight, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.textMuted),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 16),

                      // Status Selector (4 buttons)
                      const Text(
                        '1. Chọn trạng thái điểm danh:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AttendanceStatus.values.map((status) {
                          final isSelected = selectedStatus == status;
                          return InkWell(
                            onTap: () {
                              setDialogState(() {
                                selectedStatus = status;
                                if (status == AttendanceStatus.excused && (noteController.text.isEmpty || noteController.text == 'Vắng mặt')) {
                                  noteController.text = 'Có phép đi khám bệnh';
                                } else if (status == AttendanceStatus.late && (noteController.text.isEmpty || noteController.text == 'Vắng mặt')) {
                                  noteController.text = 'Đi trễ 15 phút (kẹt xe)';
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? status.color.withOpacity(0.2) : AppColors.canvas,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? status.color : AppColors.border,
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    status == AttendanceStatus.present
                                        ? Icons.check_circle_rounded
                                        : (status == AttendanceStatus.late
                                            ? Icons.access_time_filled_rounded
                                            : (status == AttendanceStatus.excused
                                                ? Icons.assignment_turned_in_rounded
                                                : Icons.cancel_rounded)),
                                    size: 16,
                                    color: status.color,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    status.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 18),

                      // Check-in Time (if present or late)
                      if (selectedStatus == AttendanceStatus.present || selectedStatus == AttendanceStatus.late) ...[
                        const Text(
                          '2. Giờ vào lớp (Thời gian check-in):',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            SizedBox(
                              width: 130,
                              child: TextField(
                                controller: timeController,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.schedule, size: 16, color: AppColors.mossAccent),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                  hintText: '07:30',
                                  filled: true,
                                  fillColor: AppColors.canvas,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Wrap(
                              spacing: 6,
                              children: ['07:15', '07:30', '07:45', '08:00', '08:15'].map((t) {
                                return ActionChip(
                                  label: Text(t, style: const TextStyle(fontSize: 11.5)),
                                  backgroundColor: AppColors.canvas,
                                  padding: EdgeInsets.zero,
                                  onPressed: () {
                                    setDialogState(() => timeController.text = t);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Note field with suggestions
                      Text(
                        selectedStatus == AttendanceStatus.present
                            ? 'Ghi chú thêm (tùy chọn):'
                            : 'Ghi chú lý do vắng / trễ (Gửi phụ huynh qua Zalo):',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: noteController,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: selectedStatus == AttendanceStatus.excused
                              ? 'Ví dụ: Có phép đi khám bệnh, việc gia đình...'
                              : 'Nhập lý do cụ thể hoặc chọn nhanh gợi ý bên dưới...',
                          filled: true,
                          fillColor: AppColors.canvas,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Quick Suggestion Chips (VD: Khám bệnh, Sốt, Kẹt xe...)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          '🏥 Có phép đi khám bệnh',
                          '🤒 Sốt / Ốm xin nghỉ',
                          '🚗 Trễ do kẹt xe / Hỏng xe',
                          '👨‍👩‍👧 Bận việc gia đình có xin phép',
                          '🌧️ Mưa bão ngập lụt',
                          '🦷 Đi khám nha khoa',
                        ].map((chip) {
                          return InkWell(
                            onTap: () {
                              setDialogState(() {
                                final clean = chip.substring(3);
                                noteController.text = clean;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.canvas,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                chip,
                                style: const TextStyle(fontSize: 11.5, color: AppColors.mossLight),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 14),

                      // Zalo checkbox
                      InkWell(
                        onTap: () => setDialogState(() => notifyZalo = !notifyZalo),
                        child: Row(
                          children: [
                            Checkbox(
                              value: notifyZalo,
                              activeColor: AppColors.mossAccent,
                              onChanged: (v) => setDialogState(() => notifyZalo = v ?? false),
                            ),
                            const Text(
                              'Gửi tin nhắn Zalo kèm ghi chú ngay cho phụ huynh',
                              style: TextStyle(fontSize: 12.5, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Hủy bỏ'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              service.updateAttendanceManual(
                                studentId: item.studentId,
                                status: selectedStatus,
                                note: noteController.text.trim(),
                                checkInTime: timeController.text.trim(),
                                notifyZalo: notifyZalo,
                              );
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppColors.mossDeep,
                                  content: Text(
                                    '✓ Đã cập nhật điểm danh: ${item.studentName} ➔ ${selectedStatus.label}'
                                    '${noteController.text.isNotEmpty ? ' (Ghi chú: ${noteController.text})' : ''}'
                                    '${notifyZalo ? ' · Đã gửi Zalo cho phụ huynh!' : ''}',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mossAccent,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text('Lưu Điểm Danh', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // DIALOG: ADD NEW STUDENT MANUALLY TO ATTENDANCE
  // =========================================================================
  void _openAddStudentDialog(BuildContext context) {
    final nameController = TextEditingController();
    final noteController = TextEditingController(text: 'Có phép đi khám bệnh');
    final timeController = TextEditingController(text: '07:30');
    String selectedClass = service.selectedClass;
    AttendanceStatus status = AttendanceStatus.excused;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.borderLight, width: 1.2),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.mossDeep,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.person_add_alt_1, color: AppColors.mossAccent, size: 22),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Thêm Học Sinh Vào Điểm Danh',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Dành cho học sinh đến trễ hoặc điểm danh bổ sung',
                                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.textMuted),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 16),

                      // Student Name
                      const Text('Họ và tên học sinh *', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameController,
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'VD: Nguyễn Văn A',
                          filled: true,
                          fillColor: AppColors.canvas,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Class selection
                      const Text('Lớp học:', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedClass,
                            isDense: true,
                            dropdownColor: AppColors.card,
                            isExpanded: true,
                            items: service.availableClasses.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (v) {
                              if (v != null) setDialogState(() => selectedClass = v);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Status Choice
                      const Text('Trạng thái điểm danh:', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: AttendanceStatus.values.map((s) {
                          final isSelected = status == s;
                          return ChoiceChip(
                            label: Text(s.label),
                            selected: isSelected,
                            onSelected: (_) => setDialogState(() => status = s),
                            selectedColor: s.color.withOpacity(0.2),
                            backgroundColor: AppColors.canvas,
                            labelStyle: TextStyle(
                              color: isSelected ? s.color : AppColors.textMuted,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            ),
                            side: BorderSide(color: isSelected ? s.color : AppColors.border),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 14),

                      // Custom note / Reason
                      const Text('Ghi chú lý do (VD: Khám bệnh, Kẹt xe...):', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: noteController,
                        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Nhập ghi chú hoặc lý do vắng/trễ...',
                          filled: true,
                          fillColor: AppColors.canvas,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Hủy'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Vui lòng nhập họ tên học sinh!')),
                                );
                                return;
                              }
                              service.addStudentToAttendance(
                                studentName: nameController.text.trim(),
                                className: selectedClass,
                                status: status,
                                note: noteController.text.trim(),
                                checkInTime: timeController.text.trim(),
                              );
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppColors.mossDeep,
                                  content: Text(
                                    '✓ Đã thêm ${nameController.text.trim()} vào sổ điểm danh (${status.label}: ${noteController.text})',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mossAccent,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            icon: const Icon(Icons.person_add, size: 16),
                            label: const Text('Thêm Học Sinh', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _counterBadge(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // TAB 2: DYNAMIC QR CODE CHECK-IN
  // =========================================================================
  Widget _buildQrAttendance() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              const Text(
                'Mã QR Điểm Danh Bảo Mật Trực Tiếp',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Mã QR tự động đổi sau mỗi 15 giây để chống gửi ảnh điểm danh hộ.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),

              // QR Code View Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.mossGlow,
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: _qrPayload,
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              // Countdown Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.mossAccent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Mã mới sau: ${_qrCountdown}s',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mossLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: _qrCountdown / 15.0,
                backgroundColor: AppColors.canvas,
                color: AppColors.mossAccent,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // TAB 3: FACE AI RECOGNITION
  // =========================================================================
  Widget _buildFaceAiAttendance() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.face_retouching_natural, color: AppColors.mossAccent, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Nhận Diện Khuôn Mặt AI (Face ID Camera)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Camera AI quét nhận diện học sinh khi bước vào cửa lớp (Tốc độ 0.2s - Độ chính xác 99.8%)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),

              // Camera Simulator Frame
              Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.mossAccent.withOpacity(0.5), width: 1.5),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.videocam_outlined, size: 64, color: AppColors.borderLight),
                    // Face Detection Bounding Box
                    Container(
                      width: 140,
                      height: 170,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.mossAccent, width: 2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(
                            'Trần Bảo Châu\n99.4% Match',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.mossAccent,
                              fontWeight: FontWeight.bold,
                              backgroundColor: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 12,
                      right: 14,
                      child: Row(
                        children: [
                          Icon(Icons.fiber_manual_record, color: Colors.red, size: 12),
                          SizedBox(width: 6),
                          Text('LIVE 60FPS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✓ Điểm danh Face ID thành công cho Trần Bảo Châu!')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mossPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                icon: const Icon(Icons.camera_alt, size: 16),
                label: const Text('Bật Camera Điểm Danh Tự Động'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
