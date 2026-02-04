class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
}

class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const postItem = '/post';
  static const itemDetails = '/item';
  static const myPosts = '/myposts';
  static const search = '/search';
  static const chat = '/chat';
  static const profile = '/profile';
}
