import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/press_effect.dart';

class TeacherAuthScreen extends StatefulWidget {
  final bool initialIsRegister;
  final bool initialIsStudent;
  final VoidCallback? onSuccess;
  final VoidCallback? onOpenStudentRoom;

  const TeacherAuthScreen({
    super.key,
    this.initialIsRegister = true,
    this.initialIsStudent = false,
    this.onSuccess,
    this.onOpenStudentRoom,
  });

  @override
  State<TeacherAuthScreen> createState() => _TeacherAuthScreenState();
}

class _TeacherAuthScreenState extends State<TeacherAuthScreen>
    with SingleTickerProviderStateMixin {
  final service = DataService();
  late TabController _tabController;

  // Active Role: false = Giáo Viên, true = Học Sinh
  late bool _isStudentRole;

  // Dedicated ScrollControllers for always-visible scrollbars
  final _teacherRegisterScroll = ScrollController();
  final _teacherLoginScroll = ScrollController();
  final _studentRegisterScroll = ScrollController();
  final _studentLoginScroll = ScrollController();

  // Teacher Register Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _schoolController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _selectedSubject = 'Toán Học';

  // Teacher Login Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _rememberMe = true;

  // Student Register Controllers
  final _stuNameController = TextEditingController(text: 'Nguyễn Minh An');
  final _stuCodeController = TextEditingController(text: 'HS-1201');
  final _stuSchoolController = TextEditingController(text: 'THPT Chuyên Hà Nội - Amsterdam');
  final _stuPhoneController = TextEditingController(text: '0912 345 678');
  final _stuPasswordController = TextEditingController(text: '123456');
  final _stuConfirmPasswordController = TextEditingController(text: '123456');
  String _selectedStuClass = 'Lớp 12A1';

  // Student Login Controllers
  final _stuLoginCodeController = TextEditingController(text: 'HS-1201');
  final _stuLoginPasswordController = TextEditingController(text: '123456');

  final List<String> subjects = [
    'Toán Học',
    'Tiếng Anh',
    'Vật Lý',
    'Hóa Học',
    'Ngữ Văn',
    'Sinh Học',
    'Lịch Sử',
    'Tin Học',
    'Địa Lý',
    'Khoa học tự nhiên',
  ];

  @override
  void initState() {
    super.initState();
    _isStudentRole = widget.initialIsStudent;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialIsRegister ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _teacherRegisterScroll.dispose();
    _teacherLoginScroll.dispose();
    _studentRegisterScroll.dispose();
    _studentLoginScroll.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _schoolController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();

    _stuNameController.dispose();
    _stuCodeController.dispose();
    _stuSchoolController.dispose();
    _stuPhoneController.dispose();
    _stuPasswordController.dispose();
    _stuConfirmPasswordController.dispose();
    _stuLoginCodeController.dispose();
    _stuLoginPasswordController.dispose();
    super.dispose();
  }

  // =========================================================================
  // TEACHER HANDLERS
  // =========================================================================
  void _handleRegister() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final school = _schoolController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (name.isEmpty) {
      _showError('Vui lòng nhập họ và tên giáo viên');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showError('Vui lòng nhập địa chỉ email hợp lệ');
      return;
    }
    if (phone.isEmpty) {
      _showError('Vui lòng nhập số điện thoại để liên kết Zalo phụ huynh');
      return;
    }
    if (password.length < 6) {
      _showError('Mật khẩu bảo mật phải có ít nhất 6 ký tự');
      return;
    }
    if (password != confirm) {
      _showError('Mật khẩu xác nhận không trùng khớp');
      return;
    }

    service.registerTeacher(
      name: name,
      email: email,
      phone: phone,
      schoolName: school.isNotEmpty ? school : 'Trường THPT',
      subject: _selectedSubject,
      password: password,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.positive),
        ),
        content: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.positive),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Chúc mừng Thầy/Cô $name đã đăng ký thành công tài khoản giáo viên',
                style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.onSuccess != null) {
      widget.onSuccess!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _handleLogin() {
    final emailOrPhone = _loginEmailController.text.trim();
    final password = _loginPasswordController.text;

    if (emailOrPhone.isEmpty) {
      _showError('Vui lòng nhập email hoặc số điện thoại giáo viên');
      return;
    }
    if (password.isEmpty) {
      _showError('Vui lòng nhập mật khẩu');
      return;
    }

    service.loginTeacher(
      emailOrPhone: emailOrPhone,
      password: password,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        content: Text('Đăng nhập thành công. Chào mừng ${service.currentTeacher?.name} trở lại Studio.'),
      ),
    );

    if (widget.onSuccess != null) {
      widget.onSuccess!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // =========================================================================
  // STUDENT HANDLERS
  // =========================================================================
  void _handleStudentRegister() {
    final name = _stuNameController.text.trim();
    final code = _stuCodeController.text.trim();
    final phone = _stuPhoneController.text.trim();
    final school = _stuSchoolController.text.trim();
    final password = _stuPasswordController.text;
    final confirm = _stuConfirmPasswordController.text;

    if (name.isEmpty) {
      _showError('Vui lòng nhập họ và tên học sinh');
      return;
    }
    if (code.isEmpty) {
      _showError('Vui lòng nhập mã học sinh / số báo danh');
      return;
    }
    if (phone.isEmpty) {
      _showError('Vui lòng nhập số điện thoại để phụ huynh nhận báo điểm Zalo');
      return;
    }
    if (password.length < 4) {
      _showError('Mật khẩu học sinh phải có ít nhất 4 ký tự');
      return;
    }
    if (password != confirm) {
      _showError('Mật khẩu xác nhận không trùng khớp');
      return;
    }

    service.registerStudent(
      name: name,
      code: code,
      className: _selectedStuClass,
      schoolName: school,
      phone: phone,
      password: password,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.positive),
        ),
        content: Row(
          children: [
            Icon(Icons.school, color: AppColors.textMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đăng ký thành công học sinh $name ($code - $_selectedStuClass). Sẵn sàng làm bài thi & bài tập.',
                style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );

    Navigator.of(context).maybePop();
    if (widget.onOpenStudentRoom != null) {
      widget.onOpenStudentRoom!();
    } else if (widget.onSuccess != null) {
      widget.onSuccess!();
    }
  }

  void _handleStudentLogin() {
    final codeOrPhone = _stuLoginCodeController.text.trim();
    final password = _stuLoginPasswordController.text;

    if (codeOrPhone.isEmpty) {
      _showError('Vui lòng nhập mã học sinh hoặc số điện thoại');
      return;
    }
    if (password.isEmpty) {
      _showError('Vui lòng nhập mật khẩu');
      return;
    }

    service.loginStudent(
      codeOrPhone: codeOrPhone,
      password: password,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.mossDeep,
        content: Text('Đăng nhập thành công học sinh ${service.currentStudent?.name}. Đang mở Cổng làm bài thi & bài tập.'),
      ),
    );

    Navigator.of(context).maybePop();
    if (widget.onOpenStudentRoom != null) {
      widget.onOpenStudentRoom!();
    } else if (widget.onSuccess != null) {
      widget.onSuccess!();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.elevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.danger),
        ),
        content: Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.danger),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: TextStyle(color: AppColors.textPrimary))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    // Bounded height so it never cuts off or overflows outside the browser viewport
    final dialogHeight = isMobile
        ? (screenHeight * 0.94).clamp(460.0, 720.0)
        : (screenHeight * 0.88).clamp(500.0, 720.0);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: dialogHeight,
        ),
        child: Container(
          height: dialogHeight,
          margin: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 20,
            vertical: isMobile ? 8 : 16,
          ),
          padding: EdgeInsets.all(isMobile ? 14 : 24),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
            border: Border.all(color: AppColors.borderLight, width: 1.5),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  // Logo & Brand Header (Compact)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.mossAccent),
                        ),
                        child: Icon(
                          _isStudentRole ? Icons.school : Icons.person_pin,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isStudentRole
                                ? 'Cổng tài khoản học sinh'
                                : 'Studio xác thực giáo viên',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            _isStudentRole
                                ? 'Đăng ký vào làm bài thi & bài tập giáo viên giao'
                                : 'Đăng ký quản lý lớp, soạn đề & tự động chấm bài thi AI',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ROLE SWITCHER: [ 👨‍🏫 Tôi là Giáo Viên ] vs [ 🎓 Tôi là Học Sinh ]
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: PressEffect(
                            child: InkWell(
                              onTap: () {
                                setState(() => _isStudentRole = false);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: !_isStudentRole ? AppColors.mossPrimary : AppColors.mossPrimary.withValues(alpha: 0),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.co_present_rounded,
                                      size: 16,
                                      color: !_isStudentRole ? Colors.white : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Tôi là giáo viên',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: !_isStudentRole ? Colors.white : AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: PressEffect(
                            child: InkWell(
                              onTap: () {
                                setState(() => _isStudentRole = true);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: _isStudentRole ? AppColors.mossPrimary : AppColors.mossPrimary.withValues(alpha: 0),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.school_rounded,
                                      size: 16,
                                      color: _isStudentRole ? Colors.white : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Tôi là học sinh',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: _isStudentRole ? Colors.white : AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Tab Bar (Đăng Ký vs Đăng Nhập)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: TabBar(
                        splashBorderRadius: BorderRadius.circular(8),
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: AppColors.mossDeep,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.5)),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: AppColors.mossLight,
                        unselectedLabelColor: AppColors.textMuted,
                        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        tabs: [
                          Tab(
                            text: _isStudentRole
                                ? 'Đăng ký học sinh mới'
                                : 'Đăng ký giáo viên',
                          ),
                          Tab(
                            text: _isStudentRole
                                ? 'Học sinh đăng nhập'
                                : 'Đăng nhập giáo viên',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // SCROLLABLE TAB BAR VIEW WITH VISIBLE SCROLLBAR
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _isStudentRole ? _buildStudentRegisterForm() : _buildRegisterForm(),
                        _isStudentRole ? _buildStudentLoginForm() : _buildLoginForm(),
                      ],
                    ),
                  ),
                ],
              ),

              // Top-right Close X button
              Positioned(
                top: -8,
                right: -8,
                child: PressEffect(
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close, color: AppColors.textMuted, size: 20),
                    tooltip: 'Đóng',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // WIDGET: STUDENT REGISTRATION FORM (WITH VISIBLE SCROLLBAR)
  // =========================================================================
  Widget _buildStudentRegisterForm() {
    return RawScrollbar(
      controller: _studentRegisterScroll,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 7.0,
      radius: const Radius.circular(4),
      thumbColor: AppColors.mossAccent,
      trackColor: AppColors.canvas,
      trackBorderColor: AppColors.border,
      interactive: true,
      child: SingleChildScrollView(
        controller: _studentRegisterScroll,
        padding: const EdgeInsets.only(right: 14, top: 4, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Họ và tên học sinh *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stuNameController,
                        decoration: const InputDecoration(
                          hintText: 'VD: Nguyễn Minh An',
                          prefixIcon: Icon(Icons.badge, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mã học sinh / SBD *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stuCodeController,
                        decoration: const InputDecoration(
                          hintText: 'VD: HS-1201',
                          prefixIcon: Icon(Icons.numbers, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lớp học *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStuClass,
                            dropdownColor: AppColors.card,
                            isExpanded: true,
                            style: AppTheme.withFont(TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                            items: service.availableClasses
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedStuClass = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SĐT nhận Zalo báo điểm *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stuPhoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'VD: 0912 345 678',
                          prefixIcon: Icon(Icons.phone_android, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Text('Trường học đang theo học', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _stuSchoolController,
              decoration: const InputDecoration(
                hintText: 'VD: THPT Chuyên Hà Nội - Amsterdam',
                prefixIcon: Icon(Icons.account_balance, size: 18),
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mật khẩu đăng nhập *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stuPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Tối thiểu 4 ký tự',
                          prefixIcon: Icon(Icons.lock_outline, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nhập lại mật khẩu *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stuConfirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Xác nhận lại',
                          prefixIcon: Icon(Icons.lock, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Register Action Button
            SizedBox(
              width: double.infinity,
              child: PressEffect(
                child: ElevatedButton.icon(
                  onPressed: _handleStudentRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.school, size: 20),
                  label: Text(
                    'Đăng ký tài khoản học sinh & vào làm bài ngay',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Close button
            Center(
              child: PressEffect(
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.close, size: 16, color: AppColors.textMuted),
                  label: Text('Thoát ra / Để sau', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // WIDGET: STUDENT LOGIN FORM (WITH VISIBLE SCROLLBAR)
  // =========================================================================
  Widget _buildStudentLoginForm() {
    return RawScrollbar(
      controller: _studentLoginScroll,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 7.0,
      radius: const Radius.circular(4),
      thumbColor: AppColors.mossAccent,
      trackColor: AppColors.canvas,
      trackBorderColor: AppColors.border,
      interactive: true,
      child: SingleChildScrollView(
        controller: _studentLoginScroll,
        padding: const EdgeInsets.only(right: 14, top: 4, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mã học sinh hoặc Số điện thoại *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _stuLoginCodeController,
              decoration: const InputDecoration(
                hintText: 'Nhập mã học sinh (VD: HS-1201) hoặc SĐT',
                prefixIcon: Icon(Icons.account_circle_outlined, size: 18),
              ),
            ),
            const SizedBox(height: 14),

            Text('Mật khẩu tài khoản *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _stuLoginPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Nhập mật khẩu',
                prefixIcon: Icon(Icons.lock_outline, size: 18),
              ),
            ),
            const SizedBox(height: 16),

            // Quick pick test students
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flash_on, color: AppColors.textMuted, size: 15),
                      SizedBox(width: 6),
                      Text(
                        'Tài khoản học sinh có sẵn trong lớp:',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: service.registeredStudents.take(2).map((s) {
                      return PressEffect(
                        child: InkWell(
                          onTap: () {
                            _stuLoginCodeController.text = s.code;
                            _stuLoginPasswordController.text = s.password;
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.mossAccent.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              '${s.name} (${s.code})',
                              style: TextStyle(fontSize: 11, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Submit Login
            SizedBox(
              width: double.infinity,
              child: PressEffect(
                child: ElevatedButton.icon(
                  onPressed: _handleStudentLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(Icons.login, size: 20),
                  label: Text(
                    'Đăng nhập & vào làm bài thi / bài tập',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Center(
              child: PressEffect(
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.close, size: 16, color: AppColors.textMuted),
                  label: Text('Thoát ra / Để sau', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // WIDGET: TEACHER REGISTRATION FORM (WITH VISIBLE SCROLLBAR)
  // =========================================================================
  Widget _buildRegisterForm() {
    return RawScrollbar(
      controller: _teacherRegisterScroll,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 7.0,
      radius: const Radius.circular(4),
      thumbColor: AppColors.mossAccent,
      trackColor: AppColors.canvas,
      trackBorderColor: AppColors.border,
      interactive: true,
      child: SingleChildScrollView(
        controller: _teacherRegisterScroll,
        padding: const EdgeInsets.only(right: 14, top: 4, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Họ và tên giáo viên *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'VD: ThS. Nguyễn Đình Hùng',
                          prefixIcon: Icon(Icons.person_outline, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Số điện thoại (Zalo) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'VD: 0912 345 678',
                          prefixIcon: Icon(Icons.phone_outlined, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Email trường / cá nhân *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'giaovien@edu.vn',
                          prefixIcon: Icon(Icons.email_outlined, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Môn giảng dạy chính *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.canvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSubject,
                            dropdownColor: AppColors.card,
                            isExpanded: true,
                            style: AppTheme.withFont(TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
                            items: subjects
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedSubject = v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Text('Trường học / Trung tâm bồi dưỡng', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _schoolController,
              decoration: const InputDecoration(
                hintText: 'VD: THPT Chuyên Lê Hồng Phong / Trung Tâm Luyện Thi Quốc Gia',
                prefixIcon: Icon(Icons.account_balance_outlined, size: 18),
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mật khẩu bảo mật *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Ít nhất 6 ký tự',
                          prefixIcon: Icon(Icons.lock_outline, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Xác nhận mật khẩu *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Nhập lại mật khẩu',
                          prefixIcon: Icon(Icons.lock_reset, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: PressEffect(
                child: ElevatedButton.icon(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(Icons.arrow_forward, size: 20),
                  label: Text(
                    'Đăng ký tài khoản & bắt đầu dùng Studio',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Center(
              child: PressEffect(
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.close, size: 16, color: AppColors.textMuted),
                  label: Text('Thoát ra / Để sau', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // WIDGET: TEACHER LOGIN FORM (WITH VISIBLE SCROLLBAR)
  // =========================================================================
  Widget _buildLoginForm() {
    return RawScrollbar(
      controller: _teacherLoginScroll,
      thumbVisibility: true,
      trackVisibility: true,
      thickness: 7.0,
      radius: const Radius.circular(4),
      thumbColor: AppColors.mossAccent,
      trackColor: AppColors.canvas,
      trackBorderColor: AppColors.border,
      interactive: true,
      child: SingleChildScrollView(
        controller: _teacherLoginScroll,
        padding: const EdgeInsets.only(right: 14, top: 4, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email hoặc Số điện thoại giáo viên *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _loginEmailController,
              decoration: const InputDecoration(
                hintText: 'VD: hung.nguyen@thptchuyen.edu.vn hoặc 0912345678',
                prefixIcon: Icon(Icons.mail_outline, size: 18),
              ),
            ),
            const SizedBox(height: 14),

            Text('Mật khẩu *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _loginPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Nhập mật khẩu',
                prefixIcon: Icon(Icons.lock_outline, size: 18),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      activeColor: AppColors.mossAccent,
                      checkColor: AppColors.background,
                      onChanged: (v) => setState(() => _rememberMe = v ?? true),
                    ),
                    Text('Ghi nhớ đăng nhập', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                PressEffect(
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mã OTP xác thực đặt lại mật khẩu đã được gửi đến Zalo số điện thoại')),
                      );
                    },
                    child: Text('Quên mật khẩu?', style: TextStyle(fontSize: 12, color: AppColors.mossAccent)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick pick test teacher
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tài khoản mẫu: ${service.currentTeacher?.email} (Mật khẩu bất kỳ)',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                  PressEffect(
                    child: TextButton(
                      onPressed: () {
                        _loginEmailController.text = service.currentTeacher?.email ?? 'hung.nguyen@thptchuyen.edu.vn';
                        _loginPasswordController.text = '123456';
                      },
                      child: Text('Điền mẫu', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.mossLight)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Submit Login Button
            SizedBox(
              width: double.infinity,
              child: PressEffect(
                child: ElevatedButton.icon(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mossPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(Icons.login, size: 20),
                  label: Text(
                    'Đăng nhập Studio giáo viên',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Center(
              child: PressEffect(
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.close, size: 16, color: AppColors.textMuted),
                  label: Text('Thoát ra / Để sau', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
