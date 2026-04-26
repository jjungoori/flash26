import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/deck_entity.dart';

abstract interface class DeckRepository {
  Stream<Either<Failure, List<DeckEntity>>> getDecks(String uid);

  Future<Either<Failure, DeckEntity>> createDeck({
    required String uid,
    required String title,
    required String description,
  });

  Future<Either<Failure, Unit>> updateDeck({
    required String uid,
    required String deckId,
    required String title,
    required String description,
  });

  Future<Either<Failure, Unit>> deleteDeck({
    required String uid,
    required String deckId,
  });
}
