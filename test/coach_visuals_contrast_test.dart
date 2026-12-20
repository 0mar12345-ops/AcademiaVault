import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/color_contrast.dart';

// These three colours are private to coach_visuals.dart, so this test
// hardcodes the same literals rather than importing them, to keep this
// check independent of any future rename inside that file. If the bar
// model's tints or text colour ever change, update both places together.
const Color _barSegmentTintA = Color(0xFFB7EEE4);
const Color _barSegmentTintB = Color(0xFF7FDCC9);
const Color _barSegmentTextColor = Color(0xFF0B3B35);

void main() {
  test(
    'the bar model segment text colour passes WCAG AA (4.5:1) against the '
    'lighter of its two alternating tints',
    () {
      expect(
        contrastRatio(_barSegmentTextColor, _barSegmentTintA),
        greaterThanOrEqualTo(4.5),
      );
    },
  );

  test(
    'the bar model segment text colour passes WCAG AA (4.5:1) against the '
    'darker of its two alternating tints',
    () {
      expect(
        contrastRatio(_barSegmentTextColor, _barSegmentTintB),
        greaterThanOrEqualTo(4.5),
      );
    },
  );
}
