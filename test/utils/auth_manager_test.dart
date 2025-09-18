import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:my_flutter_app/utils/auth_manager.dart';
import 'package:my_flutter_app/services/firestore_service.dart';
import 'package:my_flutter_app/models/user.dart';
import '../mocks/mock_firestore_service.dart';

void main() {
  group('AuthManager Tests', () {
    late AuthManager authManager;
    late MockFirestoreService mockFirestoreService;

    setUp(() {
      authManager = AuthManager();
      mockFirestoreService = MockFirestoreService();
      
      // Mock을 사용하도록 설정 (실제로는 의존성 주입이 필요)
      // 여기서는 테스트용으로 직접 설정
    });

    test('초기 상태 테스트', () {
      expect(authManager.isLoggedIn, false);
      expect(authManager.currentUser, null);
    });

    test('로그아웃 테스트', () {
      // 로그인 상태로 설정
      authManager.logout();
      
      expect(authManager.isLoggedIn, false);
      expect(authManager.currentUser, null);
    });

    test('사용자 정보 업데이트 테스트', () async {
      final user = User(
        id: 'test_id',
        email: 'test@example.com',
        name: 'Test User',
        password: 'password123',
        createdAt: DateTime.now(),
      );

      // Mock 설정
      when(mockFirestoreService.updateUser(any, any)).thenAnswer((_) async {});

      await authManager.updateUser(user);

      // Mock이 호출되었는지 확인
      verify(mockFirestoreService.updateUser(user.id, user)).called(1);
    });

    test('사용자 ID로 조회 테스트', () async {
      final expectedUser = User(
        id: 'test_id',
        email: 'test@example.com',
        name: 'Test User',
        password: 'password123',
        createdAt: DateTime.now(),
      );

      // Mock 설정
      when(mockFirestoreService.getUserById('test_id')).thenAnswer((_) async => expectedUser);

      final result = await authManager.getUserById('test_id');

      expect(result, expectedUser);
      verify(mockFirestoreService.getUserById('test_id')).called(1);
    });

    test('존재하지 않는 사용자 ID로 조회 테스트', () async {
      // Mock 설정
      when(mockFirestoreService.getUserById('nonexistent_id')).thenAnswer((_) async => null);

      final result = await authManager.getUserById('nonexistent_id');

      expect(result, null);
      verify(mockFirestoreService.getUserById('nonexistent_id')).called(1);
    });
  });
}
