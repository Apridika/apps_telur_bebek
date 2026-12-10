import 'package:flutter_test/flutter_test.dart';
import 'package:apps_telur_bebek/services/fuzzy_sugeno.dart';
import 'package:apps_telur_bebek/services/hpp_calculator.dart';

Hasil contoh({bool batas = true, int telur = 1260}) => hitungHarga(
      jumlahHari: 7,
      totalTelur: telur,
      totalPakan: 348,
      hargaKarung: 360000,
      beratKarung: 50,
      permintaan: 20,
      tawaran: 1600,
      batasHpp: batas,
    );

void main() {
  test('skenario fuzzy dari dokumen', () {
    const kasus = [
      [2000, 180, 20, 1967],
      [1900, 180, 40, 1900],
      [2000, 120, 70, 2310],
      [2000, 100, 90, 2389],
      [1400, 270, 10, 1500],
      [2300, 100, 100, 2800],
    ];
    for (final k in kasus) {
      final z = FuzzySugeno.hitung(k[0].toDouble(), k[1].toDouble(), k[2].toDouble());
      expect(z, closeTo(k[3], 1), reason: '$k');
    }
  });

  test('contoh 7 hari', () {
    final h = contoh();
    expect(h.hpp.round(), 1989);
    expect(h.fuzzy, closeTo(1961, 1));
    expect(h.saran, h.hpp);
    expect(h.status, 'Di bawah biaya pakan');
  });

  test('batas HPP dimatikan', () {
    final h = contoh(batas: false);
    expect(h.saran, h.fuzzy);
  });

  test('total telur 0 ditolak', () {
    expect(() => contoh(telur: 0), throwsArgumentError);
  });
}
