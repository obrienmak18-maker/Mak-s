class AppConstants {
  static const String appName = 'MonVPN';
  static const String appVersion = '1.0.0';

  // VPN Configuration
  static const int defaultPort = 51820;
  static const String defaultProtocol = 'wireguard';
  static const int maxReconnectAttempts = 5;
  static const Duration connectionTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';
  static const String lastServerKey = 'last_server_id';
  static const String lastProfileKey = 'last_profile_id';

  // File Extensions
  static const String profileExtension = '.monvpn';

  // Security
  static const int minPasswordLength = 6;
  static const int sessionTimeoutMinutes = 60;

  // Stats
  static const int maxHistoryItems = 50;
  static const int statsRefreshIntervalSeconds = 3;
}
