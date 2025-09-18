#!/bin/bash

# Release 모드 빌드 스크립트
echo "🚀 Release 모드 빌드 시작"
echo "========================="

# 의존성 설치
echo "📦 의존성 설치 중..."
flutter pub get

# Release 모드로 웹 빌드
echo "🌐 Release 모드 웹 빌드 중..."
flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=true

# 빌드 완료 메시지
echo "✅ Release 모드 빌드 완료!"
echo "📁 빌드 파일 위치: build/web/"
echo "🚀 실행 방법: flutter run -d chrome --release"
echo "📤 배포 방법: build/web/ 폴더를 웹 서버에 업로드"

