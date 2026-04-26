import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../repositories/deck_repository.dart';

class UpdateDeckUseCase {
  const UpdateDeckUseCase(this._repository);
  final DeckRepository _repository;

  Future<Either<Failure, Unit>> execute({
    required String uid,
    required String deckId,
    required String title,
    required String description,
  }) =>
      _repository.updateDeck(
        uid: uid,
        deckId: deckId,
        title: title,
        description: description,
      );
}
