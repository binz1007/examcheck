import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/cloud_config.dart';

/// Lỗi đã viết sẵn bằng tiếng Việt để hiện thẳng cho người dùng.
class CloudException implements Exception {
  final String message;
  const CloudException(this.message);

  @override
  String toString() => message;
}

/// Phiên đăng nhập và mọi lượt gọi tới Supabase.
class CloudApi extends ChangeNotifier {
  static final CloudApi _instance = CloudApi._internal();
  factory CloudApi() => _instance;
  CloudApi._internal();

  static const String _storageKey = 'cloud_session';
  static const Duration _timeout = Duration(seconds: 20);

  String? _accessToken;
  String? _refreshToken;
  DateTime _expiresAt = DateTime.fromMillisecondsSinceEpoch(0);
  Future<void>? _refreshing;

  String userId = '';
  String fullName = '';
  bool isTeacher = false;

  bool get isSignedIn => _accessToken != null && userId.isNotEmpty;

  // ---------- Tài khoản ----------

  /// Mở lại phiên đã lưu. Mất mạng thì ném lỗi để màn hình cho thử lại, không đăng xuất.
  Future<void> restore() async {
    if (isSignedIn || !CloudConfig.isConfigured) return;
    final prefs = await SharedPreferences.getInstance();
    _refreshToken = prefs.getString(_storageKey);
    if (_refreshToken == null) return;
    try {
      await _refresh();
      await _loadProfile();
    } on CloudException {
      _accessToken = null;
      if (_refreshToken != null) rethrow;
    }
  }

  /// Trả về false nếu Supabase còn chờ xác nhận email.
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required bool asTeacher,
  }) async {
    final data = await _auth('signup', {
      'email': email,
      'password': password,
      'data': {'full_name': name, 'role': asTeacher ? 'teacher' : 'student'},
    });
    if (data['access_token'] == null) return false;
    await _openSession(data);
    return true;
  }

  Future<void> signIn({required String email, required String password}) async {
    await _openSession(await _auth('token?grant_type=password', {'email': email, 'password': password}));
  }

  Future<void> signOut() async {
    final token = _accessToken;
    await _clearSession();
    if (token == null) return;
    try {
      await _raw('POST', '/auth/v1/logout?scope=local', token: token);
    } catch (_) {
      // Phiên trên máy đã xoá, máy chủ không phản hồi cũng không sao
    }
  }

  Future<void> _openSession(Map<String, dynamic> data) async {
    await _store(data);
    try {
      await _loadProfile();
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  Future<void> _loadProfile() async {
    final rows = await get('profiles?select=id,role,full_name&id=eq.$userId') as List;
    if (rows.isEmpty) {
      throw const CloudException('Tài khoản chưa có hồ sơ. Hãy chạy supabase/schema.sql trước khi đăng ký.');
    }
    final profile = rows.first as Map<String, dynamic>;
    fullName = profile['full_name'] as String;
    isTeacher = profile['role'] == 'teacher';
    notifyListeners();
  }

  Future<void> _store(Map<String, dynamic> data) async {
    _accessToken = data['access_token'] as String;
    _refreshToken = data['refresh_token'] as String;
    _expiresAt = DateTime.now().add(Duration(seconds: (data['expires_in'] as num).toInt()));
    userId = (data['user'] as Map<String, dynamic>)['id'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, _refreshToken!);
  }

  Future<void> _clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    userId = '';
    fullName = '';
    isTeacher = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }

  /// Nhiều lượt gọi cùng lúc chỉ làm mới phiên một lần.
  Future<void> _refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<void> _doRefresh() async {
    // Thẻ trình duyệt khác có thể vừa đổi khoá làm mới
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final token = prefs.getString(_storageKey) ?? _refreshToken;
    final response = await _raw('POST', '/auth/v1/token?grant_type=refresh_token', body: {'refresh_token': token});
    if (response.statusCode == 200) {
      await _store(jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
      return;
    }
    if (response.statusCode >= 500 || response.statusCode == 429) {
      throw const CloudException('Máy chủ đang bận. Bạn thử lại sau ít phút nhé.');
    }
    await _clearSession();
    throw const CloudException('Phiên đăng nhập đã hết hạn. Bạn đăng nhập lại nhé.');
  }

  Future<Map<String, dynamic>> _auth(String path, Map<String, dynamic> body) async {
    final response = await _raw('POST', '/auth/v1/$path', body: body);
    final data = _decode(response);
    if (response.statusCode >= 300) throw CloudException(_authError(response.statusCode, data));
    return data as Map<String, dynamic>;
  }

  static String _authError(int status, dynamic data) {
    final code = data is Map ? '${data['error_code'] ?? data['code'] ?? ''}' : '';
    return switch (code) {
      'invalid_credentials' => 'Email hoặc mật khẩu không đúng.',
      'user_already_exists' || 'email_exists' => 'Email này đã có tài khoản. Bạn đăng nhập nhé.',
      'weak_password' => 'Mật khẩu quá yếu. Hãy dùng ít nhất 8 ký tự, có cả chữ và số.',
      'email_not_confirmed' => 'Email chưa được xác nhận. Bạn mở hộp thư và bấm vào đường dẫn xác nhận nhé.',
      'email_address_invalid' || 'validation_failed' => 'Email không hợp lệ.',
      'over_email_send_rate_limit' => 'Máy chủ đã gửi hết lượt email xác nhận. Bạn thử lại sau một giờ nhé.',
      'signup_disabled' => 'Máy chủ đang tắt đăng ký tài khoản mới.',
      _ => status == 429
          ? 'Bạn thử quá nhiều lần. Chờ ít phút rồi thử lại nhé.'
          : 'Máy chủ báo lỗi $status. Bạn thử lại sau nhé.',
    };
  }

  // ---------- Dữ liệu ----------

  Future<dynamic> get(String path) => _rest('GET', path);
  Future<dynamic> insert(String table, Map<String, dynamic> row) => _rest('POST', table, body: row);
  Future<dynamic> update(String path, Map<String, dynamic> values) => _rest('PATCH', path, body: values);
  Future<dynamic> delete(String path) => _rest('DELETE', path);
  Future<dynamic> rpc(String name, Map<String, dynamic> args) => _rest('POST', 'rpc/$name', body: args);

  Future<dynamic> _rest(String method, String path, {Map<String, dynamic>? body}) async {
    if (_accessToken == null) throw const CloudException('Bạn cần đăng nhập trước.');
    if (DateTime.now().isAfter(_expiresAt.subtract(const Duration(minutes: 1)))) await _refresh();

    var response = await _raw(method, '/rest/v1/$path', body: body, token: _accessToken);
    if (response.statusCode == 401) {
      await _refresh();
      response = await _raw(method, '/rest/v1/$path', body: body, token: _accessToken);
    }
    final data = _decode(response);
    if (response.statusCode < 300) return data;

    // P0001 là lỗi do schema.sql chủ động báo, đã viết cho người dùng đọc
    if (data is Map && data['code'] == 'P0001') throw CloudException('${data['message']}');
    if (response.statusCode == 403) throw const CloudException('Bạn không có quyền làm việc này.');
    throw CloudException('Máy chủ báo lỗi ${response.statusCode}. Bạn thử lại sau nhé.');
  }

  static dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw const CloudException('Máy chủ trả về dữ liệu không đọc được.');
    }
  }

  Future<http.Response> _raw(String method, String path, {Map<String, dynamic>? body, String? token}) async {
    final request = http.Request(method, Uri.parse('${CloudConfig.url}$path'))
      ..headers['apikey'] = CloudConfig.publishableKey
      ..headers['Content-Type'] = 'application/json'
      ..headers['Prefer'] = 'return=representation';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    try {
      return await request.send().then(http.Response.fromStream).timeout(_timeout);
    } on TimeoutException {
      throw const CloudException('Máy chủ phản hồi quá lâu. Bạn thử lại nhé.');
    } catch (_) {
      throw const CloudException('Không kết nối được máy chủ. Bạn kiểm tra mạng rồi thử lại nhé.');
    }
  }
}
