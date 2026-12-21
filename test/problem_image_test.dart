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
  });
}
