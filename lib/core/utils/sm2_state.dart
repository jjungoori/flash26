class Sm2State {
  const Sm2State({
    required this.interval,
    required this.repetitions,
    required this.easeFactor,
    required this.nextReviewDate,
  });

  final int interval;
  final int repetitions;
  final double easeFactor;
  final DateTime nextReviewDate;

  Sm2State copyWith({
    int? interval,
    int? repetitions,
    double? easeFactor,
    DateTime? nextReviewDate,
  }) {
    return Sm2State(
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      easeFactor: easeFactor ?? this.easeFactor,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
    );
  }
}
