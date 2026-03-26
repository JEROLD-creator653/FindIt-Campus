import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_client.dart';
import 'notifications_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(dio: ref.read(dioProvider)),
);

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(notificationRepositoryProvider).getNotifications();
});

final unreadCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(notificationRepositoryProvider).getUnreadCount();
});

class NotificationController extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final NotificationRepository _repository;

  NotificationController(this._repository) : super(const AsyncValue.loading());

  Future<void> fetchNotifications({bool unreadOnly = false}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repository.getNotifications(unreadOnly: unreadOnly),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markAsRead(notificationId);
    await fetchNotifications();
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
    await fetchNotifications();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _repository.deleteNotification(notificationId);
    await fetchNotifications();
  }
}

final notificationControllerProvider = StateNotifierProvider<
    NotificationController,
    AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return NotificationController(ref.watch(notificationRepositoryProvider));
});
