import 'dart:typed_data';

Future<String> downloadCabTicketPdf({
  required String fileName,
  required Uint8List pdfBytes,
}) {
  throw UnsupportedError('Ticket download is not supported on this platform.');
}
