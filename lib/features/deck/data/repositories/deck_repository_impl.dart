import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/deck_entity.dart';
import '../../domain/repositories/deck_repository.dart';
import '../datasources/firestore_deck_data_source.dart';
import '../models/deck_model.dart';

class DeckRepositoryImpl implements DeckRepository {
  const DeckRepositoryImpl(this._dataSource);
  final FirestoreDeckDataSource _dataSource;

  @override
  Stream<Either<Failure, List<DeckEntity>>> getDecks(String uid) {
    return _dataSource.getDecks(uid).transform(
          StreamTransformer.fromHandlers(
            handleData: (snapshot, sink) {
              try {
                final decks = snapshot.docs
                    .map((doc) => DeckModel.fromFirestore(doc))
                    .toList();
                sink.add(right(decks));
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
  Future<Either<Failure, DeckEntity>> createDeck({
    required String uid,
    required String title,
    required String description,
  }) async {
    try {
      final tempModel = DeckModel(
        id: '',
        uid: uid,
        title: title,
        description: description,
        cardCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final ref = await _dataSource.createDeck(uid, tempModel.toCreateJson());
      final snapshot = await ref.get();
      return right(DeckModel.fromFirestore(snapshot));
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '덱 생성에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateDeck({
    required String uid,
    required String deckId,
    required String title,
    required String description,
  }) async {
    try {
      final model = DeckModel(
        id: deckId,
        uid: uid,
        title: title,
        description: description,
        cardCount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _dataSource.updateDeck(uid, deckId, model.toUpdateJson());
      return right(unit);
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '덱 수정에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteDeck({
    required String uid,
    required String deckId,
  }) async {
    try {
      await _dataSource.deleteDeck(uid, deckId);
      return right(unit);
    } on FirebaseException catch (e) {
      return left(FirestoreFailure(e.message ?? '덱 삭제에 실패했습니다'));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }
}
