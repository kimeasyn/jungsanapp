import '../models/user.dart';
import '../services/firestore_service.dart';
import '../config/app_config.dart';

class AuthManager {
  static final AuthManager _instance = AuthManager._internal();
  factory AuthManager() => _instance;
  AuthManager._internal();

  User? _currentUser;
  final FirestoreService _firestoreService = FirestoreService();

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // 회원가입
  Future<bool> register(String email, String name, String password) async {
    try {
      print('회원가입 시도: $email');
      
      // 이메일 중복 확인
      final existingUser = await _firestoreService.getUserByEmail(email);
      if (existingUser != null) {
        print('이미 존재하는 이메일: $email');
        return false;
      }

      print('새 사용자 생성 중...');
      
      // 새 사용자 생성
      final newUser = User(
        id: '', // Firestore에서 자동 생성
        email: email,
        name: name,
        password: password, // 실제로는 해시 처리 필요
        createdAt: DateTime.now(),
      );

      // Firestore에 저장
      final userId = await _firestoreService.createUser(newUser);
      print('사용자 생성 완료: $userId');
      
      _currentUser = newUser.copyWith(id: userId);
      return true;
    } catch (e) {
      print('회원가입 오류: $e');
      return false;
    }
  }

  // 로그인
  Future<bool> login(String email, String password) async {
    try {
      print('로그인 시도: $email');
      final user = await _firestoreService.getUserByEmail(email);
      
      if (user == null) {
        print('사용자를 찾을 수 없음: $email');
        return false;
      }
      
      print('사용자 발견: ${user.name}, 비밀번호 확인 중...');
      
      if (user.password == password) {
        print('비밀번호 일치, 로그인 성공');
        _currentUser = user.copyWith(lastLoginAt: DateTime.now());
        // 마지막 로그인 시간 업데이트
        await _firestoreService.updateUser(user.id, _currentUser!);
        return true;
      } else {
        print('비밀번호 불일치');
        return false;
      }
    } catch (e) {
      print('로그인 오류: $e');
      return false;
    }
  }

  // 로그아웃
  void logout() {
    _currentUser = null;
  }

  // 사용자 정보 업데이트
  Future<void> updateUser(User updatedUser) async {
    try {
      await _firestoreService.updateUser(updatedUser.id, updatedUser);
      if (_currentUser?.id == updatedUser.id) {
        _currentUser = updatedUser;
      }
    } catch (e) {
      print('사용자 업데이트 오류: $e');
    }
  }

  // 사용자 ID로 찾기
  Future<User?> getUserById(String id) async {
    try {
      return await _firestoreService.getUserById(id);
    } catch (e) {
      print('사용자 조회 오류: $e');
      return null;
    }
  }

  // 테스트용 사용자 생성 (Debug 모드에서만)
  Future<void> createTestUsers() async {
    // Debug 모드가 아니면 테스트 사용자 생성하지 않음
    if (!AppConfig.createTestUsers) {
      return;
    }
    
    try {
      if (AppConfig.enableLogging) {
        print('테스트 사용자 생성 시도...');
      }
      
      // 테스트 사용자들이 이미 존재하는지 확인
      final testUser1 = await _firestoreService.getUserByEmail('test1@example.com');
      final testUser2 = await _firestoreService.getUserByEmail('test2@example.com');

      if (testUser1 == null) {
        if (AppConfig.enableLogging) {
          print('테스트 사용자1 생성 중...');
        }
        final userId1 = await _firestoreService.createUser(User(
          id: '',
          email: 'test1@example.com',
          name: '테스트 사용자1',
          password: '1234',
          createdAt: DateTime.now(),
        ));
        if (AppConfig.enableLogging) {
          print('테스트 사용자1 생성 완료: $userId1');
        }
      } else {
        if (AppConfig.enableLogging) {
          print('테스트 사용자1 이미 존재: ${testUser1.id}');
        }
      }

      if (testUser2 == null) {
        if (AppConfig.enableLogging) {
          print('테스트 사용자2 생성 중...');
        }
        final userId2 = await _firestoreService.createUser(User(
          id: '',
          email: 'test2@example.com',
          name: '테스트 사용자2',
          password: '1234',
          createdAt: DateTime.now(),
        ));
        if (AppConfig.enableLogging) {
          print('테스트 사용자2 생성 완료: $userId2');
        }
      } else {
        if (AppConfig.enableLogging) {
          print('테스트 사용자2 이미 존재: ${testUser2.id}');
        }
      }
      
      if (AppConfig.enableLogging) {
        print('테스트 사용자 생성 완료');
      }
    } catch (e) {
      if (AppConfig.enableLogging) {
        print('테스트 사용자 생성 오류: $e');
        // 권한 오류인 경우 무시하고 계속 진행
        if (e.toString().contains('permission-denied')) {
          print('Firestore 권한 오류 - 보안 규칙을 확인해주세요');
        }
      }
    }
  }
}
