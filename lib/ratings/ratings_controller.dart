import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ratings_repository.dart';

final ratingRepositoryProvider = Provider<RatingRepository>(
  (ref) => RatingRepository(),
);

final userRatingProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, userId) => ref.watch(ratingRepositoryProvider).getUserRating(userId),
);

final userRatingsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, userId) => ref.watch(ratingRepositoryProvider).getUserRatings(userId),
);

final itemRatingsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, itemId) => ref.watch(ratingRepositoryProvider).getItemRatings(itemId),
);
