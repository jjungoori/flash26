import 'sm2_state.dart';
import 'spaced_repetition_algorithm.dart';

class Sm2Algorithm implements SpacedRepetitionAlgorithm {
  @override
  String get name => 'sm2';

  @override
  Sm2State initialState() => Sm2State(
        interval: 1,
        repetitions: 0,
        easeFactor: 2.5,
        nextReviewDate: DateTime.now(),
      );

  @override
  Sm2State calculate(Sm2State current, int quality) {
    assert(quality >= 0 && quality <= 5, 'quality must be 0~5');

    if (quality < 3) {
      return current.copyWith(
        interval: 1,
        repetitions: 0,
        nextReviewDate: DateTime.now().add(const Duration(days: 1)),
      );
    }

    final newRepetitions = current.repetitions + 1;

    final newInterval = switch (newRepetitions) {
      1 => 1,
      2 => 6,
      _ => (current.interval * current.easeFactor).round(),
    };

    final newEaseFactor = (current.easeFactor +
            (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)))
        .clamp(1.3, double.infinity);

    return current.copyWith(
      interval: newInterval,
      repetitions: newRepetitions,
      easeFactor: newEaseFactor,
      nextReviewDate: DateTime.now().add(Duration(days: newInterval)),
    );
  }
}
