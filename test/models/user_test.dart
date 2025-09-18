import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/models/user.dart';

void main() {
  group('User Model Tests', () {
    late User testUser;

    setUp(() {
      testUser = User(
        id: 'test_id',
        email: 'test@example.com',
        name: 'Test User',
        password: 'password123',
        createdAt: DateTime(2024, 1, 1),
        lastLoginAt: DateTime(2024, 1, 2),
      );
    });

    test('User 생성 테스트', () {
      expect(testUser.id, 'test_id');
      expect(testUser.email, 'test@example.com');
      expect(testUser.name, 'Test User');
      expect(testUser.password, 'password123');
      expect(testUser.createdAt, DateTime(2024, 1, 1));
      expect(testUser.lastLoginAt, DateTime(2024, 1, 2));
    });

    test('toJson 변환 테스트', () {
      final json = testUser.toJson();
      
      expect(json['id'], 'test_id');
      expect(json['email'], 'test@example.com');
      expect(json['name'], 'Test User');
      expect(json['password'], 'password123');
      expect(json['createdAt'], DateTime(2024, 1, 1).toIso8601String());
      expect(json['lastLoginAt'], DateTime(2024, 1, 2).toIso8601String());
    });

    test('fromJson 변환 테스트', () {
      final json = {
        'id': 'test_id',
        'email': 'test@example.com',
        'name': 'Test User',
        'password': 'password123',
        'createdAt': DateTime(2024, 1, 1).toIso8601String(),
        'lastLoginAt': DateTime(2024, 1, 2).toIso8601String(),
      };

      final user = User.fromJson(json);
      
      expect(user.id, 'test_id');
      expect(user.email, 'test@example.com');
      expect(user.name, 'Test User');
      expect(user.password, 'password123');
      expect(user.createdAt, DateTime(2024, 1, 1));
      expect(user.lastLoginAt, DateTime(2024, 1, 2));
    });

    test('copyWith 테스트', () {
      final updatedUser = testUser.copyWith(
        name: 'Updated Name',
        lastLoginAt: DateTime(2024, 1, 3),
      );

      expect(updatedUser.id, 'test_id');
      expect(updatedUser.email, 'test@example.com');
      expect(updatedUser.name, 'Updated Name');
      expect(updatedUser.password, 'password123');
      expect(updatedUser.createdAt, DateTime(2024, 1, 1));
      expect(updatedUser.lastLoginAt, DateTime(2024, 1, 3));
    });

    test('copyWith null 값 테스트', () {
      final updatedUser = testUser.copyWith(
        name: 'Updated Name',
        lastLoginAt: null,
      );

      expect(updatedUser.id, 'test_id');
      expect(updatedUser.email, 'test@example.com');
      expect(updatedUser.name, 'Updated Name');
      expect(updatedUser.password, 'password123');
      expect(updatedUser.createdAt, DateTime(2024, 1, 1));
      expect(updatedUser.lastLoginAt, null);
    });
  });
}

