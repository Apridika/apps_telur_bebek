import 'package:flutter/material.dart';
import '../models/models.dart';
import '../storage/store.dart';
import '../widgets/common.dart';

class LayarPengaturan extends StatefulWidget {
  const LayarPengaturan({super.key});
  @override
  State<LayarPengaturan> createState() => _PengaturanState();
}

class _PengaturanState extends State<LayarPengaturan> {
  final pakan = TextEditingController();
  final karung = TextEditingController();
  bool batas = true;
  bool siap = false;

  @override
  void initState() {
    super.initState();
    Store.pengaturan().then((p) {
      if (!mounted) return;
      setState(() {
        pakan.text = '${p.pakanDefault}';
        karung.text = '${p.hargaKarung.round()}';
        batas = p.batasHpp;
        siap = true;
      });
    });
  }

  @override
  void dispose() {
    pakan.dispose();
    karung.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final p = baca(pakan.text);
    final k = int.tryParse(karung.text.trim());
    if (p == null || p <= 0 || k == null || k <= 0) {
      return info(context, 'Isi angka lebih dari 0. Harga ditulis tanpa titik.');
    }
    await Store.simpanPengaturan(
        Pengaturan(pakanDefault: p, hargaKarung: k.toDouble(), batasHpp: batas));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: !siap
            ? const Center(child: CircularProgressIndicator())
            : Halaman(judul: 'Pengaturan', kecil: 'Nilai default', children: [
                Kartu(children: [
                  Isian('Pakan default harian (kg)', pakan, Icons.inventory_2_outlined),
                  Isian('Harga pakan default per karung 50 kg (Rp)', karung,
                      Icons.calculate_outlined),
                ]),
                Kartu(children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: hijau,
                    title: Text('Batas minimal HPP', style: tebal(16)),
                    subtitle: const Text('Harga saran tidak turun di bawah HPP.'),
                    value: batas,
                    onChanged: (v) => setState(() => batas = v),
                  ),
                ]),
                Tombol('Simpan pengaturan', onTap: simpan),
                Tombol('Kembali',
                    warna: coklatMuda, warnaTeks: gelap, onTap: () => Navigator.pop(context)),
              ]),
      );
}
