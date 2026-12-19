import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/member_id.dart';

void main() {
  group('generateMemberId', () {
    test('starts with AV-', () {
      expect(generateMemberId(), startsWith('AV-'));
    });

    test('is 9 characters long', () {
      expect(generateMemberId().length, 9);
    });

    test('uses only the restricted alphabet after the prefix', () {
      const allowed = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      for (var i = 0; i < 200; i++) {
        final id = generateMemberId();
        final suffix = id.substring(3);
        for (final char in suffix.split('')) {
          expect(allowed.contains(char), isTrue, reason: 'unexpected char $char in $id');
        }
      }
    });

    test('never contains the excluded characters 0, O, 1, I', () {
      for (var i = 0; i < 200; i++) {
        final id = generateMemberId();
        expect(id.contains('0'), isFalse);
        expect(id.contains('O'), isFalse);
        expect(id.contains('1'), isFalse);
        expect(id.contains('I'), isFalse);
      }
    });

    test('many generated IDs are all valid', () {
      for (var i = 0; i < 500; i++) {
        expect(isValidMemberId(generateMemberId()), isTrue);
      }
    });
  });

  group('isValidMemberId', () {
    test('accepts a well-formed ID', () {
      expect(isValidMemberId('AV-7KPX2Q'), isTrue);
    });

    test('rejects a missing prefix', () {
      expect(isValidMemberId('7KPX2Q'), isFalse);
    });

    test('rejects a lowercase prefix', () {
      expect(isValidMemberId('av-7KPX2Q'), isFalse);
    });

    test('rejects the wrong length', () {
      expect(isValidMemberId('AV-7KPX2'), isFalse);
      expect(isValidMemberId('AV-7KPX2QQ'), isFalse);
    });

    test('rejects excluded characters', () {
      expect(isValidMemberId('AV-0KPX2Q'), isFalse);
      expect(isValidMemberId('AV-OKPX2Q'), isFalse);
      expect(isValidMemberId('AV-1KPX2Q'), isFalse);
      expect(isValidMemberId('AV-IKPX2Q'), isFalse);
    });

    test('rejects an empty string', () {
      expect(isValidMemberId(''), isFalse);
    });
  });
}
