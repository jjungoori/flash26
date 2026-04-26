import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);
  final FirebaseAuthDataSource _dataSource;

  @override
  Future<Either<Failure, UserEntity>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _dataSource.signInWithEmail(email, password);
      final user = credential.user;
      if (user == null) return left(const AuthFailure('로그인에 실패했습니다'));
      return right(UserModel.fromFirebaseUser(user));
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(_mapError(e.code)));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      final credential = await _dataSource.signInWithGoogle();
      final user = credential.user;
      if (user == null) return left(const AuthFailure('로그인에 실패했습니다'));
      return right(UserModel.fromFirebaseUser(user));
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(_mapError(e.code)));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(
    String email,
    String password,
  ) async {
    try {
      final credential = await _dataSource.register(email, password);
      final user = credential.user;
      if (user == null) return left(const AuthFailure('회원가입에 실패했습니다'));
      return right(UserModel.fromFirebaseUser(user));
    } on FirebaseAuthException catch (e) {
      return left(AuthFailure(_mapError(e.code)));
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _dataSource.signOut();
      return right(unit);
    } catch (e) {
      return left(UnknownFailure(e.toString()));
    }
  }

  @override
  Stream<UserEntity?> authStateChanges() => _dataSource
      .authStateChanges()
      .map((user) => user == null ? null : UserModel.fromFirebaseUser(user));

  String _mapError(String code) => switch (code) {
        'user-not-found' => '존재하지 않는 이메일입니다',
        'wrong-password' => '비밀번호가 틀렸습니다',
        'invalid-credential' => '이메일 또는 비밀번호가 올바르지 않습니다',
        'email-already-in-use' => '이미 사용 중인 이메일입니다',
        'weak-password' => '비밀번호는 6자 이상이어야 합니다',
        'invalid-email' => '올바르지 않은 이메일 형식입니다',
        'popup-closed-by-user' => '로그인을 취소했습니다',
        'cancelled-popup-request' => '로그인을 취소했습니다',
        'popup-blocked' => '팝업이 차단되었습니다. 팝업을 허용해주세요',
        'account-exists-with-different-credential' => '다른 방법으로 가입된 이메일입니다',
        _ => '인증 오류가 발생했습니다 ($code)',
      };
}
