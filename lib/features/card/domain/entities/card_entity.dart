class CardEntity {
  const CardEntity({
    required this.id,
    required this.deckId,
    required this.uid,
    required this.front,
    required this.back,
    required this.interval,
    required this.repetitions,
    required this.easeFactor,
    required this.nextReviewDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String deckId;
  final String uid;
  final String front;
  final String back;
  final int interval;
  final int repetitions;
  final double easeFactor;
  final DateTime nextReviewDate;
  final DateTime createdAt;
  final DateTime updatedAt;
}
