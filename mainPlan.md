# Flashcard Web App — 구현 마스터 플랜

## 구현 원칙
- 각 Phase마다 subPlan.md를 작성하고 컨펌 후 구현
- Clean Architecture 의존성 방향 엄수: presentation → domain ← data
- domain은 순수 Dart, data만 Firebase SDK import
- 모든 비동기 결과는 Either<Failure, T> 반환

---

## Phase 0: Core Infrastructure (기반 설정)

**목적:** 모든 기능이 공유하는 뼈대 구축.
이후 모든 Phase의 선결 조건.

### 구현 범위
- `pubspec.yaml` 의존성 정의
  - riverpod, go_router, firebase_core, firebase_auth, cloud_firestore, dartz(또는 fpdart)
- Firebase 초기화 (`main.dart`, `firebase_options.dart`)
- 폴더 구조 스캐폴딩 (lib/core, lib/features, lib/shared)
- **에러 시스템** `core/errors/`
  - `Failure` sealed class (AuthFailure, NetworkFailure, FirestoreFailure 등)
- **SM-2 알고리즘** `core/utils/sm2_algorithm.dart`
  - `SpacedRepetitionAlgorithm` 추상 인터페이스 (확장 대비)
  - `Sm2Algorithm` 구현체
  - `AlgorithmRegistry` (알고리즘 등록/조회)
  - `Sm2State` 값 객체 (interval, repetitions, easeFactor, nextReviewDate)
- **테마/상수** `core/theme/`, `core/constants/`
- **GoRouter 설정** `shared/router/app_router.dart` (라우트 상수 및 셸)

### 산출물
```
lib/
  core/
    errors/failure.dart
    utils/sm2_algorithm.dart
    utils/algorithm_registry.dart
    theme/app_theme.dart
    constants/app_constants.dart
  shared/
    router/app_router.dart
  main.dart
  firebase_options.dart
pubspec.yaml
```

---

## Phase 1: Auth Feature (인증)

**목적:** 구글/이메일 로그인, 로그아웃, 인증 상태 감지.
이후 모든 Phase에서 uid 기반 Firestore 접근의 선결 조건.

### 구현 범위

#### Domain
- `UserEntity` (uid, email, displayName)
- `AuthRepository` interface
  - `signInWithGoogle()`, `signInWithEmail()`, `register()`, `signOut()`, `authStateChanges()`
- UseCase (각각 단일 파일)
  - `LoginWithGoogleUseCase`, `LoginWithEmailUseCase`
  - `RegisterUseCase`, `LogoutUseCase`
  - `GetAuthStateUseCase` (Stream 반환)

#### Data
- `UserModel` (fromJson/toJson, fromFirebaseUser)
- `FirebaseAuthDataSource` (Firebase SDK 직접 호출)
- `AuthRepositoryImpl`

#### Presentation
- `authViewModelProvider` (AsyncNotifier, authStateChanges 구독)
- `LoginPage` (구글 로그인 버튼, 이메일/패스워드 폼)
- `RegisterPage`
- `AuthGuard` (GoRouter redirect 로직 — 비로그인 시 /login으로)

### 라우트
```
/login        → LoginPage
/register     → RegisterPage
/             → DeckListPage (인증 필수)
```

---

## Phase 2: Deck Feature (덱 관리)

**목적:** 덱 CRUD. 사용자별 덱 목록 조회/생성/수정/삭제.

### 구현 범위

#### Domain
- `DeckEntity` (id, uid, title, description, cardCount, createdAt, updatedAt)
- `DeckRepository` interface
  - `getDecks(uid)`, `createDeck(...)`, `updateDeck(...)`, `deleteDeck(...)`
- UseCase
  - `GetDecksUseCase`, `CreateDeckUseCase`
  - `UpdateDeckUseCase`, `DeleteDeckUseCase`

#### Data
- `DeckModel` (fromJson/toJson, fromFirestore)
- `FirestoreDeckDataSource`
  - 컬렉션 경로: `users/{uid}/decks/{deckId}`
- `DeckRepositoryImpl`

#### Presentation
- `deckViewModelProvider` (AsyncNotifier, 덱 목록 상태)
- `DeckListPage` (덱 카드 그리드, FAB로 생성)
- `DeckFormWidget` (생성/수정 공용 바텀시트 또는 다이얼로그)
- `DeckCardWidget` (덱 카드 UI — 제목, 카드 수, 다음 복습일)

### 라우트
```
/             → DeckListPage
/decks/new    → (모달/바텀시트, 라우트 또는 오버레이)
/decks/:id    → CardListPage (Phase 3)
```

---

## Phase 3: Card Feature (카드 관리)

**목적:** 덱 내 카드 CRUD. 앞면/뒷면 + SM-2 상태값 보관.

### 구현 범위

#### Domain
- `CardEntity`
  - id, deckId, uid
  - front (앞면 텍스트), back (뒷면 텍스트)
  - SM-2 상태: interval, repetitions, easeFactor, nextReviewDate
  - createdAt, updatedAt
- `CardRepository` interface
  - `getCards(deckId)`, `createCard(...)`, `updateCard(...)`, `deleteCard(...)`
  - `getDueCards(deckId, now)` — 오늘 복습할 카드 조회
- UseCase
  - `GetCardsUseCase`, `CreateCardUseCase`
  - `UpdateCardUseCase`, `DeleteCardUseCase`
  - `GetDueCardsUseCase`

#### Data
- `CardModel` (fromJson/toJson, fromFirestore)
- `FirestoreCardDataSource`
  - 컬렉션 경로: `users/{uid}/decks/{deckId}/cards/{cardId}`
- `CardRepositoryImpl`

#### Presentation
- `cardViewModelProvider(deckId)` (AsyncNotifier)
- `CardListPage` (카드 목록, 앞면 미리보기, FAB로 추가)
- `CardFormWidget` (생성/수정 공용 — front/back 텍스트 필드)
- `CardTileWidget`

### 라우트
```
/decks/:deckId           → CardListPage
/decks/:deckId/cards/new → (모달/바텀시트)
```

---

## Phase 4: Study Feature (암기 세션)

**목적:** 플래시카드 뒤집기 + SM-2 점수 입력 → 카드 상태 업데이트.

### 구현 범위

#### Domain
- `StudySessionEntity`
  - deckId, cards (due cards 목록), currentIndex, isComplete
- `StudyRepository` interface
  - `submitAnswer(cardId, quality 0~5)` → SM-2 계산 후 카드 저장
- UseCase
  - `StartStudySessionUseCase` (due cards 로드)
  - `SubmitAnswerUseCase` (SM-2 적용 + Firestore 업데이트)
  - `GetStudyProgressUseCase`

#### Data
- `StudyRepositoryImpl`
  - SM-2 계산은 `AlgorithmRegistry`를 통해 `Sm2Algorithm` 호출
  - 결과를 `CardModel`에 반영 후 Firestore 업데이트

#### Presentation
- `studyViewModelProvider(deckId)` (AsyncNotifier)
- `StudyPage`
  - due cards가 없으면 완료 화면
  - 카드 있으면 FlipCardWidget + 난이도 버튼
- `FlipCardWidget` (3D flip 애니메이션, 앞/뒷면 표시)
- `DifficultyButtonWidget` (Again/Hard/Good/Easy — SM-2 품질 0~5 매핑)
- `StudyCompleteWidget` (세션 종료 요약)

### SM-2 품질 점수 매핑
| 버튼 | 표시 | quality |
|------|------|---------|
| Again | 완전 몰랐음 | 0 |
| Hard | 어렵게 기억 | 2 |
| Good | 적당히 기억 | 4 |
| Easy | 쉽게 기억 | 5 |

### 라우트
```
/decks/:deckId/study     → StudyPage
/decks/:deckId/complete  → StudyCompleteWidget (또는 StudyPage 내 상태)
```

---

## Phase 구현 순서 및 의존성

```
Phase 0 (Core)
    ↓
Phase 1 (Auth)
    ↓
Phase 2 (Deck)
    ↓
Phase 3 (Card)
    ↓
Phase 4 (Study)
```

각 Phase는 이전 Phase 완료 후 진행. Phase 4는 Phase 3의 카드 상태 업데이트 로직에 직접 의존.

---

## 각 Phase 진행 방식

1. `subPlan.md` 작성 (해당 Phase의 파일/클래스/메서드 상세 설계)
2. 컨펌 후 구현 시작
3. `flutter analyze` 통과 확인
4. 다음 Phase로 이동

---

## 미구현 / 추후 확장

- **통계 기능**: 학습 이력 집계, Firestore `studySessions` 컬렉션 추가
- **새 알고리즘 추가**: `SpacedRepetitionAlgorithm` 구현 + `AlgorithmRegistry` 등록만으로 확장
- **태그/필터**: CardEntity에 tags 필드 추가, GetCardsUseCase 필터 확장
- **오프라인 지원**: Firestore 로컬 캐시 설정
