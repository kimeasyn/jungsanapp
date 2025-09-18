# 🔧 환경별 설정 가이드

## 📋 개요

이 앱은 Debug 모드와 Release 모드로 나뉘어져 있으며, 각각 다른 Firebase 프로젝트를 사용합니다.

## 🏗️ 환경 구조

### Debug 모드 (개발용)
- **Firebase 프로젝트**: `settlement-app-debug`
- **용도**: 개발 및 테스트
- **특징**:
  - 상세한 로깅 활성화
  - 테스트 사용자 자동 생성
  - Hot Reload 지원
  - 디버그 정보 표시

### Release 모드 (프로덕션용)
- **Firebase 프로젝트**: `settlement-app-prod`
- **용도**: 실제 사용자 서비스
- **특징**:
  - 로깅 최소화
  - 테스트 사용자 생성하지 않음
  - 최적화된 성능
  - 프로덕션 데이터 사용

## 🚀 실행 방법

### Debug 모드 실행
```bash
# 스크립트 사용 (권장)
./run_debug.sh

# 직접 실행
flutter run -d chrome --debug
```

### Release 모드 실행
```bash
# 스크립트 사용 (권장)
./run_release.sh

# 직접 실행
flutter run -d chrome --release
```

## 🔥 Firebase 설정

### 1. Debug 프로젝트 설정
1. Firebase Console에서 `settlement-app-debug` 프로젝트 생성
2. 웹 앱 등록
3. Authentication 활성화 (이메일/비밀번호)
4. Firestore Database 생성
5. `lib/firebase_options_debug.dart`에 실제 설정값 입력

### 2. Release 프로젝트 설정
1. Firebase Console에서 `settlement-app-prod` 프로젝트 생성
2. 웹 앱 등록
3. Authentication 활성화 (이메일/비밀번호)
4. Firestore Database 생성
5. `lib/firebase_options_release.dart`에 실제 설정값 입력

### 3. 보안 규칙 설정

#### Firestore 보안 규칙
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // 사용자 문서
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // 정산 문서
    match /settlements/{settlementId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

## 📁 파일 구조

```
lib/
├── config/
│   └── app_config.dart              # 환경 설정 클래스
├── firebase_options.dart            # 기본 Firebase 설정
├── firebase_options_debug.dart      # Debug Firebase 설정
├── firebase_options_release.dart    # Release Firebase 설정
└── main.dart                        # 메인 진입점

scripts/
├── run_debug.sh                     # Debug 실행 스크립트
├── run_release.sh                   # Release 실행 스크립트
├── build_debug.sh                   # Debug 빌드 스크립트
└── build_release.sh                 # Release 빌드 스크립트
```

## 🔧 설정 변경

### 환경별 설정 수정
`lib/config/app_config.dart`에서 환경별 설정을 수정할 수 있습니다:

```dart
class AppConfig {
  // Debug 모드에서만 테스트 사용자 생성
  static bool get createTestUsers => isDebug;
  
  // Debug 모드에서만 로깅 활성화
  static bool get enableLogging => isDebug;
  
  // 환경별 앱 이름
  static String get appName => isDebug ? '정산 앱 (Debug)' : '정산 앱';
}
```

### Firebase 설정 수정
1. Firebase Console에서 프로젝트 설정 확인
2. 해당 환경의 `firebase_options_*.dart` 파일 수정
3. 실제 API 키와 프로젝트 ID 입력

## 🧪 테스트

### 환경별 테스트
```bash
# Debug 모드에서 테스트
flutter run -d chrome --debug
# 테스트 사용자가 자동 생성됨

# Release 모드에서 테스트
flutter run -d chrome --release
# 실제 사용자 계정으로 테스트
```

## 📦 배포

### Debug 모드 배포
```bash
./build_debug.sh
# build/web/ 폴더를 개발 서버에 업로드
```

### Release 모드 배포
```bash
./build_release.sh
# build/web/ 폴더를 프로덕션 서버에 업로드
```

## ⚠️ 주의사항

1. **API 키 보안**: 실제 API 키는 환경 변수나 별도 설정 파일에 저장
2. **데이터 분리**: Debug와 Release 데이터베이스는 완전히 분리
3. **권한 설정**: 각 환경별로 적절한 Firestore 보안 규칙 설정
4. **로깅**: Release 모드에서는 민감한 정보 로깅 금지

## 🔍 디버깅

### Debug 모드에서 디버깅
- 브라우저 개발자 도구에서 상세한 로그 확인
- Firebase Console에서 실시간 데이터베이스 상태 확인
- Hot Reload로 빠른 개발

### Release 모드에서 디버깅
- 최소한의 로그만 출력
- 프로덕션 환경과 동일한 조건에서 테스트
- 성능 최적화 확인

