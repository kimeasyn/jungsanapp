# 🔥 Firebase 설정 가이드

## 1. Firebase Console 설정

### 1.1 프로젝트 생성
1. [Firebase Console](https://console.firebase.google.com/) 접속
2. "프로젝트 추가" 클릭
3. 프로젝트 이름: `settlement-app` (또는 원하는 이름)
4. Google Analytics 활성화 (선택사항)

### 1.2 앱 등록
1. 프로젝트 대시보드에서 "웹 앱 추가" 클릭
2. 앱 닉네임: `settlement-app-web`
3. Firebase Hosting 설정 (선택사항)

### 1.3 Authentication 설정
1. 왼쪽 메뉴에서 "Authentication" 클릭
2. "시작하기" 클릭
3. "Sign-in method" 탭에서 "이메일/비밀번호" 활성화

### 1.4 Firestore 설정
1. 왼쪽 메뉴에서 "Firestore Database" 클릭
2. "데이터베이스 만들기" 클릭
3. 보안 규칙: "테스트 모드에서 시작" 선택
4. 위치: `asia-northeast3` (서울) 선택

## 2. 환경별 설정

### 2.1 Debug 환경
- 프로젝트 ID: `settlement-app-debug`
- 데이터베이스: 테스트 데이터 사용
- 인증: 개발자 계정만 허용

### 2.2 Release 환경
- 프로젝트 ID: `settlement-app-prod`
- 데이터베이스: 프로덕션 데이터
- 인증: 모든 사용자 허용

## 3. 보안 규칙 설정

### 3.1 Firestore 보안 규칙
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

### 3.2 Authentication 보안 규칙
- 이메일/비밀번호 인증만 허용
- 이메일 인증 필수 (선택사항)

