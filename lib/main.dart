import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config.dart';
import 'core/splash_screen.dart';
import 'core/theme_provider.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'items/home_dashboard_screen.dart';
import 'items/post_item_screen.dart';
import 'items/item_details_screen.dart';
import 'items/my_posts_screen.dart';
import 'items/search_filter_screen.dart';
import 'chat/chat_screen.dart';
import 'profile/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FindItApp()));
}

class FindItApp extends ConsumerWidget {
  const FindItApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'FindIt Campus',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.lightTheme(),
      darkTheme: AppThemes.darkTheme(),
      themeMode: themeMode,
      initialRoute: Routes.splash,
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.login: (_) => const LoginScreen(),
        Routes.register: (_) => const RegisterScreen(),
        Routes.home: (_) => const HomeDashboardScreen(),
        Routes.postItem: (_) => const PostItemScreen(),
        Routes.itemDetails: (_) => const ItemDetailsScreen(),
        Routes.myPosts: (_) => const MyPostsScreen(),
        Routes.search: (_) => const SearchFilterScreen(),
        Routes.chat: (_) => const ChatScreen(),
        Routes.profile: (_) => const ProfileScreen(),
      },
    );
  }
}
