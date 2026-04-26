import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreDeckDataSource {
  const FirestoreDeckDataSource(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _decksRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('decks');

  Stream<QuerySnapshot<Map<String, dynamic>>> getDecks(String uid) =>
      _decksRef(uid).orderBy('createdAt', descending: true).snapshots();

  Future<DocumentReference<Map<String, dynamic>>> createDeck(
    String uid,
    Map<String, dynamic> data,
  ) =>
      _decksRef(uid).add(data);

  Future<void> updateDeck(
    String uid,
    String deckId,
    Map<String, dynamic> data,
  ) =>
      _decksRef(uid).doc(deckId).update(data);

  Future<void> deleteDeck(String uid, String deckId) =>
      _decksRef(uid).doc(deckId).delete();
}
