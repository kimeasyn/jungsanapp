import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:my_flutter_app/utils/settlement_manager.dart';
import 'package:my_flutter_app/services/firestore_service.dart';
import 'package:my_flutter_app/models/settlement_info.dart';
import '../mocks/mock_firestore_service.dart';

void main() {
  group('SettlementManager Tests', () {
    late SettlementManager settlementManager;
    late MockFirestoreService mockFirestoreService;

    setUp(() {
      settlementManager = SettlementManager();
      mockFirestoreService = MockFirestoreService();
    });

    test('사용자별 정산 목록 조회 테스트', () async {
      final expectedSettlements = [
        SettlementInfo(
          id: 'settlement1',
          name: 'Test Settlement 1',
          date: '2024-01-01',
          users: ['User1', 'User2'],
          games: [],
          createdAt: DateTime.now(),
        ),
      ];

      // Mock 설정
      when(mockFirestoreService.getSettlementsByUserId('user_id'))
          .thenAnswer((_) async => expectedSettlements);

      final result = await settlementManager.getSettlementsForUser('user_id');

      expect(result, expectedSettlements);
      verify(mockFirestoreService.getSettlementsByUserId('user_id')).called(1);
    });

    test('정산 추가 테스트', () async {
      final settlement = SettlementInfo(
        id: 'settlement1',
        name: 'Test Settlement',
        date: '2024-01-01',
        users: ['User1', 'User2'],
        games: [],
        createdAt: DateTime.now(),
      );

      // Mock 설정
      when(mockFirestoreService.createSettlement('user_id', settlement))
          .thenAnswer((_) async => 'settlement_id');

      final result = await settlementManager.addSettlement('user_id', settlement);

      expect(result, 'settlement_id');
      verify(mockFirestoreService.createSettlement('user_id', settlement)).called(1);
    });

    test('정산 업데이트 테스트', () async {
      final settlement = SettlementInfo(
        id: 'settlement1',
        name: 'Updated Settlement',
        date: '2024-01-01',
        users: ['User1', 'User2'],
        games: [],
        createdAt: DateTime.now(),
      );

      // Mock 설정
      when(mockFirestoreService.updateSettlement('settlement1', settlement))
          .thenAnswer((_) async {});

      await settlementManager.updateSettlement('user_id', settlement);

      verify(mockFirestoreService.updateSettlement('settlement1', settlement)).called(1);
    });

    test('정산 삭제 테스트', () async {
      // Mock 설정
      when(mockFirestoreService.deleteSettlement('settlement1'))
          .thenAnswer((_) async {});

      await settlementManager.deleteSettlement('user_id', 'settlement1');

      verify(mockFirestoreService.deleteSettlement('settlement1')).called(1);
    });

    test('정산 스트림 테스트', () async {
      final expectedSettlements = [
        SettlementInfo(
          id: 'settlement1',
          name: 'Test Settlement 1',
          date: '2024-01-01',
          users: ['User1', 'User2'],
          games: [],
          createdAt: DateTime.now(),
        ),
      ];

      // Mock 설정
      when(mockFirestoreService.getSettlementsStream('user_id'))
          .thenAnswer((_) => Stream.value(expectedSettlements));

      final stream = settlementManager.getSettlementsStream('user_id');
      final result = await stream.first;

      expect(result, expectedSettlements);
      verify(mockFirestoreService.getSettlementsStream('user_id')).called(1);
    });

    test('오류 발생 시 빈 목록 반환 테스트', () async {
      // Mock 설정 - 오류 발생
      when(mockFirestoreService.getSettlementsByUserId('user_id'))
          .thenThrow(Exception('Database error'));

      final result = await settlementManager.getSettlementsForUser('user_id');

      expect(result, isEmpty);
    });
  });
}
