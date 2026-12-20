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

    test('has a default for every stage 1 and stage 2 feature', () {
      expect(kDefaultFreeLimits['aiCoach'], 5);
      expect(kDefaultFreeLimits['shield'], 1);
      expect(kDefaultFreeLimits['intelligenceReport'], 1);
      expect(kDefaultFreeLimits['lor'], 2);
      expect(kDefaultFreeLimits['stepHelp'], 10);
    });

    test('lists every limited feature in the allow list', () {
      expect(kUsageLimitedFeatures, [
        'aiCoach',
        'shield',
        'intelligenceReport',
        'lor',
        'stepHelp',
      ]);
    });

    test('resolves each feature from its own config field, not another '
        'feature\'s field', () {
      final configLimits = {
        'aiCoachFreeMonthly': 5,
        'shieldFreeMonthly': 1,
        'intelligenceReportFreeMonthly': 1,
        'lorFreeMonthly': 2,
        'stepHelpFreeMonthly': 10,
      };
      expect(resolveFeatureLimit('aiCoach', configLimits), 5);
      expect(resolveFeatureLimit('shield', configLimits), 1);
      expect(resolveFeatureLimit('intelligenceReport', configLimits), 1);
      expect(resolveFeatureLimit('lor', configLimits), 2);
      expect(resolveFeatureLimit('stepHelp', configLimits), 10);
    });

    test('falls back to the correct per-feature default when the config '
        'doc is null', () {
      expect(resolveFeatureLimit('shield', null), 1);
      expect(resolveFeatureLimit('intelligenceReport', null), 1);
      expect(resolveFeatureLimit('lor', null), 2);
      expect(resolveFeatureLimit('stepHelp', null), 10);
    });

    test('reads the stepHelp field matching "stepHelpFreeMonthly"', () {
      expect(resolveFeatureLimit('stepHelp', {'stepHelpFreeMonthly': 10}), 10);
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

    test('works for the Shield limit of 1', () {
      expect(remainingSessions(limit: 1, used: 0), 1);
      expect(remainingSessions(limit: 1, used: 1), 0);
    });

    test('works for the LOR limit of 2', () {
      expect(remainingSessions(limit: 2, used: 1), 1);
      expect(remainingSessions(limit: 2, used: 2), 0);
      expect(remainingSessions(limit: 2, used: 3), 0);
    });

    test('works for the stepHelp limit of 10', () {
      expect(remainingSessions(limit: 10, used: 0), 10);
      expect(remainingSessions(limit: 10, used: 9), 1);
      expect(remainingSessions(limit: 10, used: 10), 0);
      expect(remainingSessions(limit: 10, used: 11), 0);
    });
  });

  group('FeatureLimitReachedException', () {
    test('is an Exception with a readable toString', () {
      expect(FeatureLimitReachedException(), isA<Exception>());
      expect(
        FeatureLimitReachedException().toString(),
        'FeatureLimitReachedException',
      );
    });
  });
}
