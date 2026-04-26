import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/datasources/firestore_card_data_source.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/create_card_use_case.dart';
import '../../domain/usecases/delete_card_use_case.dart';
import '../../domain/usecases/get_cards_use_case.dart';
import '../../domain/usecases/get_due_cards_use_case.dart';
import '../../domain/usecases/update_card_use_case.dart';

final firestoreCardDataSourceProvider = Provider<FirestoreCardDataSource>(
  (ref) => FirestoreCardDataSource(ref.watch(firestoreProvider)),
);

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => CardRepositoryImpl(ref.watch(firestoreCardDataSourceProvider)),
);

final getCardsUseCaseProvider = Provider<GetCardsUseCase>(
  (ref) => GetCardsUseCase(ref.watch(cardRepositoryProvider)),
);

final getDueCardsUseCaseProvider = Provider<GetDueCardsUseCase>(
  (ref) => GetDueCardsUseCase(ref.watch(cardRepositoryProvider)),
);

final createCardUseCaseProvider = Provider<CreateCardUseCase>(
  (ref) => CreateCardUseCase(ref.watch(cardRepositoryProvider)),
);

final updateCardUseCaseProvider = Provider<UpdateCardUseCase>(
  (ref) => UpdateCardUseCase(ref.watch(cardRepositoryProvider)),
);

final deleteCardUseCaseProvider = Provider<DeleteCardUseCase>(
  (ref) => DeleteCardUseCase(ref.watch(cardRepositoryProvider)),
);

final cardsProvider =
    StreamProvider.family<List<CardEntity>, String>((ref, deckId) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();

  return ref.watch(getCardsUseCaseProvider).execute(uid, deckId).map((result) {
    return result.fold(
      (failure) => throw Exception(failure.message),
      (cards) => cards,
    );
  });
});
