class DeckEntity {
  const DeckEntity({
    required this.id,
    required this.uid,
    required this.title,
    required this.description,
    required this.cardCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String uid;
  final String title;
  final String description;
  final int cardCount;
  final DateTime createdAt;
  final DateTime updatedAt;
}
