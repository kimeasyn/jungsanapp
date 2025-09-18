import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_app/utils/date_utils.dart';

void main() {
  group('DateHelper Tests', () {
    test('getTodayDate 테스트', () {
      final today = DateTime.now();
      final expectedDate = '${today.year}년 ${today.month}월 ${today.day}일';
      
      final result = DateHelper.getTodayDate();
      
      expect(result, expectedDate);
    });

    test('getTodayDate 형식 테스트', () {
      final result = DateHelper.getTodayDate();
      
      // "년", "월", "일"이 포함되어야 함
      expect(result, contains('년'));
      expect(result, contains('월'));
      expect(result, contains('일'));
    });

    test('getTodayDate 현재 날짜 반환 테스트', () {
      final result = DateHelper.getTodayDate();
      final today = DateTime.now();
      
      // 현재 년도가 포함되어야 함
      expect(result, contains('${today.year}년'));
      expect(result, contains('${today.month}월'));
      expect(result, contains('${today.day}일'));
    });
  });
}
