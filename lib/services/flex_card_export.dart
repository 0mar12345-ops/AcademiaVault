import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show GlobalKey;

import 'flex_card_export_result.dart';
import 'flex_card_export_stub.dart'
    if (dart.library.html) 'flex_card_export_web.dart'
    if (dart.library.io) 'flex_card_export_io.dart' as platform;

export 'flex_card_export_result.dart';

/// Renders the widget wrapped by [boundaryKey] (a RepaintBoundary) to a PNG.
/// Uses a 3x pixel ratio so the exported image stays crisp when shared at
/// full resolution on social platforms.
Future<Uint8List?> captureFlexCardImage(GlobalKey boundaryKey) async {
  final boundary = boundaryKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return null;
  final image = await boundary.toImage(pixelRatio: 3.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData?.buffer.asUint8List();
}

/// Saves the PNG — triggers a browser download on web, writes to a temp
/// file via path_provider elsewhere.
Future<FlexCardActionResult> downloadFlexCard(Uint8List bytes) => platform.downloadFlexCard(bytes);

/// Opens the native share sheet where supported. Falls back to
/// [downloadFlexCard] when the platform reports sharing as unavailable
/// (e.g. desktop browsers without the Web Share API).
Future<FlexCardActionResult> shareFlexCard(Uint8List bytes, {required String text}) =>
    platform.shareFlexCard(bytes, text: text);
