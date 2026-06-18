import 'dart:typed_data';

Future<String> downloadHolidayTicketPdf({
  required String fileName,
  required Uint8List pdfBytes,
}) {
  throw UnsupportedError('Ticket download is not supported on this platform.');
}
