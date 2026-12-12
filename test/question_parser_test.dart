import 'package:flutter_test/flutter_test.dart';
import 'package:web_check_exam/utils/question_parser.dart';

void main() {
  test('mỗi lựa chọn một dòng, có đáp án và lời giải', () {
    final q = parseQuestions('''
Câu 1: 1 + 1 bằng mấy?
A. 1
B. 2
C. 3
D. 4
Đáp án: B
Lời giải: Một thêm một là hai.
''').single;
    expect(q.content, '1 + 1 bằng mấy?');
    expect(q.options, ['1', '2', '3', '4']);
    expect(q.correctIndex, 1);
    expect(q.explanation, 'Một thêm một là hai.');
    expect(q.problem, isNull);
  });

  test('các lựa chọn chung một dòng, đánh dấu * đáp án đúng', () {
    final q = parseQuestions('Câu 2. Số nguyên tố?\nA. 4   B. 6   *C. 7   D. 9').single;
    expect(q.options, ['4', '6', '7', '9']);
    expect(q.correctIndex, 2);
  });

  test('tách nhiều câu, kể cả dán từ Windows', () {
    final list = parseQuestions('Câu 1: a?\r\nA. x\r\nB. y\r\nĐáp án: A\r\n\r\nCÂU 2: b?\r\nA) m\r\nB) n\r\nđáp án đúng là B');
    expect(list.length, 2);
    expect(list[0].correctIndex, 0);
    expect(list[1].options, ['m', 'n']);
    expect(list[1].correctIndex, 1);
  });

  test('thiếu đáp án thì báo, không tự đoán A', () {
    final q = parseQuestions('Câu 1: a?\nA. x\nB. y').single;
    expect(q.correctIndex, isNull);
    expect(q.problem, 'Thiếu đáp án đúng');
  });

  test('đáp án ngoài các lựa chọn bị coi là thiếu', () {
    expect(parseQuestions('Câu 1: a?\nA. x\nB. y\nĐáp án: D').single.problem, 'Thiếu đáp án đúng');
  });

  test('văn bản không phải đề thì không có câu nào', () {
    expect(parseQuestions('xin chào'), isEmpty);
  });
}
