sealed class Either<L, R> {
  const Either();

  T fold<T>(T Function(L) onLeft, T Function(R) onRight) {
    return switch (this) {
      final Left<L, R> l => onLeft(l.value),
      final Right<L, R> r => onRight(r.value),
    };
  }

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  R? get getOrNull {
    return switch (this) {
      Left() => null,
      final Right<L, R> r => r.value,
    };
  }
}

final class Left<L, R> extends Either<L, R> {
  const Left(this.value);
  final L value;
}

final class Right<L, R> extends Either<L, R> {
  const Right(this.value);
  final R value;
}

Either<L, Never> left<L>(L value) => Left(value);
Either<Never, R> right<R>(R value) => Right(value);

final class Unit {
  const Unit._();
  static const instance = Unit._();
}

const unit = Unit.instance;
