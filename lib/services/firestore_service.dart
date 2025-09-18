import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/settlement_info.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Users Collection
  static const String _usersCollection = 'users';
  static const String _settlementsCollection = 'settlements';

  // User 관련 메서드들
  Future<String> createUser(User user) async {
    try {
      final docRef = await _firestore
          .collection(_usersCollection)
          .add(user.toJson());
      return docRef.id;
    } catch (e) {
      throw Exception('사용자 생성 실패: $e');
    }
  }

  Future<User?> getUserByEmail(String email) async {
    try {
      print('이메일로 사용자 조회 시도: $email');
      
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      print('쿼리 결과: ${querySnapshot.docs.length}개 문서 발견');
      
      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        print('사용자 발견: ${doc.id}');
        return User.fromJson({
          'id': doc.id,
          ...doc.data(),
        });
      }
      
      print('사용자를 찾을 수 없음');
      return null;
    } catch (e) {
      print('사용자 조회 오류: $e');
      throw Exception('사용자 조회 실패: $e');
    }
  }

  Future<User?> getUserById(String id) async {
    try {
      final doc = await _firestore
          .collection(_usersCollection)
          .doc(id)
          .get();

      if (doc.exists) {
        return User.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      throw Exception('사용자 조회 실패: $e');
    }
  }

  Future<void> updateUser(String id, User user) async {
    try {
      await _firestore
          .collection(_usersCollection)
          .doc(id)
          .update(user.toJson());
    } catch (e) {
      throw Exception('사용자 업데이트 실패: $e');
    }
  }

  // Settlement 관련 메서드들
  Future<String> createSettlement(String userId, SettlementInfo settlement) async {
    try {
      final docRef = await _firestore
          .collection(_settlementsCollection)
          .add({
            'userId': userId,
            ...settlement.toJson(),
          });
      return docRef.id;
    } catch (e) {
      throw Exception('정산 생성 실패: $e');
    }
  }

  Future<List<SettlementInfo>> getSettlementsByUserId(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_settlementsCollection)
          .where('userId', isEqualTo: userId)
          .get();

      final settlements = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return SettlementInfo.fromJson(data);
      }).toList();

      // createdAt으로 정렬 (클라이언트 사이드)
      settlements.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return settlements;
    } catch (e) {
      throw Exception('정산 목록 조회 실패: $e');
    }
  }

  Future<void> updateSettlement(String settlementId, SettlementInfo settlement) async {
    try {
      await _firestore
          .collection(_settlementsCollection)
          .doc(settlementId)
          .update(settlement.toJson());
    } catch (e) {
      throw Exception('정산 업데이트 실패: $e');
    }
  }

  Future<void> deleteSettlement(String settlementId) async {
    try {
      await _firestore
          .collection(_settlementsCollection)
          .doc(settlementId)
          .delete();
    } catch (e) {
      throw Exception('정산 삭제 실패: $e');
    }
  }

  // 실시간 정산 목록 스트림
  Stream<List<SettlementInfo>> getSettlementsStream(String userId) {
    return _firestore
        .collection(_settlementsCollection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final settlements = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return SettlementInfo.fromJson(data);
      }).toList();
      
      // createdAt으로 정렬 (클라이언트 사이드)
      settlements.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return settlements;
    });
  }

  // 실시간 사용자 스트림
  Stream<User?> getUserStream(String userId) {
    return _firestore
        .collection(_usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return User.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    });
  }
}
