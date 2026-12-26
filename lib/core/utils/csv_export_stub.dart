import 'csv_export_result.dart';

Future<CsvExportResult> exportCsvFile({
  required String filename,
  required String csv,
}) async {
  throw UnsupportedError('CSV export is not available on this platform.');
}
