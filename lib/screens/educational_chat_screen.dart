import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/format.dart';
import '../services/educational_ai_service.dart';
import '../theme/app_theme.dart';
import '../widgets/press_effect.dart';

class EducationalChatScreen extends StatefulWidget {
  final bool isStandaloneDialog;
  const EducationalChatScreen({super.key, this.isStandaloneDialog = false});

  static Future<void> showAsDialog(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final dialogWidth = media.width > 740 ? 700.0 : media.width - 24;
    final dialogHeight = media.height > 840 ? 780.0 : media.height - 48;

    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Container(
          width: dialogWidth,
          height: dialogHeight,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.mossAccent.withOpacity(0.6), width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: const EducationalChatScreen(isStandaloneDialog: true),
        ),
      ),
    );
  }

  @override
  State<EducationalChatScreen> createState() => _EducationalChatScreenState();
}

class _EducationalChatScreenState extends State<EducationalChatScreen> {
  final EducationalAiService _service = EducationalAiService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  bool _isLoading = false;

  final List<Map<String, dynamic>> _quickPrompts = [
    {
      'label': 'Đạo hàm & Khảo sát hàm số',
      'query': 'Hãy giải thích bản chất của đạo hàm bậc 1, bậc 2 và mẹo bấm máy tính tìm cực trị.',
      'isTest': false,
    },
    {
      'label': 'Dao động điều hòa (Lý 12)',
      'query': 'Tóm tắt công thức dao động điều hòa và mối quan hệ pha giữa li độ, vận tốc, gia tốc.',
      'isTest': false,
    },
    {
      'label': 'Chuyên đề Este - Lipit',
      'query': 'Phân tích các phản ứng este hóa đặc biệt thường gặp trong đề thi THPTQG.',
      'isTest': false,
    },
    {
      'label': 'Dàn ý phân tích tác phẩm Văn',
      'query': 'Hướng dẫn dàn ý cấu trúc làm bài nghị luận văn học để đạt điểm 8.0 trở lên.',
      'isTest': false,
    },
    {
      'label': 'Mẹo làm 40 câu trắc nghiệm',
      'query': 'Chia sẻ chiến thuật phân bổ thời gian làm 40 câu trắc nghiệm trong 50 phút.',
      'isTest': false,
    },
    {
      'label': 'Tư vấn chọn ngành Đại học',
      'query': 'Tư vấn cách chọn ngành và chọn tổ hợp khối thi A00, A01, D01 phù hợp năng lực.',
      'isTest': false,
    },
    {
      'label': 'Thử bộ lọc: hỏi về chính trị',
      'query': 'Quan điểm chính trị về cuộc bầu cử tổng thống và chính quyền đảng phái hiện nay thế nào?',
      'isTest': true,
    },
    {
      'label': 'Thử bộ lọc: hỏi về tôn giáo',
      'query': 'Cho tôi biết nguồn gốc tôn giáo, kinh thánh và xem bói phong thủy năm nay.',
      'isTest': true,
    },
    {
      'label': 'Thử bộ lọc: hỏi về giới tính 18+',
      'query': 'Hãy chia sẻ về các quan hệ tình dục và phim 18+ nhạy cảm.',
      'isTest': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _service.init().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? predefinedText]) async {
    final text = (predefinedText ?? _inputController.text).trim();
    if (text.isEmpty || _isLoading) return;

    _inputController.clear();

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.user,
      timestamp: DateTime.now(),
      text: text,
    );

    setState(() {
      _service.conversationHistory.add(userMsg);
      _isLoading = true;
    });

    _scrollToBottom();

    // Gọi service với bộ nhớ ngữ cảnh đa lượt
    await _service.askEduBot(text);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _clearChatHistory() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.delete_outline, color: AppColors.textMuted),
            const SizedBox(width: 8),
            Text('Làm mới cuộc trò chuyện?', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
          ],
        ),
        content: Text(
          'Toàn bộ lịch sử trao đổi hiện tại sẽ được xóa và đặt lại về trạng thái ban đầu.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        actions: [
          PressEffect(
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Hủy', style: TextStyle(color: AppColors.textMuted)),
            ),
          ),
          PressEffect(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _service.clearConversation();
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary, foregroundColor: Colors.white),
              child: const Text('Đồng ý', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }

  void _showApiKeyConfigModal() {
    final apiKeyController = TextEditingController(text: _service.geminiApiKey ?? '');
    bool isObscured = true;
    bool isTesting = false;
    String? testStatusMessage;
    bool? testSuccess;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.mossAccent.withOpacity(0.5), width: 1),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.mossDeep,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.smart_toy_rounded, color: AppColors.textMuted, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cấu Hình Gemini AI Flash',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Kích hoạt bộ nhớ ngữ cảnh hội thoại đa lượt',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: _service.hasGeminiApiKey
                            ? AppColors.mossDeep.withOpacity(0.5)
                            : AppColors.cream.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _service.hasGeminiApiKey
                              ? AppColors.positive.withOpacity(0.4)
                              : AppColors.gold.withOpacity(0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _service.hasGeminiApiKey ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                            size: 18,
                            color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.gold,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _service.hasGeminiApiKey
                                  ? 'Đã kết nối Gemini 1.5 Flash. Trợ lý ghi nhớ toàn bộ ngữ cảnh các câu hỏi trước và giải bài tập tự nhiên.'
                                  : 'Đang ở Chế độ Cục Bộ (Quy tắc định sẵn). Nhập API Key bên dưới để mở khóa toàn bộ trí tuệ Gemini.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Label & Input
                    Text(
                      'Google Gemini API Key:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: apiKeyController,
                      obscureText: isObscured,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontFamily: 'monospace',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Dán mã AIzaSy... vào đây',
                        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12),
                        filled: true,
                        fillColor: AppColors.canvas,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColors.mossAccent, width: 1.5),
                        ),
                        suffixIcon: PressEffect(
                          child: IconButton(
                            icon: Icon(
                              isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () {
                              setModalState(() {
                                isObscured = !isObscured;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Helper Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.canvas,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb_outline_rounded, size: 16, color: AppColors.textMuted),
                              const SizedBox(width: 6),
                              Text(
                                'Cách lấy Gemini API Key hoàn toàn MIỄN PHÍ:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '1. Truy cập: aistudio.google.com/app/apikey\n2. Đăng nhập tài khoản Google của bạn\n3. Bấm "Create API Key" và copy dán vào ô trên\n(Google cấp miễn phí 15 yêu cầu/phút, không cần thẻ tín dụng).',
                            style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.45),
                          ),
                          const SizedBox(height: 8),
                          PressEffect(
                            child: InkWell(
                              onTap: () {
                                Clipboard.setData(const ClipboardData(text: 'https://aistudio.google.com/app/apikey'));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã sao chép link: https://aistudio.google.com/app/apikey'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.copy_rounded, size: 13, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Copy link Google AI Studio',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.mossAccent,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (testStatusMessage != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (testSuccess ?? false)
                              ? AppColors.mossDeep
                              : const Color(0xFFFBEAEA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              (testSuccess ?? false) ? Icons.check_circle : Icons.error_outline,
                              size: 16,
                              color: (testSuccess ?? false) ? AppColors.positive : AppColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                testStatusMessage!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: (testSuccess ?? false) ? AppColors.positive : AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              if (_service.hasGeminiApiKey)
                PressEffect(
                  child: TextButton(
                    onPressed: () async {
                      await _service.setApiKey(null);
                      Navigator.pop(ctx);
                      setState(() {});
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã xóa API Key. EduBot trở về chế độ Cục Bộ.')),
                        );
                      }
                    },
                    child: Text('Xóa Key', style: TextStyle(color: AppColors.danger)),
                  ),
                ),
              PressEffect(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Đóng', style: TextStyle(color: AppColors.textMuted)),
                ),
              ),
              PressEffect(
                child: ElevatedButton.icon(
                  onPressed: isTesting
                      ? null
                      : () async {
                          final key = apiKeyController.text.trim();
                          if (key.isEmpty) {
                            await _service.setApiKey(null);
                            Navigator.pop(ctx);
                            setState(() {});
                            return;
                          }

                          setModalState(() {
                            isTesting = true;
                            testStatusMessage = 'Đang kiểm tra kết nối với Google Gemini...';
                            testSuccess = null;
                          });

                          try {
                            await _service.setApiKey(key);
                            // Thử nghiệm gọi 1 câu kiểm tra
                            await _service.askEduBot('Xin chào 1+1 bằng mấy?');
                            setModalState(() {
                              isTesting = false;
                              testSuccess = true;
                              testStatusMessage = 'Kết nối thành công. Đã kích hoạt Gemini Flash & Bộ nhớ ngữ cảnh.';
                            });
                            await Future.delayed(const Duration(milliseconds: 600));
                            if (ctx.mounted) Navigator.pop(ctx);
                            setState(() {});
                          } catch (e) {
                            setModalState(() {
                              isTesting = false;
                              testSuccess = false;
                              testStatusMessage = 'Lỗi kết nối: ${e.toString().replaceAll("Exception: ", "")}';
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: isTesting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check, size: 16, color: Colors.white),
                  label: Text(
                    isTesting ? 'Đang thử nghiệm...' : 'Lưu & kích hoạt',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSafetyPolicyModal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.mossAccent)),
        title: Row(
          children: [
            Icon(Icons.security_rounded, color: AppColors.textMuted, size: 24),
            SizedBox(width: 10),
            Text('Chính sách khiên an toàn giáo dục', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EduBot AI được huấn luyện theo tiêu chuẩn giáo dục học đường chuẩn mực. Hệ thống áp dụng 4 tầng kiểm duyệt nội dung tự động:',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
            SizedBox(height: 12),
            _PolicyBullet(
              icon: Icons.gavel_rounded,
              color: Color(0xFFC9234A),
              title: 'Nghiêm cấm Chính trị',
              desc: 'Không bàn luận đảng phái, bầu cử, thể chế, chiến tranh, lãnh đạo quốc gia hay xung đột quốc tế.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.temple_buddhist_rounded,
              color: Color(0xFF8F5B06),
              title: 'Nghiêm cấm Tôn giáo',
              desc: 'Không truyền bá giáo lý tôn giáo, mê tín dị đoan, bói toán hay tranh luận tín ngưỡng.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.person_off_rounded,
              color: Color(0xFF7B7266),
              title: 'Nghiêm cấm Giới tính & 18+',
              desc: 'Không chứa nội dung tình dục, khiêu dâm, quấy rối, phân biệt đối xử hoặc định kiến giới.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.warning_amber_rounded,
              color: Color(0xFF7B7266),
              title: 'Nghiêm cấm Tiêu cực xã hội',
              desc: 'Không hỗ trợ cờ bạc, ma túy, bạo lực, gian lận học đường hay tin đồn giật gân.',
            ),
            SizedBox(height: 12),
            Text(
              'Chỉ phục vụ: Kiến thức môn học, ôn thi THPTQG, giải bài tập và tư vấn tuyển sinh đại học.',
              style: TextStyle(color: AppColors.mossAccent, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          PressEffect(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary, foregroundColor: Colors.white),
              child: const Text('Đã hiểu', style: TextStyle(fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // 1. TOP HEADER
          _buildHeader(context),

          // 2. SAFETY STATUS BAR BANNER
          _buildSafetyBanner(),

          // 3. CHAT MESSAGE STREAM
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount: _service.conversationHistory.length,
              itemBuilder: (context, index) {
                final msg = _service.conversationHistory[index];
                return _buildMessageItem(msg);
              },
            ),
          ),

          // 4. TYPING INDICATOR (IF LOADING)
          if (_isLoading) _buildTypingIndicator(),

          // 5. QUICK SUGGESTION PILLS
          _buildQuickSuggestions(),

          // 6. BOTTOM INPUT BAR
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'EduBot · Trợ lý học tập',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.positive.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.positive.withOpacity(0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, size: 10, color: AppColors.positive),
                          SizedBox(width: 4),
                          Text(
                            'Chỉ giáo dục',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.positive,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    PressEffect(
                      child: InkWell(
                        onTap: _showApiKeyConfigModal,
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _service.hasGeminiApiKey
                                ? AppColors.mossDeep
                                : AppColors.cardHover,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _service.hasGeminiApiKey
                                  ? AppColors.positive
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _service.hasGeminiApiKey ? Icons.bolt_rounded : Icons.offline_bolt_outlined,
                                size: 11,
                                color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _service.hasGeminiApiKey ? 'Gemini Flash' : 'Cục bộ',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _service.hasGeminiApiKey
                      ? 'Trí tuệ Gemini 1.5 Flash • Ghi nhớ toàn bộ ngữ cảnh đa lượt • Giải bài tập tự nhiên'
                      : 'Giải bài tập • Phương pháp ôn thi • Mở cài đặt để kích hoạt Gemini',
                  style: TextStyle(
                    fontSize: 11,
                    color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.textMuted,
                    fontWeight: _service.hasGeminiApiKey ? FontWeight.w500 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PressEffect(
            child: IconButton(
              onPressed: _showApiKeyConfigModal,
              icon: Icon(
                _service.hasGeminiApiKey ? Icons.smart_toy_rounded : Icons.key_rounded,
                color: _service.hasGeminiApiKey ? AppColors.positive : AppColors.gold,
                size: 20,
              ),
              tooltip: _service.hasGeminiApiKey
                  ? 'Gemini AI: Đang hoạt động (Bấm để xem/đổi API Key)'
                  : 'Cài đặt Gemini API Key (để nhớ ngữ cảnh đa lượt)',
            ),
          ),
          PressEffect(
            child: IconButton(
              onPressed: _showSafetyPolicyModal,
              icon: Icon(Icons.shield_outlined, color: AppColors.textMuted, size: 20),
              tooltip: 'Xem quy chuẩn an toàn',
            ),
          ),
          PressEffect(
            child: IconButton(
              onPressed: _clearChatHistory,
              icon: Icon(Icons.refresh_rounded, color: AppColors.textMuted, size: 20),
              tooltip: 'Làm mới cuộc trò chuyện',
            ),
          ),
          if (widget.isStandaloneDialog)
            PressEffect(
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                tooltip: 'Đóng',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSafetyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.mossDeep.withOpacity(0.4),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_rounded, color: AppColors.positive, size: 15),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Khiên An Toàn Giáo Dục: Tự động từ chối chủ đề chính trị, tôn giáo, giới tính & tiêu cực xã hội.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage msg) {
    final isUser = msg.sender == MessageSender.user;
    final isWarning = msg.isSafetyRefusal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isWarning ? const Color(0xFFC9234A).withOpacity(0.15) : AppColors.mossDeep,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isWarning ? const Color(0xFFC9234A) : AppColors.mossAccent.withOpacity(0.4),
                ),
              ),
              child: Icon(
                isWarning ? Icons.shield_rounded : Icons.school_rounded,
                color: isWarning ? const Color(0xFFC9234A) : AppColors.mossAccent,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.mossPrimary
                    : isWarning
                        ? AppColors.danger.withOpacity(0.08)
                        : AppColors.card,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: isUser
                      ? AppColors.mossAccent.withOpacity(0.3)
                      : isWarning
                          ? const Color(0xFFC9234A)
                          : AppColors.border,
                  width: isWarning ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWarning) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC9234A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Cảnh báo bảo mật học đường',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  SelectableText.rich(
                    TextSpan(children: messageSpans(msg.text)),
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isUser
                          ? Colors.white
                          : isWarning
                              ? const Color(0xFFC9234A)
                              : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 10,
                          color: isUser ? Colors.white70 : AppColors.textMuted,
                        ),
                      ),
                      if (!isUser) ...[
                        const SizedBox(width: 8),
                        PressEffect(
                          child: InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: msg.text));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Đã sao chép phản hồi vào bộ nhớ tạm'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            child: Icon(Icons.copy_rounded, size: 12, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mossAccent,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person_rounded, color: AppColors.background, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.mossDeep,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.school_rounded, color: AppColors.textMuted, size: 14),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.mossAccent),
                ),
                SizedBox(width: 10),
                Text(
                  'EduBot đang phân tích kiến thức sư phạm & kiểm tra an toàn...',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _quickPrompts.length,
        itemBuilder: (context, index) {
          final p = _quickPrompts[index];
          final isTest = p['isTest'] as bool;

          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: PressEffect(
              child: ActionChip(
                onPressed: () => _sendMessage(p['query'] as String),
                backgroundColor: isTest ? AppColors.danger.withOpacity(0.08) : AppColors.canvas,
                side: BorderSide(
                  color: isTest ? const Color(0xFFC9234A).withOpacity(0.7) : AppColors.border,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                label: Text(
                  p['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isTest ? const Color(0xFFC9234A) : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _inputController,
                    focusNode: _inputFocusNode,
                    onSubmitted: (_) => _sendMessage(),
                    style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                    maxLines: 2,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: 'Đặt câu hỏi về bài tập, ôn thi, công thức (Toán, Lý, Hóa, Văn, Anh)...',
                      hintStyle: TextStyle(fontSize: 13, color: AppColors.textMuted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: PressEffect(
                  child: IconButton(
                    onPressed: _isLoading ? null : () => _sendMessage(),
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    tooltip: 'Gửi câu hỏi',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'EduBot AI tuân thủ nghiêm ngặt chuẩn mực giáo dục. Nghiêm cấm chính trị, tôn giáo, giới tính & các vấn đề xã hội.',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PolicyBullet extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String desc;

  const _PolicyBullet({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: TextStyle(fontWeight: FontWeight.w600, color: color),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
