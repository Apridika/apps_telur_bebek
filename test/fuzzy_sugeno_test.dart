import 'package:flutter_test/flutter_test.dart';
import 'package:apps_telur_bebek/services/fuzzy_sugeno.dart';

void main() {
  group('FuzzySugenoService', () {
    test('skenario Pasca Lebaran (HPP 2000, stok 180, permintaan 20)', () {
      final hasil = FuzzySugenoService.hitungRekomendasi(
        hppPerButir: 2000,
        stokPerHari: 180,
        nilaiPermintaan: KondisiPermintaan.pascaLebaran.nilai,
        tawaranMitraPerButir: 1600,
        totalTelur: 1260,
        biayaPakan: 2520000,
        batasHppAktif: true,
      );

      expect(hasil.hargaFuzzy, closeTo(1966.67, 1.0));
      expect(hasil.hargaRekomendasi, 2000); // batas HPP aktif -> tidak di bawah 2000
      expect(hasil.statusTawaran, StatusTawaran.diBawahBiayaPakan);
    });

    test('skenario Bulan biasa (HPP 1900, stok 180, permintaan 40)', () {
      final fuzzy = FuzzySugenoService.hitungHargaFuzzy(
        hppPerButir: 1900,
        stokPerHari: 180,
        nilaiPermintaan: KondisiPermintaan.bulanBiasa.nilai,
      );

      expect(fuzzy, closeTo(1900, 1.0));
    });

    test('skenario Menjelang puasa (HPP 2000, stok 120, permintaan 70)', () {
      final fuzzy = FuzzySugenoService.hitungHargaFuzzy(
        hppPerButir: 2000,
        stokPerHari: 120,
        nilaiPermintaan: KondisiPermintaan.menjelangPuasa.nilai,
      );

      expect(fuzzy, closeTo(2310, 2.0));
    });

    test('skenario Puasa sampai Lebaran (HPP 2000, stok 100, permintaan 90)', () {
      final fuzzy = FuzzySugenoService.hitungHargaFuzzy(
        hppPerButir: 2000,
        stokPerHari: 100,
        nilaiPermintaan: KondisiPermintaan.puasaSampaiLebaran.nilai,
      );

      expect(fuzzy, closeTo(2389, 2.0));
    });

    test('skenario ekstrem rendah dan ekstrem tinggi', () {
      final rendah = FuzzySugenoService.hitungHargaFuzzy(
        hppPerButir: 1400,
        stokPerHari: 270,
        nilaiPermintaan: 10,
      );
      final tinggi = FuzzySugenoService.hitungHargaFuzzy(
        hppPerButir: 2300,
        stokPerHari: 100,
        nilaiPermintaan: 100,
      );

      expect(rendah, closeTo(1500, 0.5));
      expect(tinggi, closeTo(2800, 0.5));
    });
  });
}