import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/filtration_provider.dart';
import 'screens/home_screen.dart';
import 'screens/theory_screen.dart';
import 'screens/data_input_screen.dart';
import 'screens/results_screen.dart';
import 'screens/graph_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => FiltrationProvider(),
      child: const FiltracionApp(),
    ),
  );
}

class FiltracionApp extends StatelessWidget {
  const FiltracionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Filtración App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/theory': (_) => const TheoryScreen(),
        '/data': (_) => const DataInputScreen(),
        '/results': (_) => const ResultsScreen(),
        '/graph': (_) => const GraphScreen(),
      },
    );
  }
}
