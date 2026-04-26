# subPlan — Phase 2: Deck Feature

## 목표
로그인한 사용자의 덱 CRUD 구현.
Firestore 실시간 스트림으로 덱 목록 표시.
HomePlaceholderPage → DeckListPage 교체.

---

## 파일 구조

```
lib/features/deck/
├── domain/
│   ├── entities/deck_entity.dart
│   ├── repositories/deck_repository.dart       ← interface
│   └── usecases/
│       ├── get_decks_use_case.dart
│       ├── create_deck_use_case.dart
│       ├── update_deck_use_case.dart
│       └── delete_deck_use_case.dart
├── data/
│   ├── models/deck_model.dart
│   ├── datasources/firestore_deck_data_source.dart
│   └── repositories/deck_repository_impl.dart
└── presentation/
    ├── providers/
    │   ├── deck_providers.dart       ← 의존성 체인 + StreamProvider
    │   └── deck_action_provider.dart ← AsyncNotifier (CRUD 액션)
    ├── pages/
    │   └── deck_list_page.dart
    └── widgets/
        ├── deck_card_widget.dart
        └── deck_form_widget.dart     ← 생성/수정 공용 바텀시트
```

---

## 1. Domain Layer

### deck_entity.dart
```
class DeckEntity {
  final String id
  final String uid
  final String title
  final String description     // 빈 문자열 허용
  final int cardCount          // 기본값 0, Phase 3에서 업데이트
  final DateTime createdAt
  final DateTime updatedAt
}
```
> Firebase/Flutter import 없음. 순수 Dart.

---

### deck_repository.dart (abstract interface)
```
abstract interface class DeckRepository {
  Stream<Either<Failure, List<DeckEntity>>> getDecks(String uid)
  Future<Either<Failure, DeckEntity>> createDeck({
    required String uid,
    required String title,
    required String description,
  })
  Future<Either<Failure, Unit>> updateDeck({
    required String uid,
    required String deckId,
    required String title,
    required String description,
  })
  Future<Either<Failure, Unit>> deleteDeck({
    required String uid,
    required String deckId,
  })
}
```

---

### UseCases

| 파일 | 입력 | 출력 |
|------|------|------|
| get_decks_use_case.dart | uid | Stream<Either<Failure, List<DeckEntity>>> |
| create_deck_use_case.dart | uid, title, description | Future<Either<Failure, DeckEntity>> |
| update_deck_use_case.dart | uid, deckId, title, description | Future<Either<Failure, Unit>> |
| delete_deck_use_case.dart | uid, deckId | Future<Either<Failure, Unit>> |

---

## 2. Data Layer

### deck_model.dart
```
class DeckModel extends DeckEntity {
  factory DeckModel.fromFirestore(DocumentSnapshot doc)
    → id: doc.id
      uid: doc['uid']
      title: doc['title']
      description: doc['description'] ?? ''
      cardCount: doc['cardCount'] ?? 0
      createdAt: (doc['createdAt'] as Timestamp).toDate()
      updatedAt: (doc['updatedAt'] as Timestamp).toDate()

  Map<String, dynamic> toJson() → {
    'uid': uid,
    'title': title,
    'description': description,
    'cardCount': cardCount,
    'createdAt': FieldValue.serverTimestamp(),  ← 생성 시
    'updatedAt': FieldValue.serverTimestamp(),  ← 항상
  }
}
```

---

### firestore_deck_data_source.dart
```
class FirestoreDeckDataSource {
  CollectionReference _decksRef(String uid)
    → FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('decks')

  Stream<QuerySnapshot> getDecks(String uid)
    → _decksRef(uid).orderBy('createdAt', descending: true).snapshots()

  Future<DocumentReference> createDeck(String uid, Map<String, dynamic> data)
    → _decksRef(uid).add(data)

  Future<void> updateDeck(String uid, String deckId, Map<String, dynamic> data)
    → _decksRef(uid).doc(deckId).update(data)

  Future<void> deleteDeck(String uid, String deckId)
    → _decksRef(uid).doc(deckId).delete()
}
```

---

### deck_repository_impl.dart
```
class DeckRepositoryImpl implements DeckRepository {
  - getDecks: QuerySnapshot stream → List<DeckModel> 변환
    에러 시 Left(FirestoreFailure)
  - createDeck: DocumentReference → DeckModel 반환
  - updateDeck: void → Right(unit)
  - deleteDeck: void → Right(unit)
  공통 예외 처리: FirebaseException → FirestoreFailure / 나머지 → UnknownFailure
}
```

---

## 3. Presentation Layer

### deck_providers.dart — 의존성 체인
```
firestoreProvider (Provider<FirebaseFirestore>)
  ↓
firestoreDeckDataSourceProvider
  ↓
deckRepositoryProvider
  ↓
getDecksUseCaseProvider
createDeckUseCaseProvider
updateDeckUseCaseProvider
deleteDeckUseCaseProvider
  ↓
decksProvider (StreamProvider<List<DeckEntity>>)
  - authStateProvider에서 uid 읽기
  - uid == null → Stream.empty()
  - uid 있음 → GetDecksUseCase.execute(uid)
  - Either 언래핑: Left → throw, Right → List 방출
```

---

### deck_action_provider.dart
```dart
class DeckActionNotifier extends AsyncNotifier<void> {
  Future<void> createDeck(String title, String description)
    → uid 읽기 (authStateProvider)
    → state = AsyncLoading
    → useCase 호출
    → fold: Left → AsyncError / Right → AsyncData(null)

  Future<void> updateDeck(String deckId, String title, String description)
    // 동일 패턴

  Future<void> deleteDeck(String deckId)
    // 동일 패턴
}
```

---

### deck_list_page.dart
**구성 요소:**
- `AppBar`: 'Flashcard' 타이틀 + 우측 로그아웃 IconButton
- `decksProvider` watch:
  - loading → `CircularProgressIndicator`
  - error → 에러 메시지
  - data(empty) → 빈 상태 위젯 ("덱을 만들어보세요!")
  - data(list) → `GridView` of `DeckCardWidget`
- `FloatingActionButton` → `DeckFormWidget` 바텀시트 open (생성 모드)

**그리드 레이아웃:**
- `crossAxisCount: 2` (모바일), 웹에서는 `crossAxisCount: 3~4`
- `ResponsiveGridDelegate` 또는 `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 240)`

---

### deck_card_widget.dart
```
DeckCardWidget({required DeckEntity deck})

Card 구성:
  - InkWell (tap → /decks/:deckId, Phase 3에서 연결)
  - 덱 제목 (굵게)
  - 카드 수: '{cardCount}장'
  - PopupMenuButton → 수정 / 삭제
    - 수정: DeckFormWidget 바텀시트 open (수정 모드)
    - 삭제: AlertDialog 확인 후 deleteDeck
```

---

### deck_form_widget.dart
```
DeckFormWidget({DeckEntity? deck})
  deck == null → 생성 모드 (타이틀: '새 덱 만들기')
  deck != null → 수정 모드 (타이틀: '덱 수정')

구성:
  - TextField: 덱 이름 (필수, 최대 50자)
  - TextField: 설명 (선택, 최대 200자, multiline)
  - 저장 버튼 → createDeck / updateDeck 호출
  - deckActionProvider 에러 시 SnackBar

showDeckForm(context, {DeckEntity? deck}) 헬퍼 함수:
  showModalBottomSheet(...)로 호출
```

---

### app_router.dart 변경
`HomePlaceholderPage` → `DeckListPage` 교체.
`/decks/:deckId` 라우트에 `deckId` pathParameters 전달.

---

## 구현 체크리스트

### Domain
- [ ] deck_entity.dart
- [ ] deck_repository.dart
- [ ] get_decks_use_case.dart
- [ ] create_deck_use_case.dart
- [ ] update_deck_use_case.dart
- [ ] delete_deck_use_case.dart

### Data
- [ ] deck_model.dart
- [ ] firestore_deck_data_source.dart
- [ ] deck_repository_impl.dart

### Presentation
- [ ] deck_providers.dart (의존성 체인 + decksProvider)
- [ ] deck_action_provider.dart
- [ ] deck_card_widget.dart
- [ ] deck_form_widget.dart
- [ ] deck_list_page.dart
- [ ] app_router.dart (DeckListPage 교체)

### 검증
- [ ] flutter analyze 에러 0개
- [ ] 덱 생성 → Firestore 저장 + 목록 즉시 반영 확인
- [ ] 덱 수정 → 제목/설명 업데이트 확인
- [ ] 덱 삭제 → AlertDialog 확인 후 제거 확인
- [ ] 로그아웃 버튼 → /login 리다이렉트 확인
