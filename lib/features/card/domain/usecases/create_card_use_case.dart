import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/card_entity.dart';
import '../repositories/card_repository.dart';

class CreateCardUseCase {
  const CreateCardUseCase(this._repository);
  final CardRepository _repository;

  Future<Either<Failure, CardEntity>> execute({
    required String uid,
    required String deckId,
    required String front,
    required String back,
  }) =>
      _repository.createCard(
        uid: uid,
        deckId: deckId,
        front: front,
        back: back,
      );
}
