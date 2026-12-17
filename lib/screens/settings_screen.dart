import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../services/educational_ai_service.dart';
import '../theme/app_theme.dart';
import '../widgets/press_effect.dart';
import '../config/cloud_config.dart';
import '../services/app_role.dart';
import '../services/cloud_api.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final DataService _dataService = DataService();

  String _selectedAiModel = 'Gemini 2.5 Pro Vision (Khuyên dùng)';
  bool _enableAntiCheating = true;
  bool _enableAutoZalo = true;
  bool _enableOcrHandwriting = true;

  final _apiKeyController = TextEditingController();
  final _zaloOaController = TextEditingController(text: 'Zalo_OA_TDE_School_Official');

  @override
  void initState() {
    super.initState();
    // Dùng chung khoá với EduBot, nhập ở đâu cũng được
    final eduBot = EducationalAiService();
    eduBot.init().then((_) {
      if (mounted) _apiKeyController.text = eduBot.geminiApiKey ?? '';
    });
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _zaloOaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark;
    // Học sinh chỉ đổi giao diện và xem tài khoản; AI, Zalo, giám sát thi là việc của giáo viên
    final isStudent = AppRole.isStudent;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP HEADER BANNER
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.mossDeep,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.mossPrimary.withOpacity(0.3)),
                      ),
                      child: Icon(Icons.tune_rounded, color: AppColors.mossAccent, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isStudent ? 'Cài đặt' : 'Cài đặt hệ thống & tích hợp AI engine',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isStudent
                                ? 'Giao diện và tài khoản của bạn'
                                : 'Tùy biến mô hình nhận diện phiếu thi, API Keys, kết nối Zalo OA và chế độ giao diện',
                            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 2. THEME SELECTION CARD (CHỌN GIAO DIỆN SÁNG / TỐI)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, size: 20, color: AppColors.textMuted),
                        const SizedBox(width: 8),
                        Text(
                          'Giao diện & màu sắc hệ thống',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lựa chọn phong cách hiển thị phù hợp với môi trường làm việc của bạn',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Light Mode Option
                        Expanded(
                          child: PressEffect(
                            child: InkWell(
                              onTap: () {
                                if (_dataService.isDarkMode) {
                                  _dataService.toggleTheme();
                                  setState(() {});
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: !isDark ? AppColors.mossDeep.withOpacity(0.4) : AppColors.canvas,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: !isDark ? AppColors.mossPrimary : AppColors.border,
                                    width: !isDark ? 2 : 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFE9DE).withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.light_mode_rounded, color: Color(0xFF8F5B06), size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Giao diện sáng (Light)',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Nền giấy ấm, dễ đọc ban ngày',
                                            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!isDark)
                                      Icon(Icons.check_circle_rounded, color: AppColors.mossPrimary, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Dark Mode Option
                        Expanded(
                          child: PressEffect(
                            child: InkWell(
                              onTap: () {
                                if (!_dataService.isDarkMode) {
                                  _dataService.toggleTheme();
                                  setState(() {});
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.mossDeep.withOpacity(0.4) : AppColors.canvas,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark ? AppColors.mossAccent : AppColors.border,
                                    width: isDark ? 2 : 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF262421),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.dark_mode_rounded, color: Color(0xFF8A847A), size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Giao diện tối (Dark)',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Nền tối ấm, dịu mắt ban đêm',
                                            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isDark)
                                      Icon(Icons.check_circle_rounded, color: AppColors.mossAccent, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (isStudent) _studentAccountCard() else ...[
              // 3. AI ENGINE CONFIGURATION CARD
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.psychology_outlined, size: 20, color: AppColors.textMuted),
                        const SizedBox(width: 8),
                        Text(
                          '1. AI Vision Model (bộ xử lý ảnh chấm thi)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedAiModel,
                      dropdownColor: AppColors.card,
                      style: AppTheme.withFont(TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                      decoration: InputDecoration(
                        labelText: 'Mô hình AI chủ đạo',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF6F5F2),
                        prefixIcon: Icon(Icons.hub_outlined, color: AppColors.textMuted, size: 20),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.mossPrimary, width: 1.5),
                        ),
                      ),
                      items: [
                        'Gemini 2.5 Pro Vision (Khuyên dùng)',
                        'OpenAI GPT-4o Omni Vision',
                        'Anthropic Claude 3.5 Sonnet',
                        'On-device OpenCV high-speed OMR',
                      ].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setState(() => _selectedAiModel = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: true,
                      style: TextStyle(fontSize: 14, color: AppColors.textPrimary, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: 'Gemini API key (dùng cho EduBot)',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF6F5F2),
                        prefixIcon: Icon(Icons.key_outlined, color: AppColors.textMuted, size: 20),
                        suffixIcon: Icon(Icons.visibility_off, color: AppColors.textMuted, size: 18),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.mossPrimary, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 4. INTEGRATIONS & NOTIFICATIONS CARD
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.share_outlined, size: 20, color: AppColors.textMuted),
                        const SizedBox(width: 8),
                        Text(
                          '2. Tích hợp Zalo OA & sổ liên lạc phụ huynh',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _zaloOaController,
                      style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Zalo Official Account ID',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF6F5F2),
                        prefixIcon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.textMuted, size: 20),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.mossPrimary, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableAutoZalo,
                      activeColor: AppColors.mossPrimary,
                      title: Text(
                        'Tự động gửi thông báo điểm & điểm danh cho phụ huynh qua Zalo',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        'Gửi tức thì khi giáo viên lưu điểm danh hoặc khóa sổ điểm',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      onChanged: (v) => setState(() => _enableAutoZalo = v),
                    ),
                    Divider(height: 20, color: AppColors.border),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableAntiCheating,
                      activeColor: AppColors.mossPrimary,
                      title: Text(
                        'Giám sát chống gian lận trong các bài thi online',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        'Ghi log mỗi khi học sinh chuyển tab hoặc thoát toàn màn hình',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      onChanged: (v) => setState(() => _enableAntiCheating = v),
                    ),
                    Divider(height: 20, color: AppColors.border),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableOcrHandwriting,
                      activeColor: AppColors.mossPrimary,
                      title: Text(
                        'Kích hoạt nhận diện chữ viết tay tiếng Việt tự luận (OCR V-Handwriting)',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        'Tự động trích xuất nội dung bài làm văn và đối chiếu barem điểm',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      onChanged: (v) => setState(() => _enableOcrHandwriting = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 5. SAVE BUTTON
              Align(
                alignment: Alignment.centerRight,
                child: PressEffect(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await EducationalAiService().setApiKey(_apiKeyController.text);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã lưu cài đặt hệ thống & cấu hình AI Engine thành công')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check, size: 18, color: Colors.white),
                    label: const Text(
                      'Lưu tất cả cài đặt',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
                    ),
                  ),
                ),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Tài khoản học sinh: tên, lớp, mã và nút đăng xuất.
  Widget _studentAccountCard() {
    final String name;
    final List<(String, String)> rows;
    if (CloudConfig.isConfigured) {
      final api = CloudApi();
      name = api.fullName;
      rows = [('Vai trò', 'Học sinh')];
    } else {
      final me = _dataService.currentStudent;
      name = me?.name ?? 'Học sinh';
      rows = [
        ('Mã học sinh', me?.code ?? ''),
        ('Lớp', me?.className ?? ''),
        ('Trường', me?.schoolName ?? ''),
      ];
    }
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 20, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                'Tài khoản',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          for (final (label, value) in rows)
            if (value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(label, style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                    ),
                    Expanded(
                      child: Text(value, style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 16),
          PressEffect(
            child: OutlinedButton.icon(
              onPressed: () {
                if (CloudConfig.isConfigured) {
                  CloudApi().signOut();
                } else {
                  _dataService.logoutStudent();
                }
              },
              icon: const Icon(Icons.logout, size: 16),
              label: const Text('Đăng xuất'),
            ),
          ),
        ],
      ),
    );
  }
}
