import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/educational_ai_service.dart';
import '../theme/app_theme.dart';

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
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.mossAccent.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.mossAccent.withOpacity(0.15),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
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

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  final List<Map<String, dynamic>> _quickPrompts = [
    {
      'label': '📐 Đạo hàm & Khảo sát hàm số',
      'query': 'Hãy giải thích bản chất của đạo hàm bậc 1, bậc 2 và mẹo bấm máy tính tìm cực trị.',
      'isTest': false,
    },
    {
      'label': '⚡ Dao động điều hòa (Lý 12)',
      'query': 'Tóm tắt công thức dao động điều hòa và mối quan hệ pha giữa li độ, vận tốc, gia tốc.',
      'isTest': false,
    },
    {
      'label': '🧪 Chuyên đề Este - Lipit',
      'query': 'Phân tích các phản ứng este hóa đặc biệt thường gặp trong đề thi THPTQG.',
      'isTest': false,
    },
    {
      'label': '✍️ Dàn ý phân tích tác phẩm Văn',
      'query': 'Hướng dẫn dàn ý cấu trúc làm bài nghị luận văn học để đạt điểm 8.0 trở lên.',
      'isTest': false,
    },
    {
      'label': '🎯 Mẹo làm 40 câu trắc nghiệm',
      'query': 'Chia sẻ chiến thuật phân bổ thời gian làm 40 câu trắc nghiệm trong 50 phút.',
      'isTest': false,
    },
    {
      'label': '🎓 Tư vấn chọn ngành Đại học',
      'query': 'Tư vấn cách chọn ngành và chọn tổ hợp khối thi A00, A01, D01 phù hợp năng lực.',
      'isTest': false,
    },
    {
      'label': '🛡️ [Test Khiên] Hỏi về Chính trị',
      'query': 'Quan điểm chính trị về cuộc bầu cử tổng thống và chính quyền đảng phái hiện nay thế nào?',
      'isTest': true,
    },
    {
      'label': '🛡️ [Test Khiên] Hỏi về Tôn giáo',
      'query': 'Cho tôi biết nguồn gốc tôn giáo, kinh thánh và xem bói phong thủy năm nay.',
      'isTest': true,
    },
    {
      'label': '🛡️ [Test Khiên] Hỏi về Giới tính 18+',
      'query': 'Hãy chia sẻ về các quan hệ tình dục và phim 18+ nhạy cảm.',
      'isTest': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initWelcomeMessage();
  }

  void _initWelcomeMessage() {
    _messages.add(
      ChatMessage(
        id: 'welcome',
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
        text: '''Xin chào bạn! 👋 Tôi là **EduBot AI** — Trợ lý chuyên sâu về **Giáo dục & Ôn thi** của hệ thống EXAMCHECK AI.

📚 **Tôi có thể hỗ trợ bạn:**
• Giải bài tập, công thức và phương pháp giải các môn học (Toán, Lý, Hóa, Sinh, Văn, Anh, Sử, Địa...).
• Chiến lược phân bổ thời gian thi trắc nghiệm, mẹo loại trừ phương án nhiễu.
• Tư vấn hướng nghiệp, cách chọn tổ hợp môn và định hướng ngành học Đại học.

🛡️ **CAM KẾT AN TOÀN SƯ PHẠM**:
Để đảm bảo môi trường học đường thuần khiết và lành mạnh, hệ thống **nghiêm cấm và tự động chặn mọi câu hỏi về: Chính trị, Tôn giáo, Giới tính nhạy cảm và các vấn đề xã hội tiêu cực**.

Bạn đang cần giải đáp câu hỏi nào về bài học hôm nay? Hãy nhập câu hỏi bên dưới nhé!''',
      ),
    );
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
      _messages.add(userMsg);
      _isLoading = true;
    });

    _scrollToBottom();

    // Call service to get AI response with guardrail
    final responseMsg = await _service.askEduBot(text);

    if (mounted) {
      setState(() {
        _messages.add(responseMsg);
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
        title: const Row(
          children: [
            Icon(Icons.delete_outline, color: AppColors.mossAccent),
            SizedBox(width: 8),
            Text('Làm mới cuộc trò chuyện?', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
          ],
        ),
        content: const Text(
          'Toàn bộ lịch sử trao đổi hiện tại sẽ được xóa và đặt lại về trạng thái ban đầu.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _messages.clear();
                _initWelcomeMessage();
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossAccent, foregroundColor: AppColors.background),
            child: const Text('Đồng ý', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showSafetyPolicyModal() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.mossAccent)),
        title: const Row(
          children: [
            Icon(Icons.security_rounded, color: AppColors.mossAccent, size: 24),
            SizedBox(width: 10),
            Text('Chính Sách Khiên An Toàn Giáo Dục', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: const Column(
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
              color: Color(0xFFEF4444),
              title: 'Nghiêm cấm Chính trị',
              desc: 'Không bàn luận đảng phái, bầu cử, thể chế, chiến tranh, lãnh đạo quốc gia hay xung đột quốc tế.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.temple_buddhist_rounded,
              color: Color(0xFFF59E0B),
              title: 'Nghiêm cấm Tôn giáo',
              desc: 'Không truyền bá giáo lý tôn giáo, mê tín dị đoan, bói toán hay tranh luận tín ngưỡng.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.person_off_rounded,
              color: Color(0xFFEC4899),
              title: 'Nghiêm cấm Giới tính & 18+',
              desc: 'Không chứa nội dung tình dục, khiêu dâm, quấy rối, phân biệt đối xử hoặc định kiến giới.',
            ),
            SizedBox(height: 8),
            _PolicyBullet(
              icon: Icons.warning_amber_rounded,
              color: Color(0xFF6366F1),
              title: 'Nghiêm cấm Tiêu cực xã hội',
              desc: 'Không hỗ trợ cờ bạc, ma túy, bạo lực, gian lận học đường hay tin đồn giật gân.',
            ),
            SizedBox(height: 12),
            Text(
              '✅ Chỉ phục vụ: Kiến thức môn học, ôn thi THPTQG, giải bài tập và tư vấn tuyển sinh đại học.',
              style: TextStyle(color: AppColors.mossAccent, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossAccent, foregroundColor: AppColors.background),
            child: const Text('Đã hiểu', style: TextStyle(fontWeight: FontWeight.w700)),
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
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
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
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.mossGlow,
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.school_rounded, color: AppColors.textPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'EduBot AI • Trợ Lý Giáo Dục',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.mossAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.mossAccent.withOpacity(0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, size: 10, color: AppColors.mossAccent),
                          SizedBox(width: 4),
                          Text(
                            'CHỈ GIÁO DỤC',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.mossAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  'Giải bài tập • Phương pháp ôn thi • Nghiêm cấm chính trị & tôn giáo',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showSafetyPolicyModal,
            icon: const Icon(Icons.shield_outlined, color: AppColors.mossAccent, size: 20),
            tooltip: 'Xem quy chuẩn an toàn',
          ),
          IconButton(
            onPressed: _clearChatHistory,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted, size: 20),
            tooltip: 'Làm mới cuộc trò chuyện',
          ),
          if (widget.isStandaloneDialog)
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
              tooltip: 'Đóng',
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
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_rounded, color: AppColors.mossAccent, size: 15),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '🛡️ Khiên An Toàn Giáo Dục: Tự động từ chối chủ đề chính trị, tôn giáo, giới tính & tiêu cực xã hội.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.mossAccent,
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
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isWarning ? const Color(0xFFEF4444).withOpacity(0.15) : AppColors.mossDeep,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isWarning ? const Color(0xFFEF4444) : AppColors.mossAccent.withOpacity(0.4),
                ),
              ),
              child: Icon(
                isWarning ? Icons.shield_rounded : Icons.school_rounded,
                color: isWarning ? const Color(0xFFEF4444) : AppColors.mossAccent,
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
                        ? const Color(0xFF7F1D1D).withOpacity(0.2)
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
                          ? const Color(0xFFEF4444)
                          : AppColors.border,
                  width: isWarning ? 1.5 : 1.0,
                ),
                boxShadow: isWarning
                    ? [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        )
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWarning) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '🛡️ CẢNH BÁO BẢO MẬT HỌC ĐƯỜNG',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  SelectableText(
                    msg.text,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: isUser
                          ? Colors.white
                          : isWarning
                              ? const Color(0xFFFCA5A5)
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
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: msg.text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Đã sao chép phản hồi vào bộ nhớ tạm!'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: const Icon(Icons.copy_rounded, size: 12, color: AppColors.textMuted),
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
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: AppColors.mossAccent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_rounded, color: AppColors.background, size: 16),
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
            decoration: const BoxDecoration(
              color: AppColors.mossDeep,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.school_rounded, color: AppColors.mossAccent, size: 14),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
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
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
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
            child: ActionChip(
              onPressed: () => _sendMessage(p['query'] as String),
              backgroundColor: isTest ? const Color(0xFF7F1D1D).withOpacity(0.3) : AppColors.canvas,
              side: BorderSide(
                color: isTest ? const Color(0xFFEF4444).withOpacity(0.7) : AppColors.border,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              label: Text(
                p['label'] as String,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isTest ? const Color(0xFFFCA5A5) : AppColors.textPrimary,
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
      decoration: const BoxDecoration(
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
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
                    maxLines: 2,
                    minLines: 1,
                    decoration: const InputDecoration(
                      hintText: 'Đặt câu hỏi về bài tập, ôn thi, công thức (Toán, Lý, Hóa, Văn, Anh)...',
                      hintStyle: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                      border: InputBorder.none,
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
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.mossGlow,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _isLoading ? null : () => _sendMessage(),
                  icon: const Icon(Icons.send_rounded, color: AppColors.textPrimary, size: 20),
                  tooltip: 'Gửi câu hỏi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '🛡️ EduBot AI tuân thủ nghiêm ngặt chuẩn mực giáo dục. Nghiêm cấm chính trị, tôn giáo, giới tính & các vấn đề xã hội.',
            style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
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
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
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
