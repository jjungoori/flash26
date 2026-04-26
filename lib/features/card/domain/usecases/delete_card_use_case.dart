import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../repositories/card_repository.dart';

class DeleteCardUseCase {
  const DeleteCardUseCase(this._repository);
  final CardRepository _repository;

  Future<Either<Failure, Unit>> execute({
    required String uid,
    required String deckId,
    required String cardId,
  }) =>
      _repository.deleteCard(uid: uid, deckId: deckId, cardId: cardId);
}
