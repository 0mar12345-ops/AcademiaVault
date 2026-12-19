import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/usage_limits.dart';

void main() {
  group('usageMonthKey', () {
    test('pads single-digit months with a leading zero', () {
      expect(usageMonthKey(DateTime.utc(2026, 1, 15)), '202601');
      expect(usageMonthKey(DateTime.utc(2026, 9, 1)), '202609');
    });

    test('does not pad already two-digit months', () {
      expect(usageMonthKey(DateTime.utc(2026, 12, 19)), '202612');
      expect(usageMonthKey(DateTime.utc(2026, 10, 1)), '202610');
    });

    test('a UTC instant late on the last day of the month stays in that month', () {
      expect(usageMonthKey(DateTime.utc(2026, 12, 31, 20, 30)), '202612');
    });

    test(
      'a UTC+4 local time just after midnight on the 1st converts to the '
      'previous UTC month',
      () {
        // 2027-01-01 00:30 local time at UTC+4 is the same instant as
        // 2026-12-31 20:30 UTC. Converting with toUtc() first (as every
        // caller of usageMonthKey/usageDocId must) keeps this in December,
        // matching request.time in firestore.rules, which is always UTC.
        final localWallClock = DateTime.utc(
          2027,
          1,
          1,
          0,
          30,
        ).subtract(const Duration(hours: 4));
        expect(usageMonthKey(localWallClock.toUtc()), '202612');
      },
    );
  });

  group('usageDocId', () {
    test('joins feature and month key with an underscore', () {
      expect(
        usageDocId('aiCoach', DateTime.utc(2026, 12, 19)),
        'aiCoach_202612',
      );
      expect(
        usageDocId('aiCoach', DateTime.utc(2026, 1, 1)),
        'aiCoach_202601',
      );
    });
  });

  group('resolveFeatureLimit', () {
    test('reads the field matching "<feature>FreeMonthly"', () {
      expect(
        resolveFeatureLimit('aiCoach', {'aiCoachFreeMonthly': 5}),
        5,
      );
    });

    test('falls back to the default when the config doc is null', () {
      expect(resolveFeatureLimit('aiCoach', null), kDefaultFreeLimits['aiCoach']);
    });

    test('falls back to the default when the field is missing', () {
      expect(
        resolveFeatureLimit('aiCoach', {'shieldFreeMonthly': 1}),
        kDefaultFreeLimits['aiCoach'],
      );
    });

    test('falls back to the default when the field is not an int', () {
      expect(
        resolveFeatureLimit('aiCoach', {'aiCoachFreeMonthly': 'five'}),
        kDefaultFreeLimits['aiCoach'],
      );
    });

    test('falls back to zero for a feature with no known default', () {
      expect(resolveFeatureLimit('unknownFeature', null), 0);
    });
  });

  group('remainingSessions', () {
    test('subtracts used from limit', () {
      expect(remainingSessions(limit: 5, used: 2), 3);
    });

    test('never goes negative', () {
      expect(remainingSessions(limit: 5, used: 9), 0);
    });

    test('is the full limit when nothing has been used', () {
      expect(remainingSessions(limit: 5, used: 0), 5);
    });

    test('is zero exactly at the limit', () {
      expect(remainingSessions(limit: 5, used: 5), 0);
    });
  });
}
