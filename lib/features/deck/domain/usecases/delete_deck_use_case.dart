import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../repositories/deck_repository.dart';

class DeleteDeckUseCase {
  const DeleteDeckUseCase(this._repository);
  final DeckRepository _repository;

  Future<Either<Failure, Unit>> execute({
    required String uid,
    required String deckId,
  }) =>
      _repository.deleteDeck(uid: uid, deckId: deckId);
}
