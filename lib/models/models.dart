class Harian {
  final int? id;
  final DateTime tanggal;
  final int telur;
  final double pakan;
  Harian({this.id, required this.tanggal, required this.telur, required this.pakan});

  Map<String, Object?> toMap() => {
        'tanggal': tanggal.toIso8601String().substring(0, 10),
        'telur_bisa_dijual': telur,
        'pakan_kg': pakan,
      };

  factory Harian.fromMap(Map<String, Object?> m) => Harian(
        id: m['id'] as int,
        tanggal: DateTime.parse(m['tanggal'] as String),
        telur: m['telur_bisa_dijual'] as int,
        pakan: (m['pakan_kg'] as num).toDouble(),
      );
}

class Pengaturan {
  final double pakanDefault, hargaKarung, beratKarung;
  final bool batasHpp;
  const Pengaturan({
    this.pakanDefault = 50,
    this.hargaKarung = 360000,
    this.beratKarung = 50,
    this.batasHpp = true,
  });
}
