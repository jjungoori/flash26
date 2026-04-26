import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/card_entity.dart';
import '../repositories/card_repository.dart';

class GetCardsUseCase {
  const GetCardsUseCase(this._repository);
  final CardRepository _repository;

  Stream<Either<Failure, List<CardEntity>>> execute(
    String uid,
    String deckId,
  ) =>
      _repository.getCards(uid, deckId);
}
