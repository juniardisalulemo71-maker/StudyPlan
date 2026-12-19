/// Konfigurasi endpoint backend StudyPlan.
/// Untuk XAMPP, salin backend/studyplan_api ke htdocs/studyplan_api.
class AppConfig {
  AppConfig._();

  static const String baseUrl = 'http://localhost/studyplan_api';

  static Uri endpoint(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath');
  }
}
