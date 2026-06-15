import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filtration_provider.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.watch<FiltrationProvider>().result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: r.specificCakeResistance == 0
          ? const Center(
              child: Text('No hay resultados. Calcule primero.',
                  style: TextStyle(color: Colors.red, fontSize: 16)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Resultados del Análisis de Filtración',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _card('Regresión Lineal (θ/V vs V)', [
                  _row('Pendiente (m)', _fmt(r.slope)),
                  _row('Intercepto (b)', _fmt(r.intercept)),
                  _row('Coeficiente r', r.correlationCoefficient.toStringAsFixed(6)),
                ], Colors.blue.shade50),
                const SizedBox(height: 12),
                _card('Resistencias', [
                  _row('α (resistencia torta)', '${_fmt(r.specificCakeResistance)} m/kg'),
                  _row('Rm (medio filtrante)', '${_fmt(r.mediumResistance)} m⁻¹'),
                ], Colors.teal.shade50),
                const SizedBox(height: 12),
                _card('Propiedades de la Torta', [
                  _row('Porosidad (ε)', r.cakePorosity.toStringAsFixed(4)),
                  _row('Área superficial (So)', '${_fmt(r.specificSurfaceArea)} m⁻¹'),
                  _row('Permeabilidad (K)', '${_fmt(r.permeability)} m²'),
                ], Colors.orange.shade50),
                const SizedBox(height: 12),
                _card('Datos de θ/V', r.tOverVData.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('V = ${e.value.toStringAsFixed(4)} m³  →  θ/V = ${e.key.toStringAsFixed(4)} s/m³',
                      style: const TextStyle(fontSize: 12)),
                )).toList(), Colors.grey.shade100),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/graph'),
                  icon: const Icon(Icons.show_chart),
                  label: const Text('Ver Gráfica Detallada'),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _card(String title, List<Widget> children, Color color) => Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      );

  String _fmt(double v) {
    if (v == 0) return '0';
    if (v.abs() >= 1000 || v.abs() < 0.001) return v.toStringAsExponential(4);
    return v.toStringAsFixed(6);
  }
}
