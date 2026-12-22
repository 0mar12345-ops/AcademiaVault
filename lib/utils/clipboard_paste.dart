/// One clipboard entry's kind and MIME type, mirroring a browser
/// `DataTransferItem` (`kind` is `"string"` or `"file"`, `type` is a MIME
/// type such as `"image/png"` or `"text/plain"`).
class ClipboardEntry {
  final String kind;
  final String type;

  const ClipboardEntry(this.kind, this.type);
}

/// The index of the first entry in [entries] that is a file whose MIME
/// type starts with `"image/"`, or null if the clipboard holds no image
/// (plain text, no entries at all, or files of some other type). Used by
/// the Coach screen's Ctrl+V paste handler to decide whether to treat the
/// paste as a photo instead of normal text.
int? indexOfClipboardImage(List<ClipboardEntry> entries) {
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[i];
    if (entry.kind == 'file' && entry.type.startsWith('image/')) return i;
  }
  return null;
}
