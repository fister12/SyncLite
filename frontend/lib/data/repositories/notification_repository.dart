import '../models/notification.dart';
import '../api/api_client.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0});
  Future<int> getUnreadCount();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> sendTestNotification();
}

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepositoryImpl(this._apiClient);

  @override
  Future<List<NotificationModel>> getNotifications({int limit = 20, int offset = 0}) async {
    try {
      final response = await _apiClient.get(
        '/notifications',
        queryParameters: {
          'limit': limit.toString(),
          'offset': offset.toString(),
        },
      );

      final dynamic notificationsData = response['notifications'];
      final List<dynamic> notificationsList = notificationsData is List ? notificationsData : [];
      return notificationsList
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: ${e.toString()}');
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await _apiClient.get('/notifications/unread-count');
      return response['unreadCount'] as int? ?? 0;
    } catch (e) {
      throw Exception('Failed to fetch unread count: ${e.toString()}');
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await _apiClient.post('/notifications/$notificationId/read', <String, dynamic>{});
    } catch (e) {
      throw Exception('Failed to mark notification as read: ${e.toString()}');
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.post('/notifications/mark-all-read', <String, dynamic>{});
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: ${e.toString()}');
    }
  }

  @override
  Future<void> sendTestNotification() async {
    try {
      await _apiClient.post('/notifications/send-test', <String, dynamic>{});
    } catch (e) {
      throw Exception('Failed to send test notification: ${e.toString()}');
    }
  }
}