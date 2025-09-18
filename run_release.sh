#!/bin/bash

# Release 모드 실행 스크립트
echo "🚀 Release 모드 실행 시작"
echo "========================="

# 의존성 설치
echo "📦 의존성 설치 중..."
flutter pub get

# Release 모드로 앱 실행
echo "🚀 Release 모드 앱 실행 중..."
echo "📍 Firebase 프로젝트: settlement-app-prod"
echo "🔍 로깅: 비활성화"
echo "👥 테스트 사용자: 생성하지 않음"
echo ""

flutter run -d chrome --release

