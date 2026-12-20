import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/core/theme.dart';
import 'package:milestone_os/utils/color_contrast.dart';
import 'package:milestone_os/widgets/quick_check_card.dart';

void main() {
  // AppColors.setBrightness is global mutable state shared with every other
  // test file in the same run, so each test here sets it explicitly rather
  // than relying on the default, and the whole file restores it afterwards.
  tearDownAll(() => AppColors.setBrightness(Brightness.dark));

  test(
    'the Quick check title/counter text colour passes WCAG AA (4.5:1) '
    'against the card fill it actually renders on in light mode',
    () {
      AppColors.setBrightness(Brightness.light);
      final cardFill = blendOver(
        quickCheckAccent.withAlpha(40),
        AppColors.background,
      );
      expect(contrastRatio(quickCheckTextAccent, cardFill), greaterThanOrEqualTo(4.5));
    },
  );

  test(
    'the Quick check title/counter text colour passes WCAG AA (4.5:1) '
    'against the card fill it actually renders on in dark mode',
    () {
      AppColors.setBrightness(Brightness.dark);
      final cardFill = blendOver(
        quickCheckAccent.withAlpha(40),
        AppColors.background,
      );
      expect(contrastRatio(quickCheckTextAccent, cardFill), greaterThanOrEqualTo(4.5));
    },
  );

  test('the XP chip text colour passes WCAG AA (4.5:1) against its fill', () {
    expect(contrastRatio(xpChipTextColor, xpChipFill), greaterThanOrEqualTo(4.5));
  });
}
