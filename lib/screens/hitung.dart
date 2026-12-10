import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/hpp_calculator.dart';
import '../storage/store.dart';
import '../widgets/common.dart';

class HitungHargaLayar extends StatefulWidget {
  final ValueChanged<int> pindah;
  const HitungHargaLayar({super.key, required this.pindah});
  @override
  State<HitungHargaLayar> createState() => _HitungState();
}

class _HitungState extends State<HitungHargaLayar> {
  final karung = TextEditingController();
  final tawaran = TextEditingController();
  String permintaan = permintaanPilihan.keys.first;
  List<Harian>? data;
  Pengaturan atur = const Pengaturan();
  Hasil? hasil;
  bool sibuk = false;

  int get totalTelur => data!.fold(0, (a, h) => a + h.telur);
  double get totalPakan => data!.fold(0.0, (a, h) => a + h.pakan);

  @override
  void initState() {
    super.initState();
    muat();
  }

  @override
  void dispose() {
    karung.dispose();
    tawaran.dispose();
    super.dispose();
  }

  Future<void> muat() async {
    final d = await Store.periode();
    final a = await Store.pengaturan();
    if (!mounted) return;
    setState(() {
      data = d;
      atur = a;
      karung.text = a.hargaKarung.round().toString();
    });
  }

  // Hasil lama dibuang bila ada isian yang berubah.
  void berubah([String? _]) {
    if (hasil != null) setState(() => hasil = null);
  }

  void hitung() {
    FocusScope.of(context).unfocus();
    // Isian rupiah ditulis tanpa titik atau koma.
    final k = int.tryParse(karung.text.trim());
    final t = int.tryParse(tawaran.text.trim());
    if (k == null || t == null || k <= 0 || t <= 0) {
      return info(context, 'Isi harga dengan angka saja, tanpa titik. Contoh: 1600');
    }
    setState(() {
      hasil = hitungHarga(
        jumlahHari: data!.length,
        totalTelur: totalTelur,
        totalPakan: totalPakan,
        hargaKarung: k.toDouble(),
        beratKarung: atur.beratKarung,
        permintaan: permintaanPilihan[permintaan]!,
        tawaran: t.toDouble(),
        batasHpp: atur.batasHpp,
      );
    });
  }

  Future<void> simpan() async {
    if (sibuk || hasil == null) return;
    setState(() => sibuk = true);
    try {
      final ya = await tanya(context, Icons.bar_chart, 'Simpan pengambilan?',
          'Simpan hasil pengambilan ini ke riwayat dan mulai periode pencatatan baru?', 'Ya, Simpan');
      if (!ya) return;
      await Store.simpanPengambilan(hasil!, double.parse(karung.text.trim()),
          atur.beratKarung, permintaanPilihan[permintaan]!);
      if (mounted) widget.pindah(3);
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) return const Center(child: CircularProgressIndicator());
    final kosong = data!.isEmpty || totalTelur == 0;
    return Halaman(judul: 'Hitung harga', kecil: 'Saat pengambilan', children: [
      if (kosong)
        const Kartu(warna: Color(0xFFFFF3D1), children: [
          Row(children: [
            Icon(Icons.warning_amber),
            SizedBox(width: 12),
            Expanded(child: Text('Belum bisa dihitung. Total telur masih 0.')),
          ]),
        ]),
      Kartu(children: [
        const Text('Rekap periode', style: TextStyle(color: abu)),
        Text('${data!.length} hari • ${ribuan(totalTelur)} butir • ${angka(totalPakan)} kg pakan',
            style: tebal(17)),
      ]),
      if (kosong)
        Kosong('Catat produksi dulu', 'Harga dihitung dari catatan harianmu.',
            tombol: 'Isi catatan harian', onTap: () => widget.pindah(1))
      else ...[
        Kartu(children: [
          Isian('Harga pakan per karung (Rp)', karung, Icons.inventory_2_outlined,
              onChanged: berubah),
          Text('Kondisi permintaan', style: tebal(14)),
          const SizedBox(height: 6),
          InputDecorator(
            decoration: hiasan(Icons.trending_up),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: permintaan,
                isExpanded: true,
                isDense: true,
                style: tebal(16),
                items: [
                  for (final p in permintaanPilihan.keys)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: (v) => setState(() {
                  permintaan = v!;
                  hasil = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Isian('Tawaran mitra per butir (Rp)', tawaran, Icons.calculate_outlined,
              hint: 'Contoh: 1600', onChanged: berubah),
          Tombol('Hitung', warna: coklat, onTap: hitung),
        ]),
        if (hasil != null) ..._hasil(hasil!),
      ],
    ]);
  }

  List<Widget> _hasil(Hasil h) {
    final (latar, warna) = switch (h.status) {
      'Di bawah biaya pakan' => (merahMuda, merah),
      'Impas' => (kuningMuda, gelap),
      _ => (hijauMuda, hijau),
    };
    final banding = !atur.batasHpp
        ? 'batas HPP dimatikan'
        : h.fuzzy < h.hpp
            ? 'disesuaikan ke batas HPP ${rp(h.hpp)}'
            : 'sudah di atas batas HPP ${rp(h.hpp)}';
    return [
      Kartu(warna: kuning, children: [
        const Text('Harga saran', textAlign: TextAlign.center),
        Text(rp(h.saran), textAlign: TextAlign.center, style: tebal(48)),
        const Text('per butir', textAlign: TextAlign.center),
        Text('Hasil fuzzy ${rp(h.fuzzy)} • $banding',
            textAlign: TextAlign.center, style: tebal(13)),
      ]),
      Kartu(warna: latar, children: [
        Text(h.status, style: tebal(17, warna)),
        Baris('HPP / harga minimal', rp(h.hpp)),
        Baris('Tawaran mitra', rp(h.tawaran)),
        Baris('Saran kenaikan dari tawaran',
            h.kenaikanPersen > 0 ? '+${h.kenaikanPersen.round()}%' : 'Tidak perlu naik'),
      ]),
      Kartu(children: [
        Text('Ringkasan finansial periode', style: tebal(15)),
        Baris('Biaya pakan', rp(h.biayaPakan)),
        const Divider(color: coklatMuda),
        Text('Dengan tawaran mitra', style: tebal(14)),
        Baris('Estimasi pendapatan', rp(h.pendapatanTawaran)),
        Baris('Selisih terhadap biaya pakan', rp(h.pendapatanTawaran - h.biayaPakan),
            warna: h.pendapatanTawaran < h.biayaPakan ? merah : gelap),
        const Divider(color: coklatMuda),
        Text('Dengan harga saran', style: tebal(14)),
        Baris('Estimasi pendapatan', rp(h.pendapatanSaran)),
        Baris('Selisih terhadap biaya pakan', rp(h.pendapatanSaran - h.biayaPakan),
            warna: h.pendapatanSaran < h.biayaPakan ? merah : gelap),
      ]),
      Tombol('Simpan pengambilan', onTap: sibuk ? null : simpan),
    ];
  }
}
