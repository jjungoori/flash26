import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/deck_entity.dart';

class DeckModel extends DeckEntity {
  const DeckModel({
    required super.id,
    required super.uid,
    required super.title,
    required super.description,
    required super.cardCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory DeckModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return DeckModel(
      id: doc.id,
      uid: data['uid'] as String,
      title: data['title'] as String,
      description: data['description'] as String? ?? '',
      cardCount: data['cardCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateJson() => {
        'uid': uid,
        'title': title,
        'description': description,
        'cardCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> toUpdateJson() => {
        'title': title,
        'description': description,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
