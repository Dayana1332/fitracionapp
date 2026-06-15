import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/filtration_data.dart';
import '../models/filtration_provider.dart';

class DataInputScreen extends StatelessWidget {
  const DataInputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FiltrationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingreso de Datos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showParamDialog(context, provider),
                icon: const Icon(Icons.settings),
                label: const Text('Parámetros del Sistema'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Theme.of(context).colorScheme.onSecondary,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _importFile(context, provider),
                icon: const Icon(Icons.table_chart),
                label: const Text('Importar desde Excel / ODS'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Datos (t vs V)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: provider.addDataPoint,
                    tooltip: 'Agregar fila',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: provider.removeLastDataPoint,
                    tooltip: 'Eliminar última fila',
                  ),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const SizedBox(width: 30),
                const Expanded(child: Text('Tiempo (s)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                const Expanded(child: Text('Volumen (m³)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.dataPoints.length,
              itemBuilder: (_, i) => _DataRow(
                index: i,
                point: provider.dataPoints[i],
                onTime: (v) => provider.updateDataPoint(i, v, provider.dataPoints[i].volume),
                onVolume: (v) => provider.updateDataPoint(i, provider.dataPoints[i].time, v),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      provider.calculate();
                      Navigator.pushNamed(context, '/results');
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Calcular'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      provider.calculate();
                      Navigator.pushNamed(context, '/graph');
                    },
                    icon: const Icon(Icons.show_chart),
                    label: const Text('Ver Gráfica'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _importFile(BuildContext context, FiltrationProvider provider) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'ods'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;
    final file = result.files.single;
    final ext = file.extension?.toLowerCase() ?? '';
    provider.parseFile(Uint8List.fromList(file.bytes!), ext);
    if (!context.mounted) return;
    if (provider.excelError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.excelError!), backgroundColor: Colors.red),
      );
      return;
    }
    if (provider.parsedSheet.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontraron datos en el archivo.')),
      );
      return;
    }
    await _showColumnPickerDialog(context, provider);
  }

  Future<void> _showColumnPickerDialog(BuildContext context, FiltrationProvider provider) async {
    final headers = provider.columnHeaders;
    final options = List.generate(headers.length, (i) {
      final label = headers[i].isNotEmpty ? headers[i] : 'Columna ${i + 1}';
      return '$label (col ${i + 1})';
    });
    int timeCol = 0;
    int volCol = headers.length > 1 ? 1 : 0;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Seleccionar columnas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('¿Cuál columna es el Tiempo?'),
              DropdownButton<int>(
                value: timeCol,
                isExpanded: true,
                items: List.generate(options.length,
                    (i) => DropdownMenuItem(value: i, child: Text(options[i]))),
                onChanged: (v) => setState(() => timeCol = v!),
              ),
              const SizedBox(height: 12),
              const Text('¿Cuál columna es el Volumen?'),
              DropdownButton<int>(
                value: volCol,
                isExpanded: true,
                items: List.generate(options.length,
                    (i) => DropdownMenuItem(value: i, child: Text(options[i]))),
                onChanged: (v) => setState(() => volCol = v!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                provider.loadColumnsAsData(timeCol, volCol);
                provider.calculate();
                Navigator.pushNamed(context, '/graph');
              },
              child: const Text('Generar Gráfica'),
            ),
          ],
        ),
      ),
    );
  }

  void _showParamDialog(BuildContext context, FiltrationProvider provider) {
    final p = provider.params;
    final dpC = TextEditingController(text: p.pressureDrop > 0 ? p.pressureDrop.toString() : '');
    final muC = TextEditingController(text: p.viscosity > 0 ? p.viscosity.toString() : '');
    final aC = TextEditingController(text: p.area > 0 ? p.area.toString() : '');
    final rsC = TextEditingController(text: p.solidDensity > 0 ? p.solidDensity.toString() : '');
    final rlC = TextEditingController(text: p.liquidDensity > 0 ? p.liquidDensity.toString() : '');
    final wC = TextEditingController(text: p.solidFraction > 0 ? p.solidFraction.toString() : '');
    final wmC = TextEditingController(text: p.wetCakeMass > 0 ? p.wetCakeMass.toString() : '');
    final dmC = TextEditingController(text: p.dryCakeMass > 0 ? p.dryCakeMass.toString() : '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Parámetros del Sistema'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _paramField('Presión (ΔP) [kgf/m²]', dpC),
              _paramField('Viscosidad (μ) [kg/m·s]', muC),
              _paramField('Área (A) [m²]', aC),
              _paramField('Densidad sólido (ρs) [kg/m³]', rsC),
              _paramField('Densidad líquido (ρ) [kg/m³]', rlC),
              _paramField('Fracción sólidos (w)', wC),
              _paramField('Masa torta húmeda [kg]', wmC),
              _paramField('Masa torta seca [kg]', dmC),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              provider.updateParams(FiltrationParams(
                pressureDrop: double.tryParse(dpC.text) ?? 0,
                viscosity: double.tryParse(muC.text) ?? 0,
                area: double.tryParse(aC.text) ?? 0,
                solidDensity: double.tryParse(rsC.text) ?? 0,
                liquidDensity: double.tryParse(rlC.text) ?? 0,
                solidFraction: double.tryParse(wC.text) ?? 0,
                wetCakeMass: double.tryParse(wmC.text) ?? 0,
                dryCakeMass: double.tryParse(dmC.text) ?? 0,
              ));
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Widget _paramField(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: TextField(
          controller: c,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          keyboardType: TextInputType.number,
        ),
      );
}

class _DataRow extends StatelessWidget {
  final int index;
  final DataPoint point;
  final ValueChanged<double> onTime;
  final ValueChanged<double> onVolume;

  const _DataRow({
    required this.index,
    required this.point,
    required this.onTime,
    required this.onVolume,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('${index + 1}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: TextEditingController(
                    text: point.time > 0 ? point.time.toString() : ''),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    hintText: 't'),
                onChanged: (v) => onTime(double.tryParse(v) ?? 0),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: TextEditingController(
                    text: point.volume > 0 ? point.volume.toString() : ''),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    hintText: 'V'),
                onChanged: (v) => onVolume(double.tryParse(v) ?? 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
