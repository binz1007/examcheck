import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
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
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.tune, color: AppColors.mossAccent, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cài Đặt Hệ Thống & Tích Hợp AI Engine',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tùy biến mô hình nhận diện phiếu thi, API Keys, kết nối Zalo OA và bảo mật',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // AI Engine Configuration Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. AI Vision Model (Bộ Xử Lý Thị Giác Chấm Thi)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedAiModel,
                  dropdownColor: AppColors.card,
                  decoration: const InputDecoration(labelText: 'Mô hình AI chủ đạo'),
                  items: [
                    'Gemini 2.5 Pro Vision (Khuyên dùng)',
                    'OpenAI GPT-4o Omni Vision',
                    'Anthropic Claude 3.5 Sonnet',
                    'On-Device OpenCV High-Speed OMR',
                  ].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setState(() => _selectedAiModel = v!),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _apiKeyController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'API Secret Key',
                    suffixIcon: Icon(Icons.visibility_off, color: AppColors.textMuted, size: 18),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Integrations & Notification Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '2. Tích Hợp Zalo OA & Sổ Liên Lạc Phụ Huynh',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _zaloOaController,
                  decoration: const InputDecoration(labelText: 'Zalo Official Account ID'),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _enableAutoZalo,
                  activeColor: AppColors.mossAccent,
                  title: const Text('Tự động gửi thông báo điểm & điểm danh cho phụ huynh qua Zalo',
                      style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Gửi tức thì khi giáo viên lưu điểm danh hoặc khóa sổ điểm',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  onChanged: (v) => setState(() => _enableAutoZalo = v),
                ),
                const Divider(height: 20, color: AppColors.border),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _enableAntiCheating,
                  activeColor: AppColors.mossAccent,
                  title: const Text('Giám sát chống gian lận trong các bài thi online',
                      style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Ghi log mỗi khi học sinh chuyển tab hoặc thoát toàn màn hình',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  onChanged: (v) => setState(() => _enableAntiCheating = v),
                ),
                const Divider(height: 20, color: AppColors.border),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _enableOcrHandwriting,
                  activeColor: AppColors.mossAccent,
                  title: const Text('Kích hoạt nhận diện chữ viết tay tiếng Việt tự luận (OCR V-Handwriting)',
                      style: TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Tự động trích xuất nội dung bài làm văn và đối chiếu barem điểm',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  onChanged: (v) => setState(() => _enableOcrHandwriting = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Save Button
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✓ Đã lưu cài đặt hệ thống & cấu hình AI Engine thành công!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mossAccent,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Lưu Tất Cả Cài Đặt', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
