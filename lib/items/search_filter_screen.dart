import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../core/widgets/empty_state.dart';
import '../models/item.dart';
import 'items_repository.dart';
import 'home_dashboard_screen.dart';

final searchResultsProvider = FutureProvider.autoDispose<List<Item>>((ref) async {
  final query = ref.watch(_searchQueryProvider);
  final category = ref.watch(_searchCategoryProvider);
  final location = ref.watch(_searchLocationProvider);
  final status = ref.watch(_searchStatusProvider);
  final dateRange = ref.watch(_searchDateRangeProvider);

  return ref.read(itemsRepositoryProvider).getItems(
        query: query.isEmpty ? null : query,
        category: category == 'All' ? null : category,
        location: location.isEmpty ? null : location,
        statusFilter: status == 'All' ? null : status,
        dateFrom: dateRange?.start.toIso8601String(),
        dateTo: dateRange?.end.toIso8601String(),
        limit: 50,
      );
});

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _searchCategoryProvider = StateProvider<String>((ref) => 'All');
final _searchLocationProvider = StateProvider<String>((ref) => '');
final _searchStatusProvider = StateProvider<String>((ref) => 'All');
final _searchDateRangeProvider = StateProvider<DateTimeRange?>((ref) => null);

class SearchFilterScreen extends ConsumerWidget {
  const SearchFilterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search & Filter')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => ref.read(_searchQueryProvider.notifier).state = value,
                  decoration: const InputDecoration(
                    labelText: 'Search items',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: ref.watch(_searchCategoryProvider),
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Categories')),
                          DropdownMenuItem(value: 'Electronics', child: Text('Electronics')),
                          DropdownMenuItem(value: 'ID/Card', child: Text('ID/Card')),
                          DropdownMenuItem(value: 'Clothing', child: Text('Clothing')),
                          DropdownMenuItem(value: 'Accessories', child: Text('Accessories')),
                          DropdownMenuItem(value: 'Books', child: Text('Books')),
                          DropdownMenuItem(value: 'Other', child: Text('Other')),
                        ],
                        onChanged: (value) => ref.read(_searchCategoryProvider.notifier).state = value ?? 'All',
                        decoration: const InputDecoration(labelText: 'Category'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: ref.watch(_searchStatusProvider),
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Status')),
                          DropdownMenuItem(value: 'LOST', child: Text('Lost')),
                          DropdownMenuItem(value: 'FOUND', child: Text('Found')),
                          DropdownMenuItem(value: 'RETURNED', child: Text('Returned')),
                        ],
                        onChanged: (value) => ref.read(_searchStatusProvider.notifier).state = value ?? 'All',
                        decoration: const InputDecoration(labelText: 'Status'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) => ref.read(_searchLocationProvider.notifier).state = value,
                        decoration: const InputDecoration(labelText: 'Location'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now(),
                        );
                        ref.read(_searchDateRangeProvider.notifier).state = range;
                      },
                      icon: const Icon(Icons.date_range_outlined),
                      label: const Text('Date range'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref.invalidate(searchResultsProvider),
                    child: const Text('Apply filters'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: results.when(
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    title: 'No results',
                    subtitle: 'Try adjusting your filters.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(item.title),
                        subtitle: Text('${item.location} • ${item.formattedDate}'),
                        trailing: Chip(label: Text(item.status.name.toUpperCase())),
                        onTap: () => Navigator.pushNamed(
                          context,
                          Routes.itemDetails,
                          arguments: ItemDetailsArgs(item: item),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => const Center(child: Text('Unable to search items.')),
            ),
          ),
        ],
      ),
    );
  }
}
