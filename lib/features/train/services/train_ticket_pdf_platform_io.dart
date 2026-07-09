import 'dart:io';
import 'dart:typed_data';

import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class TrainTicketPdfPlatform {
  static Future<String> save(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<String> open(Uint8List bytes, String fileName) async {
    final path = await save(bytes, fileName);
    final result = await OpenFile.open(path, type: 'application/pdf');
    if (result.type != ResultType.done) {
      throw Exception(result.message);
    }
    return path;
  }

  static Future<String> download(Uint8List bytes, String fileName) {
    return save(bytes, fileName);
  }
}
