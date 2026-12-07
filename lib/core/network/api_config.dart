class ApiConfig {
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String defaultProductionUrl =
      'https://front-end-admin-pasar-gamma.vercel.app';

  static String get baseUrl {
    final configured = _configuredBaseUrl.trim();
    if (configured.isNotEmpty) {
      return configured.replaceFirst(RegExp(r'/$'), '');
    }

    return defaultProductionUrl;
  }

  static const Map<String, String> getHeaders = {
    'Accept': 'application/json',
  };

  static const Map<String, String> jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
