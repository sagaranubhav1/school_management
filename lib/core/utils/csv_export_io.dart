import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'csv_export_result.dart';

Future<CsvExportResult> exportCsvFile({
  required String filename,
  required String csv,
}) async {
  final directory = await _exportDirectory();
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  final file = File('${directory.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(csv, flush: true);

  if (Platform.isAndroid || Platform.isIOS) {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        fileNameOverrides: [filename],
        subject: filename,
        title: 'Campus snapshot',
      ),
    );
    return const CsvExportResult('Campus snapshot ready to save or share.');
  }

  return CsvExportResult('Campus snapshot saved to ${file.path}');
}

Future<Directory> _exportDirectory() async {
  try {
    final downloads = await getDownloadsDirectory();
    if (downloads != null) return downloads;
  } on UnsupportedError {
    // Some platforms have no Downloads folder.
  }
  return getApplicationDocumentsDirectory();
}
