import 'dart:math';

/// Fuzzy Sugeno orde nol, 27 aturan (Dokumen Desain Sistem bagian 5).
class FuzzySugeno {
  static double _kiri(double x, double penuh, double nol) =>
      x <= penuh ? 1 : (x >= nol ? 0 : (nol - x) / (nol - penuh));
  static double _kanan(double x, double nol, double penuh) =>
      x <= nol ? 0 : (x >= penuh ? 1 : (x - nol) / (penuh - nol));
  static double _segitiga(double x, double a, double b, double c) =>
      (x <= a || x >= c) ? 0 : (x <= b ? (x - a) / (b - a) : (c - x) / (c - b));

  static double hitung(double hpp, double stok, double permintaan) {
    // Urutan HPP: rendah, sedang, tinggi
    final h = [
      _kiri(hpp, 1500, 1900),
      _segitiga(hpp, 1500, 1900, 2300),
      _kanan(hpp, 1900, 2300),
    ];
    // Urutan stok: banyak, sedang, sedikit
    final s = [
      _kanan(stok, 180, 260),
      _segitiga(stok, 100, 180, 260),
      _kiri(stok, 100, 180),
    ];
    // Urutan permintaan: rendah, sedang, tinggi
    final p = [
      _kiri(permintaan, 0, 50),
      _segitiga(permintaan, 0, 50, 100),
      _kanan(permintaan, 50, 100),
    ];
    // Indeks = skor (0..6)
    const harga = [1500.0, 1500.0, 1900.0, 1900.0, 2300.0, 2300.0, 2800.0];
    var atas = 0.0, bawah = 0.0;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        for (var k = 0; k < 3; k++) {
          final alpha = min(h[i], min(s[j], p[k]));
          atas += alpha * harga[i + j + k];
          bawah += alpha;
        }
      }
    }
    return atas / bawah;
  }
}
