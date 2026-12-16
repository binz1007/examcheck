import 'package:flutter_test/flutter_test.dart';
import 'package:web_check_exam/utils/vietqr.dart';

void main() {
  test('mã có số tiền và nội dung', () {
    expect(
      buildVietQr(bankBin: '970436', accountNumber: '0123 456 789', amount: 960000, message: 'Học phí Nguyễn Minh An'),
      '00020101021238540010A00000072701240006970436011001234567890208QRIBFTTA'
      '530370454069600005802VN62260822HOC PHI NGUYEN MINH AN6304C720',
    );
  });

  test('mã chỉ có số tài khoản', () {
    expect(
      buildVietQr(bankBin: '970415', accountNumber: '113366668888'),
      '00020101021138560010A0000007270126000697041501121133666688880208QRIBFTTA53037045802VN6304F443',
    );
  });

  test('tìm ngân hàng theo mã cũ đã lưu', () {
    expect(bankFor(bin: 'VCB', name: 'Vietcombank (VCB)').bin, '970436');
    expect(bankFor(bin: 'CTG', name: 'VietinBank (Công Thương)').bin, '970415');
    expect(bankFor(bin: 'STB', name: 'Sacombank (Sài Gòn Thương Tín)').bin, '970403');
    expect(bankFor(bin: '970449').name, 'LPBank (Lộc Phát)');
  });

  test('mỗi ngân hàng một mã riêng', () {
    expect(vietQrBanks.map((b) => b.bin).toSet().length, vietQrBanks.length);
    expect(vietQrBanks.map((b) => b.name).toSet().length, vietQrBanks.length);
  });
}
