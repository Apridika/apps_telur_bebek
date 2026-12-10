import 'package:flutter/material.dart';
import '../storage/store.dart';
import '../widgets/common.dart';

class Riwayat extends StatefulWidget {
  final ValueChanged<int> pindah;
  const Riwayat({super.key, required this.pindah});
  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  late final Future<List<Map<String, Object?>>> data = Store.riwayat();

  Widget kotak(String label, num nilai) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: putih, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 12, color: abu)),
            Text(rp(nilai), style: tebal(19)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: data,
        builder: (context, snap) {
          final d = snap.data;
          if (d == null) return const Center(child: CircularProgressIndicator());
          return Halaman(judul: 'Riwayat', kecil: 'Pengambilan sebelumnya', children: [
            if (d.isEmpty)
              Kosong('Belum ada riwayat', 'Hasil pengambilan yang disimpan akan muncul di sini.',
                  tombol: 'Mulai catat produksi hari ini', onTap: () => widget.pindah(1)),
            for (final r in d)
              Kartu(children: [
                Text(tgl(DateTime.parse(r['tanggal'] as String)), style: tebal(16)),
                Text(r['status'] as String,
                    style: TextStyle(
                        color: r['status'] == 'Di bawah biaya pakan' ? merah : hijau,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('${r['jumlah_hari']} hari • ${ribuan(r['total_telur'] as int)} butir',
                    style: tebal(14)),
                const SizedBox(height: 8),
                Row(children: [
                  kotak('HPP', r['hpp'] as num),
                  const SizedBox(width: 10),
                  kotak('Tawaran', r['tawaran_rata'] as num),
                ]),
              ]),
          ]);
        },
      );
}
