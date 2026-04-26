import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetAuthStateUseCase {
  const GetAuthStateUseCase(this._repository);
  final AuthRepository _repository;

  Stream<UserEntity?> execute() => _repository.authStateChanges();
}
