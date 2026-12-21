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
  Future<PreparedProblemImage?> pickAndPrepare({
    ImageSource source = ImageSource.gallery,
  }) async {
    final file = await _pick(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return prepareProblemImage(bytes);
  }
}
