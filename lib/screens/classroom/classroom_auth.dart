import 'package:flutter/material.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import 'classroom_widgets.dart';

class ClassroomAuth extends StatefulWidget {
  const ClassroomAuth({super.key});

  @override
  State<ClassroomAuth> createState() => _ClassroomAuthState();
}

class _ClassroomAuthState extends State<ClassroomAuth> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;
  bool _asTeacher = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final name = _name.text.trim();
    if (_isRegister && name.isEmpty) throw const CloudException('Bạn nhập họ và tên nhé.');
    if (!email.contains('@')) throw const CloudException('Bạn nhập email nhé.');
    if (_isRegister && _password.text.length < 8) {
      throw const CloudException('Mật khẩu cần ít nhất 8 ký tự.');
    }
    if (_password.text.isEmpty) throw const CloudException('Bạn nhập mật khẩu nhé.');

    if (!_isRegister) {
      await CloudApi().signIn(email: email, password: _password.text);
      return;
    }
    final signedIn = await CloudApi().signUp(
      email: email,
      password: _password.text,
      name: name,
      asTeacher: _asTeacher,
    );
    if (!signedIn && mounted) {
      showMessage(context, 'Đã tạo tài khoản. Bạn mở email để xác nhận rồi đăng nhập nhé.');
      setState(() => _isRegister = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClassroomPage(
      maxWidth: 440,
      children: [
        ClassroomCard(
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(
                  _isRegister ? 'Tạo tài khoản' : 'Đăng nhập lớp học',
                  note: _isRegister
                      ? 'Giáo viên tạo lớp và giao đề. Học sinh vào lớp bằng mã giáo viên đưa.'
                      : 'Đề thi và điểm được lưu theo tài khoản, mở ở máy nào cũng thấy.',
                ),
                if (_isRegister) ...[
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Học sinh')),
                      ButtonSegment(value: true, label: Text('Giáo viên')),
                    ],
                    selected: {_asTeacher},
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onSelectionChanged: (value) => setState(() => _asTeacher = value.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _name,
                    autofillHints: const [AutofillHints.name],
                    decoration: const InputDecoration(labelText: 'Họ và tên'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  autofillHints: [_isRegister ? AutofillHints.newPassword : AutofillHints.password],
                  decoration: InputDecoration(labelText: _isRegister ? 'Mật khẩu, ít nhất 8 ký tự' : 'Mật khẩu'),
                ),
                const SizedBox(height: 20),
                ActionButton(label: _isRegister ? 'Tạo tài khoản' : 'Đăng nhập', onPressed: _submit),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(_isRegister ? 'Đã có tài khoản, đăng nhập' : 'Chưa có tài khoản, đăng ký'),
                ),
                if (!_isRegister)
                  Text(
                    'Quên mật khẩu thì báo người quản lý trang để đặt lại',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
