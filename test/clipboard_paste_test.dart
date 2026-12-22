import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/clipboard_paste.dart';

void main() {
  group('indexOfClipboardImage', () {
    test('an image file entry is found', () {
      expect(
        indexOfClipboardImage([ClipboardEntry('file', 'image/png')]),
        0,
      );
    });

    test('text only clipboard has no image', () {
      expect(
        indexOfClipboardImage([ClipboardEntry('string', 'text/plain')]),
        isNull,
      );
    });

    test('an empty clipboard has no image', () {
      expect(indexOfClipboardImage(const []), isNull);
    });

    test(
      'several items: finds the image among text and a non-image file',
      () {
        expect(
          indexOfClipboardImage([
            ClipboardEntry('string', 'text/plain'),
            ClipboardEntry('file', 'application/pdf'),
            ClipboardEntry('file', 'image/jpeg'),
          ]),
          2,
        );
      },
    );

    test('a non-image file alone is not treated as an image', () {
      expect(
        indexOfClipboardImage([ClipboardEntry('file', 'application/pdf')]),
        isNull,
      );
    });

    test('the first image entry wins when there are two', () {
      expect(
        indexOfClipboardImage([
          ClipboardEntry('file', 'image/png'),
          ClipboardEntry('file', 'image/jpeg'),
        ]),
        0,
      );
    });
  });
}
