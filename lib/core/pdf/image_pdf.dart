import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:pdf/pdf.dart';

/// A4 in PDF points, which is also the logical size pages are laid out at.
const Size a4 = Size(595.28, 841.89);

/// Lays out each of [pages] at A4 with Flutter's own text engine, draws it
/// at [scale] × 72 dpi and stores it as one PDF page. Text isn't
/// selectable, but every script (Urdu, Hindi, Bengali…) shapes exactly as
/// in the app, which PDF text drawing can't promise. Pages must paint
/// their own opaque background and be ready to paint on the first frame
/// (decode images beforehand).
Future<Uint8List> imagePdf(
  List<Widget> pages, {
  required ui.FlutterView view,
  String? title,
  double scale = 2.5,
}) async {
  final rendered = <(int, int, Uint8List)>[];
  for (final page in pages) {
    final image = await _render(page, view: view, scale: scale);
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    rendered.add((image.width, image.height, rgba!.buffer.asUint8List()));
    image.dispose();
  }
  // Packing and compressing ~15 MB a page would stall the UI.
  return Isolate.run(() => _assemble(rendered, title));
}

Future<Uint8List> _assemble(List<(int, int, Uint8List)> pages, String? title) {
  final doc = PdfDocument();
  // Registers itself with the document.
  PdfInfo(doc, title: title, creator: 'Kharcha', producer: 'Kharcha');
  for (final (width, height, rgba) in pages) {
    final rgb = Uint8List(width * height * 3);
    for (var i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
      rgb[j] = rgba[i];
      rgb[j + 1] = rgba[i + 1];
      rgb[j + 2] = rgba[i + 2];
    }
    final page = PdfPage(doc, pageFormat: PdfPageFormat.a4);
    final image = PdfImage(
      doc,
      image: rgb,
      width: width,
      height: height,
      alpha: false,
    );
    page.getGraphics().drawImage(
      image,
      0,
      0,
      PdfPageFormat.a4.width,
      PdfPageFormat.a4.height,
    );
  }
  return doc.save();
}

/// Builds, lays out and paints [widget] outside the app's tree.
Future<ui.Image> _render(
  Widget widget, {
  required ui.FlutterView view,
  required double scale,
}) async {
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(a4),
      physicalConstraints: BoxConstraints.tight(a4 * scale),
      devicePixelRatio: scale,
    ),
  );
  final pipeline = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final buildOwner = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: widget,
  ).attachToRenderTree(buildOwner);
  try {
    buildOwner
      ..buildScope(root)
      ..finalizeTree();
    pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    return await boundary.toImage(pixelRatio: scale);
  } finally {
    buildOwner.focusManager.dispose();
  }
}
