import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';

import '../utils/problem_image.dart';

/// Matches [ImagePicker.pickImage]'s signature for the arguments this
/// wrapper actually uses, so a test can inject a fake without touching the
/// real platform channel or the real browser file picker.
typedef PickImageFunction = Future<XFile?> Function({
  required ImageSource source,
  double? maxWidth,
  double? maxHeight,
  int? imageQuality,
});

Future<XFile?> _defaultPickImage({
  required ImageSource source,
  double? maxWidth,
  double? maxHeight,
  int? imageQuality,
}) => ImagePicker().pickImage(
  source: source,
  maxWidth: maxWidth,
  maxHeight: maxHeight,
  imageQuality: imageQuality,
);

/// Picks a problem photo and runs it through [prepareProblemImage].
///
/// Requests the picker's own maxWidth/maxHeight/imageQuality limits too
/// (1600 px, quality 80): on web this resizes natively in a canvas before
/// the bytes ever reach Dart, so a large photo is never fully decoded
/// twice at full resolution. [prepareProblemImage] still runs on the
/// result, since the picker only bounds the pixel dimensions and does not
/// guarantee JPEG output, a 2 MB ceiling, or stripped metadata.
class ProblemImagePicker {
  final PickImageFunction _pick;

  ProblemImagePicker({PickImageFunction? pick})
    : _pick = pick ?? _defaultPickImage;

  /// Returns null when the user cancels the picker. Never returns a
  /// partially prepared image: [prepareProblemImage] either returns a
  /// complete, validated result or throws.
  ///
  /// The picker call and the [XFile.readAsBytes] step are each wrapped so a
  /// failure in either is distinguishable from a failure inside
  /// [prepareProblemImage] itself: see [ProblemImageException.detail].
  Future<PreparedProblemImage?> pickAndPrepare({
    ImageSource source = ImageSource.gallery,
  }) async {
    final XFile? file;
    try {
      // On web, image_picker_for_web resizes by drawing into a canvas and
      // re-encoding there, which is a suspected source of pick failures on
      // some PNGs (see problem_image_picker.dart history). prepareProblemImage
      // already downscales and re-encodes everything it receives, so skipping
      // the picker's own resize on web preserves behaviour while avoiding
      // that canvas round-trip.
      file = kIsWeb
          ? await _pick(source: source)
          : await _pick(
              source: source,
              maxWidth: 1600,
              maxHeight: 1600,
              imageQuality: 80,
            );
    } catch (e) {
      throw ProblemImageException(
        ProblemImageReason.unreadable,
        'The image could not be decoded.',
        detail: 'pick: ${describeError(e)}',
      );
    }
    if (file == null) return null;

    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      throw ProblemImageException(
        ProblemImageReason.unreadable,
        'The image could not be decoded.',
        detail: 'read: ${describeError(e)}',
      );
    }

    return prepareProblemImage(bytes);
  }
}
