import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

class ThumbnailGenerator {
  ThumbnailGenerator._();

  /// Generates a thumbnail image from the first page of a PDF file.
  /// Saves it as PNG at [destinationPath] and returns whether it succeeded.
  static Future<bool> generateCoverThumbnail({
    required String pdfPath,
    required String destinationPath,
    int maxWidth = 400,
  }) async {
    PdfDocument? doc;
    try {
      doc = await PdfDocument.openFile(pdfPath);
      if (doc.pages.isEmpty) return false;

      final firstPage = doc.pages[0];
      final aspectRatio = firstPage.width / firstPage.height;
      final targetWidth = maxWidth;
      final targetHeight = (maxWidth / aspectRatio).round();

      final pdfImage = await firstPage.render(
        width: targetWidth,
        height: targetHeight,
        fullWidth: targetWidth.toDouble(),
        fullHeight: targetHeight.toDouble(),
      );

      if (pdfImage == null) return false;

      final image = img.Image.fromBytes(
        width: pdfImage.width,
        height: pdfImage.height,
        bytes: pdfImage.pixels.buffer,
        order: img.ChannelOrder.bgra,
      );

      final pngBytes = img.encodePng(image);
      final file = File(destinationPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(pngBytes, flush: true);

      pdfImage.dispose();
      return true;
    } catch (e) {
      return false;
    } finally {
      await doc?.dispose();
    }
  }

  /// Extracts total page count from a PDF file.
  static Future<int> getPageCount(String pdfPath) async {
    PdfDocument? doc;
    try {
      doc = await PdfDocument.openFile(pdfPath);
      return doc.pages.length;
    } catch (e) {
      return 1;
    } finally {
      await doc?.dispose();
    }
  }
}
