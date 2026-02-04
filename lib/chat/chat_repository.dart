import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/message.dart';
import '../services/api_client.dart';

class ChatRepository {
  ChatRepository(this._dio);

  final Dio _dio;

  Future<List<Message>> getMessages(String itemId) async {
    final response = await _dio.get('/messages/$itemId');
    final data = response.data as List<dynamic>;
    return data.map((msg) => Message.fromJson(msg as Map<String, dynamic>)).toList();
  }

  Future<Message> sendMessage({
    required String receiverId,
    required String itemId,
    required String message,
  }) async {
    final response = await _dio.post('/messages', data: {
      'receiverId': receiverId,
      'itemId': itemId,
      'message': message,
    });
    return Message.fromJson(response.data as Map<String, dynamic>);
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.read(dioProvider));
});
