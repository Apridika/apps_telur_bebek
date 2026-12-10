import '../models/perhitungan_models.dart';

class HppCalculator {
  static RekapPeriode hitungPeriode({
    required List<CatatanHarian> catatan,
    double hargaKarung = 360000,
    double beratKarungKg = 50,
    double pakanDefaultKg = 50,
  }) {
    final int jumlahHari = catatan.length;

    if (jumlahHari == 0 || beratKarungKg <= 0) {
      return const RekapPeriode(
        jumlahHari: 0,
        totalTelur: 0,
        totalPakanKg: 0,
        biayaPakan: 0,
        hppPerButir: 0,
        stokPerHari: 0,
      );
    }

    int totalTelur = 0;
    double totalPakanKg = 0;

    for (final item in catatan) {
      totalTelur += item.telurBisaDijual;
      totalPakanKg += item.pakanKg ?? pakanDefaultKg;
    }

    final double hargaPerKg = hargaKarung / beratKarungKg;
    final double biayaPakan = totalPakanKg * hargaPerKg;
    final double hppPerButir = totalTelur > 0 ? biayaPakan / totalTelur : 0;
    final double stokPerHari = totalTelur / jumlahHari;

    return RekapPeriode(
      jumlahHari: jumlahHari,
      totalTelur: totalTelur,
      totalPakanKg: totalPakanKg,
      biayaPakan: biayaPakan,
      hppPerButir: hppPerButir,
      stokPerHari: stokPerHari,
    );
  }
}