import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/leaderboard_name_validator.dart';

void main() {
  group('validateLeaderboardName', () {
    test('accepts a valid name', () {
      expect(validateLeaderboardName('Alex_99'), isNull);
    });

    test('accepts the minimum length', () {
      expect(validateLeaderboardName('Abc'), isNull);
    });

    test('accepts the maximum length', () {
      expect(validateLeaderboardName('Abcdefghijklmnop'), isNull);
    });

    test('rejects a name that is too short', () {
      expect(validateLeaderboardName('Ab'), isNotNull);
    });

    test('rejects a name that is too long', () {
      expect(validateLeaderboardName('Abcdefghijklmnopq'), isNotNull);
    });

    test('rejects a name starting with a digit', () {
      expect(validateLeaderboardName('9Alex'), isNotNull);
    });

    test('rejects a name starting with an underscore', () {
      expect(validateLeaderboardName('_Alex'), isNotNull);
    });

    test('rejects spaces', () {
      expect(validateLeaderboardName('Alex Jones'), isNotNull);
    });

    test('rejects punctuation', () {
      expect(validateLeaderboardName('Alex-J'), isNotNull);
    });

    test('rejects a reserved word regardless of case', () {
      expect(validateLeaderboardName('Admin'), isNotNull);
      expect(validateLeaderboardName('ADMIN'), isNotNull);
    });

    test('rejects a profanity entry regardless of case', () {
      expect(validateLeaderboardName('Shit'), isNotNull);
    });

    test('accepts digits and underscore in the middle', () {
      expect(validateLeaderboardName('A_1_b_2'), isNull);
    });
  });
}
