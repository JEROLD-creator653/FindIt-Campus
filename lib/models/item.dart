import 'package:intl/intl.dart';

import '../core/config.dart';

enum ItemStatus { lost, found, returned }

enum ItemCategory { electronics, idCard, clothing, accessories, books, other }

extension ItemStatusX on ItemStatus {
  String get apiValue {
    switch (this) {
      case ItemStatus.lost:
        return 'LOST';
      case ItemStatus.found:
        return 'FOUND';
      case ItemStatus.returned:
        return 'RETURNED';
    }
  }

  static ItemStatus fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'FOUND':
        return ItemStatus.found;
      case 'RETURNED':
        return ItemStatus.returned;
      default:
        return ItemStatus.lost;
    }
  }
}

extension ItemCategoryX on ItemCategory {
  String get label {
    switch (this) {
      case ItemCategory.electronics:
        return 'Electronics';
      case ItemCategory.idCard:
        return 'ID/Card';
      case ItemCategory.clothing:
        return 'Clothing';
      case ItemCategory.accessories:
        return 'Accessories';
      case ItemCategory.books:
        return 'Books';
      case ItemCategory.other:
        return 'Other';
    }
  }

  static ItemCategory fromLabel(String value) {
    return ItemCategory.values.firstWhere(
      (category) => category.label.toLowerCase() == value.toLowerCase(),
      orElse: () => ItemCategory.other,
    );
  }
}

class Item {
  const Item({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.imageUrl,
    required this.location,
    required this.date,
    required this.userId,
    required this.createdAt,
    this.userName,
    this.userEmail,
    this.userPhone,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final ItemStatus status;
  final String imageUrl;
  final String location;
  final DateTime date;
  final String userId;
  final DateTime createdAt;
  final String? userName;
  final String? userEmail;
  final String? userPhone;

  String get formattedDate => DateFormat.yMMMd().format(date);

  String get resolvedImageUrl {
    if (imageUrl.isEmpty) return '';
    if (imageUrl.startsWith('http')) return imageUrl;
    return '${AppConfig.apiBaseUrl}$imageUrl';
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      status: ItemStatusX.fromApi(json['status'] as String),
      imageUrl: json['image_url'] as String? ?? '',
      location: json['location'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      userName: json['user_name'] as String?,
      userEmail: json['user_email'] as String?,
      userPhone: json['user_phone'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'status': status.apiValue,
      'image_url': imageUrl,
      'location': location,
      'date': date.toIso8601String(),
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
