import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import 'deck_providers.dart';

class DeckActionNotifier extends AsyncNotifier<void> {
  String? get _uid => ref.read(authStateProvider).valueOrNull?.uid;

  @override
  Future<void> build() async {}

  Future<void> createDeck(String title, String description) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(createDeckUseCaseProvider).execute(
          uid: uid,
          title: title,
          description: description,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> updateDeck(
    String deckId,
    String title,
    String description,
  ) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(updateDeckUseCaseProvider).execute(
          uid: uid,
          deckId: deckId,
          title: title,
          description: description,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> deleteDeck(String deckId) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(deleteDeckUseCaseProvider).execute(
          uid: uid,
          deckId: deckId,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }
}

final deckActionProvider =
    AsyncNotifierProvider<DeckActionNotifier, void>(DeckActionNotifier.new);
