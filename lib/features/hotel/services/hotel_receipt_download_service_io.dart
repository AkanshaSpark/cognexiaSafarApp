import 'dart:io';
import 'dart:typed_data';

Future<String> downloadReceiptPdf({
  required String fileName,
  required Uint8List pdfBytes,
}) async {
  final directory = await Directory.systemTemp.createTemp('hotel_receipt_');
  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(pdfBytes, flush: true);
  return file.path;
}
