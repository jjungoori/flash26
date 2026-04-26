import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/deck_entity.dart';
import '../repositories/deck_repository.dart';

class GetDecksUseCase {
  const GetDecksUseCase(this._repository);
  final DeckRepository _repository;

  Stream<Either<Failure, List<DeckEntity>>> execute(String uid) =>
      _repository.getDecks(uid);
}
