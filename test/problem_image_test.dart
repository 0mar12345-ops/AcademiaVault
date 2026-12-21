import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:milestone_os/services/problem_image_picker.dart';
import 'package:milestone_os/utils/problem_image.dart';

Uint8List _solidJpeg(int width, int height, {int quality = 90}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(120, 140, 160));
  return img.encodeJpg(image, quality: quality);
}

int _crc32(List<int> bytes) {
  const poly = 0xEDB88320;
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ poly : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

void _writeUint32(BytesBuilder out, int value) {
  out.add([
    (value >> 24) & 0xFF,
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
  ]);
}

/// Builds the smallest possible PNG that still truthfully declares
/// [width] x [height]: just the signature, a valid IHDR chunk (with a
/// correct CRC), and an IEND chunk, no IDAT at all. The PNG decoder's
/// header-only `startDecode` returns as soon as it sees IEND, without
/// ever needing real pixel data, so this is enough to test the
/// before-a-full-decode pixel-count guard without actually allocating or
/// encoding tens of millions of pixels.
Uint8List _pngHeaderOnly(int width, int height) {
  final out = BytesBuilder();
  out.add(const [137, 80, 78, 71, 13, 10, 26, 10]);

  final ihdrData = BytesBuilder();
  _writeUint32(ihdrData, width);
  _writeUint32(ihdrData, height);
  ihdrData.add([8, 2, 0, 0, 0]); // 8-bit depth, RGB, default compression/filter/interlace
  final ihdrTypeAndData = BytesBuilder()
    ..add('IHDR'.codeUnits)
    ..add(ihdrData.toBytes());
  _writeUint32(out, 13);
  out.add(ihdrTypeAndData.toBytes());
  _writeUint32(out, _crc32(ihdrTypeAndData.toBytes()));

  _writeUint32(out, 0);
  out.add('IEND'.codeUnits);
  _writeUint32(out, _crc32('IEND'.codeUnits));

  return out.toBytes();
}

/// An RGBA PNG resembling a browser screenshot: partially transparent, with
/// a block of high-contrast "text" on an otherwise solid background, the
/// shape canvas.toBlob() in image_picker_for_web's resize path tends to
/// produce from a picked screenshot.
Uint8List _screenshotLikePng(int width, int height) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final alpha = y < height ~/ 2 ? 255 : 180;
      image.setPixelRgba(x, y, 245, 245, 245, alpha);
    }
  }
  for (var y = 100; y < 140; y++) {
    for (var x = 50; x < 600; x += 3) {
      image.setPixelRgba(x, y, 20, 20, 20, 255);
    }
  }
  return img.encodePng(image);
}

/// A small indexed/palette PNG, the kind some screenshot and icon tools
/// export instead of full RGB(A).
Uint8List _palettePng(int width, int height) {
  final image = img.Image(
    width: width,
    height: height,
    numChannels: 3,
    withPalette: true,
  );
  final palette = image.palette!;
  palette.setRgb(0, 255, 255, 255);
  palette.setRgb(1, 10, 10, 10);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelIndex(x, y, (x + y) % 2 == 0 ? 0 : 1);
    }
  }
  return img.encodePng(image);
}

Uint8List _noisyJpeg(int width, int height, {required int quality}) {
  final random = Random(7);
  final image = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelRgb(
        x,
        y,
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      );
    }
  }
  return img.encodeJpg(image, quality: quality);
}

void main() {
  group('prepareProblemImage', () {
    test('a large landscape image is downscaled to a 1600 px longest edge', () async {
      final input = _solidJpeg(3000, 2000);
      final result = await prepareProblemImage(input);
      expect(result.mimeType, 'image/jpeg');
      expect(result.width, 1600);
      expect(result.height, lessThan(1600));
      expect(result.width > result.height, isTrue);
    });

    test('a large portrait image is downscaled to a 1600 px longest edge', () async {
      final input = _solidJpeg(2000, 3000);
      final result = await prepareProblemImage(input);
      expect(result.height, 1600);
      expect(result.width, lessThan(1600));
      expect(result.height > result.width, isTrue);
    });

    test('a small image already under the target is never upscaled', () async {
      final input = _solidJpeg(300, 200);
      final result = await prepareProblemImage(input);
      expect(result.width, 300);
      expect(result.height, 200);
    });

    test('the output always starts with the JPEG magic bytes', () async {
      final input = _solidJpeg(600, 400);
      final result = await prepareProblemImage(input);
      expect(result.bytes[0], 0xFF);
      expect(result.bytes[1], 0xD8);
    });

    test(
      'an image that stays over 2 MB at every quality falls back to a '
      '1280 px longest edge',
      () async {
        final input = _noisyJpeg(1600, 1600, quality: 95);
        final result = await prepareProblemImage(input);
        expect(result.bytes.lengthInBytes, lessThanOrEqualTo(2 * 1024 * 1024));
        // Random noise barely compresses, so this only comes back under
        // 2 MB at all once the fallback resize to 1280 kicks in: a plain
        // quality-only reduction at 1600 is not enough for this fixture.
        expect(result.width, 1280);
      },
    );

    test('re-encoding strips EXIF and GPS metadata from the output', () async {
      final image = img.Image(width: 400, height: 300);
      img.fill(image, color: img.ColorRgb8(200, 50, 50));
      image.exif.imageIfd.orientation = 1;
      image.exif.gpsIfd[1] = 'N';
      image.exif.gpsIfd[2] = [1, 1, 1];
      final input = img.encodeJpg(image, quality: 90);
      // Confirm the fixture actually carries EXIF before it goes in.
      expect(img.decodeJpgExif(input)?.isEmpty, isFalse);

      final result = await prepareProblemImage(input);
      final outputExif = img.decodeJpgExif(result.bytes);
      expect(outputExif == null || outputExif.isEmpty, isTrue);
    });

    test('garbage bytes throw unreadable', () async {
      final garbage = Uint8List.fromList(List.filled(64, 7));
      await expectLater(
        prepareProblemImage(garbage),
        throwsA(
          isA<ProblemImageException>().having(
            (e) => e.reason,
            'reason',
            ProblemImageReason.unreadable,
          ),
        ),
      );
    });

    test('an image under 100 px on its longest edge throws tooSmall', () async {
      final input = _solidJpeg(80, 60);
      await expectLater(
        prepareProblemImage(input),
        throwsA(
          isA<ProblemImageException>().having(
            (e) => e.reason,
            'reason',
            ProblemImageReason.tooSmall,
          ),
        ),
      );
    });

    test(
      'an image declaring over 40 megapixels throws tooLarge before a full decode',
      () async {
        final hugeHeader = _pngHeaderOnly(8000, 6000); // 48,000,000 px
        await expectLater(
          prepareProblemImage(hugeHeader),
          throwsA(
            isA<ProblemImageException>().having(
              (e) => e.reason,
              'reason',
              ProblemImageReason.tooLarge,
            ),
          ),
        );
      },
    );

    test(
      'an RGBA screenshot-like PNG with transparency prepares successfully '
      'as a JPEG at most 1600 px on its longest edge',
      () async {
        final input = _screenshotLikePng(1700, 900);
        final result = await prepareProblemImage(input);
        expect(result.mimeType, 'image/jpeg');
        expect(result.bytes[0], 0xFF);
        expect(result.bytes[1], 0xD8);
        final longestEdge = result.width > result.height
            ? result.width
            : result.height;
        expect(longestEdge, lessThanOrEqualTo(1600));
      },
    );

    test(
      'a small indexed/palette PNG prepares successfully as a JPEG',
      () async {
        final input = _palettePng(120, 80);
        final result = await prepareProblemImage(input);
        expect(result.mimeType, 'image/jpeg');
        expect(result.bytes[0], 0xFF);
        expect(result.bytes[1], 0xD8);
        final longestEdge = result.width > result.height
            ? result.width
            : result.height;
        expect(longestEdge, lessThanOrEqualTo(1600));
      },
    );

    test(
      'a forced internal failure (an extreme aspect ratio that collapses '
      'to a zero-width resize) is reported as unreadable with a non-empty '
      'detail',
      () async {
        // 1 x 100000 downscales to a 1600 px longest edge on height,
        // leaving a width that rounds to 0: img.encodeJpg then throws
        // ImageException("Cannot encode an empty image"), which exercises
        // prepareProblemImage's catch-all rather than one of its own
        // explicit throws.
        final input = _solidJpeg(1, 100000);
        await expectLater(
          prepareProblemImage(input),
          throwsA(
            isA<ProblemImageException>()
                .having((e) => e.reason, 'reason', ProblemImageReason.unreadable)
                .having((e) => e.detail, 'detail', isNotNull)
                .having((e) => e.detail, 'detail', isNotEmpty),
          ),
        );
      },
    );

    test('input over 20 MB throws tooLarge', () async {
      final tooBig = Uint8List(20 * 1024 * 1024 + 1);
      await expectLater(
        prepareProblemImage(tooBig),
        throwsA(
          isA<ProblemImageException>().having(
            (e) => e.reason,
            'reason',
            ProblemImageReason.tooLarge,
          ),
        ),
      );
    });
  });

  group('ProblemImagePicker', () {
    test(
      'passes resize parameters to the picker on non-web platforms',
      () async {
        // kIsWeb is a compile-time constant that is false in VM tests and
        // cannot be overridden here, so the kIsWeb-true branch (no resize
        // parameters) cannot be exercised from this test file; it can only
        // be verified by running on an actual web target.
        double? capturedMaxWidth;
        double? capturedMaxHeight;
        int? capturedImageQuality;
        final picker = ProblemImagePicker(
          pick: ({
            required ImageSource source,
            double? maxWidth,
            double? maxHeight,
            int? imageQuality,
          }) async {
            capturedMaxWidth = maxWidth;
            capturedMaxHeight = maxHeight;
            capturedImageQuality = imageQuality;
            return null;
          },
        );
        await picker.pickAndPrepare();
        expect(capturedMaxWidth, 1600);
        expect(capturedMaxHeight, 1600);
        expect(capturedImageQuality, 80);
      },
    );

    test('returns null when the user cancels the picker', () async {
      final picker = ProblemImagePicker(
        pick: ({
          required ImageSource source,
          double? maxWidth,
          double? maxHeight,
          int? imageQuality,
        }) async => null,
      );
      final result = await picker.pickAndPrepare();
      expect(result, isNull);
    });

    test('a pick failure is reported as unreadable with a "pick: " detail', () async {
      final picker = ProblemImagePicker(
        pick: ({
          required ImageSource source,
          double? maxWidth,
          double? maxHeight,
          int? imageQuality,
        }) async => throw StateError('platform channel unavailable'),
      );
      await expectLater(
        picker.pickAndPrepare(),
        throwsA(
          isA<ProblemImageException>()
              .having((e) => e.reason, 'reason', ProblemImageReason.unreadable)
              .having(
                (e) => e.detail,
                'detail',
                startsWith('pick: '),
              ),
        ),
      );
    });

    test('a readAsBytes failure is reported as unreadable with a "read: " detail', () async {
      final picker = ProblemImagePicker(
        pick: ({
          required ImageSource source,
          double? maxWidth,
          double? maxHeight,
          int? imageQuality,
        }) async => XFile(
          'Z:/this/path/does/not/exist/photo.jpg',
          mimeType: 'image/jpeg',
        ),
      );
      await expectLater(
        picker.pickAndPrepare(),
        throwsA(
          isA<ProblemImageException>()
              .having((e) => e.reason, 'reason', ProblemImageReason.unreadable)
              .having(
                (e) => e.detail,
                'detail',
                startsWith('read: '),
              ),
        ),
      );
    });
  });

  group('describeError', () {
    test('includes the runtimeType and the message, truncated to 120 chars', () {
      final description = describeError(StateError('x' * 200));
      expect(description, startsWith('StateError: '));
      expect(description.length, lessThanOrEqualTo(120 + 'StateError: '.length));
    });
  });
}
