import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/filtration_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasResults = context.watch<FiltrationProvider>().hasCalculated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtración App'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Icon(Icons.science, size: 80, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            const Text(
              'Práctica Nº 5: Filtración',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const Text(
              'Aprende, calcula y analiza procesos de filtración',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _MenuButton(
              icon: Icons.menu_book,
              title: 'Fundamento Teórico',
              desc: 'Contenido teórico completo de la práctica',
              onTap: () => Navigator.pushNamed(context, '/theory'),
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.edit_note,
              title: 'Ingreso de Datos',
              desc: 'Datos experimentales de tiempo y volumen (20+ datos)',
              onTap: () => Navigator.pushNamed(context, '/data'),
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.calculate,
              title: 'Resultados',
              desc: 'Resistencia específica de la torta y del medio filtrante',
              onTap: hasResults ? () => Navigator.pushNamed(context, '/results') : null,
            ),
            const SizedBox(height: 12),
            _MenuButton(
              icon: Icons.show_chart,
              title: 'Gráficas',
              desc: 'Gráficos detallados V vs t y θ/V vs V',
              onTap: hasResults ? () => Navigator.pushNamed(context, '/graph') : null,
            ),
            if (!hasResults) ...[
              const SizedBox(height: 16),
              const Text(
                'Primero ingrese datos y calcule',
                style: TextStyle(color: Colors.red, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final VoidCallback? onTap;

  const _MenuButton({
    required this.icon,
    required this.title,
    required this.desc,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Card(
      color: enabled
          ? Theme.of(context).colorScheme.primaryContainer
          : Colors.grey.shade200,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
