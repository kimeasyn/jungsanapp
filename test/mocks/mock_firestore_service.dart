import 'package:mockito/mockito.dart';
import 'package:my_flutter_app/services/firestore_service.dart';
import 'package:my_flutter_app/models/user.dart';
import 'package:my_flutter_app/models/settlement_info.dart';

class MockFirestoreService extends Mock implements FirestoreService {
  @override
  Future<String> createUser(User user) async {
    return 'mock_user_id';
  }

  @override
  Future<User?> getUserByEmail(String email) async {
    if (email == 'test@example.com') {
      return User(
        id: 'mock_user_id',
        email: 'test@example.com',
        name: 'Test User',
        password: 'password123',
        createdAt: DateTime.now(),
      );
    }
    return null;
  }

  @override
  Future<User?> getUserById(String id) async {
    if (id == 'mock_user_id') {
      return User(
        id: 'mock_user_id',
        email: 'test@example.com',
        name: 'Test User',
        password: 'password123',
        createdAt: DateTime.now(),
      );
    }
    return null;
  }

  @override
  Future<void> updateUser(String id, User user) async {
    // Mock implementation
  }

  @override
  Future<String> createSettlement(String userId, SettlementInfo settlement) async {
    return 'mock_settlement_id';
  }

  @override
  Future<List<SettlementInfo>> getSettlementsByUserId(String userId) async {
    if (userId == 'mock_user_id') {
      return [
        SettlementInfo(
          id: 'settlement1',
          name: 'Test Settlement 1',
          date: '2024-01-01',
          users: ['User1', 'User2'],
          games: [],
          createdAt: DateTime.now(),
        ),
        SettlementInfo(
          id: 'settlement2',
          name: 'Test Settlement 2',
          date: '2024-01-02',
          users: ['User1', 'User2', 'User3'],
          games: [],
          createdAt: DateTime.now(),
        ),
      ];
    }
    return [];
  }

  @override
  Future<void> updateSettlement(String settlementId, SettlementInfo settlement) async {
    // Mock implementation
  }

  @override
  Future<void> deleteSettlement(String settlementId) async {
    // Mock implementation
  }

  @override
  Stream<List<SettlementInfo>> getSettlementsStream(String userId) async* {
    final settlements = await getSettlementsByUserId(userId);
    yield settlements;
  }

  @override
  Stream<User?> getUserStream(String userId) async* {
    final user = await getUserById(userId);
    yield user;
  }
}
