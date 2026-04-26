# Flashcard Web App — CLAUDE.md

## 프로젝트 개요
Flutter Web 기반 플래시카드 앱. Firebase Auth + Firestore 사용.
SM-2 알고리즘 기반 스페이스드 리피티션 지원.

## 프로젝트 목적
효율적인 구간학습 보조.

## 구현해야할 기능
덱 관리
- 덱 생성, 삭제, 수정, 조회... 등

덱 수정
- 카드 추가, 삭제, 수정... 등

플래시카드 암기 기능
- 플래시카드 앞 뒤 뒤집기
- 구간학습 알고리즘 기반 정/오답 또는 체감 난이도 확인 버튼 (기본 SM-2, 확장 가능성 남겨두기)

## 추후 확장 가능성이 있는 기능
통계

## 기술 스택
- Flutter Web
- Riverpod (상태관리)
- GoRouter (라우팅)
- Firebase Auth + Firestore

## 아키텍처: Clean Architecture (Feature-first)
의존성 방향: presentation → domain ← data
- domain 레이어는 절대 외부 패키지를 import하지 않는다 (순수 Dart)
- data 레이어만 Firebase SDK를 import한다
- UseCase는 단일 책임: 파일 하나에 public method 하나

## 폴더 구조 규칙
lib/
core/        → 전역 상수, 테마, 에러, 유틸
features/    → auth / deck / card / study (각각 data/domain/presentation)
shared/      → 재사용 위젯, GoRouter 설정

## 네이밍 컨벤션
- Entity:      UserEntity, DeckEntity, CardEntity, StudySessionEntity
- Model:       UserModel, DeckModel, CardModel (fromJson/toJson 보유)
- Repository:  AuthRepository (interface), AuthRepositoryImpl (구현체)
- UseCase:     LoginUseCase, CreateDeckUseCase, StudyCardUseCase
- Provider:    authViewModelProvider, deckViewModelProvider
- Page:        LoginPage, DeckListPage, StudyPage
- Widget:      FlipCardWidget, TagChipWidget, ProgressBarWidget

## 에러 처리
- 모든 repository/usecase는 Either<Failure, T> 반환 (또는 Result 패턴)
- Failure 클래스는 core/errors/에 정의
- UI에서 AsyncValue로 로딩/에러/데이터 상태 처리

## 금지 사항
- domain 레이어에서 Firebase/Flutter import 금지
- BuildContext를 ViewModel에 전달 금지
- StatefulWidget 남용 금지 (Riverpod ConsumerWidget 사용)
- God object, God provider 금지

## SM-2 알고리즘
- core/utils/sm2_algorithm.dart에 구현
- 품질 점수 0~5: 0~2 = 오답(interval 초기화), 3~5 = 정답
- easeFactor 최솟값: 1.3

## Firestore 컬렉션 구조
users/{uid}/
decks/{deckId}/
cards/{cardId}/

## 자주 쓰는 커맨드
flutter run -d chrome
flutter pub get
dart fix --apply
flutter analyze

## 알고리즘 확장 규칙
- 새 알고리즘은 SpacedRepetitionAlgorithm 인터페이스 구현
- 알고리즘 상태는 Map<String, dynamic>으로 직렬화
- AlgorithmRegistry에 등록하는 것 외 기존 코드 수정 금지
- domain 레이어 (인터페이스/값객체)는 절대 수정하지 않음