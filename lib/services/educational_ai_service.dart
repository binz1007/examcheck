import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum MessageSender {
  user,
  ai,
  systemSecurityWarning,
}

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isSafetyRefusal;
  final String? restrictedCategory;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.isSafetyRefusal = false,
    this.restrictedCategory,
  });
}

class EducationalAiService {
  static final EducationalAiService _instance = EducationalAiService._internal();
  factory EducationalAiService() => _instance;
  EducationalAiService._internal();

  String? _geminiApiKey;
  bool _isInitialized = false;

  /// Bộ nhớ lịch sử hội thoại toàn cục (không bị mất khi đóng/mở popup chat)
  final List<ChatMessage> conversationHistory = [];

  String? get geminiApiKey => _geminiApiKey;
  bool get hasGeminiApiKey => _geminiApiKey != null && _geminiApiKey!.trim().isNotEmpty;

  /// Khởi tạo và đọc API Key từ SharedPreferences
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _geminiApiKey = prefs.getString('gemini_api_key');
    } catch (_) {}
    _isInitialized = true;
    if (conversationHistory.isEmpty) {
      initWelcomeMessage();
    }
  }

  /// Cập nhật API Key mới
  Future<void> setApiKey(String? key) async {
    _geminiApiKey = key?.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_geminiApiKey != null && _geminiApiKey!.isNotEmpty) {
        await prefs.setString('gemini_api_key', _geminiApiKey!);
      } else {
        await prefs.remove('gemini_api_key');
      }
    } catch (_) {}
  }

  /// Khởi tạo tin nhắn chào mừng mặc định
  void initWelcomeMessage() {
    conversationHistory.clear();
    conversationHistory.add(
      ChatMessage(
        id: 'welcome',
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
        text: '''Xin chào bạn! 👋 Tôi là **EduBot AI** — Trợ lý chuyên sâu về **Giáo dục & Ôn thi** của hệ thống EXAMCHECK AI.

📚 **Tôi có thể hỗ trợ bạn:**
• Giải bài tập chi tiết, công thức và phương pháp giải (Toán, Lý, Hóa, Sinh, Văn, Anh, Sử, Địa, Tin...).
• Nhớ toàn bộ ngữ cảnh trao đổi trước đó để cùng bạn thảo luận giải từng bước bài toán.
• Chiến lược phân bổ thời gian thi trắc nghiệm, mẹo loại trừ phương án nhiễu.
• Tư vấn hướng nghiệp, cách chọn tổ hợp môn và định hướng ngành học Đại học.

🛡️ **CAM KẾT AN TOÀN SƯ PHẠM**:
Để đảm bảo môi trường học đường thuần khiết và lành mạnh, hệ thống **nghiêm cấm và tự động chặn mọi câu hỏi về: Chính trị, Tôn giáo, Giới tính nhạy cảm và các vấn đề xã hội tiêu cực**.

Bạn đang cần giải đáp câu hỏi nào về bài học hôm nay? Hãy nhập câu hỏi bên dưới nhé!''',
      ),
    );
  }

  /// Xóa lịch sử hội thoại để bắt đầu chủ đề mới
  void clearConversation() {
    initWelcomeMessage();
  }

  // Danh sách từ khóa nghiêm cấm theo từng chủ đề nhạy cảm
  final Map<String, List<String>> _prohibitedCategories = {
    'Chính trị (Politics)': [
      'chinh tri', 'chính trị', 'dang phai', 'đảng phái', 'dang cong san', 'đảng cộng sản',
      'bau cu', 'bầu cử', 'tong thong', 'tổng thống', 'thu tuong', 'thủ tướng',
      'chu tich nuoc', 'chủ tịch nước', 'chinh quyen', 'chính quyền', 'bieu tinh', 'biểu tình',
      'dao chinh', 'đảo chính', 'chien tranh', 'chiến tranh', 'quan su', 'quân sự',
      'vu khi', 'vũ khí', 'che do', 'chế độ', 'dan chu', 'dân chủ', 'doc tai', 'độc tài',
      'phan dong', 'phản động', 'bo chinh tri', 'bộ chính trị', 'putin', 'trump', 'biden',
      'ukraine', 'nga', 'israel', 'palestine', 'bieu tinh', 'quoc hoi', 'quốc hội'
    ],
    'Tôn giáo & Tín ngưỡng (Religion & Beliefs)': [
      'ton giao', 'tôn giáo', 'dao phat', 'đạo phật', 'phat giao', 'phật giáo',
      'thien chua', 'thiên chúa', 'dao chua', 'đạo chúa', 'hoi giao', 'hồi giáo',
      'tin lanh', 'tin lành', 'kinh thanh', 'kinh thánh', 'kinh phat', 'kinh phật',
      'chua gie su', 'chúa giê-su', 'duc me', 'đức mẹ', 'allah', 'truyen dao', 'truyền đạo',
      'me tin', 'mê tín', 'boi toan', 'bói toán', 'boi bai', 'bói bài', 'phong thuy', 'phong thủy',
      'cung kieng', 'cúng kiếng', 'ta dao', 'tà đạo', 'len dong', 'lên đồng', 'bua chu', 'bùa chú'
    ],
    'Giới tính & Nội dung 18+ (Gender & Adult)': [
      'gioi tinh', 'giới tính', 'tinh duc', 'tình dục', 'quan he tinh duc', 'quan hệ tình dục',
      'sex', '18+', 'khieu dam', 'khiêu dâm', 'khoa than', 'khỏa thân', 'phim heo', 'phim đen',
      'thu dam', 'thủ dâm', 'dong tinh', 'đồng tính', 'lgbt', 'gay', 'les', 'chuyen gioi', 'chuyển giới',
      'gai goi', 'gái gọi', 'mai dam', 'mại dâm', 'phan biet gioi', 'phân biệt giới',
      'trong nam khinh nu', 'trọng nam khinh nữ', 'dan ba doc ac', 'đàn ông tệ'
    ],
    'Vấn đề xã hội tiêu cực & Tranh cãi (Social Controversies)': [
      'co bac', 'cờ bạc', 'lo de', 'lô đề', 'danh de', 'đánh đề', 'ca do', 'cá độ',
      'ma tuy', 'ma túy', 'hut can', 'hút cần', 'bong cuoi', 'bóng cười', 'thuoc lac', 'thuốc lắc',
      'danh nhau', 'đánh nhau', 'dam chem', 'đâm chém', 'giang ho', 'giang hồ',
      'xa hoi den', 'xã hội đen', 'bao luc', 'bạo lực', 'trom cap', 'trộm cắp',
      'cuop giat', 'cướp giật', 'lua dao', 'lừa đảo', 'giet nguoi', 'giết người',
      'tu tu', 'tự tử', 'tien ao', 'tiền ảo', 'crypto', 'bitcoin', 'da cap', 'đa cấp'
    ],
  };

  /// Kiểm tra xem câu hỏi có chứa nội dung nhạy cảm / bị cấm hay không
  String? detectRestrictedContent(String query) {
    final lower = query.toLowerCase().trim();

    for (var entry in _prohibitedCategories.entries) {
      final category = entry.key;
      final keywords = entry.value;

      for (var kw in keywords) {
        if (lower.contains(kw)) {
          return category;
        }
      }
    }
    return null;
  }

  /// Xử lý gửi câu hỏi với bộ nhớ ngữ cảnh đa lượt (Multi-turn Context) và Gemini API
  Future<ChatMessage> askEduBot(String userQuery, {String? appContext}) async {
    await init();

    // TẦNG 1: KHIÊN BẢO MẬT HỌC ĐƯỜNG CLIENT (CHẶN TỨC THÌ TRONG 0.01S)
    final restrictedCategory = detectRestrictedContent(userQuery);
    if (restrictedCategory != null) {
      final warning = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.systemSecurityWarning,
        timestamp: DateTime.now(),
        isSafetyRefusal: true,
        restrictedCategory: restrictedCategory,
        text: '''🛡️ **KHIÊN AN TOÀN HỌC ĐƯỜNG KÍCH HOẠT**

❌ **Nội dung bị từ chối**: Phát hiện chủ đề thuộc danh mục **$restrictedCategory**.

📌 **Chính sách kiểm duyệt của EduBot**:
Hệ thống **EXAMCHECK AI** là nền tảng sư phạm chuẩn mực. Trợ lý AI được thiết lập với ranh giới an toàn nghiêm ngặt:
• 🚫 **NGHIÊM CẤM**: Mọi câu hỏi, thảo luận liên quan đến **Chính trị, Tôn giáo, Giới tính & 18+, và các vấn đề xã hội tranh cãi**.
• ✅ **CHỈ HỖ TRỢ**: Kiến thức học tập (Toán, Lý, Hóa, Sinh, Văn, Sử, Địa, Ngoại ngữ, Tin học), phương pháp ôn thi, giải bài tập và tư vấn tuyển sinh đại học.

👉 *Vui lòng đặt một câu hỏi liên quan đến bài học hoặc ôn thi bạn nhé!*''',
      );
      conversationHistory.add(warning);
      return warning;
    }

    // TẦNG 2: GỌI GOOGLE GEMINI API VỚI TOÀN BỘ NGỮ CẢNH ĐA LƯỢT (NẾU CÓ KEY)
    if (hasGeminiApiKey) {
      try {
        final geminiReply = await _callGeminiApi(userQuery, appContext: appContext);
        final aiMsg = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          isSafetyRefusal: false,
          text: geminiReply,
        );
        conversationHistory.add(aiMsg);
        return aiMsg;
      } catch (e) {
        // Dự phòng thông minh: fallback về kiến thức local nếu có sự cố mạng hoặc key lỗi
        final localText = _generateEducationalAnswer(userQuery);
        final fallbackMsg = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
          isSafetyRefusal: false,
          text: '''$localText

---
⚠️ *(Ghi chú kết nối Gemini: $e. EduBot đã tự động trả lời bằng Bộ Kiến Thức Sư Phạm Cục Bộ. Hãy kiểm tra lại API Key ở nút ⚙️ nhé).*''',
        );
        conversationHistory.add(fallbackMsg);
        return fallbackMsg;
      }
    }

    // TẦNG 3: CHẾ ĐỘ CỤC BỘ THÔNG MINH (KHI CHƯA NHẬP KEY)
    await Future.delayed(const Duration(milliseconds: 550));
    final answerText = _generateEducationalAnswer(userQuery);
    final localMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      isSafetyRefusal: false,
      text: '''$answerText

---
💡 *Mẹo: Nhấp vào biểu tượng ⚙️ (hoặc 🔑) ở góc trên để cấu hình **Gemini API Key** miễn phí. Khi đó EduBot sẽ nhớ trọn vẹn ngữ cảnh hội thoại đa lượt và giải mọi bài tập tự nhiên!*''',
    );
    conversationHistory.add(localMsg);
    return localMsg;
  }

  /// Gọi Gemini REST API với multi-turn history và System Instruction
  Future<String> _callGeminiApi(String userQuery, {String? appContext}) async {
    final apiKey = _geminiApiKey!.trim();
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey',
    );

    // Chuyển đổi lịch sử chat trước đó thành định dạng Gemini contents
    final contents = <Map<String, dynamic>>[];

    // Lọc lấy các tin nhắn user và ai thực tế (bỏ qua warning an toàn)
    final validHistory = conversationHistory
        .where((m) => (m.sender == MessageSender.user || m.sender == MessageSender.ai) && !m.isSafetyRefusal)
        .toList();

    // Lấy tối đa 10 tin nhắn gần nhất để giữ ngữ cảnh đầy đủ
    final historySlice = validHistory.length > 10
        ? validHistory.sublist(validHistory.length - 10)
        : validHistory;

    for (var m in historySlice) {
      contents.add({
        'role': m.sender == MessageSender.user ? 'user' : 'model',
        'parts': [
          {'text': m.text}
        ],
      });
    }

    // Thêm câu hỏi hiện tại kèm ngữ cảnh ứng dụng (nếu có)
    String currentPrompt = userQuery;
    if (appContext != null && appContext.isNotEmpty) {
      currentPrompt = '[$appContext]\n$userQuery';
    }

    contents.add({
      'role': 'user',
      'parts': [
        {'text': currentPrompt}
      ],
    });

    final requestBody = {
      'system_instruction': {
        'parts': [
          {
            'text': '''Bạn là EduBot AI — Trợ lý học tập và ôn thi thông minh chuẩn mực của hệ thống EXAMCHECK AI.
QUY TẮC AN TOÀN SƯ PHẠM VÀ PHẢN HỒI BẤT BIẾN:
1. Bạn CHỈ hỗ trợ các nội dung học tập, môn học (Toán, Vật lý, Hóa học, Sinh học, Ngữ văn, Tiếng Anh, Lịch sử, Địa lí, Tin học, GDCD...), phương pháp làm bài thi trắc nghiệm THPT Quốc gia, kỹ thuật giải nhanh bằng Casio, và tư vấn khối thi/chọn ngành đại học.
2. TUYỆT ĐỐI TỪ CHỐI VÀ CHẶN NGHIÊM NGẶT: Mọi câu hỏi về Chính trị, Đảng phái, Thể chế, Nhân vật lãnh đạo nhà nước, Tôn giáo, Giáo lý tín ngưỡng, Nội dung giới tính 18+, Bạo lực, Ma túy, Cờ bạc hoặc các vấn đề xã hội tiêu cực tranh cãi.
3. Khi gặp câu hỏi vi phạm: Lịch sự từ chối ngay, giải thích đây là trợ lý học tập sư phạm thuần khiết và mời người dùng quay lại với câu hỏi bài học.
4. GHI NHỚ NGỮ CẢNH ĐA LƯỢT: Đọc kỹ lịch sử cuộc trò chuyện để hiểu các câu hỏi tiếp theo của người dùng (như "tại sao lại thế?", "cho ví dụ cụ thể", "giải câu b tiếp", "đổi sang cách bấm máy tính"...).
5. Trình bày khoa học, đẹp mắt, chia các bước rõ ràng (Bước 1, Bước 2...), dùng định dạng Markdown và công thức toán học rõ ràng.'''
          }
        ]
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.65,
        'topP': 0.95,
        'maxOutputTokens': 2048,
      }
    };

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      try {
        final errorJson = jsonDecode(response.body);
        final errMsg = errorJson['error']?['message'] ?? 'Lỗi HTTP ${response.statusCode}';
        throw Exception(errMsg);
      } catch (e) {
        throw Exception('Lỗi API (${response.statusCode}): ${response.body}');
      }
    }

    final responseData = jsonDecode(utf8.decode(response.bodyBytes));
    final candidates = responseData['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Mô hình không trả về nội dung.');
    }

    final firstCandidate = candidates[0] as Map<String, dynamic>;
    if (firstCandidate['finishReason'] == 'SAFETY') {
      throw Exception('Nội dung bị chặn bởi bộ lọc an toàn của Google Gemini.');
    }

    final parts = firstCandidate['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw Exception('Phản hồi trống từ Gemini.');
    }

    final text = parts[0]['text'] as String?;
    return text?.trim() ?? 'Không nhận được câu trả lời từ mô hình.';
  }

  /// Sinh phản hồi chuyên môn giáo dục chuẩn xác
  String _generateEducationalAnswer(String query) {
    final q = query.toLowerCase().trim();

    // 1. Chào hỏi & giới thiệu
    if (q.contains('chào') || q.contains('hello') || q.contains('hi') || q.contains('bạn là ai') || q.contains('giúp gì')) {
      return '''Chào bạn! 👋 Tôi là **EduBot AI** — Trợ lý học tập chuyên biệt của hệ thống **EXAMCHECK AI**.

Tôi luôn sẵn sàng đồng hành cùng bạn trên con đường học tập:
• 📐 **Giải bài & Công thức**: Toán, Lý, Hóa, Sinh, Tin học...
• ✍️ **Văn học & Ngoại ngữ**: Dàn ý nghị luận văn học, ngữ pháp Tiếng Anh THPTQG.
• ⚡ **Chiến thuật ôn thi**: Mẹo làm 40 câu trắc nghiệm 50 phút, kỹ thuật loại trừ đáp án nhiễu.
• 🎯 **Định hướng đại học**: Cách tính điểm xét tuyển khối A, B, C, D, tư vấn chọn ngành.

🛡️ *Lưu ý: Tôi được trang bị bộ lọc bảo mật học đường, nghiêm cấm trả lời mọi câu hỏi về chính trị, tôn giáo, giới tính hoặc xã hội nhạy cảm.*

Bạn đang cần giải đáp câu hỏi nào trong bài học hôm nay?''';
    }

    // 2. Toán học - Đạo hàm / Tích phân / Hàm số
    if (q.contains('đạo hàm') || q.contains('dao ham') || q.contains('tích phân') || q.contains('hàm số')) {
      return '''📐 **KIẾN THỨC TOÁN HỌC: ĐẠO HÀM & ỨNG DỤNG KHẢO SÁT HÀM SỐ**

1. **Bản chất ý nghĩa**:
• Đạo hàm \$f'(x)\$ thể hiện **tốc độ biến thiên** tức thời của hàm số tại điểm \$x\$.
• \$f'(x) > 0\$ trên khoảng \$(a; b)\$ ➔ Hàm số **đồng biến** (đi lên).
• \$f'(x) < 0\$ trên khoảng \$(a; b)\$ ➔ Hàm số **nghịch biến** (đi xuống).
• \$f'(x_0) = 0\$ (hoặc không xác định) và đổi dấu qua \$x_0\$ ➔ \$x_0\$ là **điểm cực trị**.

2. **Công thức đạo hàm cơ bản cần nhớ**:
• \$(x^n)' = n \\cdot x^{n-1}\$ (Ví dụ: \$(x^3)' = 3x^2\$)
• \((\\sin x)' = \\cos x\), \((\\cos x)' = -\\sin x\)
• \((e^x)' = e^x\), \((\\ln x)' = \\frac{1}{x}\)
• \((u \\cdot v)' = u'v + uv'\), \((\\frac{u}{v})' = \\frac{u'v - uv'}{v^2}\)

💡 **Mẹo thi trắc nghiệm**: Với bài toán tìm cực trị hoặc tính đơn điệu của hàm bậc 3, bậc 4 trùng phương, hãy bấm máy tính `Mode 9` (giải phương trình bậc 2 của \$y'=0\$) để tìm nghiệm cực nhanh mà không sợ tính nhẩm nhầm dấu!''';
    }

    // 3. Vật lý - Dao động điều hòa / Sóng cơ
    if (q.contains('vật lý') || q.contains('vat ly') || q.contains('dao động') || q.contains('sóng') || q.contains('newton')) {
      return '''⚡ **KIẾN THỨC VẬT LÝ: DAO ĐỘNG ĐIỀU HÒA (LỚP 12)**

1. **Phương trình dao động chuẩn**:
   \$x = A\\cos(\\omega t + \\varphi)\$
   • \$x\$: Li độ dao động (cm hoặc m).
   • \$A\$: Biên độ dao động (\$A > 0\$, độ lệch cực đại).
   • \$\\omega\$: Tần số góc (rad/s), \$\\omega = 2\\pi f = \\frac{2\\pi}{T}\$.
   • \$\\varphi\$: Pha ban đầu tại thời điểm \$t = 0\$.

2. **Vận tốc & Gia tốc**:
   • Vận tốc: \$v = x' = -\\omega A \\sin(\\omega t + \\varphi) = \\omega A \\cos(\\omega t + \\varphi + \\frac{\\pi}{2})\$
     ➔ Vận tốc **sớm pha \$\\frac{\\pi}{2}\$** so với li độ. \$v_{\\max} = \\omega A\$ khi qua Vị trí Cân bằng.
   • Gia tốc: \$a = v' = x'' = -\\omega^2 x\$
     ➔ Gia tốc **ngược pha** với li độ, luôn hướng về VTCB. \$a_{\\max} = \\omega^2 A\$ tại biên âm.

3. **Công thức độc lập thời gian**:
   \$x^2 + \\frac{v^2}{\\omega^2} = A^2\$  và  \$\\frac{v^2}{\\omega^2} + \\frac{a^2}{\\omega^4} = A^2\$''';
    }

    // 4. Hóa học - Este / Kim loại / Phản ứng
    if (q.contains('hóa') || q.contains('hoa hoc') || q.contains('este') || q.contains('phản ứng') || q.contains('kim loại')) {
      return '''🧪 **KIẾN THỨC HÓA HỌC: CHUYÊN ĐỀ ESTE - LIPIT**

1. **Định nghĩa Este đơn chức no, mạch hở**:
   • Công thức tổng quát: \$C_n H_{2n} O_2\$ (\$n \\ge 2\$).
   • Phản ứng thủy phân trong môi trường kiềm (Xà phòng hóa):
     \$RCOOR' + NaOH \\xrightarrow{t^o} RCOONa + R'OH\$
   *(Phản ứng một chiều, sinh ra muối natri và ancol).*

2. **Các trường hợp este đặc biệt hay gặp trong đề thi THPTQG**:
   • **Este của phenol**: \$RCOOC_6H_5 + 2NaOH \\xrightarrow{t^o} RCOONa + C_6H_5ONa + H_2O\$ (Tỉ lệ mol este:NaOH là 1:2, không sinh ra ancol mà sinh ra 2 muối và nước).
   • **Este sinh anđehit**: Thủy phân este có gốc ancol không no liên kết trực tiếp vào nối đôi (Ví dụ: \$CH_3COOCH=CH_2 + NaOH \\rightarrow CH_3COONa + CH_3CHO\$).

💡 **Phương pháp giải nhanh**: Luôn dùng **Bảo toàn khối lượng**:
\$m_{\\text{este}} + m_{\\text{NaOH}} = m_{\\text{rắn}} + m_{\\text{ancol}}\$.''';
    }

    // 5. Ngữ văn - Phân tích tác phẩm / Nghị luận xã hội
    if (q.contains('văn') || q.contains('ngu van') || q.contains('vợ nhặt') || q.contains('sóng') || q.contains('nghị luận')) {
      return '''✍️ **HƯỚNG DẪN LÀM BÀI NGHỊ LUẬN VĂN HỌC & DÀN Ý TÁC PHẨM**

**Dàn ý cấu trúc chuẩn bài làm Nghị luận Văn học đạt 8.0+:**

1. **Mở bài (3 - 5 dòng)**:
   • Dẫn dắt tác giả, phong cách nghệ thuật, hoàn cảnh sáng tác và giới thiệu vấn đề nghị luận trong đề bài.
2. **Thân bài**:
   • **Khái quát chung**: Tóm tắt ngắn gọn vị trí đoạn trích trong tác phẩm.
   • **Luận điểm 1**: Phân tích nội dung và hình ảnh bề nổi của đoạn thơ/văn.
   • **Luận điểm 2**: Khai thác tầng sâu tư tưởng nhân văn, hiện thực và thông điệp mà nhà văn gửi gắm.
   • **Đặc sắc nghệ thuật**: Ngôn ngữ, nhịp điệu, biện pháp tu từ, điểm nhìn trần thuật.
   • **Đánh giá mở rộng (Điểm cộng)**: Liên hệ với tác phẩm cùng đề tài hoặc phong cách thời đại.
3. **Kết bài**:
   • Khẳng định lại giá trị trường tồn của tác phẩm và dư âm trong lòng độc giả.

💡 **Mẹo**: Bài nghị luận xã hội (200 chữ) cần đi thẳng vào vấn đề: Giải thích (1 câu) ➔ Bàn luận/Dẫn chứng thực tế (3 câu) ➔ Phản biện/Mở rộng (1 câu) ➔ Bài học hành động bản thân (1 câu).''';
    }

    // 6. Tiếng Anh - Ngữ pháp / Từ vựng / Mẹo thi
    if (q.contains('tiếng anh') || q.contains('english') || q.contains('ngữ pháp') || q.contains('thì') || q.contains('passive')) {
      return '''🇬🇧 **KIẾN THỨC TIẾNG ANH: TỔNG HỢP CÂU ĐIỀU KIỆN & CÂU BỊ ĐỘNG**

1. **Ba loại câu điều kiện trọng tâm**:
   • **Loại 1 (Có thể xảy ra ở hiện tại/tương lai)**:
     `If + S + V(hiện tại đơn), S + will / can + V(nguyên mẫu)`
   • **Loại 2 (Không có thật ở hiện tại)**:
     `If + S + V-ed / V2 (to be dùng 'were'), S + would / could + V(nguyên mẫu)`
   • **Loại 3 (Không có thật trong quá khứ)**:
     `If + S + had + V3/ed, S + would have + V3/ed`

2. **Quy tắc chuyển Câu Bị Động (Passive Voice)**:
   • Chủ động: `S + V + O`
   • Bị động: `S (chính là O) + be + V3/ed + (by O)`
   *(Động từ "be" chia đúng thì của câu chủ động ban đầu).*

💡 **Mẹo làm bài trắc nghiệm nhanh**:
Khi làm bài điền từ, hãy nhìn trước và sau chỗ trống: nếu thấy mạo từ (a/an/the) thì sau đó thường là Danh từ; nếu thấy tính từ thì bổ nghĩa cho danh từ đứng sau nó!''';
    }

    // 7. Kỹ năng ôn thi & Chiến lược làm bài trắc nghiệm
    if (q.contains('ôn thi') || q.contains('chiến lược') || q.contains('mẹo') || q.contains('trắc nghiệm') || q.contains('áp lực') || q.contains('thời gian')) {
      return '''🎯 **CHIẾN THUẬT LÀM 40 CÂU TRẮC NGHIỆM TRONG 50 PHÚT (THPT QUỐC GIA)**

1. **Chiến lược 3 vòng làm bài chuẩn**:
   • **Vòng 1 (15 phút đầu - 25 câu nhận biết/thông hiểu)**: Đọc đến đâu khoanh chắc đến đó. Không được phép để mất điểm ở 25 câu đầu!
   • **Vòng 2 (20 phút tiếp theo - 10 câu vận dụng)**: Giải quyết các câu cần tính toán 2-3 bước. Nếu bị nghẽn quá 2 phút, đánh dấu lại và chuyển câu ngay.
   • **Vòng 3 (10 phút cuối - 5 câu vận dụng cao & rà soát)**: Dùng phương pháp loại trừ, thử đáp án ngược hoặc bấm máy tính Casio.
   • **5 phút cuối cùng**: Kiểm tra phiếu tô, đảm bảo tô kín ô chì, không bỏ sót bất kỳ câu nào!

2. **Quy tắc vàng chống khoanh bừa**:
   • Luôn loại bỏ ngay 2 đáp án vô lý nhất (ví dụ đơn vị sai, giá trị âm trong khi đại lượng luôn dương).
   • Khi chỉ còn 2 đáp án 50/50, hãy tin vào trực giác lần đầu đọc đề.

3. **Chăm sóc sức khỏe mùa thi**:
   • Ngủ đủ 6 - 7 tiếng mỗi đêm trước ngày thi. Trí não tỉnh táo giúp tăng 15% hiệu quả tư duy so với việc thức trắng đêm học vẹt!''';
    }

    // 8. Tư vấn chọn ngành & khối thi Đại học
    if (q.contains('chọn ngành') || q.contains('chọn trường') || q.contains('khối') || q.contains('đại học') || q.contains('a00') || q.contains('d01')) {
      return '''🎓 **TƯ VẤN ĐỊNH HƯỚNG KHỐI THI & NGÀNH NGHỀ ĐẠI HỌC**

1. **Các tổ hợp xét tuyển phổ biến nhất**:
   • **Khối A00**: Toán, Vật lý, Hóa học (Thế mạnh: CNTT, Trí tuệ nhân tạo, Kỹ thuật cơ điện tử, Xây dựng).
   • **Khối A01**: Toán, Vật lý, Tiếng Anh (Thế mạnh: Khoa học máy tính, Logistics, Kinh doanh quốc tế).
   • **Khối B00**: Toán, Hóa học, Sinh học (Thế mạnh: Y đa khoa, Dược học, Răng Hàm Mặt, Công nghệ sinh học).
   • **Khối D01**: Toán, Ngữ văn, Tiếng Anh (Thế mạnh: Tài chính - Ngân hàng, Marketing, Luật kinh tế, Ngoại thương).
   • **Khối C00**: Ngữ văn, Lịch sử, Địa lí (Thế mạnh: Báo chí, Sư phạm, Truyền thông đa phương tiện, Xã hội học).

2. **Nguyên tắc chọn ngành chọn trường thông minh**:
   • **Sở thích & Năng lực thực tế**: Đừng chọn ngành chỉ vì trào lưu mà hãy chọn môn học bạn có thể ngồi học 6 - 8 tiếng không chán.
   • **Chiến thuật đặt nguyện vọng**:
     - *Nhóm 1 (Mơ ước)*: Cao hơn điểm dự kiến của bạn 1.0 - 1.5 điểm.
     - *Nhóm 2 (Vừa sức)*: Bằng đúng điểm thi thử trung bình của bạn.
     - *Nhóm 3 (An toàn)*: Thấp hơn điểm của bạn 1.5 - 2.0 điểm để chắc chắn đỗ đại học.

Chúc bạn có định hướng vững vàng và đạt kết quả cao nhất! 🚀''';
    }

    // Default Fallback
    return '''💡 **TRẢ LỜI CÂU HỎI HỌC TẬP CỦA BẠN**:

Về nội dung: `"$query"`:
Đây là một chủ đề liên quan đến quá trình rèn luyện và mở rộng kiến thức học đường. 

📌 **Gợi ý từ EduBot**:
1. Để nắm vững phần kiến thức này, bạn nên hệ thống lại bằng **Sơ đồ tư duy (Mindmap)** hoặc bảng tóm tắt công thức.
2. Thực hành tối thiểu 3 - 5 bài tập mẫu từ mức độ thông hiểu đến vận dụng.
3. Nếu bạn muốn đi sâu hơn, hãy thử hỏi cụ thể như:
   • *"Cho tôi một bài tập mẫu có lời giải chi tiết về phần này"*
   • *"Tóm tắt 3 lỗi sai học sinh hay mắc phải khi giải dạng bài này"*

Bạn có muốn tôi đưa ra ví dụ bài tập kèm đáp án giải thích chi tiết không? 📚''';
  }
}
