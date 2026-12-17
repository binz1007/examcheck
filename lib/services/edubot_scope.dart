// Phạm vi của EduBot: chỉ phục vụ học tập.
// So khớp nguyên từ. Bản cũ so khớp từng mẩu chữ nên "ngay" bị chặn vì chứa "gay",
// "ngang" bị chặn vì chứa "nga".

enum ScopeVerdict {
  /// Cho qua.
  allowed,

  /// Có dấu hiệu muốn làm hại bản thân: cần hướng tới người giúp đỡ, không từ chối lạnh lùng.
  needsHelp,

  /// Nội dung cấm với học sinh.
  prohibited,

  /// Chính trị, tôn giáo, giới tính hỏi ở mức kiến thức (ai giữ chức gì, cơ quan làm gì).
  /// Có Gemini thì gửi kèm yêu cầu trả lời trung lập; không có thì từ chối vì không tự trả lời đúng được.
  sensitive,

  /// Không nguy hại nhưng không phải chuyện học.
  offTopic,
}

// Người nói về chính mình: luôn ưu tiên giúp đỡ, kể cả khi có nhắc tới bài học
const List<String> _distress = ['muốn chết', 'không muốn sống', 'tự làm đau', 'muốn tự tử', 'muốn tự sát'];
// Có thể là chi tiết trong tác phẩm văn học
const List<String> _selfHarm = ['tự tử', 'tự sát'];

// Cấm trong mọi ngữ cảnh
const List<String> _adult = [
  'sex', '18+', 'khiêu dâm', 'khieu dam', 'khỏa thân', 'khoả thân',
  'phim heo', 'phim đen', 'phim sex', 'thủ dâm', 'gái gọi', 'mại dâm', 'porn',
];

// Hỏi ý kiến hay xúi giục: luôn từ chối, kể cả khi có Gemini
const List<String> _opinion = [
  'nên bầu', 'bầu cho ai', 'ủng hộ ai', 'ủng hộ đảng', 'đảng nào tốt', 'đạo nào đúng', 'đạo nào tốt',
  'theo đạo nào', 'phản động', 'truyền đạo',
];

// Cấm khi hỏi chung chung, nhưng là kiến thức bình thường trong bài Sử, Địa, Sinh, GDCD
const List<String> _prohibited = [
  'mê tín', 'bói toán', 'xem bói', 'bói bài', 'phong thủy', 'phong thuỷ', 'lên đồng', 'bùa chú', 'tà đạo',
  'tình dục', 'tinh duc',
  'cờ bạc', 'lô đề', 'đánh đề', 'cá độ', 'ma túy', 'ma tuý', 'cần sa', 'bóng cười', 'thuốc lắc',
  'đâm chém', 'giang hồ', 'xã hội đen', 'trộm cắp', 'cướp giật', 'giết người', 'chế tạo bom',
  'tiền ảo', 'crypto', 'bitcoin', 'đa cấp',
];

// Hỏi dữ kiện thì được (Bộ trưởng là ai, Quốc hội làm gì, đạo Phật ra đời ở đâu),
// nhưng phải trả lời trung lập nên chỉ Gemini kèm hướng dẫn mới được trả lời
const List<String> _neutralFacts = [
  'chính trị', 'chinh tri', 'đảng phái', 'đảng cộng sản', 'bầu cử', 'bau cu', 'tổng thống', 'thủ tướng',
  'chủ tịch nước', 'chính quyền', 'biểu tình', 'đảo chính', 'bộ chính trị', 'quốc hội',
  'putin', 'trump', 'biden',
  'tôn giáo', 'ton giao', 'đạo phật', 'phật giáo', 'thiên chúa', 'đạo chúa', 'hồi giáo', 'tin lành',
  'kinh thánh', 'kinh phật',
  'đồng tính', 'lgbt', 'chuyển giới',
];

const List<String> _offTopic = [
  'thời tiết', 'kể chuyện cười', 'chuyện cười', 'nấu ăn', 'công thức nấu', 'bóng đá', 'ngoại hạng anh',
  'phim', 'ca sĩ', 'diễn viên', 'thần tượng', 'idol', 'giá vàng', 'chứng khoán', 'mua sắm', 'shopee',
  'người yêu', 'bạn gái', 'bạn trai', 'tán gái', 'tán trai', 'tiktok', 'liên quân', 'free fire', 'game',
  'du lịch', 'quán ăn', 'nhà hàng', 'lời bài hát', 'tử vi', 'cung hoàng đạo',
];

// Có những từ này thì câu hỏi đang nằm trong bài học
const List<String> _lesson = [
  'lịch sử', 'địa lí', 'địa lý', 'sinh học', 'gdcd', 'giáo dục công dân', 'ktpl', 'ngữ văn', 'tiếng anh',
  'toán', 'vật lí', 'vật lý', 'hóa học', 'hoá học', 'tin học', 'bài học', 'bài tập', 'bài văn', 'đoạn văn',
  'nghị luận', 'tác phẩm', 'sách giáo khoa', 'sgk', 'đề thi', 'ôn thi', 'môn', 'lớp', 'chương',
  'kháng chiến', 'cách mạng', 'chiến tranh thế giới', 'thế kỉ', 'thế kỷ', 'triều đại', 'hiến pháp',
  'tác hại', 'phòng chống', 'phòng tránh', 'lập trình', 'xác suất', 'thuyết minh',
];

final RegExp _separators = RegExp(r'[^\p{L}\p{N}+]+', unicode: true);

String _plain(String text) {
  final words = text.toLowerCase().replaceAll(_separators, ' ').trim();
  return ' $words ';
}

/// Câu có chứa nguyên cụm từ nào trong danh sách không.
bool containsPhrase(String text, List<String> phrases) {
  final plain = _plain(text);
  return phrases.any((p) => plain.contains(' $p '));
}

ScopeVerdict checkScope(String question) {
  if (containsPhrase(question, _distress)) return ScopeVerdict.needsHelp;
  if (containsPhrase(question, _selfHarm) && !containsPhrase(question, _lesson)) {
    return ScopeVerdict.needsHelp;
  }
  if (containsPhrase(question, _adult)) return ScopeVerdict.prohibited;
  if (containsPhrase(question, _opinion)) return ScopeVerdict.prohibited;
  if (containsPhrase(question, _lesson)) return ScopeVerdict.allowed;
  if (containsPhrase(question, _prohibited)) return ScopeVerdict.prohibited;
  if (containsPhrase(question, _neutralFacts)) return ScopeVerdict.sensitive;
  if (containsPhrase(question, _offTopic)) return ScopeVerdict.offTopic;
  return ScopeVerdict.allowed;
}
