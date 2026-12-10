import 'dart:math';
import 'fuzzy_sugeno.dart';

const permintaanPilihan = <String, double>{
  'Pasca Lebaran': 20,
  'Bulan biasa': 40,
  'Menjelang puasa': 70,
  'Puasa sampai Lebaran': 90,
};

class Hasil {
  final int jumlahHari, totalTelur;
  final double totalPakan, biayaPakan, hpp, fuzzy, saran, tawaran;
  Hasil({
    required this.jumlahHari,
    required this.totalTelur,
    required this.totalPakan,
    required this.biayaPakan,
    required this.hpp,
    required this.fuzzy,
    required this.saran,
    required this.tawaran,
  });

  String get status => statusTawaran(tawaran, hpp);
  double get kenaikanPersen => (saran / tawaran - 1) * 100;
  double get pendapatanTawaran => totalTelur * tawaran;
  double get pendapatanSaran => totalTelur * saran;
}

/// Dibandingkan dalam rupiah bulat, sama seperti yang tampil di layar.
String statusTawaran(double tawaran, double hpp) {
  final selisih = tawaran.round() - hpp.round();
  if (selisih < 0) return 'Di bawah biaya pakan';
  if (selisih == 0) return 'Impas';
  return 'Di atas biaya pakan';
}

Hasil hitungHarga({
  required int jumlahHari,
  required int totalTelur,
  required double totalPakan,
  required double hargaKarung,
  required double beratKarung,
  required double permintaan,
  required double tawaran,
  required bool batasHpp,
}) {
  if (jumlahHari <= 0 || totalTelur <= 0) {
    throw ArgumentError('Belum ada catatan harian. Total telur masih 0.');
  }
  if (hargaKarung <= 0 || beratKarung <= 0 || tawaran <= 0) {
    throw ArgumentError('Harga pakan dan tawaran mitra harus lebih dari 0.');
  }
  final biaya = totalPakan * (hargaKarung / beratKarung);
  final hpp = biaya / totalTelur;
  final fuzzy = FuzzySugeno.hitung(hpp, totalTelur / jumlahHari, permintaan);
  return Hasil(
    jumlahHari: jumlahHari,
    totalTelur: totalTelur,
    totalPakan: totalPakan,
    biayaPakan: biaya,
    hpp: hpp,
    fuzzy: fuzzy,
    saran: batasHpp ? max(fuzzy, hpp) : fuzzy,
    tawaran: tawaran,
  );
}
