import 'dart:typed_data';

Future<String> downloadReceiptPdf({
  required String fileName,
  required Uint8List pdfBytes,
}) {
  throw UnsupportedError(
    'Receipt download is not supported on this platform.',
  );
}
