class CatatanHarian {
  final int? id;
  final DateTime tanggal;
  final int telurBisaDijual;
  final double? pakanKg; // null berarti kosong -> pakai default saat rekap

  const CatatanHarian({
    this.id,
    required this.tanggal,
    required this.telurBisaDijual,
    this.pakanKg,
  });
}

class RekapPeriode {
  final int jumlahHari;
  final int totalTelur;
  final double totalPakanKg;
  final double biayaPakan;
  final double hppPerButir;
  final double stokPerHari;

  const RekapPeriode({
    required this.jumlahHari,
    required this.totalTelur,
    required this.totalPakanKg,
    required this.biayaPakan,
    required this.hppPerButir,
    required this.stokPerHari,
  });
}