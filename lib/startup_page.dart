
import 'package:flutter/material.dart';

class StartupPage extends StatelessWidget {
  final Widget child;

  const StartupPage({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: Future.delayed(const Duration(seconds: 2)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return child;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F8F5),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.eco,
                  size: 80,
                  color: Color(0xFF218C55),
                ),
                const SizedBox(height: 16),
                const Text(
                  'EcoTrack SDG13',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF174D32),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Jurnal Aksi Hijau & Hemat Energi',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(
                  color: Color(0xFF218C55),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
