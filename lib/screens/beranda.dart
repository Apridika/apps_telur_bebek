import 'dart:math';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/hpp_calculator.dart';
import '../storage/store.dart';
import '../widgets/common.dart';
import 'pengaturan.dart';

class Beranda extends StatefulWidget {
  final ValueChanged<int> pindah;
  const Beranda({super.key, required this.pindah});
  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  List<Harian>? data;
  Pengaturan atur = const Pengaturan();

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    final d = await Store.periode();
    final a = await Store.pengaturan();
    if (mounted) setState(() { data = d; atur = a; });
  }

  Widget mini(IconData ikon, String nilai, String label) => Expanded(
        child: Kartu(children: [
          Icon(ikon, color: coklat),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(nilai, style: tebal(20))),
          Text(label, style: const TextStyle(fontSize: 12, color: abu)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final d = data;
    if (d == null) return const Center(child: CircularProgressIndicator());
    final telur = d.fold<int>(0, (a, h) => a + h.telur);
    final pakan = d.fold<double>(0, (a, h) => a + h.pakan);
    final hpp = telur > 0 ? pakan * atur.hargaKarung / atur.beratKarung / telur : 0.0;
    final grafik = d.take(7).toList().reversed.toList();
    final puncak = grafik.fold<int>(1, (a, h) => max(a, h.telur));

    return Halaman(
      judul: 'Pak Asror',
      kecil: 'Selamat datang',
      aksi: IconButton.filledTonal(
        tooltip: 'Pengaturan',
        style: IconButton.styleFrom(backgroundColor: Colors.white),
        icon: const Icon(Icons.settings_outlined, color: gelap),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const LayarPengaturan()));
          muat();
        },
      ),
      children: [
        if (d.isEmpty)
          Kosong('Belum ada catatan', '0 hari • 0 butir • 0 kg pakan',
              tombol: 'Mulai catat produksi hari ini', onTap: () => widget.pindah(1))
        else ...[
          Kartu(warna: coklat, children: [
            const Text('Telur terkumpul periode ini', style: TextStyle(color: Colors.white)),
            Text('${ribuan(telur)} butir', style: tebal(38, Colors.white)),
            Text('${d.length} hari tercatat sejak pengambilan terakhir',
                style: const TextStyle(color: Colors.white)),
          ]),
          Row(children: [
            mini(Icons.inventory_2_outlined, '${angka(pakan)} kg', 'Pakan'),
            const SizedBox(width: 10),
            mini(Icons.egg_outlined, ribuan(telur / d.length), 'Butir/hari'),
            const SizedBox(width: 10),
            mini(Icons.calculate_outlined, rp(hpp), 'HPP/butir'),
          ]),
          Kartu(children: [
            Text('Produksi ${grafik.length} catatan terakhir (butir)', style: tebal(15)),
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final h in grafik)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Container(
                          height: 80 * h.telur / puncak,
                          decoration: BoxDecoration(
                            color: h == grafik.last ? coklat : coklatMuda,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        Text('${h.tanggal.day}', style: const TextStyle(fontSize: 11, color: abu)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ]),
          Tombol('+ Catat hari ini', onTap: () => widget.pindah(1)),
        ],
      ],
    );
  }
}
