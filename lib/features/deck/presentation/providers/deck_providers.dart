import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/datasources/firestore_deck_data_source.dart';
import '../../data/repositories/deck_repository_impl.dart';
import '../../domain/entities/deck_entity.dart';
import '../../domain/repositories/deck_repository.dart';
import '../../domain/usecases/create_deck_use_case.dart';
import '../../domain/usecases/delete_deck_use_case.dart';
import '../../domain/usecases/get_decks_use_case.dart';
import '../../domain/usecases/update_deck_use_case.dart';

final firestoreDeckDataSourceProvider = Provider<FirestoreDeckDataSource>(
  (ref) => FirestoreDeckDataSource(ref.watch(firestoreProvider)),
);

final deckRepositoryProvider = Provider<DeckRepository>(
  (ref) => DeckRepositoryImpl(ref.watch(firestoreDeckDataSourceProvider)),
);

final getDecksUseCaseProvider = Provider<GetDecksUseCase>(
  (ref) => GetDecksUseCase(ref.watch(deckRepositoryProvider)),
);

final createDeckUseCaseProvider = Provider<CreateDeckUseCase>(
  (ref) => CreateDeckUseCase(ref.watch(deckRepositoryProvider)),
);

final updateDeckUseCaseProvider = Provider<UpdateDeckUseCase>(
  (ref) => UpdateDeckUseCase(ref.watch(deckRepositoryProvider)),
);

final deleteDeckUseCaseProvider = Provider<DeleteDeckUseCase>(
  (ref) => DeleteDeckUseCase(ref.watch(deckRepositoryProvider)),
);

final decksProvider = StreamProvider<List<DeckEntity>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull?.uid;
  if (uid == null) return const Stream.empty();

  return ref.watch(getDecksUseCaseProvider).execute(uid).map((result) {
    return result.fold(
      (failure) => throw Exception(failure.message),
      (decks) => decks,
    );
  });
});
