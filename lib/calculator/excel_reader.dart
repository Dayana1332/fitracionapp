import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import '../models/filtration_data.dart';

class ExcelReader {
  static Future<List<DataPoint>> pickAndRead() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return [];

    final bytes = result.files.first.bytes;
    if (bytes == null) return [];

    return _readFromBytes(bytes);
  }

  static List<DataPoint> _readFromBytes(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables.values.isNotEmpty ? excel.tables.values.first : null;
    if (sheet == null || sheet.rows.isEmpty) return [];

    final data = <DataPoint>[];
    for (var i = 1; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];
      if (row.length < 2) continue;

      final time = _parseCell(row[0]);
      final volume = _parseCell(row[1]);
      if (time != null && volume != null && time > 0 && volume > 0) {
        data.add(DataPoint(time: time, volume: volume));
      }
    }
    return data;
  }

  static double? _parseCell(dynamic cell) {
    if (cell == null) return null;
    if (cell is double) return cell;
    if (cell is int) return cell.toDouble();
    if (cell is String) return double.tryParse(cell.trim());
    return null;
  }
}
