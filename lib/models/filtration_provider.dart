import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:excel/excel.dart';
import 'package:xml/xml.dart';
import 'filtration_data.dart';
import '../calculator/filtration_calculator.dart';

class FiltrationProvider extends ChangeNotifier {
  List<DataPoint> dataPoints = List.generate(20, (_) => DataPoint());
  FiltrationParams params = FiltrationParams();
  FiltrationResult result = FiltrationResult();
  bool hasCalculated = false;
  String? excelError;

  // Parsed sheet: list of rows, each row is list of strings
  List<List<String>> parsedSheet = [];
  List<String> columnHeaders = [];

  void updateDataPoint(int index, double time, double volume) {
    if (index >= 0 && index < dataPoints.length) {
      dataPoints[index] = DataPoint(time: time, volume: volume);
      notifyListeners();
    }
  }

  void addDataPoint() {
    dataPoints.add(DataPoint());
    notifyListeners();
  }

  void removeLastDataPoint() {
    if (dataPoints.length > 2) {
      dataPoints.removeLast();
      notifyListeners();
    }
  }

  void updateParams(FiltrationParams newParams) {
    params = newParams;
    notifyListeners();
  }

  /// Parses .xlsx or .ods bytes and stores rows for column selection
  void parseFile(Uint8List bytes, String extension) {
    excelError = null;
    parsedSheet = [];
    columnHeaders = [];
    try {
      if (extension == 'xlsx') {
        _parseXlsx(bytes);
      } else if (extension == 'ods') {
        _parseOds(bytes);
      } else {
        excelError = 'Formato no soportado. Usa .xlsx u .ods';
      }
    } catch (e) {
      excelError = 'Error al leer el archivo: $e';
    }
    notifyListeners();
  }

  void _parseXlsx(Uint8List bytes) {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables.values.first;
    for (final row in sheet.rows) {
      final cells = row.map((c) => c?.value?.toString() ?? '').toList();
      if (cells.any((c) => c.isNotEmpty)) parsedSheet.add(cells);
    }
    if (parsedSheet.isNotEmpty) columnHeaders = parsedSheet.first;
  }

  void _parseOds(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final contentFile = archive.findFile('content.xml');
    if (contentFile == null) throw Exception('content.xml no encontrado');
    final xmlStr = String.fromCharCodes(contentFile.content as List<int>);
    final doc = XmlDocument.parse(xmlStr);
    final rows = doc.findAllElements('table:table-row');
    for (final row in rows) {
      final cells = <String>[];
      for (final cell in row.childElements) {
        final name = cell.name.local;
        if (name == 'table-cell' || name == 'covered-table-cell') {
          final repeated = int.tryParse(
                  cell.getAttribute('table:number-columns-repeated') ?? '1') ??
              1;
          final textNodes = cell.findAllElements('text:p');
          final val = textNodes.isNotEmpty ? textNodes.first.innerText : '';
          for (var r = 0; r < repeated && r < 50; r++) cells.add(val);
        }
      }
      if (cells.any((c) => c.isNotEmpty)) parsedSheet.add(cells);
    }
    if (parsedSheet.isNotEmpty) columnHeaders = parsedSheet.first;
  }

  /// After user picks column indices, load data points
  void loadColumnsAsData(int timeColIndex, int volumeColIndex) {
    final newPoints = <DataPoint>[];
    for (final row in parsedSheet) {
      if (row.length <= timeColIndex || row.length <= volumeColIndex) continue;
      final t = double.tryParse(row[timeColIndex].replaceAll(',', '.'));
      final v = double.tryParse(row[volumeColIndex].replaceAll(',', '.'));
      if (t != null && v != null) newPoints.add(DataPoint(time: t, volume: v));
    }
    if (newPoints.isNotEmpty) dataPoints = newPoints;
    notifyListeners();
  }

  void calculate() {
    result = FiltrationCalculator.calculate(
      dataPoints.where((dp) => dp.time > 0 && dp.volume > 0).toList(),
      params,
    );
    hasCalculated = true;
    notifyListeners();
  }
}
