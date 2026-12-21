import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _maxInputBytes = 20 * 1024 * 1024;
const int _maxOutputBytes = 2 * 1024 * 1024;
const int _targetLongestEdge = 1600;
const int _fallbackLongestEdge = 1280;
const int _minLongestEdge = 100;
const int _maxPixelsBeforeDecode = 40 * 1000 * 1000;
const List<int> _qualityLadder = [80, 70, 60, 50];
const int _fallbackQuality = 50;

/// Why [prepareProblemImage] rejected an image, so callers can show a
/// specific message instead of a generic failure.
enum ProblemImageReason {
  /// The input was over 20 MB, or no re-encoding attempt could bring the
  /// result under 2 MB.
  tooLarge,

  /// The bytes could not be decoded as an image at all.
  unreadable,

  /// The image's longest edge is under 100 px.
  tooSmall,
}

/// Thrown by [prepareProblemImage] when an image cannot be prepared.
class ProblemImageException implements Exception {
  final ProblemImageReason reason;
  final String message;
  const ProblemImageException(this.reason, this.message);

  @override
  String toString() => 'ProblemImageException($reason): $message';
}

/// A problem photo ready to send to the Coach: always a JPEG, already
/// downscaled and stripped of metadata. Never partially built: every
/// field here reflects the same final, already-validated image.
class PreparedProblemImage {
  final Uint8List bytes;
  final String mimeType;
  final int width;
  final int height;

  const PreparedProblemImage({
    required this.bytes,
    required this.width,
    required this.height,
  }) : mimeType = 'image/jpeg';
}

/// Decodes [input], bakes its EXIF orientation into the pixels, downscales
/// it so its longest edge is at most 1600 px (never upscaling a smaller
/// image), and re-encodes it as a JPEG with no EXIF or GPS metadata.
///
/// Starts at quality 80. If that JPEG is still over 2 MB, it is re-encoded
/// at progressively lower quality (70, 60, 50) at the same size, and if
/// that is still too big, resized again to a 1280 px longest edge at
/// quality 50. If even that does not fit under 2 MB, throws
/// [ProblemImageException] with [ProblemImageReason.tooLarge].
///
/// Throws [ProblemImageReason.tooLarge] up front for input over 20 MB,
/// [ProblemImageReason.unreadable] for bytes that cannot be decoded as an
/// image, and [ProblemImageReason.tooSmall] for an image under 100 px on
/// its longest edge. Never returns a partial or unvalidated result: every
/// throw happens before any bytes are produced.
Future<PreparedProblemImage> prepareProblemImage(Uint8List input) async {
  if (input.lengthInBytes > _maxInputBytes) {
    throw const ProblemImageException(
      ProblemImageReason.tooLarge,
      'The image is larger than 20 MB.',
    );
  }

  _rejectIfTooManyPixels(input);

  final decoded = img.decodeImage(input);
  if (decoded == null) {
    throw const ProblemImageException(
      ProblemImageReason.unreadable,
      'The image could not be decoded.',
    );
  }

  final oriented = img.bakeOrientation(decoded);
  final longestEdge = oriented.width > oriented.height
      ? oriented.width
      : oriented.height;
  if (longestEdge < _minLongestEdge) {
    throw const ProblemImageException(
      ProblemImageReason.tooSmall,
      'The image is smaller than 100 px on its longest edge.',
    );
  }

  final resized = _resizeToLongestEdge(oriented, _targetLongestEdge);
  _stripMetadata(resized);
  for (final quality in _qualityLadder) {
    final bytes = img.encodeJpg(resized, quality: quality);
    if (bytes.lengthInBytes <= _maxOutputBytes) {
      return PreparedProblemImage(
        bytes: bytes,
        width: resized.width,
        height: resized.height,
      );
    }
  }

  final smaller = _resizeToLongestEdge(oriented, _fallbackLongestEdge);
  _stripMetadata(smaller);
  final smallerBytes = img.encodeJpg(smaller, quality: _fallbackQuality);
  if (smallerBytes.lengthInBytes <= _maxOutputBytes) {
    return PreparedProblemImage(
      bytes: smallerBytes,
      width: smaller.width,
      height: smaller.height,
    );
  }

  throw const ProblemImageException(
    ProblemImageReason.tooLarge,
    'The image could not be compressed under 2 MB.',
  );
}

/// Returns [source] unchanged if its longest edge is already at or under
/// [maxEdge] (this never upscales), otherwise a proportionally downscaled
/// copy with that longest edge.
img.Image _resizeToLongestEdge(img.Image source, int maxEdge) {
  final longestEdge = source.width > source.height
      ? source.width
      : source.height;
  if (longestEdge <= maxEdge) {
    return source;
  }
  return source.width >= source.height
      ? img.copyResize(
          source,
          width: maxEdge,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          source,
          height: maxEdge,
          interpolation: img.Interpolation.average,
        );
}

/// Reads just the image header (via [img.findDecoderForData] and
/// [img.Decoder.startDecode], which parse dimensions without inflating any
/// pixel data) and throws [ProblemImageReason.tooLarge] if its declared
/// width times height is over 40 megapixels, before [img.decodeImage] ever
/// does a full decode. If the header cannot be read this way for any
/// reason, this simply does nothing: the full decode below still runs and
/// surfaces whatever the real problem is (for example
/// [ProblemImageReason.unreadable]).
void _rejectIfTooManyPixels(Uint8List input) {
  img.DecodeInfo? info;
  try {
    info = img.findDecoderForData(input)?.startDecode(input);
  } catch (_) {
    return;
  }
  if (info == null) return;
  if (info.width * info.height > _maxPixelsBeforeDecode) {
    throw const ProblemImageException(
      ProblemImageReason.tooLarge,
      'The image is too large to process (over 40 megapixels).',
    );
  }
}

/// Clears every EXIF tag (including GPS, which the `image` package nests
/// under the same EXIF container) so [img.encodeJpg] writes no metadata
/// segment at all into the output JPEG.
void _stripMetadata(img.Image image) {
  image.exif = img.ExifData();
}
