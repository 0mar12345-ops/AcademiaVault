import 'dart:typed_data';

/// Non-web fallback: there is no browser paste event to listen for, so
/// this registers nothing and returns a no-op cancel callback.
void Function() registerPasteImageListener({
  required bool Function() canHandle,
  required void Function(Uint8List bytes) onImage,
}) {
  return () {};
}
