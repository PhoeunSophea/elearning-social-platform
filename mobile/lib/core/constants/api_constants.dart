class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://127.0.0.1:5000';

  static const String loginPath = '/api/v1/mobile/auth/login';
  static const String registerPath = '/api/v1/mobile/users/register';
  static const String meProfilePath = '/api/v1/mobile/users/me';
  static const String meStatsPath = '/api/v1/mobile/users/me/stats';

  static const String postsPath = '/api/v1/mobile/posts';
}
