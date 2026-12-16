import 'dart:math' as math;

// Bộ tính toán chạy ngay trong app, không cần mạng hay API key.
// Hiểu phép tính viết bằng ký hiệu ("1+1", "20% của 150") hoặc bằng chữ
// ("một cộng một bằng mấy"), và giải phương trình bậc 1, bậc 2 theo x.

/// Trả lời câu hỏi tính toán, hoặc null nếu câu hỏi không phải phép tính.
String? solveMath(String question) {
  final words = question.toLowerCase().trim();
  final special = _solveNumberTheory(words);
  if (special != null) return special;

  final text = _normalize(words);
  if (text.isEmpty) return null;

  try {
    if (text.contains('=')) return _solveEquation(text);
    return _solveExpression(text);
  } on _DivideByZero {
    return 'Không tính được: **không thể chia cho 0**.\n\nPhép chia cho 0 không có nghĩa trong toán học.';
  } on FormatException {
    return null;
  }
}

class _DivideByZero implements Exception {}

// ---------- Đưa câu hỏi về biểu thức ----------

String _wordPattern(String body) => r'(?<![\p{L}])(?:' + body + r')(?![\p{L}])';

String _swap(String text, String body, String to) =>
    text.replaceAll(RegExp(_wordPattern(body), unicode: true), to);

const String _filler =
    'bằng mấy|bằng bao nhiêu|còn mấy|còn lại|còn bao nhiêu|còn|bằng gì|là bao nhiêu|là mấy|ra mấy|ra bao nhiêu|bao nhiêu|kết quả của|kết quả|'
    'giá trị của|giá trị|biểu thức|phép tính|phép toán|phép|phương trình|nghiệm của|tìm nghiệm|tìm x|tìm|biết|'
    'giải giúp|tính giúp|tính toán|tính|giải|hãy|cho hỏi|cho em hỏi|cho mình hỏi|cho tôi hỏi|giúp em|giúp mình|có thể|được không|được|đúng ko|giúp tôi|giúp|'
    'xin chào|chào|hello|hi|edubot|bot|bạn ơi|thầy ơi|cô ơi|ơi|bạn|em|mình|tôi|ạ|nhé|nha|vậy|thế|với|đi|thì|là|mấy|'
    'đúng không|phải không|đúng hay sai|có đúng|có phải|có|hả|à|nè|giùm|bang may|bang bao nhieu|bao nhieu|tinh|giai|phuong trinh|ket qua';

String _normalize(String input) {
  var s = input
      .replaceAll(RegExp(r'[−–—]'), '-')
      .replaceAll(RegExp(r'[×∙·]'), '*')
      .replaceAll('÷', '/')
      .replaceAll('²', '^2')
      .replaceAll('³', '^3')
      .replaceAll('√', ' sqrt ')
      .replaceAll('π', ' pi ')
      .replaceAll('**', '^')
      .replaceAll(RegExp(r'[?"“”]'), ' ');

  // "5! bằng mấy" là giai thừa, còn "1+1!" chỉ là dấu chấm than
  if (!RegExp(r'^\s*(?:tính\s+)?\d+!\s*(?:(?:bằng|=|là).*)?$').hasMatch(s)) {
    s = s.replaceAll('!', ' ');
  }
  // "... bằng 3 không": chữ "không" cuối câu hỏi không phải số 0
  s = s.replaceAllMapped(RegExp(r'([\dx])\s+không\s*$'), (m) => m[1]!);

  s = _swap(s, 'cộng với|cộng|cong', '+');
  s = _swap(s, 'trừ đi|trừ cho|trừ|tru', '-');
  s = _swap(s, 'nhân với|nhân cho|nhân|nhan', '*');
  s = _swap(s, 'chia cho|chia', '/');
  s = _swap(s, 'bình phương', '^2');
  s = _swap(s, 'lập phương', '^3');
  s = _swap(s, 'lũy thừa|luỹ thừa|mũ', '^');
  s = _swap(s, 'căn bậc ba của|căn bậc ba|căn bậc 3 của|căn bậc 3', ' cbrt ');
  s = _swap(s, 'căn bậc hai của|căn bậc hai|căn bậc 2 của|căn bậc 2|căn của|căn', ' sqrt ');
  s = _swap(s, 'phần trăm', '%');
  s = _swap(s, 'giai thừa', '!');
  s = _swap(s, 'độ', '°');
  s = s.replaceAllMapped(RegExp(r'%\s*của'), (m) => '% *');
  s = _swap(s, 'bằng', '=');
  s = _swap(s, _filler, ' ');
  // Sau dấu bằng chỉ còn chữ, không có số hay x: đó là chữ hỏi kết quả gõ sai dấu ("bằng máy", "bằng bao nhiu")
  final asked = RegExp(r'^(.*\S)\s*=\s*[^=\dx()]*$').firstMatch(s);
  if (asked != null && !RegExp(r'\d|x').hasMatch(s.substring(s.lastIndexOf('=') + 1))) {
    s = asked[1]!;
  }
  // "bằng mấy" đã thành "= " sau khi thay "bằng": dấu bằng ở cuối là dấu hỏi kết quả
  s = s.replaceAll(RegExp(r'^[\s.,;:]+|[=\s.,;:]+$'), '');
  s = _numbersFromWords(s);

  // Chữ x giữa hai số là dấu nhân; trong phương trình thì x2 nghĩa là x bình phương
  final isEquation = s.contains('=') && RegExp(r'x(?!\s*\d)').hasMatch(s);
  if (isEquation) {
    s = s.replaceAllMapped(RegExp(r'x([23])(?!\d)'), (m) => 'x^${m[1]}');
  }
  s = s.replaceAllMapped(RegExp(r'(\d|\))\s*x\s*(?=\d)'), (m) => '${m[1]}*');
  s = s.replaceAllMapped(RegExp(r'(\d)\s*:\s*(?=[\d(])'), (m) => '${m[1]}/');
  return s.trim();
}

const Map<String, int> _digits = {
  'không': 0, 'một': 1, 'mốt': 1, 'hai': 2, 'ba': 3, 'bốn': 4, 'tư': 4,
  'năm': 5, 'lăm': 5, 'sáu': 6, 'bảy': 7, 'bẩy': 7, 'tám': 8, 'chín': 9,
};

/// "hai mươi lăm" -> "25". Dừng ở hàng trăm, đủ cho câu hỏi bằng lời.
String _numbersFromWords(String s) {
  final out = <String>[];
  var current = -1;
  var pending = -1;
  void flush() {
    if (pending >= 0) current = (current < 0 ? 0 : current) + pending;
    if (current >= 0) out.add('$current');
    current = -1;
    pending = -1;
  }

  for (final token in s.split(RegExp(r'\s+'))) {
    final digit = _digits[token];
    if (digit != null) {
      if (pending >= 0) flush();
      pending = digit;
    } else if (token == 'mười') {
      current = (current < 0 ? 0 : current) + 10;
    } else if (token == 'mươi' && pending >= 0) {
      current = (current < 0 ? 0 : current) + pending * 10;
      pending = -1;
    } else if (token == 'trăm' && pending >= 0) {
      current = pending * 100;
      pending = -1;
    } else if ((token == 'linh' || token == 'lẻ') && current >= 100) {
      continue;
    } else {
      flush();
      out.add(token);
    }
  }
  flush();
  return out.join(' ');
}

// ---------- Trả lời ----------

String? _solveExpression(String text) {
  final parser = _Parser(text);
  final value = parser.parseAll();
  if (parser.operations == 0 || _degree(value) > 0) return null;

  final result = value[0];
  if (result.isNaN || result.isInfinite) {
    return 'Phép tính này không có kết quả là số thực (ví dụ căn bậc hai của số âm).';
  }
  final order = parser.operations > 1
      ? '\n\nThứ tự thực hiện: trong ngoặc trước, rồi luỹ thừa và căn, nhân chia, cuối cùng là cộng trừ.'
      : '';
  final shown = _pretty(text);
  final answer = _number(result);
  // Phân số đã tối giản như 17/3 thì không lặp lại "17/3 = 17/3"
  if (answer.startsWith('$shown ≈')) return '**$answer**';
  return '**$shown ${_equals(result)}**$order';
}

String? _solveEquation(String text) {
  final sides = text.split('=');
  if (sides.length != 2 || sides[0].trim().isEmpty || sides[1].trim().isEmpty) return null;
  final left = _Parser(sides[0]).parseAll();
  final right = _Parser(sides[1]).parseAll();
  final shown = '${_pretty(sides[0])} = ${_pretty(sides[1])}';

  if (!text.contains('x')) {
    final same = (left[0] - right[0]).abs() < 1e-9;
    if (same) return '**Đúng.** ${_pretty(sides[0])} = ${_number(left[0])}.';
    return '**Chưa đúng.** ${_pretty(sides[0])} = ${_number(left[0])}, không phải ${_number(right[0])}.';
  }

  final a = left[2] - right[2];
  final b = left[1] - right[1];
  final c = left[0] - right[0];
  if (a.abs() < 1e-12) return _solveLinear(shown, b, c);
  return _solveQuadratic(shown, a, b, c);
}

String _solveLinear(String shown, double b, double c) {
  if (b.abs() < 1e-12) {
    return c.abs() < 1e-12
        ? 'Phương trình $shown đúng với mọi x: **vô số nghiệm**.'
        : 'Phương trình $shown **vô nghiệm**, vì rút gọn lại được ${_number(c)} = 0.';
  }
  return 'Giải phương trình **$shown**\n\n'
      'Bước 1: Chuyển vế và thu gọn: ${_number(b)}x = ${_number(-c)}\n'
      'Bước 2: Chia hai vế cho ${_number(b)}\n\n'
      '**x ${_equals(-c / b)}**';
}

String _solveQuadratic(String shown, double a, double b, double c) {
  final delta = b * b - 4 * a * c;
  final head = 'Giải phương trình **$shown**\n\n'
      'Bước 1: Đưa về dạng ax² + bx + c = 0, với a = ${_number(a)}, b = ${_number(b)}, c = ${_number(c)}\n'
      'Bước 2: Δ = b² − 4ac = ${_number(delta)}\n';
  if (delta.abs() < 1e-9) {
    return '$head'
        'Bước 3: Δ = 0 nên phương trình có nghiệm kép x = −b / 2a\n\n'
        '**x₁ = x₂ ${_equals(-b / (2 * a))}**';
  }
  if (delta < 0) {
    return '$head'
        'Bước 3: Δ < 0\n\n**Phương trình không có nghiệm thực.**';
  }
  final root = math.sqrt(delta);
  final x1 = (-b + root) / (2 * a);
  final x2 = (-b - root) / (2 * a);
  return '$head'
      'Bước 3: Δ > 0 nên phương trình có hai nghiệm x = (−b ± √Δ) / 2a\n\n'
      '**x₁ ${_equals(x1)}; x₂ ${_equals(x2)}**';
}

/// ƯCLN, BCNN và kiểm tra số nguyên tố.
String? _solveNumberTheory(String text) {
  final numbers = RegExp(r'\d+').allMatches(text).map((m) => int.tryParse(m[0]!) ?? 0).toList();
  if (numbers.any((n) => n <= 0 || n > 1000000000)) return null;

  final wantsGcd = RegExp(r'[uư]cln|ước chung lớn nhất').hasMatch(text);
  final wantsLcm = RegExp(r'bcnn|bội chung nhỏ nhất').hasMatch(text);
  if ((wantsGcd || wantsLcm) && numbers.length >= 2 && numbers.length <= 6) {
    var gcd = numbers.first;
    var lcm = numbers.first.toDouble();
    for (final n in numbers.skip(1)) {
      gcd = _gcd(gcd, n);
      lcm = lcm * n / _gcd(lcm.round(), n);
      if (lcm > 1e15) return null;
    }
    final list = numbers.join(', ');
    final lines = <String>[];
    if (wantsGcd) lines.add('**ƯCLN($list) = $gcd**');
    if (wantsLcm) lines.add('**BCNN($list) = ${lcm.round()}**');
    return lines.join('\n');
  }

  if (text.contains('số nguyên tố') && numbers.length == 1) {
    final n = numbers.first;
    if (n < 2) return '**$n không phải số nguyên tố.** Số nguyên tố phải lớn hơn 1.';
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) return '**$n không phải số nguyên tố**, vì $n = $d × ${n ~/ d}.';
    }
    return '**$n là số nguyên tố**, vì chỉ chia hết cho 1 và chính nó.';
  }
  return null;
}

int _gcd(int a, int b) {
  var x = a;
  var y = b;
  while (y != 0) {
    final r = x % y;
    x = y;
    y = r;
  }
  return x;
}

// ---------- Định dạng ----------

/// Số theo kiểu Việt Nam. Số lẻ kèm phân số tối giản nếu có: "5/6 ≈ 0,833333".
String _number(double value) {
  if (value == 0) return '0';
  final rounded = value.roundToDouble();
  if ((value - rounded).abs() < 1e-9 && value.abs() < 1e15) {
    return rounded.toStringAsFixed(0).replaceAll('-', '−');
  }
  if (value.abs() >= 1e15 || value.abs() < 1e-6) {
    return '≈ ${value.toStringAsExponential(4).replaceAll('.', ',').replaceAll('e+', ' × 10^').replaceAll('e-', ' × 10^−')}';
  }
  final decimal = _trimZeros(value.toStringAsFixed(6));
  final exact = (double.parse(decimal) - value).abs() < 1e-12;
  final shown = decimal.replaceAll('.', ',').replaceAll('-', '−');
  if (exact) return shown;

  for (var d = 2; d <= 1000; d++) {
    final n = value * d;
    if ((n - n.roundToDouble()).abs() < 1e-9) {
      return '${n.round()}/$d ≈ $shown'.replaceAll('-', '−');
    }
  }
  return '≈ $shown';
}

/// "= 2" hoặc "≈ 1,414214" khi chỉ viết được gần đúng.
String _equals(double value) {
  final shown = _number(value);
  return shown.startsWith('≈') ? shown : '= $shown';
}

String _trimZeros(String s) => s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');

String _pretty(String s) => s
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAll('sqrt', '√')
    .replaceAll('cbrt', '∛')
    .replaceAll('pi', 'π')
    .replaceAll(RegExp(r'\^2(?!\d)'), '²')
    .replaceAll(RegExp(r'\^3(?!\d)'), '³')
    .replaceAll('*', ' × ')
    .replaceAll('+', ' + ')
    .replaceAll('-', ' − ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

// ---------- Phân tích biểu thức ----------

// Mỗi giá trị là một đa thức [hệ số tự do, hệ số x, hệ số x²]
int _degree(List<double> p) {
  if (p[2] != 0) return 2;
  if (p[1] != 0) return 1;
  return 0;
}

class _Parser {
  final String src;
  int pos = 0;
  int operations = 0;

  _Parser(String text) : src = text.trim().replaceAll(RegExp(r'\s+(?=[^\d])|(?<=[^\d])\s+'), '');

  Never fail() => throw const FormatException('Không phải biểu thức');

  bool eat(String token) {
    if (!src.startsWith(token, pos)) return false;
    pos += token.length;
    return true;
  }

  List<double> parseAll() {
    if (src.isEmpty || src.length > 200) fail();
    final value = parseSum();
    if (pos != src.length) fail();
    return value;
  }

  List<double> parseSum() {
    var left = parseProduct();
    while (true) {
      if (eat('+')) {
        final right = parseProduct();
        operations++;
        left = [left[0] + right[0], left[1] + right[1], left[2] + right[2]];
      } else if (eat('-')) {
        final right = parseProduct();
        operations++;
        left = [left[0] - right[0], left[1] - right[1], left[2] - right[2]];
      } else {
        return left;
      }
    }
  }

  List<double> parseProduct() {
    var left = parseUnary();
    while (true) {
      if (eat('*')) {
        final right = parseUnary();
        operations++;
        left = multiply(left, right);
      } else if (eat('/')) {
        final right = parseUnary();
        operations++;
        if (_degree(right) > 0) fail();
        if (right[0] == 0) throw _DivideByZero();
        left = [left[0] / right[0], left[1] / right[0], left[2] / right[0]];
      } else if (pos < src.length && RegExp(r'[(xsc]|pi').matchAsPrefix(src, pos) != null) {
        // Nhân ngầm: 2x, 2(3+4), 2√3
        final right = parsePower();
        operations++;
        left = multiply(left, right);
      } else {
        return left;
      }
    }
  }

  List<double> parseUnary() {
    if (eat('-')) {
      final value = parseUnary();
      return [-value[0], -value[1], -value[2]];
    }
    if (eat('+')) return parseUnary();
    return parsePower();
  }

  List<double> parsePower() {
    final base = parsePostfix();
    if (!eat('^')) return base;
    final exponent = parseUnary();
    operations++;
    if (_degree(exponent) > 0) fail();
    final e = exponent[0];
    if (_degree(base) == 0) return [math.pow(base[0], e).toDouble(), 0.0, 0.0];
    if (e != e.roundToDouble() || e < 0 || e > 2) fail();
    var result = <double>[1.0, 0.0, 0.0];
    for (var i = 0; i < e; i++) {
      result = multiply(result, base);
    }
    return result;
  }

  List<double> parsePostfix() {
    var value = parseAtom();
    while (true) {
      if (eat('%')) {
        operations++;
        value = [value[0] / 100, value[1] / 100, value[2] / 100];
      } else if (eat('°')) {
        value = [value[0] * math.pi / 180, 0.0, 0.0];
      } else if (eat('!')) {
        operations++;
        value = [factorial(value), 0.0, 0.0];
      } else {
        return value;
      }
    }
  }

  List<double> parseAtom() {
    if (eat('(')) {
      final value = parseSum();
      if (!eat(')')) fail();
      return value;
    }
    if (eat('sqrt')) return [call(math.sqrt), 0.0, 0.0];
    if (eat('cbrt')) return [call(cubeRoot), 0.0, 0.0];
    if (eat('sin')) return [trig(math.sin), 0.0, 0.0];
    if (eat('cos')) return [trig(math.cos), 0.0, 0.0];
    if (eat('tan')) return [trig(math.tan), 0.0, 0.0];
    if (eat('pi')) return [math.pi, 0.0, 0.0];
    if (eat('x')) return [0.0, 1.0, 0.0];

    final match = RegExp(r'\d+(?:[.,]\d+)*').matchAsPrefix(src, pos);
    if (match == null) fail();
    final raw = match[0]!;
    pos += raw.length;
    return [readNumber(raw), 0.0, 0.0];
  }

  double call(double Function(double) f) {
    final value = parsePostfix();
    operations++;
    if (_degree(value) > 0) fail();
    return f(value[0]);
  }

  /// sin 30 mà không ghi độ hay π thì không rõ đơn vị: không đoán bừa.
  double trig(double Function(double) f) {
    final start = pos;
    final value = call(f);
    final argument = src.substring(start, pos);
    if (!argument.contains('°') && !argument.contains('pi')) fail();
    if (value.abs() > 1e15) return double.nan;
    return value.abs() < 1e-15 ? 0.0 : value;
  }

  double cubeRoot(double v) => v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

  double factorial(List<double> value) {
    final n = value[0];
    if (_degree(value) > 0 || n < 0 || n > 170 || n != n.roundToDouble()) fail();
    var result = 1.0;
    for (var i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  /// "3,5" và "3.5" là số thập phân; "1.000" và "1.250.000" là số có dấu tách nghìn.
  double readNumber(String raw) {
    if (RegExp(r'^[1-9]\d{0,2}(\.\d{3})+(,\d+)?$').hasMatch(raw)) {
      return double.parse(raw.replaceAll('.', '').replaceAll(',', '.'));
    }
    final value = double.tryParse(raw.replaceAll(',', '.'));
    if (value == null) fail();
    return value;
  }

  List<double> multiply(List<double> a, List<double> b) {
    final out = <double>[0.0, 0.0, 0.0];
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        final term = a[i] * b[j];
        if (term == 0) continue;
        if (i + j > 2) fail();
        out[i + j] += term;
      }
    }
    return out;
  }
}
