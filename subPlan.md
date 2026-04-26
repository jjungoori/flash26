# subPlan — Phase 3: Card Feature

## 목표
덱 내 카드 CRUD 구현.
SM-2 초기 상태값을 카드 생성 시 주입.
덱의 cardCount를 Firestore batch로 원자적 동기화.
DeckDetailPlaceholderPage → CardListPage 교체.

---

## 파일 구조

```
lib/features/card/
├── domain/
│   ├── entities/card_entity.dart
│   ├── repositories/card_repository.dart
│   └── usecases/
│       ├── get_cards_use_case.dart
│       ├── get_due_cards_use_case.dart        ← Phase 4에서 사용
│       ├── create_card_use_case.dart
│       ├── update_card_use_case.dart
│       └── delete_card_use_case.dart
├── data/
│   ├── models/card_model.dart
│   ├── datasources/firestore_card_data_source.dart
│   └── repositories/card_repository_impl.dart
└── presentation/
    ├── providers/
    │   ├── card_providers.dart       ← 의존성 체인 + cardsProvider(family)
    │   └── card_action_provider.dart ← AsyncNotifier
    ├── pages/
    │   └── card_list_page.dart
    └── widgets/
        ├── card_item_widget.dart
        └── card_form_widget.dart
```

---

## 1. Domain Layer

### card_entity.dart
```
class CardEntity {
  final String id
  final String deckId
  final String uid
  final String front          ← 앞면 텍스트
  final String back           ← 뒷면 텍스트
  // SM-2 상태 (평탄화)
  final int interval          ← 초기값 1
  final int repetitions       ← 초기값 0
  final double easeFactor     ← 초기값 2.5
  final DateTime nextReviewDate
  final DateTime createdAt
  final DateTime updatedAt
}
```
> Firebase import 없음. SM-2 필드는 Sm2State에서 평탄화해서 직접 보유.
> 도메인 개념상 카드가 SM-2 상태값을 소유하는 것이 자연스럽다.

---

### card_repository.dart (abstract interface)
```
abstract interface class CardRepository {
  Stream<Either<Failure, List<CardEntity>>> getCards(String uid, String deckId)
  Future<Either<Failure, List<CardEntity>>> getDueCards(String uid, String deckId)
  Future<Either<Failure, CardEntity>> createCard({
    required String uid,
    required String deckId,
    required String front,
    required String back,
  })
  Future<Either<Failure, Unit>> updateCard({
    required String uid,
    required String deckId,
    required String cardId,
    required String front,
    required String back,
  })
  Future<Either<Failure, Unit>> deleteCard({
    required String uid,
    required String deckId,
    required String cardId,
  })
}
```

---

### UseCases

| 파일 | 입력 | 출력 |
|------|------|------|
| get_cards_use_case.dart | uid, deckId | Stream<Either<Failure, List<CardEntity>>> |
| get_due_cards_use_case.dart | uid, deckId | Future<Either<Failure, List<CardEntity>>> |
| create_card_use_case.dart | uid, deckId, front, back | Future<Either<Failure, CardEntity>> |
| update_card_use_case.dart | uid, deckId, cardId, front, back | Future<Either<Failure, Unit>> |
| delete_card_use_case.dart | uid, deckId, cardId | Future<Either<Failure, Unit>> |

---

## 2. Data Layer

### card_model.dart
```
class CardModel extends CardEntity {
  factory CardModel.fromFirestore(DocumentSnapshot doc)
    → id: doc.id
      deckId: data['deckId']
      uid: data['uid']
      front: data['front']
      back: data['back']
      interval: data['interval'] ?? 1
      repetitions: data['repetitions'] ?? 0
      easeFactor: (data['easeFactor'] as num?)?.toDouble() ?? 2.5
      nextReviewDate: (data['nextReviewDate'] as Timestamp).toDate()
      createdAt / updatedAt: Timestamp → DateTime

  Map<String, dynamic> toCreateJson()   ← SM-2 초기값 포함
  Map<String, dynamic> toUpdateJson()   ← front, back, updatedAt만
  Map<String, dynamic> toSm2Json()      ← SM-2 상태 업데이트 (Phase 4 사용)
}
```

---

### firestore_card_data_source.dart
```
CollectionReference _cardsRef(uid, deckId)
  → users/{uid}/decks/{deckId}/cards

DocumentReference _deckRef(uid, deckId)
  → users/{uid}/decks/{deckId}

Stream<QuerySnapshot> getCards(uid, deckId)
  → _cardsRef(...).orderBy('createdAt').snapshots()

Future<QuerySnapshot> getDueCards(uid, deckId)
  → _cardsRef(...).get()
  (in-memory 필터링 후 Impl에서 처리)

Future<DocumentReference> createCard(uid, deckId, data)
  → WriteBatch:
      batch.set(newCardRef, data)
      batch.update(deckRef, {'cardCount': FieldValue.increment(1)})
      batch.commit()

Future<void> updateCard(uid, deckId, cardId, data)
  → _cardsRef(...).doc(cardId).update(data)

Future<void> deleteCard(uid, deckId, cardId)
  → WriteBatch:
      batch.delete(cardRef)
      batch.update(deckRef, {'cardCount': FieldValue.increment(-1)})
      batch.commit()
```
> WriteBatch 사용 이유: card 수정 시 deck의 cardCount를 원자적으로 갱신.

---

### card_repository_impl.dart
```
- getCards: QuerySnapshot stream → List<CardModel> 변환 (StreamTransformer)
- getDueCards: 전체 조회 후 nextReviewDate <= now 필터링 + 오름차순 정렬
- createCard: SM-2 초기값(AlgorithmRegistry.defaultAlgorithm.initialState()) 주입
- updateCard: front/back만 업데이트
- deleteCard: batch로 카드 삭제 + cardCount 감소
```

---

## 3. Presentation Layer

### card_providers.dart
```
firestoreCardDataSourceProvider
cardRepositoryProvider
getCardsUseCaseProvider
getDueCardsUseCaseProvider
createCardUseCaseProvider
updateCardUseCaseProvider
deleteCardUseCaseProvider

cardsProvider = StreamProvider.family<List<CardEntity>, String>
  (ref, deckId) {
    uid → authStateProvider
    uid == null → Stream.empty()
    stream → getCardsUseCase.execute(uid, deckId)
    Either 언래핑: Left → throw / Right → emit
  }
```

---

### card_action_provider.dart
```dart
class CardActionNotifier extends AsyncNotifier<void> {
  Future<void> createCard(String deckId, String front, String back)
  Future<void> updateCard(String deckId, String cardId, String front, String back)
  Future<void> deleteCard(String deckId, String cardId)
  // uid는 authStateProvider에서 읽기
  // 패턴: state = AsyncLoading → useCase → fold
}
```

---

### card_list_page.dart
**파라미터:** `deckId` (GoRouter pathParameters에서 추출)

**구성 요소:**
- AppBar:
  - 타이틀: decksProvider에서 deckId 매칭해서 deck.title 표시 (없으면 '...')
  - 우측: `학습 시작` IconButton → `/decks/:deckId/study` (Phase 4 연결)
- Body: `cardsProvider(deckId)` watch
  - loading → CircularProgressIndicator
  - error → 에러 위젯
  - data(empty) → 빈 상태 ("카드를 추가해보세요!")
  - data(list) → ListView of CardItemWidget
- FAB: 카드 추가 → `showCardForm(context, deckId: deckId)`
- `cardActionProvider` 에러 리스너 → SnackBar

---

### card_item_widget.dart
```
CardItemWidget({required CardEntity card, required String deckId})

구성:
  Card → ListTile
    leading: Container (카드 순번 또는 Icon)
    title: 앞면 텍스트 (굵게, maxLines: 2)
    subtitle: 뒷면 텍스트 (회색, maxLines: 1)
    trailing: PopupMenuButton
      - 수정 → showCardForm(context, deckId: deckId, card: card)
      - 삭제 → AlertDialog 확인 후 deleteCard
```

---

### card_form_widget.dart
```
CardFormWidget({required String deckId, CardEntity? card})
  card == null → 생성 모드 ('새 카드 추가')
  card != null → 수정 모드 ('카드 수정')

구성:
  - TextField: 앞면 (required, maxLines: 3)
  - TextField: 뒷면 (required, maxLines: 3)
  - 저장 버튼

showCardForm(context, {required String deckId, CardEntity? card}) 헬퍼 함수
```

---

### app_router.dart 변경
`DeckDetailPlaceholderPage` → `CardListPage` 교체.
`deckId`를 `state.pathParameters['deckId']!`로 전달.

---

## 구현 체크리스트

### Domain
- [ ] card_entity.dart
- [ ] card_repository.dart
- [ ] get_cards_use_case.dart
- [ ] get_due_cards_use_case.dart
- [ ] create_card_use_case.dart
- [ ] update_card_use_case.dart
- [ ] delete_card_use_case.dart

### Data
- [ ] card_model.dart
- [ ] firestore_card_data_source.dart (WriteBatch)
- [ ] card_repository_impl.dart

### Presentation
- [ ] card_providers.dart (StreamProvider.family)
- [ ] card_action_provider.dart
- [ ] card_item_widget.dart
- [ ] card_form_widget.dart
- [ ] card_list_page.dart
- [ ] app_router.dart (CardListPage 교체)

### 검증
- [ ] flutter analyze 에러 0개
- [ ] 카드 생성 → Firestore cards 저장 + deck cardCount +1 확인
- [ ] 카드 삭제 → cardCount -1 확인
- [ ] 카드 수정 → front/back 업데이트, SM-2 상태 유지 확인
- [ ] cardsProvider 실시간 반영 확인
