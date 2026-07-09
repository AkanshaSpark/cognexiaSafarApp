import 'dart:typed_data';

class TrainTicketPdfPlatform {
  static Future<String> save(Uint8List bytes, String fileName) {
    throw UnsupportedError('PDF saving is not supported on this platform.');
  }

  static Future<String> open(Uint8List bytes, String fileName) {
    throw UnsupportedError('PDF opening is not supported on this platform.');
  }

  static Future<String> download(Uint8List bytes, String fileName) {
    throw UnsupportedError('PDF download is not supported on this platform.');
  }
}
