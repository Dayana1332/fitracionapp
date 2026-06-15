import 'package:flutter/material.dart';

class TheoryScreen extends StatelessWidget {
  const TheoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fundamento Teórico'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('PRÁCTICA Nº 5: FILTRACIÓN',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _section('5.1 OBJETIVO'),
          _body('Determinar la resistencia específica de la torta formada, '
              'mediante filtración a presión constante, así como también '
              'determinar la resistencia del medio filtrante.'),
          _section('5.2 FUNDAMENTO TEÓRICO'),
          _body('Por lo general el flujo del líquido filtrado a través de la '
              'torta sólida, se realiza en régimen laminar, es decir, la caída '
              'de presión es proporcional a la primera potencia de la velocidad.'),
          _body('Ecuación de Poiseuille:'),
          _equation('dV/dθ = (gc · ΔP · π · r⁴) / (8 · μ · L)'),
          _body('Ecuación de Hagen-Poiseuille:'),
          _equation('ΔP = (32 · μ · v · L) / (gc · D²)'),
          _body('Ecuación de Carman-Kozeny:'),
          _equation('dV/dθ = (gc · ΔP · A) / (μ · α · L)'),
          _body('Para filtración a presión constante:'),
          _equation('dθ/dV = (μ·α/(A²·ΔP·gc))·V + (μ·Rm/(A·ΔP·gc))'),
          _body('Graficando θ/V vs V se obtiene una línea recta donde:'),
          _bullet('Pendiente (m) = μ·α/(A²·ΔP·gc)'),
          _bullet('Intercepto (b) = μ·Rm/(A·ΔP·gc)'),
          _body('A partir de pendiente e intercepto:'),
          _bullet('α = m·A²·ΔP·gc/μ  (Resistencia específica de la torta)'),
          _bullet('Rm = b·A·ΔP·gc/μ  (Resistencia del medio filtrante)'),
          _section('5.3 PROCEDIMIENTO EXPERIMENTAL'),
          _body('1. Pesar ~15 g de carbonato de calcio y disolver en 1 L de agua con agitación.'),
          _body('2. Colocar papel filtro en embudo Buchner. Pesar embudo + papel.'),
          _body('3. Insertar embudo en probeta de 500 mL con tapón de goma.'),
          _body('4. Agregar solución y accionar bomba de vacío. Controlar volumen vs tiempo.'),
          _body('5. Detener al tener espesor aceptable de torta.'),
          _body('6. Pesar torta húmeda y medir espesor.'),
          _body('7. Secar torta y pesar (líquido retenido).'),
          _body('8. Medir densidad y volumen del filtrado.'),
          _section('5.4 MATERIAL Y EQUIPO'),
          _body('• Equipo de filtración a presión constante'),
          _body('• 3 vasos de precipitados de 250 mL'),
          _body('• Picnómetro, Carbonato de Calcio'),
          _body('• Piseta, Espátula, Vidrio de reloj, Cronómetro'),
          _body('• Probeta graduada de 1000 mL'),
          _body('• Embudo Buchner, Equipo de vacío'),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
      );

  Widget _body(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 14)),
      );

  Widget _equation(String t) => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(t, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      );

  Widget _bullet(String t) => Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('• ', style: TextStyle(fontSize: 14)),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 14))),
        ]),
      );
}
