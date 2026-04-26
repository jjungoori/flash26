import 'spaced_repetition_algorithm.dart';

class AlgorithmRegistry {
  AlgorithmRegistry._();

  static final Map<String, SpacedRepetitionAlgorithm> _registry = {};

  static void register(SpacedRepetitionAlgorithm algorithm) {
    _registry[algorithm.name] = algorithm;
  }

  static SpacedRepetitionAlgorithm get(String name) {
    final algorithm = _registry[name];
    if (algorithm == null) throw StateError('Algorithm "$name" not registered');
    return algorithm;
  }

  static SpacedRepetitionAlgorithm get defaultAlgorithm => get('sm2');
}
