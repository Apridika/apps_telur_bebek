import 'package:flutter/material.dart';

const coklatMuda = Color(0xFFEBD3B6);
const coklat = Color(0xFF8A5634);
const putih = Color(0xFFFFFBF6);
const hijau = Color(0xFF2F6B4F);
const kuning = Color(0xFFFFC857);
const gelap = Color(0xFF3D2416);
const abu = Color(0xFF765A46);
const merah = Color(0xFF9A3320);
const merahMuda = Color(0xFFFBE3DC);
const kuningMuda = Color(0xFFFFE7AE);
const hijauMuda = Color(0xFFD6EADF);

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];
String tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

String ribuan(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer(n.round() < 0 ? '−' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

String rp(num n) => n.round() < 0 ? '−Rp${ribuan(-n)}' : 'Rp${ribuan(n)}';
String angka(double n) =>
    n == n.roundToDouble() ? ribuan(n) : n.toStringAsFixed(1).replaceAll('.', ',');
double? baca(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

TextStyle tebal(double s, [Color c = gelap]) =>
    TextStyle(fontSize: s, fontWeight: FontWeight.w800, color: c);

/// Kerangka layar: header coklat muda melengkung + isi yang bisa digulir.
class Halaman extends StatelessWidget {
  final String judul, kecil;
  final Widget? aksi;
  final List<Widget> children;
  const Halaman(
      {super.key, required this.judul, required this.kecil, this.aksi, required this.children});

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 24),
            decoration: const BoxDecoration(
              color: coklatMuda,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(kecil, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(judul, style: tebal(25)),
                ]),
              ),
              aksi ?? const Keranjang(lebar: 90),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final c in children) Padding(padding: const EdgeInsets.only(bottom: 14), child: c),
              ],
            ),
          ),
        ],
      );
}

class Kartu extends StatelessWidget {
  final List<Widget> children;
  final Color warna;
  const Kartu({super.key, required this.children, this.warna = Colors.white});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x1F6E4628), blurRadius: 18, offset: Offset(0, 6))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );
}

class Baris extends StatelessWidget {
  final String label, nilai;
  final Color warna;
  const Baris(this.label, this.nilai, {super.key, this.warna = gelap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: abu))),
          const SizedBox(width: 8),
          Text(nilai, style: tebal(14, warna)),
        ]),
      );
}

class Tombol extends StatelessWidget {
  final String teks;
  final VoidCallback? onTap;
  final Color warna, warnaTeks;
  const Tombol(this.teks,
      {super.key, required this.onTap, this.warna = hijau, this.warnaTeks = Colors.white});

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: warna,
          foregroundColor: warnaTeks,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(teks, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );
}

InputDecoration hiasan(IconData ikon, {String? hint}) {
  OutlineInputBorder garis(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: 2));
  return InputDecoration(
    prefixIcon: Icon(ikon, color: gelap),
    hintText: hint,
    enabledBorder: garis(coklatMuda),
    focusedBorder: garis(coklat),
  );
}

class Isian extends StatelessWidget {
  final String label;
  final TextEditingController c;
  final IconData ikon;
  final String? hint;
  final ValueChanged<String>? onChanged;
  const Isian(this.label, this.c, this.ikon, {super.key, this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: tebal(14)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          onChanged: onChanged,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: tebal(18),
          decoration: hiasan(ikon, hint: hint),
        ),
        const SizedBox(height: 12),
      ]);
}

class Kosong extends StatelessWidget {
  final String judul, pesan;
  final String? tombol;
  final VoidCallback? onTap;
  const Kosong(this.judul, this.pesan, {super.key, this.tombol, this.onTap});

  @override
  Widget build(BuildContext context) => Kartu(children: [
        const Center(child: Keranjang(lebar: 160, adaTelur: false)),
        const SizedBox(height: 12),
        Text(judul, textAlign: TextAlign.center, style: tebal(20)),
        const SizedBox(height: 6),
        Text(pesan, textAlign: TextAlign.center, style: const TextStyle(color: abu)),
        if (tombol != null) ...[const SizedBox(height: 14), Tombol(tombol!, onTap: onTap)],
      ]);
}

Future<bool> tanya(BuildContext context, IconData ikon, String judul, String pesan, String ya,
    {Color warna = hijau}) async {
  final jawab = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(ikon, color: gelap, size: 32),
            const SizedBox(height: 10),
            Text(judul, textAlign: TextAlign.center, style: tebal(20)),
            const SizedBox(height: 8),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            Tombol(ya, warna: warna, onTap: () => Navigator.pop(ctx, true)),
            const SizedBox(height: 8),
            Tombol('Batal',
                warna: coklatMuda, warnaTeks: gelap, onTap: () => Navigator.pop(ctx, false)),
          ],
        ),
      ),
    ),
  );
  return jawab ?? false;
}

void info(BuildContext context, String pesan) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));

class Keranjang extends StatelessWidget {
  final double lebar;
  final bool adaTelur;
  const Keranjang({super.key, required this.lebar, this.adaTelur = true});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(lebar, lebar * .8), painter: _Lukis(adaTelur));
}

class _Lukis extends CustomPainter {
  final bool adaTelur;
  _Lukis(this.adaTelur);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 124, size.height / 100);
    final isi = Paint();
    final garis = Paint()
      ..color = coklat
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    void telur(double x, double y, double r, Color w) => canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * 2.6), isi..color = w);
    if (adaTelur) {
      telur(58, 48, 22, const Color(0xFFFFF8EE));
      telur(96, 56, 18, const Color(0xFFCFE5DA));
      telur(28, 62, 15, const Color(0xFFF6DFC0));
    } else {
      canvas.drawPath(Path()..moveTo(30, 70)..cubicTo(34, 35, 90, 35, 94, 70), garis);
    }
    final badan = Path()
      ..moveTo(6, 70)
      ..lineTo(118, 70)
      ..cubicTo(110, 94, 88, 98, 62, 98)
      ..cubicTo(36, 98, 14, 94, 6, 70)
      ..close();
    canvas.drawPath(badan, isi..color = kuning);
    canvas.drawLine(const Offset(14, 78), const Offset(110, 84), garis);
    canvas.drawLine(const Offset(20, 90), const Offset(100, 76), garis);
  }

  @override
  bool shouldRepaint(_Lukis lama) => lama.adaTelur != adaTelur;
}
