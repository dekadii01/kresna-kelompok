import 'package:flutter/material.dart';

void main() => runApp(const KoswataBootstrapApp());

/// Kerangka setup kelompok; belum mengimplementasikan paket fitur A/R/B.
class KoswataBootstrapApp extends StatelessWidget {
  const KoswataBootstrapApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Koswata',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(primary: Color(0xFF171717)),
      scaffoldBackgroundColor: Colors.white,
    ),
    home: const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.home_outlined, size: 48),
                SizedBox(height: 16),
                Text(
                  'Koswata',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 12),
                Text(
                  'Kerangka proyek kelompok siap.\nFitur dibangun sesuai pembagian tugas.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
