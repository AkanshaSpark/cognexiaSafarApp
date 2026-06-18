import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<String> downloadHolidayTicketPdf({
  required String fileName,
  required Uint8List pdfBytes,
}) async {
  final directory = await _resolveDownloadDirectory();
  await directory.create(recursive: true);

  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(pdfBytes, flush: true);
  return file.path;
}

Future<Directory> _resolveDownloadDirectory() async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    final downloads = await getDownloadsDirectory();
    if (downloads != null) return downloads;
    return getApplicationDocumentsDirectory();
  }

  if (Platform.isAndroid) {
    final publicDownloads = Directory('/storage/emulated/0/Download');
    try {
      if (await publicDownloads.exists()) return publicDownloads;
      await publicDownloads.create(recursive: true);
      if (await publicDownloads.exists()) return publicDownloads;
    } catch (_) {
      // Some Android versions only allow writing to the app-scoped folder.
    }

    final scopedDownloads =
        await getExternalStorageDirectories(type: StorageDirectory.downloads);
    if (scopedDownloads != null && scopedDownloads.isNotEmpty) {
      return scopedDownloads.first;
    }

    final external = await getExternalStorageDirectory();
    if (external != null) return external;
  }

  return getApplicationDocumentsDirectory();
}
