import 'dart:typed_data';

import 'flex_card_export_result.dart';

/// Default branch for the conditional import in flex_card_export.dart.
/// Unreachable in practice — every real target is either web (dart:html)
/// or io (dart:io) — but required so the conditional import has a fallback.
Future<FlexCardActionResult> downloadFlexCard(Uint8List bytes) async {
  return FlexCardActionResult.error;
}

Future<FlexCardActionResult> shareFlexCard(Uint8List bytes, {required String text}) async {
  return FlexCardActionResult.error;
}
