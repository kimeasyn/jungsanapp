#!/bin/bash

# Debug 모드 실행 스크립트
echo "🔧 Debug 모드 실행 시작"
echo "========================"

# 의존성 설치
echo "📦 의존성 설치 중..."
flutter pub get

# Debug 모드로 앱 실행
echo "🚀 Debug 모드 앱 실행 중..."
echo "📍 Firebase 프로젝트: settlement-app-debug"
echo "🔍 로깅: 활성화"
echo "👥 테스트 사용자: 자동 생성"
echo ""

flutter run -d chrome --debug

