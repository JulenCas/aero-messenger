import 'package:aero_messenger/features/auth/presentation/auth_screens.dart';
import 'package:aero_messenger/features/chats/presentation/chat_screens.dart';
import 'package:aero_messenger/features/search/presentation/search_screen.dart';
import 'package:aero_messenger/features/settings/presentation/settings_screens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((_) =>
    GoRouter(initialLocation: '/login', routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
          path: '/complete-profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/chats', builder: (_, __) => const ChatsScreen()),
      GoRoute(
          path: '/chats/:chatId',
          builder: (_, s) =>
              ConversationScreen(chatId: s.pathParameters['chatId']!)),
      GoRoute(
          path: '/search-users', builder: (_, __) => const UserSearchScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(
          path: '/settings/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: '/settings/permissions',
          builder: (_, __) => const PermissionsScreen()),
      GoRoute(
          path: '/settings/privacy', builder: (_, __) => const PrivacyScreen()),
      GoRoute(
          path: '/settings/language',
          builder: (_, __) => const LanguageScreen())
    ]));
