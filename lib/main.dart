import 'package:flutter/material.dart';
import 'screens/beranda.dart';
import 'screens/catat.dart';
import 'screens/hitung.dart';
import 'screens/riwayat.dart';
import 'widgets/common.dart';

void main() => runApp(const Aplikasi());

class Aplikasi extends StatelessWidget {
  const Aplikasi({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Harga Telur',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: coklat, primary: coklat, surface: putih),
          scaffoldBackgroundColor: putih,
        ),
        home: const Utama(),
      );
}

class Utama extends StatefulWidget {
  const Utama({super.key});
  @override
  State<Utama> createState() => _UtamaState();
}

class _UtamaState extends State<Utama> {
  int tab = 0;
  void pindah(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    // Layar dibuat ulang saat tab dibuka agar datanya selalu terbaru.
    final layar = switch (tab) {
      0 => Beranda(pindah: pindah),
      1 => const CatatHarian(),
      2 => HitungHargaLayar(pindah: pindah),
      _ => Riwayat(pindah: pindah),
    };
    return Scaffold(
      body: layar,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: pindah,
        backgroundColor: Colors.white,
        indicatorColor: coklatMuda,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.edit_outlined), label: 'Catat'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), label: 'Hitung'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Riwayat'),
        ],
      ),
    );
  }
}
