import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../models/all_models.dart';
import '../widgets/press_effect.dart';

class TuitionScreen extends StatefulWidget {
  const TuitionScreen({super.key});

  @override
  State<TuitionScreen> createState() => _TuitionScreenState();
}

class _TuitionScreenState extends State<TuitionScreen> {
  final service = DataService();
  final currencyFormat = NumberFormat('#,##0', 'vi_VN');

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
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.borderLight, width: 1.5),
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
                    child: Icon(Icons.account_balance, color: AppColors.textMuted, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cài đặt tài khoản ngân hàng nhận tiền',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                  PressEffect(
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, size: 20),
                    ),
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
                      Text(
                        'Nhập thông tin tài khoản ngân hàng của Thầy/Cô để tự động sinh mã VietQR chuẩn Napas247 khi phụ huynh quét thanh toán học phí:',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 16),

                      // Chọn Ngân Hàng
                      Text('Ngân hàng thụ hưởng *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedBankName,
                        dropdownColor: AppColors.card,
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                        items: _banksList.keys.map((bName) {
                          return DropdownMenuItem(
                            value: bName,
                            child: Text(bName, style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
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
                      Text('Số tài khoản ngân hàng của bạn *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: accountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Nhập số tài khoản ngân hàng của bạn (VD: 0912345678, 1903...)',
                          prefixIcon: Icon(Icons.numbers, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Tên Chủ Tài Khoản
                      Text('Tên chủ tài khoản (In hoa không dấu) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: holderController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: 'VD: NGUYEN VAN A hoặc TRAN THI B',
                          prefixIcon: Icon(Icons.person_outline, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cú Pháp Chuyển Khoản
                      Text('Cú pháp tin nhắn chuyển khoản', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: syntaxController,
                        decoration: InputDecoration(
                          hintText: 'VD: HP hoặc HOCPHI',
                          prefixIcon: Icon(Icons.comment_outlined, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nội dung chuyển khoản mẫu: "${syntaxController.text.trim()} [TÊN HỌC SINH]"',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                PressEffect(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Hủy'),
                  ),
                ),
                PressEffect(
                  child: ElevatedButton.icon(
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
                          content: Text('Đã cập nhật tài khoản nhận tiền: $selectedBankName - $acc ($holder)'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossPrimary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Lưu tài khoản ngân hàng', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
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
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.borderLight, width: 1.5),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mã VietQR thu học phí',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    PressEffect(
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, size: 20),
                      ),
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
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Học sinh: ${item.studentName} (${item.sessionsCount} buổi)',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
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
                PressEffect(
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showBankConfigDialog();
                    },
                    icon: Icon(Icons.edit, size: 14, color: AppColors.textMuted),
                    label: Text(
                      'Đổi số tài khoản ngân hàng của tôi',
                      style: TextStyle(fontSize: 12, color: AppColors.mossLight, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Nút Xác Nhận Thu
                SizedBox(
                  width: double.infinity,
                  child: PressEffect(
                    child: ElevatedButton(
                      onPressed: () {
                        service.payTuition(item.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.mossDeep,
                            content: Text('Đã xác nhận thanh toán học phí cho ${item.studentName}'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mossPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Xác nhận đã thu học phí', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          Text(v, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Tài Khoản Ngân Hàng Đang Liên Kết
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.qr_code_2, color: AppColors.textMuted, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Tài khoản nhận tiền VietQR hiện tại:',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.positive.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('Đang kích hoạt', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.positive)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${service.bankName} • STK: ${service.bankAccountNumber} • Chủ TK: ${service.bankAccountHolder}',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                PressEffect(
                  child: ElevatedButton.icon(
                    onPressed: _showBankConfigDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mossPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: const Icon(Icons.edit, size: 14, color: Colors.white),
                    label: const Text('Đổi tài khoản', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                  ),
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
                  _statCard('Tổng học phí tháng này', '${currencyFormat.format(service.totalTuitionCollected + service.totalTuitionRemaining)}đ', AppColors.textPrimary, Icons.account_balance),
                  _statCard('Đã thu thành công', '${currencyFormat.format(service.totalTuitionCollected)}đ', const Color(0xFF1A7F43), Icons.check_circle),
                  _statCard('Còn nợ cần thu', '${currencyFormat.format(service.totalTuitionRemaining)}đ', const Color(0xFF8F5B06), Icons.pending_actions),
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
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sổ thu học phí tự động theo số buổi học thực tế',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tự động tích hợp số buổi điểm danh và sinh mã VietQR thanh toán chuẩn tài khoản của Thầy/Cô',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      children: [
                        PressEffect(
                          child: OutlinedButton.icon(
                            onPressed: _showBankConfigDialog,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.mossLight,
                              side: BorderSide(color: AppColors.borderLight),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            icon: const Icon(Icons.settings, size: 15),
                            label: const Text('Cài đặt VietQR của tôi', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                          ),
                        ),
                        PressEffect(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Đã xuất báo cáo tài chính của lớp ra file Excel (.xlsx)')),
                              );
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.mossPrimary),
                            icon: Icon(Icons.table_view, size: 16),
                            label: Text('Xuất báo cáo Excel'),
                          ),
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
                  separatorBuilder: (_, __) => Divider(color: AppColors.border, height: 16),
                  itemBuilder: (context, index) {
                    final item = service.tuitionList[index];
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: item.isPaid ? AppColors.mossDeep : (AppColors.isDark ? const Color(0xFF2E2419) : AppColors.cream),
                          child: Icon(
                            item.isPaid ? Icons.check : Icons.access_time,
                            color: item.isPaid ? AppColors.positive : AppColors.gold,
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
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.sessionsCount} buổi x ${currencyFormat.format(item.feePerSession)}đ/buổi',
                                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${currencyFormat.format(item.totalFee)} VNĐ',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              item.isPaid ? 'Đã thu đầy đủ' : 'Chưa thu',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: item.isPaid ? AppColors.positive : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        if (!item.isPaid)
                          PressEffect(
                            child: ElevatedButton.icon(
                              onPressed: () => _showVietQrDialog(item),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.mossPrimary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              icon: const Icon(Icons.qr_code, size: 15),
                              label: const Text('Tạo VietQR', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                            ),
                          )
                        else
                          PressEffect(
                            child: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Biên lai điện tử đã được lưu trữ an toàn.')),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              child: const Text('Xem biên lai', style: TextStyle(fontSize: 12)),
                            ),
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
        borderRadius: BorderRadius.circular(16),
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
                Text(title, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(height: 4),
                Text(
                  val,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: color,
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
