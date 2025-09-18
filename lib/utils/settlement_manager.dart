import '../models/settlement_info.dart';
import '../services/firestore_service.dart';

class SettlementManager {
  static final SettlementManager _instance = SettlementManager._internal();
  factory SettlementManager() => _instance;
  SettlementManager._internal();

  final FirestoreService _firestoreService = FirestoreService();
  
  // 현재 로그인한 사용자의 정산 목록 가져오기
  Future<List<SettlementInfo>> getSettlementsForUser(String userId) async {
    try {
      return await _firestoreService.getSettlementsByUserId(userId);
    } catch (e) {
      print('정산 목록 조회 오류: $e');
      return [];
    }
  }
  
  // 정산 추가
  Future<String> addSettlement(String userId, SettlementInfo settlement) async {
    try {
      return await _firestoreService.createSettlement(userId, settlement);
    } catch (e) {
      print('정산 추가 오류: $e');
      return '';
    }
  }
  
  // 정산 업데이트
  Future<void> updateSettlement(String userId, SettlementInfo settlement) async {
    try {
      await _firestoreService.updateSettlement(settlement.id, settlement);
    } catch (e) {
      print('정산 업데이트 오류: $e');
    }
  }
  
  // 정산 삭제
  Future<void> deleteSettlement(String userId, String settlementId) async {
    try {
      await _firestoreService.deleteSettlement(settlementId);
    } catch (e) {
      print('정산 삭제 오류: $e');
    }
  }
  
  // 실시간 정산 목록 스트림
  Stream<List<SettlementInfo>> getSettlementsStream(String userId) {
    return _firestoreService.getSettlementsStream(userId);
  }
}
