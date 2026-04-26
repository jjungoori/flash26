import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_state_provider.dart';

class AuthActionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    final result = await ref
        .read(loginWithEmailUseCaseProvider)
        .execute(email, password);
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final result = await ref.read(loginWithGoogleUseCaseProvider).execute();
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> register(String email, String password) async {
    state = const AsyncLoading();
    final result =
        await ref.read(registerUseCaseProvider).execute(email, password);
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    final result = await ref.read(logoutUseCaseProvider).execute();
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }
}

final authActionProvider =
    AsyncNotifierProvider<AuthActionNotifier, void>(AuthActionNotifier.new);
