// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

class TrainTicketPdfPlatform {
  static Future<String> save(Uint8List bytes, String fileName) {
    return download(bytes, fileName);
  }

  static Future<String> open(Uint8List bytes, String fileName) async {
    final url = _createPdfObjectUrl(bytes);
    html.window.open(url, '_blank');
    unawaited(_revokeObjectUrlLater(url));
    return url;
  }

  static Future<String> download(Uint8List bytes, String fileName) async {
    final url = _createPdfObjectUrl(bytes);
    html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    unawaited(_revokeObjectUrlLater(url));
    return url;
  }

  static String _createPdfObjectUrl(Uint8List bytes) {
    final blob = html.Blob([bytes], 'application/pdf');
    return html.Url.createObjectUrlFromBlob(blob);
  }

  static Future<void> _revokeObjectUrlLater(String url) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    html.Url.revokeObjectUrl(url);
  }
}
