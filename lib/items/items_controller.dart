import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/item.dart';
import 'items_repository.dart';

class ItemsListState {
  const ItemsListState({
    required this.items,
    required this.page,
    required this.isLoading,
    required this.hasMore,
    this.errorMessage,
  });

  final List<Item> items;
  final int page;
  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;

  ItemsListState copyWith({
    List<Item>? items,
    int? page,
    bool? isLoading,
    bool? hasMore,
    String? errorMessage,
  }) {
    return ItemsListState(
      items: items ?? this.items,
      page: page ?? this.page,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
    );
  }
}

class ItemsListController extends StateNotifier<ItemsListState> {
  ItemsListController(this._repository, this.status)
      : super(const ItemsListState(items: [], page: 1, isLoading: false, hasMore: true));

  final ItemsRepository _repository;
  final ItemStatus status;

  Future<void> fetchNext({bool refresh = false}) async {
    if (state.isLoading || (!state.hasMore && !refresh)) return;
    final nextPage = refresh ? 1 : state.page;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _repository.getItems(status: status, page: nextPage, limit: 10);
      final merged = refresh ? items : [...state.items, ...items];
      state = state.copyWith(
        items: merged,
        page: nextPage + 1,
        hasMore: items.length == 10,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load items. Please try again.',
      );
    }
  }
}

final itemsListControllerProvider = StateNotifierProvider.family<ItemsListController, ItemsListState, ItemStatus>(
  (ref, status) => ItemsListController(ref.read(itemsRepositoryProvider), status)..fetchNext(),
);

final myPostsProvider = FutureProvider<List<Item>>((ref) async {
  return ref.read(itemsRepositoryProvider).getItems(
        mine: true,
        limit: 50,
      );
});
