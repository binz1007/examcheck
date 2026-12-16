// Mã VietQR chuyển khoản theo chuẩn EMVCo của Napas, quét được bằng app ngân hàng.
// Mã BIN lấy từ danh sách ngân hàng chính thức của VietQR (api.vietqr.io/v2/banks).

class VietQrBank {
  final String bin;
  final String name;
  const VietQrBank(this.bin, this.name);
}

const List<VietQrBank> vietQrBanks = [
  // Ngân hàng nhiều người dùng nhất lên đầu, còn lại theo bảng chữ cái
  VietQrBank('970436', 'Vietcombank (Ngoại Thương)'),
  VietQrBank('970418', 'BIDV (Đầu tư và Phát triển)'),
  VietQrBank('970415', 'VietinBank (Công Thương)'),
  VietQrBank('970405', 'Agribank (Nông nghiệp)'),
  VietQrBank('970422', 'MB Bank (Quân Đội)'),
  VietQrBank('970407', 'Techcombank (Kỹ Thương)'),
  VietQrBank('970416', 'ACB (Á Châu)'),
  VietQrBank('970432', 'VPBank (Việt Nam Thịnh Vượng)'),
  VietQrBank('970423', 'TPBank (Tiên Phong)'),
  VietQrBank('970403', 'Sacombank'),
  VietQrBank('970425', 'ABBANK (An Bình)'),
  VietQrBank('970409', 'Bac A Bank (Bắc Á)'),
  VietQrBank('970438', 'BaoViet Bank (Bảo Việt)'),
  VietQrBank('555666', 'BIDC (Hà Nội)'),
  VietQrBank('963666', 'BNP Paribas (TP.HCM)'),
  VietQrBank('963668', 'BNP Paribas (Hà Nội)'),
  VietQrBank('963688', 'Bank of China Hong Kong (TP.HCM)'),
  VietQrBank('546034', 'CAKE by VPBank'),
  VietQrBank('970444', 'CBBank (Vietcombank Neo)'),
  VietQrBank('422589', 'CIMB'),
  VietQrBank('533948', 'Citibank (Hà Nội)'),
  VietQrBank('970446', 'Co-opBank (Hợp tác xã)'),
  VietQrBank('168999', 'Cathay United Bank (TP.HCM)'),
  VietQrBank('796500', 'DBS Bank (TP.HCM)'),
  VietQrBank('963686', 'E.SUN Bank (Đồng Nai)'),
  VietQrBank('970431', 'Eximbank (Xuất Nhập khẩu)'),
  VietQrBank('970408', 'GPBank (Dầu Khí Toàn Cầu)'),
  VietQrBank('970437', 'HDBank (Phát triển TP.HCM)'),
  VietQrBank('970442', 'Hong Leong Bank'),
  VietQrBank('458761', 'HSBC'),
  VietQrBank('970456', 'IBK (TP.HCM)'),
  VietQrBank('970455', 'IBK (Hà Nội)'),
  VietQrBank('963669', 'ICBC (Hà Nội)'),
  VietQrBank('970434', 'Indovina Bank'),
  VietQrBank('668888', 'KBank (Kasikornbank)'),
  VietQrBank('970466', 'KEB Hana (TP.HCM)'),
  VietQrBank('970467', 'KEB Hana (Hà Nội)'),
  VietQrBank('970452', 'KienlongBank (Kiên Long)'),
  VietQrBank('970463', 'Kookmin (TP.HCM)'),
  VietQrBank('970462', 'Kookmin (Hà Nội)'),
  VietQrBank('970449', 'LPBank (Lộc Phát)'),
  VietQrBank('970414', 'MBV (Việt Nam Hiện Đại)'),
  VietQrBank('970426', 'MSB (Hàng Hải)'),
  VietQrBank('970428', 'Nam A Bank (Nam Á)'),
  VietQrBank('970419', 'NCB (Quốc Dân)'),
  VietQrBank('801011', 'Nonghyup (Hà Nội)'),
  VietQrBank('970448', 'OCB (Phương Đông)'),
  VietQrBank('970430', 'PGBank (Thịnh vượng và Phát triển)'),
  VietQrBank('970439', 'Public Bank'),
  VietQrBank('970412', 'PVcomBank (Đại Chúng)'),
  VietQrBank('971133', 'PVcomBank Pay'),
  VietQrBank('970400', 'Saigonbank (Sài Gòn Công Thương)'),
  VietQrBank('970429', 'SCB (Sài Gòn)'),
  VietQrBank('970440', 'SeABank (Đông Nam Á)'),
  VietQrBank('970443', 'SHB (Sài Gòn – Hà Nội)'),
  VietQrBank('970424', 'Shinhan Bank'),
  VietQrBank('970465', 'SinoPac (TP.HCM)'),
  VietQrBank('970410', 'Standard Chartered'),
  VietQrBank('963388', 'Timo by Ban Viet'),
  VietQrBank('963326', 'TNEX by MSB'),
  VietQrBank('546035', 'Ubank by VPBank'),
  VietQrBank('970458', 'UOB (TP.HCM)'),
  VietQrBank('999888', 'VBSP (Chính sách Xã hội)'),
  VietQrBank('970441', 'VIB (Quốc Tế)'),
  VietQrBank('970427', 'VietABank (Việt Á)'),
  VietQrBank('970433', 'VietBank (Việt Nam Thương Tín)'),
  VietQrBank('970454', 'Viet Capital Bank (Bản Việt)'),
  VietQrBank('970406', 'Vikki'),
  VietQrBank('970421', 'VRB (Việt – Nga)'),
  VietQrBank('970457', 'Woori Bank'),
];

/// Tìm ngân hàng theo mã BIN, theo tên, hoặc theo mã cũ ("VCB", "CTG"...) đã lưu từ trước.
VietQrBank bankFor({String? bin, String? name}) {
  for (final b in vietQrBanks) {
    if (b.bin == bin || b.name == name) return b;
  }
  final key = '${name ?? ''} ${bin ?? ''}'.toLowerCase();
  for (final b in vietQrBanks) {
    final short = b.name.split(' (').first.toLowerCase();
    if (key.contains(short)) return b;
  }
  const oldCodes = {
    'vcb': '970436', 'mb': '970422', 'tcb': '970407', 'acb': '970416', 'vpb': '970432',
    'bidv': '970418', 'ctg': '970415', 'icb': '970415', 'tpb': '970423', 'stb': '970403',
    'vba': '970405', 'hdb': '970437', 'ocb': '970448', 'vib': '970441', 'msb': '970426',
    'seab': '970440', 'lpb': '970449',
  };
  final old = oldCodes[(bin ?? '').toLowerCase()];
  if (old != null) return vietQrBanks.firstWhere((b) => b.bin == old);
  return vietQrBanks.first;
}

/// Bỏ dấu tiếng Việt và ký tự lạ để nội dung chuyển khoản hiện đúng ở mọi ngân hàng.
String plainTransferText(String text, {int maxLength = 50}) {
  const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
  const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  final buffer = StringBuffer();
  for (final ch in text.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    buffer.write(i >= 0 ? to[i] : ch);
  }
  final cleaned = buffer
      .toString()
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.length > maxLength ? cleaned.substring(0, maxLength).trim() : cleaned;
}

String _field(String id, String value) => '$id${value.length.toString().padLeft(2, '0')}$value';

/// CRC-16/CCITT-FALSE, phần kiểm tra cuối mã theo chuẩn EMVCo.
String _crc16(String data) {
  var crc = 0xFFFF;
  for (final unit in data.codeUnits) {
    crc ^= unit << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) & 0xFFFF : (crc << 1) & 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

/// Chuỗi mã VietQR chuyển tiền đến số tài khoản, kèm số tiền và nội dung nếu có.
String buildVietQr({
  required String bankBin,
  required String accountNumber,
  int? amount,
  String message = '',
}) {
  final account = accountNumber.replaceAll(RegExp(r'\s'), '');
  final beneficiary = _field('00', bankBin) + _field('01', account);
  final merchant = _field('00', 'A000000727') + _field('01', beneficiary) + _field('02', 'QRIBFTTA');
  final memo = plainTransferText(message);
  final hasAmount = amount != null && amount > 0;
  final body = StringBuffer()
    ..write(_field('00', '01'))
    ..write(_field('01', hasAmount ? '12' : '11'))
    ..write(_field('38', merchant))
    ..write(_field('53', '704'));
  if (hasAmount) body.write(_field('54', amount.toString()));
  body.write(_field('58', 'VN'));
  if (memo.isNotEmpty) body.write(_field('62', _field('08', memo)));
  body.write('6304');
  final text = body.toString();
  return text + _crc16(text);
}
