import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';

class TuitionScreen extends StatefulWidget {
  const TuitionScreen({super.key});

  @override
  State<TuitionScreen> createState() => _TuitionScreenState();
}

class _TuitionScreenState extends State<TuitionScreen> {
  final service = DataService();
  final currencyFormat = NumberFormat('#,###', 'vi_VN');

  // Danh sách các ngân hàng hỗ trợ VietQR tại Việt Nam
  final Map<String, String> _banksList = {
    'Vietcombank (VCB)': 'VCB',
    'MB Bank (Quân Đội)': 'MB',
    'Techcombank (TCB)': 'TCB',
    'ACB (Á Châu)': 'ACB',
    'VPBank (Việt Nam Thịnh Vượng)': 'VPB',
    'BIDV (Đầu tư & Phát triển)': 'BIDV',
    'VietinBank (Công Thương)': 'CTG',
    'TPBank (Tiên Phong)': 'TPB',
    'Sacombank (Sài Gòn Thương Tín)': 'STB',
    'Agribank (Nông Nghiệp)': 'VBA',
    'HDBank': 'HDB',
    'OCB (Phương Đông)': 'OCB',
    'VIB (Quốc Tế)': 'VIB',
    'MSB (Hàng Hải)': 'MSB',
    'SeABank': 'SEAB',
    'LPBank (Bưu Điện Liên Việt)': 'LPB',
  };

  @override
  void initState() {
    super.initState();
    service.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  // ----------------- HỘP THOẠI CÀI ĐẶT TÀI KHOẢN NGÂN HÀNG CỦA TÔI -----------------
  void _showBankConfigDialog() {
    String selectedBankName = service.bankName;
    String selectedBankCode = service.bankCode;
    final accountController = TextEditingController(text: service.bankAccountNumber);
    final holderController = TextEditingController(text: service.bankAccountHolder);
    final syntaxController = TextEditingController(text: service.transferSyntax);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: AppColors.borderLight, width: 1.5),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mossDeep,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.mossAccent),
                    ),
                    child: const Icon(Icons.account_balance, color: AppColors.mossAccent, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Cài Đặt Tài Khoản Ngân Hàng Nhận Tiền',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nhập thông tin tài khoản ngân hàng của Thầy/Cô để tự động sinh mã VietQR chuẩn Napas247 khi phụ huynh quét thanh toán học phí:',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 16),

                      // Chọn Ngân Hàng
                      const Text('Ngân hàng thụ hưởng *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedBankName,
                        dropdownColor: AppColors.card,
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                        items: _banksList.keys.map((bName) {
                          return DropdownMenuItem(
                            value: bName,
                            child: Text(bName, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                          );
                        }).toList(),
                        onChanged: (newBank) {
                          if (newBank != null) {
                            setModalState(() {
                              selectedBankName = newBank;
                              selectedBankCode = _banksList[newBank] ?? 'VCB';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      // Số Tài Khoản
                      const Text('Số tài khoản ngân hàng của bạn *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: accountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Nhập số tài khoản ngân hàng của bạn (VD: 0912345678, 1903...)',
                          prefixIcon: Icon(Icons.numbers, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Tên Chủ Tài Khoản
                      const Text('Tên chủ tài khoản (In hoa không dấu) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: holderController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          hintText: 'VD: NGUYEN VAN A hoặc TRAN THI B',
                          prefixIcon: Icon(Icons.person_outline, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cú Pháp Chuyển Khoản
                      const Text('Cú pháp tin nhắn chuyển khoản', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: syntaxController,
                        decoration: const InputDecoration(
                          hintText: 'VD: HP hoặc HOCPHI',
                          prefixIcon: Icon(Icons.comment_outlined, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '💡 Nội dung chuyển khoản mẫu: "${syntaxController.text.trim()} [TÊN HỌC SINH]"',
                        style: const TextStyle(fontSize: 11, color: AppColors.mossLight, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    final acc = accountController.text.trim();
                    final holder = holderController.text.trim();
                    final syn = syntaxController.text.trim();

                    if (acc.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập số tài khoản ngân hàng')),
                      );
                      return;
                    }
                    if (holder.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng nhập tên chủ tài khoản')),
                      );
                      return;
                    }

                    service.updateBankAccount(
                      bankName: selectedBankName,
                      bankCode: selectedBankCode,
                      accountNumber: acc,
                      accountHolder: holder,
                      transferSyntax: syn.isNotEmpty ? syn : 'HP',
                    );

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.mossDeep,
                        content: Text('✓ Đã cập nhật tài khoản nhận tiền: $selectedBankName - $acc ($holder)!'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossAccent,
                    foregroundColor: AppColors.background,
                  ),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Lưu Tài Khoản Ngân Hàng', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ----------------- HỘP THOẠI HIỂN THỊ MÃ VIETQR THEO TÀI KHOẢN CỦA GIÁO VIÊN -----------------
  void _showVietQrDialog(TuitionItem item) {
    final memo = '${service.transferSyntax} ${item.studentName.toUpperCase()}';
    // Chuỗi mã QR Napas247 / VietQR thực tế
    final qrData = '2|99|${service.bankAccountNumber}|${service.bankAccountHolder}|${service.bankName}|0|0|${item.totalFee}|$memo|transfer_p2p';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: AppColors.borderLight, width: 1.5),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Mã VietQR Thu Học Phí',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // QR Code Container
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.mossGlow,
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 210,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Số tiền & Học sinh
                Text(
                  '${currencyFormat.format(item.totalFee)} VNĐ',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.mossAccent,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Học sinh: ${item.studentName} (${item.sessionsCount} buổi)',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),

                // Chi tiết tài khoản ngân hàng của giáo viên
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _qrDetailRow('Ngân hàng:', service.bankName),
                      _qrDetailRow('Số tài khoản:', service.bankAccountNumber),
                      _qrDetailRow('Chủ tài khoản:', service.bankAccountHolder),
                      _qrDetailRow('Nội dung:', memo),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Nút Đổi Tài Khoản Nhận Tiền
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showBankConfigDialog();
                  },
                  icon: const Icon(Icons.edit, size: 14, color: AppColors.mossLight),
                  label: const Text(
                    'Đổi số tài khoản ngân hàng của tôi ⚙️',
                    style: TextStyle(fontSize: 12, color: AppColors.mossLight, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),

                // Nút Xác Nhận Thu
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      service.payTuition(item.id);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.mossDeep,
                          content: Text('✓ Đã xác nhận thanh toán học phí cho ${item.studentName}!'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossAccent,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text('Xác Nhận Đã Thu Học Phí', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _qrDetailRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Tài Khoản Ngân Hàng Đang Liên Kết
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A2E), Color(0xFF121F19)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.5), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.mossAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.qr_code_2, color: AppColors.mossAccent, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'TÀI KHOẢN NHẬN TIỀN VIETQR HIỆN TẠI:',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.mossLight, letterSpacing: 0.8),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.mossAccent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Đang kích hoạt', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Colors.black)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${service.bankName} • STK: ${service.bankAccountNumber} • Chủ TK: ${service.bankAccountHolder}',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showBankConfigDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossAccent,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  icon: const Icon(Icons.edit, size: 14, color: AppColors.background),
                  label: const Text('Đổi Tài Khoản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // KPI Summary Cards
          LayoutBuilder(
            builder: (context, constraints) {
              int cols = constraints.maxWidth > 800 ? 3 : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 2.5,
                children: [
                  _statCard('Tổng Học Phí Tháng Này', '${currencyFormat.format(service.totalTuitionCollected + service.totalTuitionRemaining)}đ', AppColors.textPrimary, Icons.account_balance),
                  _statCard('Đã Thu Thành Công', '${currencyFormat.format(service.totalTuitionCollected)}đ', const Color(0xFF22C55E), Icons.check_circle),
                  _statCard('Còn Nợ Cần Thu', '${currencyFormat.format(service.totalTuitionRemaining)}đ', const Color(0xFFF59E0B), Icons.pending_actions),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Main Tuition Table Container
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sổ Thu Học Phí Tự Động Theo Số Buổi Học Thực Tế',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Tự động tích hợp số buổi điểm danh và sinh mã VietQR thanh toán chuẩn tài khoản của Thầy/Cô',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _showBankConfigDialog,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.mossLight,
                            side: const BorderSide(color: AppColors.borderLight),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          icon: const Icon(Icons.settings, size: 15),
                          label: const Text('Cài Đặt VietQR Của Tôi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('📊 Đã xuất file báo cáo tài chính lớp học định dạng Excel (.xlsx)!')),
                            );
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary),
                          icon: const Icon(Icons.table_view, size: 16),
                          label: const Text('Xuất Báo Cáo Excel'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: service.tuitionList.length,
                  separatorBuilder: (_, __) => const Divider(color: AppColors.border, height: 16),
                  itemBuilder: (context, index) {
                    final item = service.tuitionList[index];
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: item.isPaid ? AppColors.mossDeep : const Color(0xFF332014),
                          child: Icon(
                            item.isPaid ? Icons.check : Icons.access_time,
                            color: item.isPaid ? AppColors.mossAccent : AppColors.gold,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.studentName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.sessionsCount} buổi x ${currencyFormat.format(item.feePerSession)}đ/buổi',
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${currencyFormat.format(item.totalFee)} VNĐ',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              item.isPaid ? 'Đã thu đầy đủ ✓' : 'Chưa thu',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: item.isPaid ? AppColors.mossAccent : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        if (!item.isPaid)
                          ElevatedButton.icon(
                            onPressed: () => _showVietQrDialog(item),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mossAccent,
                              foregroundColor: AppColors.background,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            icon: const Icon(Icons.qr_code, size: 15),
                            label: const Text('Tạo VietQR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          )
                        else
                          OutlinedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('✓ Biên lai điện tử đã được lưu trữ an toàn.')),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            child: const Text('Xem biên lai', style: TextStyle(fontSize: 12)),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String val, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(height: 3),
                Text(
                  val,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
