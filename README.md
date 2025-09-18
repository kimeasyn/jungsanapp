# 정산 앱 (Settlement App)

Flutter로 개발된 정산 관리 애플리케이션입니다.

## 주요 기능

- 사용자 인증 (회원가입/로그인)
- 정산 그룹 관리
- 게임별 정산 입력
- 최적 정산 계산
- Firebase Firestore 연동

## 환경별 실행

### Debug 모드 (개발용)
```bash
# Debug 모드 실행
./run_debug.sh
# 또는
flutter run -d chrome --debug

# Debug 모드 빌드
./build_debug.sh
```

**Debug 모드 특징:**
- Firebase 프로젝트: `settlement-app-debug`
- 로깅: 활성화
- 테스트 사용자: 자동 생성
- Hot Reload: 지원

### Release 모드 (프로덕션용)
```bash
# Release 모드 실행
./run_release.sh
# 또는
flutter run -d chrome --release

# Release 모드 빌드
./build_release.sh
```

**Release 모드 특징:**
- Firebase 프로젝트: `settlement-app-prod`
- 로깅: 비활성화
- 테스트 사용자: 생성하지 않음
- 최적화된 성능

## 테스트 실행

### 단위 테스트
```bash
# 모든 단위 테스트 실행
flutter test test/models/ test/utils/date_utils_test.dart test/utils/calculation_utils_test.dart test/widgets/

# 개별 테스트 실행
flutter test test/models/           # 모델 테스트만
flutter test test/widgets/          # 위젯 테스트만
flutter test test/utils/            # 유틸리티 테스트만
```

### 통합 테스트
```bash
# UI 통합 테스트 실행
flutter test test/integration/simple_ui_test.dart

# 수동 테스트 (앱 실행 후)
flutter run -d chrome
# 브라우저에서 http://localhost:포트번호 접속하여 수동 테스트
```

### 전체 테스트
```bash
# 모든 테스트 실행 (단위 + 통합)
flutter test test/models/ test/utils/date_utils_test.dart test/utils/calculation_utils_test.dart test/widgets/ test/integration/simple_ui_test.dart

# 테스트 실행 스크립트 사용
./test_runner.sh
```

### E2E 테스트 (선택사항)
```bash
# Node.js와 Puppeteer 필요
./test_e2e.sh
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
