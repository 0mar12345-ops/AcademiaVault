import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'flex_card_export_result.dart';

const _kFileName = 'academiavault_flex_card.png';

Future<File> _writeTempFile(Uint8List bytes) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$_kFileName');
  return file.writeAsBytes(bytes);
}

Future<FlexCardActionResult> downloadFlexCard(Uint8List bytes) async {
  await _writeTempFile(bytes);
  return FlexCardActionResult.downloaded;
}

Future<FlexCardActionResult> shareFlexCard(Uint8List bytes, {required String text}) async {
  try {
    final file = await _writeTempFile(bytes);
    final result = await Share.shareXFiles([XFile(file.path)], text: text);
    if (result.status == ShareResultStatus.unavailable) {
      return FlexCardActionResult.sharedUnsupportedFallbackDownloaded;
    }
    return FlexCardActionResult.shared;
  } catch (_) {
    await _writeTempFile(bytes);
    return FlexCardActionResult.sharedUnsupportedFallbackDownloaded;
  }
}
