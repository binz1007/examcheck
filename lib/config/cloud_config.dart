/// Địa chỉ máy chủ Supabase, truyền vào lúc build bằng --dart-define.
/// Khoá publishable được phép công khai: quyền truy cập do supabase/schema.sql quyết định.
/// Không bao giờ đưa khoá secret hay service_role vào đây.
class CloudConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isConfigured => url.startsWith('https://') && publishableKey.isNotEmpty;
}
