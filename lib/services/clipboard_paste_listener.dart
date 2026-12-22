import 'dart:typed_data';

import 'clipboard_paste_listener_stub.dart'
    if (dart.library.html) 'clipboard_paste_listener_web.dart'
    as platform;

/// Registers a browser "paste" event listener on `document` for Ctrl+V /
/// Cmd+V screenshot pasting (web only; a no-op returning a working, no-op
/// cancel callback on every other platform and in tests, so call sites
/// stay platform-agnostic and still compile).
///
/// [canHandle] is checked synchronously, first, on every paste: when it
/// returns false the event is left completely alone, so normal text
/// pasting (or a paste into some other focused field) is never disturbed.
/// When it returns true and the clipboard holds an image (see
/// [indexOfClipboardImage] in clipboard_paste.dart), the event's
/// preventDefault() is called and [onImage] is given that image's raw
/// bytes once read, asynchronously. If the clipboard holds no image,
/// nothing happens and preventDefault() is never called either way.
///
/// Returns a callback that removes the listener again.
void Function() registerPasteImageListener({
  required bool Function() canHandle,
  required void Function(Uint8List bytes) onImage,
}) => platform.registerPasteImageListener(canHandle: canHandle, onImage: onImage);
