# subPlan — Phase 1: Auth Feature

## 목표
이메일/패스워드 기반 회원가입·로그인·로그아웃 구현.
인증 상태를 GoRouter AuthGuard에 연결하여 라우트 보호.

---

## 파일 구조

```
lib/features/auth/
├── domain/
│   ├── entities/user_entity.dart
│   ├── repositories/auth_repository.dart       ← interface
│   └── usecases/
│       ├── login_with_email_use_case.dart
│       ├── register_use_case.dart
│       ├── logout_use_case.dart
│       └── get_auth_state_use_case.dart
├── data/
│   ├── models/user_model.dart
│   ├── datasources/firebase_auth_data_source.dart
│   └── repositories/auth_repository_impl.dart
└── presentation/
    ├── providers/
    │   ├── auth_state_provider.dart             ← StreamProvider
    │   └── auth_action_provider.dart            ← AsyncNotifier
    ├── pages/
    │   ├── login_page.dart
    │   └── register_page.dart
    └── widgets/
        └── auth_text_field.dart                 ← 공용 텍스트 필드

lib/shared/router/
├── app_router.dart          ← appRouterProvider로 교체
└── router_notifier.dart     ← ChangeNotifier, AuthGuard 로직
```

---

## 1. Domain Layer

### user_entity.dart
```
class UserEntity {
  final String uid
  final String email
  final String? displayName
}
```
> 순수 Dart. Firebase import 없음.

---

### auth_repository.dart (abstract interface)
```
abstract interface class AuthRepository {
  Future<Either<Failure, UserEntity>> signInWithEmail(String email, String password)
  Future<Either<Failure, UserEntity>> register(String email, String password)
  Future<Either<Failure, Unit>> signOut()
  Stream<UserEntity?> authStateChanges()
}
```

---

### UseCases (파일 하나 = public method 하나)

| 파일 | 입력 | 출력 |
|------|------|------|
| login_with_email_use_case.dart | email, password | Future<Either<Failure, UserEntity>> |
| register_use_case.dart | email, password | Future<Either<Failure, UserEntity>> |
| logout_use_case.dart | 없음 | Future<Either<Failure, Unit>> |
| get_auth_state_use_case.dart | 없음 | Stream<UserEntity?> |

각 UseCase 생성자에서 `AuthRepository`를 주입받음.

---

## 2. Data Layer

### user_model.dart
```
class UserModel extends UserEntity {
  factory UserModel.fromFirebaseUser(User firebaseUser)
    → uid: firebaseUser.uid
      email: firebaseUser.email ?? ''
      displayName: firebaseUser.displayName
}
```
> UserModel은 UserEntity를 상속 또는 포함. Firebase import는 data 레이어에만.

---

### firebase_auth_data_source.dart
```
class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._firebaseAuth)
  final FirebaseAuth _firebaseAuth

  Future<UserCredential> signInWithEmail(email, password)
  Future<UserCredential> register(email, password)
  Future<void> signOut()
  Stream<User?> authStateChanges()
}
```
> Raw Firebase 호출만 담당. 예외는 그대로 throw (변환은 Impl이 담당).

---

### auth_repository_impl.dart
```
class AuthRepositoryImpl implements AuthRepository {
  - signInWithEmail: try/catch → FirebaseAuthException → AuthFailure
  - register: try/catch → FirebaseAuthException → AuthFailure
  - signOut: try/catch → UnknownFailure
  - authStateChanges: _dataSource.authStateChanges().map(UserModel.fromFirebaseUser)
}
```

**FirebaseAuthException 코드 → Failure 메시지 매핑:**
| code | 메시지 |
|------|--------|
| user-not-found | 존재하지 않는 이메일입니다 |
| wrong-password | 비밀번호가 틀렸습니다 |
| email-already-in-use | 이미 사용 중인 이메일입니다 |
| weak-password | 비밀번호는 6자 이상이어야 합니다 |
| invalid-email | 올바르지 않은 이메일 형식입니다 |

---

## 3. Presentation Layer

### auth_state_provider.dart
```dart
// authStateProvider: 인증 상태 스트림 (라우터·UI 공용)
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  final useCase = ref.watch(getAuthStateUseCaseProvider);
  return useCase.execute();
});
```

### auth_action_provider.dart
```dart
// authActionProvider: 로그인·회원가입·로그아웃 액션
// state = AsyncValue<void> — 현재 액션 상태(loading / error / idle)
class AuthActionNotifier extends AsyncNotifier<void> {
  Future<void> signInWithEmail(String email, String password)
    → state = AsyncLoading
    → useCase 호출
    → Left(Failure) → state = AsyncError(failure.message, ...)
    → Right → state = AsyncData(null)

  Future<void> register(String email, String password)  // 동일 패턴

  Future<void> signOut()  // 동일 패턴
}
```

---

### Provider 의존성 체인

```
firebaseAuthProvider (Provider<FirebaseAuth>)
  ↓
firebaseAuthDataSourceProvider
  ↓
authRepositoryProvider
  ↓
loginWithEmailUseCaseProvider
registerUseCaseProvider
logoutUseCaseProvider
getAuthStateUseCaseProvider
  ↓
authStateProvider (StreamProvider)
authActionProvider (AsyncNotifier)
```

---

### router_notifier.dart
```dart
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    // authStateProvider 변경 시 GoRouter redirect 재실행
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authStateProvider);
    final isAuthenticated = authState.valueOrNull != null;
    final isLoading = authState.isLoading;
    final loc = state.matchedLocation;

    if (isLoading) return null;  // 로딩 중엔 리다이렉트 보류

    final isAuthRoute = loc == AppRoutes.login || loc == AppRoutes.register;

    if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;
    if (isAuthenticated && isAuthRoute) return AppRoutes.home;
    return null;
  }
}
```

### app_router.dart 변경
`appRouter` (전역 변수) → `appRouterProvider` (Provider<GoRouter>) 로 교체.
```dart
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);
  return GoRouter(
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [...],  // 기존 라우트 유지, Placeholder → 실제 Page 교체
  );
});
```

`main.dart`의 `FlashcardApp`은 `ConsumerWidget`으로 변경:
```dart
routerConfig: ref.watch(appRouterProvider)
```

---

### login_page.dart
**구성 요소:**
- 이메일 / 패스워드 텍스트 필드 (`AuthTextField`)
- 로그인 버튼 → `authActionProvider.notifier.signInWithEmail()`
- 버튼 상태: 로딩 중 `CircularProgressIndicator`, 에러 시 SnackBar
- 하단 "회원가입" 링크 → `context.go(AppRoutes.register)`

---

### register_page.dart
**구성 요소:**
- 이메일 / 패스워드 / 패스워드 확인 텍스트 필드
- 회원가입 버튼 → `authActionProvider.notifier.register()`
- 패스워드 불일치 시 UI 단에서 사전 검증 (usecase 호출 전)
- 하단 "로그인" 링크 → `context.go(AppRoutes.login)`

---

### auth_text_field.dart
```
AuthTextField({
  required TextEditingController controller,
  required String label,
  bool obscureText = false,
  String? errorText,
})
```

---

## 구현 체크리스트

### Domain
- [ ] user_entity.dart
- [ ] auth_repository.dart
- [ ] login_with_email_use_case.dart
- [ ] register_use_case.dart
- [ ] logout_use_case.dart
- [ ] get_auth_state_use_case.dart

### Data
- [ ] user_model.dart
- [ ] firebase_auth_data_source.dart
- [ ] auth_repository_impl.dart

### Presentation
- [ ] auth_state_provider.dart + 의존성 Provider 체인
- [ ] auth_action_provider.dart
- [ ] router_notifier.dart
- [ ] app_router.dart (appRouterProvider로 교체)
- [ ] main.dart (ConsumerWidget으로 변경)
- [ ] auth_text_field.dart
- [ ] login_page.dart
- [ ] register_page.dart

### 검증
- [ ] flutter analyze 에러 0개
- [ ] flutter run -d chrome 실행 후 /login 진입 확인
- [ ] 회원가입 → 자동 로그인 → / 리다이렉트 확인
- [ ] 로그아웃 → /login 리다이렉트 확인
- [ ] 잘못된 비밀번호 → SnackBar 에러 표시 확인

---

## 추가: Google 로그인
- `signInWithGoogle()` → `FirebaseAuth.signInWithPopup(GoogleAuthProvider())` (web)
- 추가 패키지 없음, firebase_auth만 사용
- Domain: `LoginWithGoogleUseCase` 추가
- Data: `FirebaseAuthDataSource.signInWithGoogle()` 추가
- UI: LoginPage에 Google 로그인 버튼 추가 - 구현해줘!
