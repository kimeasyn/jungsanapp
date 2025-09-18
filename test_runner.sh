#!/bin/bash

# 정산 앱 테스트 실행 스크립트
# 사용법: ./test_runner.sh
# 
# 이 스크립트는 다음을 수행합니다:
# 1. 의존성 설치
# 2. Mock 파일 생성
# 3. 단위 테스트 실행 (모델, 유틸리티, 위젯)
# 4. 통합 테스트 실행 (UI 컴포넌트 상호작용)
# 5. 테스트 커버리지 생성

echo "🧪 Flutter 앱 테스트 실행 스크립트"
echo "=================================="

# 의존성 설치
echo "📦 의존성 설치 중..."
flutter pub get

# Mock 파일 생성 (필요시)
echo "🔧 Mock 파일 생성 중..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# 단위 테스트 실행
# 모델, 유틸리티, 위젯 테스트를 포함
echo "🔬 단위 테스트 실행 중..."
flutter test test/models/
flutter test test/utils/
flutter test test/widgets/

# 통합 테스트 실행
# UI 컴포넌트 간의 상호작용 테스트
echo "🔗 통합 테스트 실행 중..."
flutter test test/integration/simple_ui_test.dart

# 테스트 커버리지 생성
echo "📊 테스트 커버리지 생성 중..."
flutter test --coverage

echo "✅ 모든 테스트 완료!"
echo "📈 커버리지 리포트: coverage/lcov.info"
