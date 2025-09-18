# 정산 앱 테스트 가이드

## 📋 테스트 구조

### 단위 테스트 (Unit Tests)
- **위치**: `test/` 디렉토리
- **목적**: 개별 클래스와 함수의 동작 검증
- **범위**: 모델, 유틸리티, 서비스 클래스

### 통합 테스트 (Integration Tests)
- **위치**: `integration_test/` 디렉토리
- **목적**: 전체 앱의 사용자 플로우 검증
- **범위**: 페이지 간 네비게이션, 사용자 상호작용

### 위젯 테스트 (Widget Tests)
- **위치**: `test/widgets/` 디렉토리
- **목적**: UI 컴포넌트의 렌더링과 상호작용 검증
- **범위**: 개별 위젯의 동작

## 🚀 테스트 실행 방법

### 1. 전체 테스트 실행
```bash
# 모든 테스트 실행 (단위 + 통합)
flutter test test/models/ test/utils/date_utils_test.dart test/utils/calculation_utils_test.dart test/widgets/ test/integration/simple_ui_test.dart

# 테스트 실행 스크립트 사용
./test_runner.sh
```

### 2. 개별 테스트 실행

#### 단위 테스트만 실행
```bash
flutter test test/models/ test/utils/date_utils_test.dart test/utils/calculation_utils_test.dart test/widgets/
```

#### 통합 테스트만 실행
```bash
flutter test test/integration/simple_ui_test.dart
```

#### 특정 테스트 파일 실행
```bash
flutter test test/models/user_test.dart
flutter test test/utils/calculation_utils_test.dart
flutter test test/widgets/settlement_card_test.dart
```

### 3. 앱 실행 (수동 테스트)
```bash
# 앱 실행
flutter run -d chrome

# 수동 테스트 가이드 참조
cat manual_test_guide.md
```

### 4. 커버리지와 함께 실행
```bash
flutter test --coverage
```

## 📁 테스트 파일 구조

```
test/
├── models/
│   ├── user_test.dart
│   ├── settlement_test.dart
│   └── settlement_info_test.dart
├── utils/
│   ├── auth_manager_test.dart
│   ├── settlement_manager_test.dart
│   ├── date_utils_test.dart
│   └── calculation_utils_test.dart
├── widgets/
│   └── settlement_card_test.dart
└── mocks/
    └── mock_firestore_service.dart

integration_test/
└── app_test.dart
```

## 🧪 테스트 케이스 목록

### 모델 테스트
- ✅ User 모델 생성, 직렬화, 역직렬화
- ✅ Settlement 모델 생성, 직렬화, 역직렬화
- ✅ SettlementInfo 모델 생성, 직렬화, 역직렬화

### 유틸리티 테스트
- ✅ DateHelper 날짜 포맷팅
- ✅ CalculationUtils 최적 정산 계산
- ✅ AuthManager 사용자 인증 관리
- ✅ SettlementManager 정산 데이터 관리

### 위젯 테스트
- ✅ SettlementCard 기본 표시
- ✅ SettlementCard 상호작용 (탭, 편집, 삭제)
- ✅ 긴 텍스트 처리

### 통합 테스트
- ✅ 앱 시작 및 로그인 플로우
- ✅ 새 정산 생성 플로우
- ✅ 정산 삭제 플로우
- ✅ 로그아웃 플로우
- ✅ 빈 정산 목록 상태

## 🔧 Mock 사용

### FirestoreService Mock
- 실제 Firebase 연결 없이 테스트
- 예상되는 데이터 반환
- 오류 상황 시뮬레이션

### 사용 예시
```dart
final mockService = MockFirestoreService();
when(mockService.getUserByEmail('test@example.com'))
    .thenAnswer((_) async => expectedUser);
```

## 📊 테스트 커버리지

테스트 실행 후 `coverage/lcov.info` 파일에서 커버리지 리포트를 확인할 수 있습니다.

### 커버리지 확인 방법
1. `genhtml` 도구 설치 (Ubuntu: `sudo apt-get install lcov`)
2. HTML 리포트 생성: `genhtml coverage/lcov.info -o coverage/html`
3. 브라우저에서 `coverage/html/index.html` 열기

## 🐛 테스트 디버깅

### 테스트 실패 시
1. 테스트 로그 확인
2. Mock 설정 검증
3. 비동기 작업 대기 시간 조정 (`pumpAndSettle()`)

### 일반적인 문제
- **타이밍 이슈**: `await tester.pumpAndSettle()` 사용
- **Mock 설정 오류**: `when()` 절에서 올바른 매개변수 사용
- **위젯 찾기 실패**: `find.byType()` 또는 `find.text()` 사용

## 📝 테스트 작성 가이드

### 새로운 테스트 추가 시
1. 적절한 디렉토리에 테스트 파일 생성
2. `group()` 으로 관련 테스트 그룹화
3. `setUp()` 으로 테스트 데이터 준비
4. `test()` 또는 `testWidgets()` 로 테스트 케이스 작성
5. `expect()` 로 결과 검증

### 모범 사례
- 테스트는 독립적이어야 함
- 명확하고 설명적인 테스트 이름 사용
- Mock을 사용하여 외부 의존성 제거
- 경계값과 오류 상황 테스트 포함
