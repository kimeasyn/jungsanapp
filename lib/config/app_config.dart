import 'package:flutter/foundation.dart';

/// 앱 환경 설정 클래스
class AppConfig {
  static const String _debugProjectId = 'settlement-app-debug';
  static const String _releaseProjectId = 'settlement-app-prod';
  
  /// 현재 환경이 Debug 모드인지 확인
  static bool get isDebug => kDebugMode;
  
  /// 현재 환경이 Release 모드인지 확인
  static bool get isRelease => kReleaseMode;
  
  /// 현재 Firebase 프로젝트 ID
  static String get projectId => isDebug ? _debugProjectId : _releaseProjectId;
  
  /// 현재 환경 이름
  static String get environment => isDebug ? 'Debug' : 'Release';
  
  /// 로그 레벨 설정
  static bool get enableLogging => isDebug;
  
  /// 테스트 사용자 생성 여부
  static bool get createTestUsers => isDebug;
  
  /// 앱 이름 (환경별)
  static String get appName => isDebug ? '정산 앱 (Debug)' : '정산 앱';
  
  /// 앱 버전 (환경별)
  static String get appVersion => isDebug ? '1.0.0-debug' : '1.0.0';
  
  /// Firebase 설정 정보
  static Map<String, dynamic> get firebaseConfig => {
    'projectId': projectId,
    'environment': environment,
    'enableLogging': enableLogging,
  };
  
  /// 디버그 정보 출력
  static void printDebugInfo() {
    if (enableLogging) {
      print('🔧 App Config:');
      print('  Environment: $environment');
      print('  Project ID: $projectId');
      print('  App Name: $appName');
      print('  App Version: $appVersion');
      print('  Enable Logging: $enableLogging');
      print('  Create Test Users: $createTestUsers');
    }
  }
}

