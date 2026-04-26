import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import 'card_providers.dart';

class CardActionNotifier extends AsyncNotifier<void> {
  String? get _uid => ref.read(authStateProvider).valueOrNull?.uid;

  @override
  Future<void> build() async {}

  Future<void> createCard(String deckId, String front, String back) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(createCardUseCaseProvider).execute(
          uid: uid,
          deckId: deckId,
          front: front,
          back: back,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> updateCard(
    String deckId,
    String cardId,
    String front,
    String back,
  ) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(updateCardUseCaseProvider).execute(
          uid: uid,
          deckId: deckId,
          cardId: cardId,
          front: front,
          back: back,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }

  Future<void> deleteCard(String deckId, String cardId) async {
    final uid = _uid;
    if (uid == null) return;
    state = const AsyncLoading();
    final result = await ref.read(deleteCardUseCaseProvider).execute(
          uid: uid,
          deckId: deckId,
          cardId: cardId,
        );
    result.fold(
      (failure) => state = AsyncError(failure.message, StackTrace.current),
      (_) => state = const AsyncData(null),
    );
  }
}

final cardActionProvider =
    AsyncNotifierProvider<CardActionNotifier, void>(CardActionNotifier.new);
