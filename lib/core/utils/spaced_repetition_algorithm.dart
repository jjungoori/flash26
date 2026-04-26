import 'sm2_state.dart';

abstract interface class SpacedRepetitionAlgorithm {
  String get name;
  Sm2State calculate(Sm2State current, int quality);
  Sm2State initialState();
}
