import 'package:flutter_test/flutter_test.dart';
import 'package:apps_telur_bebek/models/perhitungan_models.dart';
import 'package:apps_telur_bebek/services/hpp_calculator.dart';

void main() {
  group('HppCalculator.hitungPeriode', () {
    test('menghitung contoh 7 hari sesuai dokumen rancangan', () {
      // Total telur = 1.260 butir, total pakan = 348 kg dalam 7 hari
      final catatan = [
        CatatanHarian(tanggal: DateTime(2026, 11, 1), telurBisaDijual: 180, pakanKg: 50),
        CatatanHarian(tanggal: DateTime(2026, 11, 2), telurBisaDijual: 180, pakanKg: 50),
        CatatanHarian(tanggal: DateTime(2026, 11, 3), telurBisaDijual: 180, pakanKg: 50),
        CatatanHarian(tanggal: DateTime(2026, 11, 4), telurBisaDijual: 180, pakanKg: 50),
        CatatanHarian(tanggal: DateTime(2026, 11, 5), telurBisaDijual: 180, pakanKg: 48),
        CatatanHarian(tanggal: DateTime(2026, 11, 6), telurBisaDijual: 180, pakanKg: 50),
        CatatanHarian(tanggal: DateTime(2026, 11, 7), telurBisaDijual: 180, pakanKg: 50),
      ];

      final hasil = HppCalculator.hitungPeriode(
        catatan: catatan,
        hargaKarung: 360000,
        beratKarungKg: 50,
      );

      expect(hasil.jumlahHari, 7);
      expect(hasil.totalTelur, 1260);
      expect(hasil.totalPakanKg, 348);
      expect(hasil.biayaPakan, 2505600);
      expect(hasil.stokPerHari, 180);
      // 2.505.600 / 1.260 = 1988.5714... -> sekitar Rp1.989
      expect(hasil.hppPerButir, closeTo(1988.57, 0.01));
    });

    test('memakai pakan default 50 kg jika pakanKg bernilai null', () {
      final catatan = [
        CatatanHarian(tanggal: DateTime(2026, 11, 1), telurBisaDijual: 180, pakanKg: null),
        CatatanHarian(tanggal: DateTime(2026, 11, 2), telurBisaDijual: 180),
      ];

      final hasil = HppCalculator.hitungPeriode(catatan: catatan);

      expect(hasil.totalPakanKg, 100);
      expect(hasil.biayaPakan, 720000);
    });

    test('aman dari pembagian dengan nol saat catatan kosong', () {
      final hasil = HppCalculator.hitungPeriode(catatan: []);

      expect(hasil.jumlahHari, 0);
      expect(hasil.totalTelur, 0);
      expect(hasil.totalPakanKg, 0);
      expect(hasil.biayaPakan, 0);
      expect(hasil.hppPerButir, 0);
      expect(hasil.stokPerHari, 0);
    });
  });
}