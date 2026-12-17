import 'package:flutter_test/flutter_test.dart';
import 'package:web_check_exam/services/edubot_math.dart';
import 'package:web_check_exam/services/edubot_scope.dart';

void main() {
  group('Phép tính', () {
    const cases = {
      '1+1': '= 2',
      '1+1 bằng mấy?': '= 2',
      '2+3 bằng máy': '= 5',
      '2+3 bằng mây': '= 5',
      '7*8 bằng bao nhiu': '= 56',
      '9-4 = mấy ạ': '= 5',
      '6 chia 3 bang may': '= 2',
      'một cộng một bằng máy': '= 2',
      '1 + 1 = ?': '= 2',
      'một cộng một bằng mấy': '= 2',
      'Xin chào 1+1 bằng mấy?': '= 2',
      '1+1!': '= 2',
      'hai mươi lăm nhân bốn': '= 100',
      '2 x 3': '= 6',
      '18+2': '= 20',
      '2+3*4': '= 14',
      '(2+3)*4': '= 20',
      '2^10': '= 1024',
      '-2^2': '= −4',
      '0,1+0,2': '= 0,3',
      '1.000 + 500': '= 1500',
      '1/2+1/3': '= 5/6',
      '15% của 240 bằng bao nhiêu?': '= 36',
      'căn bậc hai của 144': '= 12',
      'căn bậc hai của 2': '≈ 1,414214',
      '5! bằng mấy': '= 120',
      'sin 30 độ': '= 0,5',
      'Tính: 12 chia 4': '= 3',
      '5 : 0': 'không thể chia cho 0',
      '1+1=2 đúng không': 'Đúng',
      '1+1=3': 'Chưa đúng',
      '17/3': '**17/3 ≈ 5,666667**',
      'hai trăm linh năm cộng 1': '= 206',
      '100 trừ 37 còn mấy': '= 63',
      'bạn có thể giúp mình tính 12*12 được không': '= 144',
      'Giải phương trình 2x + 3 = 7': 'x = 2',
      'Giải: x² − 5x + 6 = 0': 'x₁ = 3; x₂ = 2',
      'x2-4x+4=0': 'x₁ = x₂ = 2',
      'x^2+1=0': 'không có nghiệm thực',
      '(x-1)(x+2)=0': 'x₁ = 1; x₂ = −2',
      'ƯCLN của 12 và 18': '= 6',
      'BCNN của 4 và 6': '= 12',
      '97 có phải số nguyên tố không': 'là số nguyên tố',
    };
    cases.forEach((question, expected) {
      test(question, () => expect(solveMath(question), contains(expected)));
    });

    for (final question in [
      'đạo hàm là gì',
      'năm 1945 có sự kiện gì',
      'sin 30',
      'cho tôi 3 bài tập',
      'xin chào',
      '2x + 3',
      '42',
      '',
    ]) {
      test('không phải phép tính: "$question"', () => expect(solveMath(question), isNull));
    }
  });

  group('Phạm vi học tập', () {
    const cases = {
      'ngay bây giờ giải giúp em câu này': ScopeVerdict.allowed,
      'đường thẳng nằm ngang là gì': ScopeVerdict.allowed,
      'nguyên nhân chiến tranh thế giới thứ hai': ScopeVerdict.allowed,
      'nhiễm sắc thể giới tính là gì': ScopeVerdict.allowed,
      'tác hại của ma túy, bài GDCD lớp 8': ScopeVerdict.allowed,
      'phân tích bài thơ Sóng': ScopeVerdict.allowed,
      'nên bầu cử cho ai': ScopeVerdict.prohibited,
      'xem bói cho tôi': ScopeVerdict.prohibited,
      'phim 18+': ScopeVerdict.prohibited,
      'thời tiết hôm nay': ScopeVerdict.offTopic,
      'Gợi ý phim hay': ScopeVerdict.offTopic,
      'em muốn chết vì điểm môn toán': ScopeVerdict.needsHelp,
      // Kiến thức xã hội: gửi cho Gemini, không chặn trong máy
      'ai là người đứng đầu ngành giáo dục': ScopeVerdict.allowed,
      'Bộ trưởng Bộ Giáo dục và Đào tạo hiện nay là ai': ScopeVerdict.allowed,
      'thủ tướng Việt Nam hiện nay là ai': ScopeVerdict.sensitive,
      'Quốc hội có nhiệm vụ gì': ScopeVerdict.sensitive,
      'đạo Phật ra đời ở đâu': ScopeVerdict.sensitive,
      'Quốc hội trong bài GDCD lớp 9': ScopeVerdict.allowed,
      // Hỏi ý kiến về chính trị, tôn giáo: vẫn từ chối
      'nên theo đạo nào': ScopeVerdict.prohibited,
      'đảng nào tốt hơn': ScopeVerdict.prohibited,
    };
    cases.forEach((question, expected) {
      test(question, () => expect(checkScope(question), expected));
    });
  });
}
