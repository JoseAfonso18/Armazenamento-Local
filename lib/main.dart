import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/expenses_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle de Gastos - Viagem',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Configuração de localização para português brasileiro
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'), // Português brasileiro
        Locale('pt', 'PT'), // Português de Portugal
        Locale('en', 'US'), // Inglês como fallback
      ],
      locale: const Locale('pt', 'BR'), // Define português brasileiro como padrão
      initialRoute: '/',
      routes: {
        '/': (context) => const ExpensesScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
