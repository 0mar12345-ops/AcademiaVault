// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
// dart:html is deprecated in favor of package:web, but remains fully
// functional; this file is only ever compiled for the web target via the
// conditional import in flex_card_export.dart, so the plugin-only lint
// doesn't apply here.
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'flex_card_export_result.dart';

const _kFileName = 'academiavault_flex_card.png';

Future<FlexCardActionResult> downloadFlexCard(Uint8List bytes) async {
  final blob = html.Blob([bytes], 'image/png');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', _kFileName)
    ..click();
  html.Url.revokeObjectUrl(url);
  return FlexCardActionResult.downloaded;
}

Future<FlexCardActionResult> shareFlexCard(Uint8List bytes, {required String text}) async {
  try {
    final file = XFile.fromData(bytes, name: _kFileName, mimeType: 'image/png');
    final result = await Share.shareXFiles([file], text: text);
    if (result.status == ShareResultStatus.unavailable) {
      await downloadFlexCard(bytes);
      return FlexCardActionResult.sharedUnsupportedFallbackDownloaded;
    }
    return FlexCardActionResult.shared;
  } catch (_) {
    // Desktop browsers without the Web Share API throw rather than return
    // `unavailable` in some share_plus versions — treat that the same way.
    await downloadFlexCard(bytes);
    return FlexCardActionResult.sharedUnsupportedFallbackDownloaded;
  }
}
