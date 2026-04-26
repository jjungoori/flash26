import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/card_entity.dart';

abstract interface class CardRepository {
  Stream<Either<Failure, List<CardEntity>>> getCards(String uid, String deckId);

  Future<Either<Failure, List<CardEntity>>> getDueCards(
    String uid,
    String deckId,
  );

  Future<Either<Failure, CardEntity>> createCard({
    required String uid,
    required String deckId,
    required String front,
    required String back,
  });

  Future<Either<Failure, Unit>> updateCard({
    required String uid,
    required String deckId,
    required String cardId,
    required String front,
    required String back,
  });

  Future<Either<Failure, Unit>> deleteCard({
    required String uid,
    required String deckId,
    required String cardId,
  });
}
