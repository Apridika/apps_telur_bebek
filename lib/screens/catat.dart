import 'package:flutter/material.dart';
import '../models/models.dart';
import '../storage/store.dart';
import '../widgets/common.dart';

class CatatHarian extends StatefulWidget {
  const CatatHarian({super.key});
  @override
  State<CatatHarian> createState() => _CatatState();
}

class _CatatState extends State<CatatHarian> {
  final telur = TextEditingController();
  final pakan = TextEditingController();
  DateTime tanggal = DateUtils.dateOnly(DateTime.now());
  List<Harian> data = [];
  Pengaturan atur = const Pengaturan();
  int? editId;
  bool sibuk = false;

  @override
  void initState() {
    super.initState();
    muat();
  }

  @override
  void dispose() {
    telur.dispose();
    pakan.dispose();
    super.dispose();
  }

  Future<void> muat() async {
    final d = await Store.periode();
    final a = await Store.pengaturan();
    if (mounted) setState(() { data = d; atur = a; });
  }

  void kosongkan() {
    telur.clear();
    pakan.clear();
    editId = null;
    tanggal = DateUtils.dateOnly(DateTime.now());
  }

  Future<void> simpan() async {
    if (sibuk) return;
    final t = int.tryParse(telur.text.trim());
    final p = pakan.text.trim().isEmpty ? atur.pakanDefault : baca(pakan.text);
    if (t == null || t < 0) return info(context, 'Isi jumlah telur dengan angka bulat.');
    if (p == null || p < 0) return info(context, 'Pakan harus berupa angka.');

    setState(() => sibuk = true);
    try {
      final sama = data
          .where((h) => DateUtils.isSameDay(h.tanggal, tanggal) && h.id != editId)
          .toList();
      var id = editId;
      int? hapus;
      if (sama.isNotEmpty) {
        final ya = await tanya(context, Icons.warning_amber, 'Tanggal sudah ada',
            'Catatan tanggal ini sudah ada. Perbarui data hari ini?', 'Ya, Perbarui');
        if (!ya) return;
        hapus = id; // saat edit, baris lama digantikan
        id = sama.first.id;
      }
      await Store.simpanHarian(Harian(tanggal: tanggal, telur: t, pakan: p),
          id: id, hapusId: hapus);
      if (!mounted) return;
      info(context, 'Catatan tersimpan.');
      kosongkan();
      await muat();
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  Future<void> hapus(Harian h) async {
    final ya = await tanya(
        context,
        Icons.delete_outline,
        'Hapus catatan?',
        'Catatan ${tgl(h.tanggal)} (${h.telur} butir, ${angka(h.pakan)} kg) akan dihapus.',
        'Ya, Hapus',
        warna: merah);
    if (!ya) return;
    await Store.hapusHarian(h.id!);
    if (editId == h.id) kosongkan();
    await muat();
  }

  void ubah(Harian h) => setState(() {
        editId = h.id;
        tanggal = h.tanggal;
        telur.text = '${h.telur}';
        pakan.text = '${h.pakan}';
      });

  Future<void> pilihTanggal() async {
    final d = await showDatePicker(
        context: context,
        initialDate: tanggal,
        firstDate: DateTime(2020),
        lastDate: DateTime.now());
    if (d != null) setState(() => tanggal = d);
  }

  @override
  Widget build(BuildContext context) => Halaman(
        judul: 'Catatan harian',
        kecil: 'Cukup dua angka',
        children: [
          Kartu(children: [
            Text('Tanggal', style: tebal(14)),
            const SizedBox(height: 6),
            InkWell(
              onTap: pilihTanggal,
              child: InputDecorator(
                decoration: hiasan(Icons.calendar_today_outlined),
                child: Text(tgl(tanggal), style: tebal(18)),
              ),
            ),
            const SizedBox(height: 12),
            Isian('Telur bisa dijual (butir)', telur, Icons.egg_outlined, hint: 'Isi jumlah'),
            Isian('Pakan terpakai (kg)', pakan, Icons.inventory_2_outlined,
                hint: 'Default ${angka(atur.pakanDefault)}'),
            Tombol(editId == null ? 'Simpan catatan' : 'Simpan perubahan',
                onTap: sibuk ? null : simpan),
            if (editId != null)
              TextButton(onPressed: () => setState(kosongkan), child: const Text('Batal ubah')),
          ]),
          if (data.isEmpty)
            const Kosong('Keranjang masih kosong', 'Mulai catat produksi hari ini.')
          else
            Kartu(children: [
              Text('Catatan periode ini', style: tebal(15)),
              for (final h in data)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tgl(h.tanggal), style: tebal(15)),
                  subtitle: Text('${h.telur} butir • ${angka(h.pakan)} kg pakan'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        tooltip: 'Ubah',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => ubah(h)),
                    IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline, color: merah),
                        onPressed: () => hapus(h)),
                  ]),
                ),
            ]),
        ],
      );
}
