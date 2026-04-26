# subPlan — Phase 4: Study Feature

## 목표
플래시카드 뒤집기 + SM-2 품질 점수 입력 → 카드 상태 업데이트.
StudyPlaceholderPage → StudyPage 교체.

---

## 파일 구조

```
lib/features/study/
├── domain/
│   ├── repositories/study_repository.dart       ← interface
│   └── usecases/submit_answer_use_case.dart
├── data/
│   └── repositories/study_repository_impl.dart  ← SM-2 계산 + Firestore 업데이트
└── presentation/
    ├── providers/
    │   ├── study_session_state.dart   ← UI 상태 값 객체 (도메인 아님)
    │   ├── study_providers.dart       ← DI 체인 + studySessionProvider
    │   └── study_notifier.dart        ← FamilyAsyncNotifier<StudySessionState, String>
    ├── pages/
    │   └── study_page.dart
    └── widgets/
        ├── flip_card_widget.dart
        ├── difficulty_buttons_widget.dart
        └── study_complete_widget.dart
```

---

## 1. Domain Layer

### study_repository.dart (abstract interface)
```
abstract interface class StudyRepository {
  Future<Either<Failure, Unit>> submitAnswer({
    required String uid,
    required String deckId,
    required CardEntity card,     ← 현재 카드 (SM-2 현재 상태 포함)
    required int quality,         ← 0~5
  })
}
```

---

### submit_answer_use_case.dart
```
class SubmitAnswerUseCase {
  Future<Either<Failure, Unit>> execute({
    required String uid,
    required String deckId,
    required CardEntity card,
    required int quality,
  }) → _repository.submitAnswer(...)
}
```

---

## 2. Data Layer

### study_repository_impl.dart
```
class StudyRepositoryImpl implements StudyRepository {
  submitAnswer(...):
    1. Sm2State currentState = Sm2State(
         interval: card.interval,
         repetitions: card.repetitions,
         easeFactor: card.easeFactor,
         nextReviewDate: card.nextReviewDate,
       )
    2. Sm2State newState = AlgorithmRegistry.defaultAlgorithm
                                .calculate(currentState, quality)
    3. CardModel updated = CardModel(
         id: card.id, deckId: card.deckId, uid: card.uid,
         front: card.front, back: card.back,
         interval: newState.interval,
         repetitions: newState.repetitions,
         easeFactor: newState.easeFactor,
         nextReviewDate: newState.nextReviewDate,
         createdAt: card.createdAt,
         updatedAt: DateTime.now(),
       )
    4. FirestoreCardDataSource.updateCardSm2(uid, deckId, card.id, updated.toSm2Json())
    5. return right(unit)
  에러: FirebaseException → FirestoreFailure
}
```
> data 레이어에서 AlgorithmRegistry(core/utils) 사용 — domain은 import 없음.

---

## 3. Presentation Layer

### study_session_state.dart (값 객체)
```dart
class StudySessionState {
  final List<CardEntity> cards     ← 이번 세션의 due cards
  final int currentIndex           ← 0부터 시작
  final bool isFlipped             ← 카드 뒤집힘 여부
  final bool isSubmitting          ← 점수 제출 중

  bool get isComplete → currentIndex >= cards.length
  bool get isEmpty → cards.isEmpty
  CardEntity? get currentCard → cards[currentIndex] (범위 초과 시 null)
  int get total → cards.length
  int get progress → currentIndex   ← 완료된 카드 수

  StudySessionState copyWith(...)
}
```

---

### study_notifier.dart
```dart
class StudyNotifier
    extends FamilyAsyncNotifier<StudySessionState, String> {
  // arg = deckId

  @override
  Future<StudySessionState> build(String deckId) async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid
    if uid == null → return StudySessionState.empty()
    result = await getDueCardsUseCase.execute(uid, deckId)
    fold:
      Left → throw Exception(failure.message)
      Right → StudySessionState(cards: cards, currentIndex: 0, isFlipped: false)
  }

  void flip() {
    final s = state.valueOrNull; if null → return
    if (s.isFlipped) return          ← 이미 뒤집혔으면 무시
    state = AsyncData(s.copyWith(isFlipped: true))
  }

  Future<void> submitAnswer(int quality) async {
    final s = state.valueOrNull; if null → return
    final card = s.currentCard; if null → return
    state = AsyncData(s.copyWith(isSubmitting: true))

    final uid = ref.read(authStateProvider).valueOrNull?.uid
    final result = await submitAnswerUseCase.execute(
      uid: uid!, deckId: arg, card: card, quality: quality,
    )
    result.fold(
      Left  → state = AsyncError(...)
      Right → state = AsyncData(s.copyWith(
                 currentIndex: s.currentIndex + 1,
                 isFlipped: false,
                 isSubmitting: false,
               ))
    )
  }
}

final studySessionProvider =
  AsyncNotifierProvider.family<StudyNotifier, StudySessionState, String>(
    StudyNotifier.new,
  )
```

---

### study_providers.dart
```
firestoreCardDataSource → 이미 card_providers에 있으므로 재사용
studyRepositoryProvider → StudyRepositoryImpl(ref.watch(firestoreCardDataSourceProvider))
submitAnswerUseCaseProvider → SubmitAnswerUseCase(ref.watch(studyRepositoryProvider))
```

---

### study_page.dart
**파라미터:** `deckId` (GoRouter에서 전달)

**상태 분기:**
```
studySessionProvider(deckId).when(
  loading → 로딩 스피너
  error   → 에러 + 뒤로 가기
  data(session):
    session.isEmpty    → NoDueCardsWidget ("오늘 복습할 카드가 없습니다")
    session.isComplete → StudyCompleteWidget (완료 요약)
    else               → 카드 학습 UI
)
```

**카드 학습 UI 레이아웃:**
```
AppBar: '학습 중 (currentIndex/total)'
Body:
  Column:
    LinearProgressIndicator (progress/total)
    SizedBox.expand → FlipCardWidget (GestureDetector onTap → flip())
    if !isFlipped → Text('탭하여 뒤집기', style: hint)
    if isFlipped  → DifficultyButtonsWidget
```

---

### flip_card_widget.dart
```dart
FlipCardWidget({
  required String front,
  required String back,
  required bool isFlipped,
  required VoidCallback onTap,
})

// TweenAnimationBuilder 사용 → StatefulWidget 불필요
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: isFlipped ? 1.0 : 0.0),
  duration: Duration(milliseconds: 400),
  curve: Curves.easeInOut,
  builder: (context, value, _) {
    final isFrontVisible = value < 0.5
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)   ← perspective
        ..rotateY(value * pi),
      child: isFrontVisible
        ? _CardFace(text: front, isFront: true)
        : Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(pi),   ← back-face correction
            child: _CardFace(text: back, isFront: false),
          ),
    )
  },
)

GestureDetector(onTap: isFlipped ? null : onTap, child: ...)
```

---

### difficulty_buttons_widget.dart
```
DifficultyButtonsWidget({
  required bool isSubmitting,
  required void Function(int quality) onRate,
})

버튼 4개 (Row):
  Again  → quality 0 → Colors.red
  Hard   → quality 2 → Colors.orange
  Good   → quality 4 → Colors.blue
  Easy   → quality 5 → Colors.green

isSubmitting == true → 버튼 전체 disabled
```

---

### study_complete_widget.dart
```
StudyCompleteWidget({
  required int totalReviewed,
  required VoidCallback onBackToDeck,
})

UI:
  Icon: check_circle (green, large)
  Text: '오늘 복습 완료!'
  Text: '${totalReviewed}장을 복습했습니다'
  FilledButton: '덱으로 돌아가기' → context.pop()
```

---

### app_router.dart 변경
`StudyPlaceholderPage` → `StudyPage(deckId: ...)` 교체.

---

## SM-2 품질 점수 매핑 (확정)
| 버튼 | 레이블 | quality | 색상 |
|------|--------|---------|------|
| Again | 모름 | 0 | red |
| Hard | 어려움 | 2 | orange |
| Good | 보통 | 4 | blue |
| Easy | 쉬움 | 5 | green |

---

## 구현 체크리스트

### Domain
- [ ] study_repository.dart
- [ ] submit_answer_use_case.dart

### Data
- [ ] study_repository_impl.dart (AlgorithmRegistry 사용)

### Presentation
- [ ] study_session_state.dart
- [ ] study_providers.dart
- [ ] study_notifier.dart
- [ ] flip_card_widget.dart (TweenAnimationBuilder)
- [ ] difficulty_buttons_widget.dart
- [ ] study_complete_widget.dart
- [ ] study_page.dart
- [ ] app_router.dart (StudyPage 교체)

### 검증
- [ ] flutter analyze 에러 0개
- [ ] due cards 없을 때 "오늘 복습할 카드가 없습니다" 화면 확인
- [ ] 카드 탭 → 뒷면 flip 애니메이션 확인
- [ ] Again 선택 → interval=1, nextReviewDate=내일 확인
- [ ] Easy 선택 → interval 증가, easeFactor 증가 확인
- [ ] 전체 카드 완료 → StudyCompleteWidget 표시 확인
- [ ] Firestore에 SM-2 상태 업데이트 확인
