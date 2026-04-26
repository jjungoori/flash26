import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../repositories/card_repository.dart';

class UpdateCardUseCase {
  const UpdateCardUseCase(this._repository);
  final CardRepository _repository;

  Future<Either<Failure, Unit>> execute({
    required String uid,
    required String deckId,
    required String cardId,
    required String front,
    required String back,
  }) =>
      _repository.updateCard(
        uid: uid,
        deckId: deckId,
        cardId: cardId,
        front: front,
        back: back,
      );
}
