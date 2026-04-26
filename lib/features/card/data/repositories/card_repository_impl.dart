import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/algorithm_registry.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../datasources/firestore_card_data_source.dart';
import '../models/card_model.dart';

class CardRepositoryImpl implements CardRepository {
  const CardRepositoryImpl(this._dataSource);
  final FirestoreCardDataSource _dataSource;

  @override
  Stream<Either<Failure, List<CardEntity>>> getCards(
    String uid,
    String deckId,
  ) {
    return _dataSource.getCards(uid, deckId).transform(
          StreamTransformer.fromHandlers(
            handleData: (snapshot, sink) {
              try {
                final cards =
                    snapshot.docs.map((doc) => CardModel.fromFirestore(doc)).toList();
                sink.add(right(cards));
              } catch (e) {
                sink.add(left(FirestoreFailure(e.toString())));
              }
            },
            handleError: (error, stackTrace, sink) {
              if (error is FirebaseException) {
                sink.add(left(FirestoreFailure(error.message ?? '알 수 없는 오류')));
              } else {
                sink.add(left(UnknownFailure(error.toString())));
              }
            },
          ),
        );
  }

  @override
  Future<Either<Failure, List<CardEntity>>> getDueCards(
    String uid,
    String deckId,
  ) async {
    try {
      final snapshot = await _dataSource.getAllCards(uid, deckId);
      final now = DateTime.now();
      final dueCards = snapshot.docs
          .map((doc) => CardModel.fromFirestore(doc))
          .where((card) => !card.nextReviewDate.isAfter(now))
          .toList()
        ..sort((a, b) => a.nextReviewDate.compareTo(b.nextReviewDate));
      return right(dueCards);
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '알 수 없는 오류'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CardEntity>> createCard({
    required String uid,
    required String deckId,
    required String front,
    required String back,
  }) async {
    try {
      final initialState = AlgorithmRegistry.defaultAlgorithm.initialState();
      final model = CardModel(
        id: '',
        deckId: deckId,
        uid: uid,
        front: front,
        back: back,
        interval: initialState.interval,
        repetitions: initialState.repetitions,
        easeFactor: initialState.easeFactor,
        nextReviewDate: initialState.nextReviewDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final ref = await _dataSource.createCard(uid, deckId, model.toCreateJson());
      final snapshot = await ref.get();
      return right(CardModel.fromFirestore(snapshot));
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '카드 생성에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateCard({
    required String uid,
    required String deckId,
    required String cardId,
    required String front,
    required String back,
  }) async {
    try {
      final data = CardModel(
        id: cardId,
        deckId: deckId,
        uid: uid,
        front: front,
        back: back,
        interval: 1,
        repetitions: 0,
        easeFactor: 2.5,
        nextReviewDate: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ).toUpdateJson();
      await _dataSource.updateCard(uid, deckId, cardId, data);
      return right(unit);
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '카드 수정에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCard({
    required String uid,
    required String deckId,
    required String cardId,
  }) async {
    try {
      await _dataSource.deleteCard(uid, deckId, cardId);
      return right(unit);
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '카드 삭제에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}
