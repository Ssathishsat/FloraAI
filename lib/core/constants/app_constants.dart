class AppConstants {
  AppConstants._();
  static const String appName = 'FloraAI';
  static const String appVersion = '1.0.0';
  static const String baseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000');
  static const String apiPrefix = '/api';
  static const String authRegister = '$apiPrefix/auth/register';
  static const String authLogin = '$apiPrefix/auth/login';
  static const String authProfile = '$apiPrefix/auth/profile';
  static const String plantsIdentify = '$apiPrefix/plants/identify';
  static const String plantsSearch = '$apiPrefix/plants/search';
  static const String chatMessage = '$apiPrefix/chat/message';
  static const String chatImageMessage = '$apiPrefix/chat/image-message';
  static const String chatHistory = '$apiPrefix/chat/history';
  static const String plantHistory = '$apiPrefix/plant-history';
  static const String feedback = '$apiPrefix/feedback';
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String languageKey = 'selected_language';
  static const String onboardingKey = 'onboarding_complete';
  static const int maxImageSizeBytes = 10 * 1024 * 1024;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 60);
}
