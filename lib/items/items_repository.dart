import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/item.dart';
import '../services/api_client.dart';

class ItemsRepository {
  ItemsRepository(this._dio);

  final Dio _dio;

  Future<List<Item>> getItems({
    ItemStatus? status,
    int page = 1,
    int limit = 10,
    String? query,
    String? category,
    String? location,
    String? dateFrom,
    String? dateTo,
    String? statusFilter,
    bool? mine,
  }) async {
    final response = await _dio.get('/items', queryParameters: {
      if (status != null) 'status': status.apiValue,
      'page': page,
      'limit': limit,
      if (query != null) 'query': query,
      if (category != null) 'category': category,
      if (location != null) 'location': location,
      if (dateFrom != null) 'dateFrom': dateFrom,
      if (dateTo != null) 'dateTo': dateTo,
      if (statusFilter != null) 'statusFilter': statusFilter,
      if (mine != null) 'mine': mine,
    });

    final data = response.data as List<dynamic>;
    return data.map((item) => Item.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Item> getItem(String id) async {
    final response = await _dio.get('/items/$id');
    return Item.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Item> createItem({
    required String title,
    required String description,
    required String category,
    required ItemStatus status,
    required String location,
    required DateTime date,
    XFile? imageFile,
  }) async {
    MultipartFile? multipartFile;
    if (imageFile != null) {
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        multipartFile = MultipartFile.fromBytes(
          bytes,
          filename: imageFile.name,
        );
      } else {
        multipartFile = await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.name,
        );
      }
    }

    final formData = FormData.fromMap({
      'title': title,
      'description': description,
      'category': category,
      'status': status.apiValue,
      'location': location,
      'date': date.toIso8601String(),
      if (multipartFile != null) 'image': multipartFile,
    });

    final response = await _dio.post('/items', data: formData);
    return Item.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Item> updateItem(String id, Map<String, dynamic> payload) async {
    final response = await _dio.put('/items/$id', data: payload);
    return Item.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteItem(String id) async {
    await _dio.delete('/items/$id');
  }

  Future<Item> markReturned(String id) async {
    final response = await _dio.patch('/items/$id/return');
    return Item.fromJson(response.data as Map<String, dynamic>);
  }
}

final itemsRepositoryProvider = Provider<ItemsRepository>((ref) {
  return ItemsRepository(ref.read(dioProvider));
});
