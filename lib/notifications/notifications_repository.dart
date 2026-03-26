import 'package:dio/dio.dart';

import '../core/config.dart';

class NotificationRepository {
  final Dio _dio;

  NotificationRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  Future<List<Map<String, dynamic>>> getNotifications({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get(
        '/notifications',
        queryParameters: {'unread_only': unreadOnly},
      );
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get('/notifications/unread-count');
      return response.data['unreadCount'] ?? 0;
    } catch (e) {
      throw Exception('Failed to fetch unread count: $e');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _dio.patch('/notifications/$notificationId/read');
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _dio.patch('/notifications/mark-all/read');
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _dio.delete('/notifications/$notificationId');
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }
}
