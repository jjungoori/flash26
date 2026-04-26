import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/providers/auth_state_provider.dart';
import 'app_routes.dart';

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(Ref ref) : _ref = ref {
    ref.listen<AsyncValue<UserEntity?>>(
      authStateProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authStateProvider);
    if (authState.isLoading) return null;

    final isAuthenticated = authState.valueOrNull != null;
    final loc = state.matchedLocation;
    final isAuthRoute = loc == AppRoutes.login || loc == AppRoutes.register;

    if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;
    if (isAuthenticated && isAuthRoute) return AppRoutes.home;
    return null;
  }
}
