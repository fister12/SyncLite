class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:3000/api';
  static const String youtubeChannelId = 'UCwXdFgeE9KYzlDdR7TG9cMw'; // Default channel
  
  // Database
  static const String databaseName = 'streamsync.db';
  static const int databaseVersion = 1;
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String fcmTokenKey = 'fcm_token';
  static const String themeKey = 'theme_mode';
  
  // Notification Settings
  static const String notificationChannelId = 'streamsync_notifications';
  static const String notificationChannelName = 'StreamSync Notifications';
  static const String notificationChannelDescription = 'Notifications for StreamSync Lite';
  
  // Video Settings
  static const int maxVideosToCache = 50;
  static const Duration syncInterval = Duration(minutes: 15);
  static const Duration cacheExpiry = Duration(hours: 24);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const int maxRetryAttempts = 3;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}

class ApiEndpoints {
  // Authentication
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  
  // Videos
  static const String videosLatest = '/videos/latest';
  static String videoById(String id) => '/videos/$id';
  static const String videoProgress = '/videos/progress';
  
  // Users
  static String userFcmToken(String userId) => '/users/$userId/fcm-token';
  static String userProfile(String userId) => '/users/$userId';
  
  // Notifications
  static const String notifications = '/notifications';
  static const String sendTestNotification = '/notifications/send-test';
  static String notificationById(String id) => '/notifications/$id';
  static const String markNotificationRead = '/notifications/mark-read';
  
  // Favorites
  static const String favorites = '/favorites';
  static String favoriteById(String id) => '/favorites/$id';
}

class ErrorMessages {
  static const String networkError = 'Network connection failed. Please check your internet connection.';
  static const String serverError = 'Server error occurred. Please try again later.';
  static const String authenticationError = 'Authentication failed. Please login again.';
  static const String notFoundError = 'Requested resource not found.';
  static const String validationError = 'Invalid input provided.';
  static const String unknownError = 'An unknown error occurred. Please try again.';
  static const String offlineError = 'You are offline. Some features may not be available.';
  static const String cacheError = 'Cache operation failed.';
}