import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/card_entity.dart';
import '../repositories/card_repository.dart';

class GetDueCardsUseCase {
  const GetDueCardsUseCase(this._repository);
  final CardRepository _repository;

  Future<Either<Failure, List<CardEntity>>> execute(
    String uid,
    String deckId,
  ) =>
      _repository.getDueCards(uid, deckId);
}
