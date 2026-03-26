import 'package:dio/dio.dart';

import '../core/config.dart';

class RatingRepository {
  final Dio _dio;

  RatingRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  Future<Map<String, dynamic>> getUserRating(String userId) async {
    try {
      final response = await _dio.get('/ratings/users/$userId/rating');
      return response.data ?? {};
    } catch (e) {
      throw Exception('Failed to fetch user rating: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserRatings(String userId) async {
    try {
      final response = await _dio.get('/ratings/users/$userId');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw Exception('Failed to fetch user ratings: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getItemRatings(String itemId) async {
    try {
      final response = await _dio.get('/ratings/items/$itemId/ratings');
      return List<Map<String, dynamic>>.from(response.data ?? []);
    } catch (e) {
      throw Exception('Failed to fetch item ratings: $e');
    }
  }

  Future<void> submitRating({
    required String ratedUserId,
    required int rating,
    String? itemId,
    String? comment,
  }) async {
    try {
      await _dio.post(
        '/ratings',
        data: {
          'rated_user_id': ratedUserId,
          'item_id': itemId,
          'rating': rating,
          'comment': comment,
        },
      );
    } catch (e) {
      throw Exception('Failed to submit rating: $e');
    }
  }
}
