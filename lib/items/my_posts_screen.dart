import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../core/widgets/empty_state.dart';
import '../models/item.dart';
import 'items_controller.dart';
import 'items_repository.dart';
import 'home_dashboard_screen.dart';

class MyPostsScreen extends ConsumerWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myPosts = ref.watch(myPostsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Posts')),
      body: myPosts.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'No posts yet',
              subtitle: 'Your posted items will appear here.',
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
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      final repo = ref.read(itemsRepositoryProvider);
                      if (value == 'delete') {
                        await repo.deleteItem(item.id);
                        ref.refresh(myPostsProvider);
                      }
                      if (value == 'return') {
                        await repo.markReturned(item.id);
                        ref.refresh(myPostsProvider);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'return', child: Text('Mark returned')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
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
        error: (error, stack) => const Center(child: Text('Unable to load posts.')),
      ),
    );
  }
}
