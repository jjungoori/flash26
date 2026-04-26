import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/card_entity.dart';

class CardModel extends CardEntity {
  const CardModel({
    required super.id,
    required super.deckId,
    required super.uid,
    required super.front,
    required super.back,
    required super.interval,
    required super.repetitions,
    required super.easeFactor,
    required super.nextReviewDate,
    required super.createdAt,
    required super.updatedAt,
  });

  factory CardModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return CardModel(
      id: doc.id,
      deckId: data['deckId'] as String,
      uid: data['uid'] as String,
      front: data['front'] as String,
      back: data['back'] as String,
      interval: data['interval'] as int? ?? 1,
      repetitions: data['repetitions'] as int? ?? 0,
      easeFactor: (data['easeFactor'] as num?)?.toDouble() ?? 2.5,
      nextReviewDate:
          (data['nextReviewDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateJson() => {
        'deckId': deckId,
        'uid': uid,
        'front': front,
        'back': back,
        'interval': interval,
        'repetitions': repetitions,
        'easeFactor': easeFactor,
        'nextReviewDate': Timestamp.fromDate(nextReviewDate),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> toUpdateJson() => {
        'front': front,
        'back': back,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> toSm2Json() => {
        'interval': interval,
        'repetitions': repetitions,
        'easeFactor': easeFactor,
        'nextReviewDate': Timestamp.fromDate(nextReviewDate),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
