import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreCardDataSource {
  const FirestoreCardDataSource(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _cardsRef(
    String uid,
    String deckId,
  ) =>
      _firestore
          .collection('users')
          .doc(uid)
          .collection('decks')
          .doc(deckId)
          .collection('cards');

  DocumentReference<Map<String, dynamic>> _deckRef(
    String uid,
    String deckId,
  ) =>
      _firestore.collection('users').doc(uid).collection('decks').doc(deckId);

  Stream<QuerySnapshot<Map<String, dynamic>>> getCards(
    String uid,
    String deckId,
  ) =>
      _cardsRef(uid, deckId).orderBy('createdAt').snapshots();

  Future<QuerySnapshot<Map<String, dynamic>>> getAllCards(
    String uid,
    String deckId,
  ) =>
      _cardsRef(uid, deckId).get();

  Future<DocumentReference<Map<String, dynamic>>> createCard(
    String uid,
    String deckId,
    Map<String, dynamic> data,
  ) async {
    final batch = _firestore.batch();
    final cardRef = _cardsRef(uid, deckId).doc();
    batch.set(cardRef, data);
    batch.update(_deckRef(uid, deckId), {
      'cardCount': FieldValue.increment(1),
    });
    await batch.commit();
    return cardRef;
  }

  Future<void> updateCard(
    String uid,
    String deckId,
    String cardId,
    Map<String, dynamic> data,
  ) =>
      _cardsRef(uid, deckId).doc(cardId).update(data);

  Future<void> updateCardSm2(
    String uid,
    String deckId,
    String cardId,
    Map<String, dynamic> data,
  ) =>
      _cardsRef(uid, deckId).doc(cardId).update(data);

  Future<void> deleteCard(String uid, String deckId, String cardId) async {
    final batch = _firestore.batch();
    batch.delete(_cardsRef(uid, deckId).doc(cardId));
    batch.update(_deckRef(uid, deckId), {
      'cardCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }
}
