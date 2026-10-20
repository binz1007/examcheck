import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';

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

  final _apiKeyController = TextEditingController(text: 'AIzaSyA88x_demo_gemini_key_examcheck_secure');
  final _zaloOaController = TextEditingController(text: 'Zalo_OA_TDE_School_Official');

  @override
  void dispose() {
    _apiKeyController.dispose();
    _zaloOaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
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
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? const Color(0x30000000) : const Color(0x0A007979),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.mossDeep,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.teal.withOpacity(0.3)),
                      ),
                      child: Icon(Icons.tune_rounded, color: isDark ? AppColors.mossAccent : AppColors.teal, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cài Đặt Hệ Thống & Tích Hợp AI Engine',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Tùy biến mô hình nhận diện phiếu thi, API Keys, kết nối Zalo OA và chế độ giao diện',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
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
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? const Color(0x30000000) : const Color(0x0A007979),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, size: 20, color: AppColors.teal),
                        const SizedBox(width: 8),
                        Text(
                          'Giao Diện & Màu Sắc Hệ Thống',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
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
                                  color: !isDark ? AppColors.teal : AppColors.border,
                                  width: !isDark ? 2 : 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE2AF).withOpacity(0.5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.light_mode_rounded, color: Color(0xFFE37434), size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '☀️ Giao Diện Sáng (Light)',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Tươi tắn, trong trẻo, tương phản sắc nét',
                                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isDark)
                                    Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Dark Mode Option
                        Expanded(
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
                                      color: const Color(0xFF004343),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.dark_mode_rounded, color: Color(0xFF5ED4D4), size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '🌙 Giao Diện Tối (Dark)',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Obsidian Deep Teal dịu mắt ban đêm',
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
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3. AI ENGINE CONFIGURATION CARD
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? const Color(0x30000000) : const Color(0x0A007979),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.psychology_outlined, size: 20, color: AppColors.teal),
                        const SizedBox(width: 8),
                        Text(
                          '1. AI Vision Model (Bộ Xử Lý Thị Giác Chấm Thi)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedAiModel,
                      dropdownColor: AppColors.card,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Mô hình AI chủ đạo',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF7FCFC),
                        prefixIcon: Icon(Icons.hub_outlined, color: AppColors.teal, size: 20),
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
                          borderSide: BorderSide(color: AppColors.teal, width: 1.5),
                        ),
                      ),
                      items: [
                        'Gemini 2.5 Pro Vision (Khuyên dùng)',
                        'OpenAI GPT-4o Omni Vision',
                        'Anthropic Claude 3.5 Sonnet',
                        'On-Device OpenCV High-Speed OMR',
                      ].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setState(() => _selectedAiModel = v!),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: true,
                      style: TextStyle(fontSize: 13.5, color: AppColors.textPrimary, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: 'API Secret Key',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF7FCFC),
                        prefixIcon: Icon(Icons.key_outlined, color: AppColors.teal, size: 20),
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
                          borderSide: BorderSide(color: AppColors.teal, width: 1.5),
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
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? const Color(0x30000000) : const Color(0x0A007979),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.share_outlined, size: 20, color: AppColors.teal),
                        const SizedBox(width: 8),
                        Text(
                          '2. Tích Hợp Zalo OA & Sổ Liên Lạc Phụ Huynh',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _zaloOaController,
                      style: TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Zalo Official Account ID',
                        labelStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        filled: true,
                        fillColor: isDark ? AppColors.canvas : const Color(0xFFF7FCFC),
                        prefixIcon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.teal, size: 20),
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
                          borderSide: BorderSide(color: AppColors.teal, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableAutoZalo,
                      activeColor: AppColors.teal,
                      title: Text(
                        'Tự động gửi thông báo điểm & điểm danh cho phụ huynh qua Zalo',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Gửi tức thì khi giáo viên lưu điểm danh hoặc khóa sổ điểm',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                      onChanged: (v) => setState(() => _enableAutoZalo = v),
                    ),
                    Divider(height: 20, color: AppColors.border),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableAntiCheating,
                      activeColor: AppColors.teal,
                      title: Text(
                        'Giám sát chống gian lận trong các bài thi online',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Ghi log mỗi khi học sinh chuyển tab hoặc thoát toàn màn hình',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                      onChanged: (v) => setState(() => _enableAntiCheating = v),
                    ),
                    Divider(height: 20, color: AppColors.border),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _enableOcrHandwriting,
                      activeColor: AppColors.teal,
                      title: Text(
                        'Kích hoạt nhận diện chữ viết tay tiếng Việt tự luận (OCR V-Handwriting)',
                        style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Tự động trích xuất nội dung bài làm văn và đối chiếu barem điểm',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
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
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✓ Đã lưu cài đặt hệ thống & cấu hình AI Engine thành công!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.check, size: 18, color: Colors.white),
                  label: const Text(
                    'Lưu Tất Cả Cài Đặt',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
