import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/card/presentation/pages/card_list_page.dart';
import '../../features/deck/presentation/pages/deck_list_page.dart';
import 'app_routes.dart';
import 'placeholder_pages.dart';
import 'router_notifier.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const DeckListPage(),
      ),
      GoRoute(
        path: AppRoutes.deckDetail,
        builder: (context, state) => CardListPage(
          deckId: state.pathParameters['deckId']!,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.study,
            builder: (context, state) => const StudyPlaceholderPage(),
          ),
        ],
      ),
    ],
  );
});
