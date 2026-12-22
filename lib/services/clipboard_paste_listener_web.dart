// This file is only ever compiled for the web target via the conditional
// import in clipboard_paste_listener.dart.
import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../utils/clipboard_paste.dart';

void Function() registerPasteImageListener({
  required bool Function() canHandle,
  required void Function(Uint8List bytes) onImage,
}) {
  void handlePaste(web.ClipboardEvent event) {
    // Checked first, before looking at the clipboard at all: when this is
    // false (wrong mode, or busy generating/picking) the paste is left
    // completely alone, same as if this listener didn't exist.
    if (!canHandle()) return;

    final clipboardData = event.clipboardData;
    if (clipboardData == null) return;

    final items = clipboardData.items;
    final entries = <ClipboardEntry>[];
    for (var i = 0; i < items.length; i++) {
      entries.add(ClipboardEntry(items[i].kind, items[i].type));
    }

    final imageIndex = indexOfClipboardImage(entries);
    if (imageIndex == null) return; // plain text: leave the paste alone.

    final file = items[imageIndex].getAsFile();
    if (file == null) return;

    // Only once we're certain this paste is an image we're going to
    // handle do we stop it from also being handled as a normal paste.
    event.preventDefault();

    unawaited(
      file.arrayBuffer().toDart.then((buffer) {
        onImage(buffer.toDart.asUint8List());
      }),
    );
  }

  final listener = handlePaste.toJS;
  web.document.addEventListener('paste', listener);
  return () => web.document.removeEventListener('paste', listener);
}
