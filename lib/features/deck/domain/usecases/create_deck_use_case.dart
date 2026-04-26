import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/deck_entity.dart';
import '../repositories/deck_repository.dart';

class CreateDeckUseCase {
  const CreateDeckUseCase(this._repository);
  final DeckRepository _repository;

  Future<Either<Failure, DeckEntity>> execute({
    required String uid,
    required String title,
    required String description,
  }) =>
      _repository.createDeck(uid: uid, title: title, description: description);
}
