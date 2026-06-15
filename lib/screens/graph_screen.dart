import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filtration_provider.dart';

class GraphScreen extends StatelessWidget {
  const GraphScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FiltrationProvider>();
    final data = provider.dataPoints.where((d) => d.time > 0 && d.volume > 0).toList();
    final r = provider.result;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gráficas'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: data.isEmpty
          ? const Center(child: Text('No hay datos para graficar.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Volumen vs Tiempo (V vs t)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 260,
                  child: _VtChart(dataPoints: data),
                ),
                const SizedBox(height: 24),
                const Text('θ/V vs V (Regresión Lineal)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                if (r.tOverVData.isNotEmpty)
                  SizedBox(
                    height: 260,
                    child: _LinearizedChart(
                      points: r.tOverVData,
                      slope: r.slope,
                      intercept: r.intercept,
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.grey.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Interpretación',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text(
                          'θ/V vs V muestra relación lineal. Pendiente → α, Intercepto → Rm.',
                          style: TextStyle(fontSize: 13),
                        ),
                        Text('r = ${r.correlationCoefficient.toStringAsFixed(4)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        if (r.correlationCoefficient.abs() > 0.99)
                          const Text('Excelente correlación (r > 0.99)',
                              style: TextStyle(color: Colors.green, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }
}

class _VtChart extends StatelessWidget {
  final List<dynamic> dataPoints;
  const _VtChart({required this.dataPoints});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _VtChartPainter(dataPoints),
    );
  }
}

class _VtChartPainter extends CustomPainter {
  final List<dynamic> data;
  _VtChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final pts = data.map((d) => Offset(d.volume.toDouble(), d.time.toDouble())).toList();
    if (pts.isEmpty) return;

    final maxX = pts.map((p) => p.dx).reduce(max) * 1.15;
    final maxY = pts.map((p) => p.dy).reduce(max) * 1.15;

    final left = 60.0, top = 20.0, right = size.width - 20, bottom = size.height - 40;
    final cw = right - left, ch = bottom - top;

    _drawGrid(canvas, left, top, right, bottom);

    final paintLine = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = left + (pts[i].dx / maxX * cw);
      final y = bottom - (pts[i].dy / maxY * ch);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paintLine);

    for (final p in pts) {
      final x = left + (p.dx / maxX * cw);
      final y = bottom - (p.dy / maxY * ch);
      canvas.drawCircle(Offset(x, y), 5, Paint()..color = Colors.deepOrange);
      canvas.drawCircle(Offset(x, y), 2.5, Paint()..color = Colors.white);
    }

    _drawLabels(canvas, left, right, bottom, maxX, maxY, 'Tiempo (s)', 'Volumen (m³)');
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LinearizedChart extends StatelessWidget {
  final List<MapEntry<double, double>> points;
  final double slope;
  final double intercept;

  const _LinearizedChart({
    required this.points,
    required this.slope,
    required this.intercept,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _LinearChartPainter(points, slope, intercept),
    );
  }
}

class _LinearChartPainter extends CustomPainter {
  final List<MapEntry<double, double>> points;
  final double slope;
  final double intercept;

  _LinearChartPainter(this.points, this.slope, this.intercept);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final maxX = points.map((e) => e.value).reduce(max) * 1.15;
    final dataY = points.map((e) => e.key).toList();
    final regY = slope * maxX + intercept;
    final maxY = [dataY.reduce(max), regY, 0.0].reduce(max) * 1.2;
    final minY = [dataY.reduce(min), intercept, 0.0].reduce(min) * 0.8;

    final left = 60.0, top = 20.0, right = size.width - 20, bottom = size.height - 40;
    final cw = right - left, ch = bottom - top;

    _drawGrid(canvas, left, top, right, bottom);

    for (final e in points) {
      final x = left + (e.value / maxX * cw);
      final y = bottom - ((e.key - minY) / (maxY - minY) * ch);
      canvas.drawCircle(Offset(x, y), 5, Paint()..color = Colors.blue);
      canvas.drawCircle(Offset(x, y), 2.5, Paint()..color = Colors.white);
    }

    final x1 = left + (0.0 / maxX * cw);
    final y1 = bottom - ((intercept - minY) / (maxY - minY) * ch);
    final x2 = left + (maxX / maxX * cw);
    final y2 = bottom - ((slope * maxX + intercept - minY) / (maxY - minY) * ch);
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2),
        Paint()..color = Colors.red..strokeWidth = 2.5);

    _drawLabels(canvas, left, right, bottom, maxX, maxY, 'Volumen V (m³)', 'θ/V (s/m³)');
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

void _drawGrid(Canvas c, double l, double t, double r, double b) {
  final grid = Paint()..color = Colors.grey.shade300..strokeWidth = 0.5;
  for (var i = 0; i <= 5; i++) {
    final f = i / 5;
    final x = l + f * (r - l);
    final y = t + f * (b - t);
    c.drawLine(Offset(x, t), Offset(x, b), grid);
    c.drawLine(Offset(l, y), Offset(r, y), grid);
  }
  final axis = Paint()..color = Colors.black..strokeWidth = 2;
  c.drawLine(Offset(l, t), Offset(l, b), axis);
  c.drawLine(Offset(l, b), Offset(r, b), axis);
}

void _drawLabels(Canvas c, double l, double r, double b, double maxX, double maxY, String xl, String yl) {
  final tp = TextPainter(textDirection: TextDirection.ltr);
  for (var i = 0; i <= 5; i++) {
    final f = i / 5;
    tp.text = TextSpan(text: _fmt(maxX * f), style: const TextStyle(fontSize: 10, color: Colors.black87));
    tp.layout();
    tp.paint(c, Offset(l + f * (r - l) - tp.width / 2, b + 5));

    tp.text = TextSpan(text: _fmt(maxY * (1 - f)), style: const TextStyle(fontSize: 10, color: Colors.black87));
    tp.layout();
    tp.paint(c, Offset(l - tp.width - 5, b - f * (b - 20) - tp.height / 2));
  }
}

String _fmt(double v) {
  if (v >= 1000 || v <= -1000) return v.toStringAsFixed(0);
  if (v >= 1 || v <= -1) return v.toStringAsFixed(1);
  return v.toStringAsFixed(3);
}
