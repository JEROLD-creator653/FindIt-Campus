import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../core/config.dart';
import '../core/theme_provider.dart';
import '../core/animations.dart';
import '../core/widgets/empty_state.dart';
import '../models/item.dart';
import 'items_controller.dart';
import 'post_item_screen.dart';
import 'my_posts_screen.dart';
import 'search_filter_screen.dart';
import '../chat/chat_screen.dart';
import '../profile/profile_screen.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider) == ThemeMode.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FindIt Campus'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Lost Items'),
            Tab(text: 'Found Items'),
          ]),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.of(context).push(
                PageRouteSlideTransition(
                  child: SearchFilterScreen(),
                ),
              ),
            ),
            IconButton(
              icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
              tooltip: 'Toggle theme',
              onPressed: () {
                ref.read(themeModeProvider.notifier).toggleTheme();
              },
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () => Navigator.pushNamed(context, Routes.profile),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).push(
            PageRouteSlideTransition(
              child: PostItemScreen(),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Post Item'),
        ),
        body: TabBarView(
          children: [
            _ItemsTab(status: ItemStatus.lost),
            _ItemsTab(status: ItemStatus.found),
          ],
        ),
        drawer: Drawer(
          child: ListView(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 36),
                    const SizedBox(height: 12),
                    Text('FindIt Campus', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    const Text('Lost on campus? Found in seconds.'),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.list_alt_outlined),
                title: const Text('My Posts'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    PageRouteSlideTransition(
                      child: MyPostsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: const Text('Messages'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    FadeScaleTransition(
                      child: ChatScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profile'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    FadeScaleTransition(
                      child: ProfileScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () async {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemsTab extends ConsumerWidget {
  const _ItemsTab({required this.status});

  final ItemStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(itemsListControllerProvider(status));
    final controller = ref.read(itemsListControllerProvider(status).notifier);
    final authState = ref.watch(authControllerProvider);
    final displayName = authState.user?.name?.trim().isNotEmpty == true
        ? authState.user!.name!.trim().split(' ').first
        : 'there';
    final lostState = status == ItemStatus.lost
      ? state
      : ref.watch(itemsListControllerProvider(ItemStatus.lost));
    final foundState = status == ItemStatus.found
      ? state
      : ref.watch(itemsListControllerProvider(ItemStatus.found));
    final allItems = [...lostState.items, ...foundState.items];
    final matchedCount = allItems.where((item) => item.status == ItemStatus.returned).length;
    final activeUsers = allItems.map((item) => item.userId).toSet().length;

    if (state.items.isEmpty && state.isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => const ItemCardShimmer(),
      );
    }

    if (state.items.isEmpty) {
      return const EmptyState(
        title: 'No items yet',
        subtitle: 'Be the first to post an item in this category.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => controller.fetchNext(refresh: true),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.items.length + 4,
        itemBuilder: (context, index) {
          if (index == 0) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.waving_hand_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, $displayName',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Help the community find lost items faster.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (index == 1) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4B6FFF), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Search lost & found items',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          onPressed: () => Navigator.of(context).push(
                            PageRouteSlideTransition(
                              child: SearchFilterScreen(),
                            ),
                          ),
                          child: const Text('Go'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                            onPressed: () => Navigator.of(context).push(
                              PageRouteSlideTransition(
                                child: PostItemScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Post'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                            onPressed: () => Navigator.of(context).push(
                              PageRouteSlideTransition(
                                child: MyPostsScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.list_alt_outlined),
                            label: const Text('My Posts'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
          if (index == 2) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Campus Statistics',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 3.4,
                  children: [
                    _StatsCard(
                      icon: Icons.search_rounded,
                      label: 'Lost Items',
                      value: lostState.items.length.toString(),
                      color: const Color(0xFF7C3AED),
                    ),
                    _StatsCard(
                      icon: Icons.check_circle_rounded,
                      label: 'Found Items',
                      value: foundState.items.length.toString(),
                      color: const Color(0xFF16A34A),
                    ),
                    _StatsCard(
                      icon: Icons.handshake_rounded,
                      label: 'Matched',
                      value: matchedCount.toString(),
                      color: const Color(0xFF0EA5E9),
                    ),
                    _StatsCard(
                      icon: Icons.group_rounded,
                      label: 'Active Users',
                      value: activeUsers.toString(),
                      color: const Color(0xFFF59E0B),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            );
          }
          if (index == state.items.length + 3) {
            if (!state.hasMore) {
              return const SizedBox(height: 80);
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: state.isLoading
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: () => controller.fetchNext(),
                        child: const Text('Load more'),
                      ),
              ),
            );
          }
          final item = state.items[index - 3];
          return _ItemCard(item: item, index: index - 3);
        },
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatefulWidget {
  const _ItemCard({required this.item, required this.index});

  final Item item;
  final int index;

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (widget.index * 50)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(
            context,
            Routes.itemDetails,
            arguments: ItemDetailsArgs(item: widget.item),
          ),
          onLongPress: () {
            setState(() => isExpanded = !isExpanded);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                child: widget.item.resolvedImageUrl.isNotEmpty
                    ? Hero(
                        tag: 'item-${widget.item.id}',
                        child: Container(
                          width: double.infinity,
                          height: 190,
                          color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.25),
                          child: Center(
                            child: Image.network(
                              widget.item.resolvedImageUrl,
                              width: double.infinity,
                              height: 190,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        height: 190,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                        ),
                        child: const Icon(Icons.inventory_2_outlined, size: 48),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.item.location} • ${widget.item.formattedDate}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(widget.item.status.name.toUpperCase()),
                          avatar: Icon(
                            widget.item.status == ItemStatus.lost
                                ? Icons.help_outline
                                : Icons.check_circle_outline,
                            size: 16,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.share, size: 20),
                              onPressed: () => _showShareMenu(context),
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              icon: const Icon(Icons.star_outline, size: 20),
                              onPressed: () {},
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isExpanded)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          widget.item.description,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showShareMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Share Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ShareButton(
                    icon: Icons.message_outlined,
                    label: 'WhatsApp',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Share to WhatsApp feature coming soon')),
                      );
                      Navigator.pop(context);
                    },
                  ),
                  _ShareButton(
                    icon: Icons.mail_outline,
                    label: 'Email',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Share via Email feature coming soon')),
                      );
                      Navigator.pop(context);
                    },
                  ),
                  _ShareButton(
                    icon: Icons.link,
                    label: 'Copy Link',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link copied to clipboard')),
                      );
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Icon(icon, size: 28),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class ItemDetailsArgs {
  const ItemDetailsArgs({required this.item});

  final Item item;
}
