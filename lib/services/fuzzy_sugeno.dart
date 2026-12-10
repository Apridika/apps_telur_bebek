import 'dart:math';

enum KondisiPermintaan {
  pascaLebaran(20),
  bulanBiasa(40),
  menjelangPuasa(70),
  puasaSampaiLebaran(90);

  final double nilai;
  const KondisiPermintaan(this.nilai);
}

enum StatusTawaran {
  diBawahBiayaPakan,
  impas,
  diAtasBiayaPakan,
}

class HasilRekomendasi {
  final double hargaFuzzy;
  final double hargaMinimal;
  final double hargaRekomendasi;
  final StatusTawaran statusTawaran;
  final double saranKenaikanPersen; // contoh: 0.243 artinya 24,3%
  final double estimasiPendapatanTawaran;
  final double estimasiPendapatanRekomendasi;
  final double selisihBiayaPakanTawaran;
  final double selisihBiayaPakanRekomendasi;

  const HasilRekomendasi({
    required this.hargaFuzzy,
    required this.hargaMinimal,
    required this.hargaRekomendasi,
    required this.statusTawaran,
    required this.saranKenaikanPersen,
    required this.estimasiPendapatanTawaran,
    required this.estimasiPendapatanRekomendasi,
    required this.selisihBiayaPakanTawaran,
    required this.selisihBiayaPakanRekomendasi,
  });
}

class _AturanSugeno {
  final int idxHpp; // 0: rendah, 1: sedang, 2: tinggi
  final int idxStok; // 0: banyak, 1: sedang, 2: sedikit
  final int idxPermintaan; // 0: rendah, 1: sedang, 2: tinggi
  final double z; // nilai output konstanta Sugeno

  const _AturanSugeno({
    required this.idxHpp,
    required this.idxStok,
    required this.idxPermintaan,
    required this.z,
  });
}

class FuzzySugenoService {
  static const Map<int, double> _konstantaOutput = {
    0: 1500, // Rendah
    1: 1900, // Sedang
    2: 2300, // Tinggi
    3: 2800, // Sangat tinggi
  };

  // Fungsi keanggotaan bahu kiri: penuh (1.0) sampai `penuhSampai`, turun ke 0.0 di `nolDi`
  static double bahuKiri(double x, double penuhSampai, double nolDi) {
    if (x <= penuhSampai) return 1.0;
    if (x >= nolDi) return 0.0;
    return (nolDi - x) / (nolDi - penuhSampai);
  }

  // Fungsi keanggotaan segitiga: 0.0 di `a`, puncak 1.0 di `b`, 0.0 di `c`
  static double segitiga(double x, double a, double b, double c) {
    if (x <= a || x >= c) return 0.0;
    if (x == b) return 1.0;
    if (x < b) return (x - a) / (b - a);
    return (c - x) / (c - b);
  }

  // Fungsi keanggotaan bahu kanan: 0.0 sampai `nolDi`, naik ke penuh (1.0) mulai `penuhMulai`
  static double bahuKanan(double x, double nolDi, double penuhMulai) {
    if (x <= nolDi) return 0.0;
    if (x >= penuhMulai) return 1.0;
    return (x - nolDi) / (penuhMulai - nolDi);
  }

  static List<double> fuzzifikasiHpp(double hpp) {
    return [
      bahuKiri(hpp, 1500, 1900), // 0: Rendah
      segitiga(hpp, 1500, 1900, 2300), // 1: Sedang
      bahuKanan(hpp, 1900, 2300), // 2: Tinggi
    ];
  }

  // Urutan indeks stok: [0: Banyak, 1: Sedang, 2: Sedikit]
  static List<double> fuzzifikasiStokPerHari(double stokPerHari) {
    return [
      bahuKanan(stokPerHari, 180, 260), // 0: Banyak
      segitiga(stokPerHari, 100, 180, 260), // 1: Sedang
      bahuKiri(stokPerHari, 100, 180), // 2: Sedikit
    ];
  }

  static List<double> fuzzifikasiPermintaan(double permintaan) {
    return [
      bahuKiri(permintaan, 0, 50), // 0: Rendah
      segitiga(permintaan, 0, 50, 100), // 1: Sedang
      bahuKanan(permintaan, 50, 100), // 2: Tinggi
    ];
  }

  static int _skorKeIndexOutput(int skor) {
    if (skor <= 1) return 0; // Rendah -> 1.500
    if (skor <= 3) return 1; // Sedang -> 1.900
    if (skor <= 5) return 2; // Tinggi -> 2.300
    return 3; // Sangat tinggi (6) -> 2.800
  }

  static final List<_AturanSugeno> _daftarAturan = _buat27Aturan();

  static List<_AturanSugeno> _buat27Aturan() {
    final aturan = <_AturanSugeno>[];
    for (int h = 0; h < 3; h++) {
      for (int s = 0; s < 3; s++) {
        for (int p = 0; p < 3; p++) {
          // h: 0=rendah, 1=sedang, 2=tinggi
          // s: 0=banyak, 1=sedang, 2=sedikit
          // p: 0=rendah, 1=sedang, 2=tinggi
          final int skor = h + s + p;
          final int idxOutput = _skorKeIndexOutput(skor);
          aturan.add(
            _AturanSugeno(
              idxHpp: h,
              idxStok: s,
              idxPermintaan: p,
              z: _konstantaOutput[idxOutput]!,
            ),
          );
        }
      }
    }
    return aturan;
  }

  static double hitungHargaFuzzy({
    required double hppPerButir,
    required double stokPerHari,
    required double nilaiPermintaan,
  }) {
    final muHpp = fuzzifikasiHpp(hppPerButir);
    final muStok = fuzzifikasiStokPerHari(stokPerHari);
    final muPermintaan = fuzzifikasiPermintaan(nilaiPermintaan);

    double pembilang = 0; // jumlah (alpha * z)
    double penyebut = 0; // jumlah alpha

    for (final rule in _daftarAturan) {
      final double alpha = min(
        muHpp[rule.idxHpp],
        min(muStok[rule.idxStok], muPermintaan[rule.idxPermintaan]),
      );

      if (alpha > 0) {
        pembilang += alpha * rule.z;
        penyebut += alpha;
      }
    }

    if (penyebut == 0) return 0;
    return pembilang / penyebut;
  }

  static HasilRekomendasi hitungRekomendasi({
    required double hppPerButir,
    required double stokPerHari,
    required double nilaiPermintaan,
    required double tawaranMitraPerButir,
    required int totalTelur,
    required double biayaPakan,
    bool batasHppAktif = true,
  }) {
    final double hargaFuzzy = hitungHargaFuzzy(
      hppPerButir: hppPerButir,
      stokPerHari: stokPerHari,
      nilaiPermintaan: nilaiPermintaan,
    );

    final double hargaMinimal = hppPerButir;
    final double hargaRekomendasi = batasHppAktif
        ? max(hargaFuzzy, hargaMinimal)
        : hargaFuzzy;

    StatusTawaran status;
    if (tawaranMitraPerButir < hppPerButir - 0.0001) {
      status = StatusTawaran.diBawahBiayaPakan;
    } else if ((tawaranMitraPerButir - hppPerButir).abs() <= 0.0001) {
      status = StatusTawaran.impas;
    } else {
      status = StatusTawaran.diAtasBiayaPakan;
    }

    final double saranKenaikanPersen = tawaranMitraPerButir > 0
        ? (hargaRekomendasi / tawaranMitraPerButir) - 1
        : 0;

    final double estimasiPendapatanTawaran = totalTelur * tawaranMitraPerButir;
    final double estimasiPendapatanRekomendasi = totalTelur * hargaRekomendasi;

    return HasilRekomendasi(
      hargaFuzzy: hargaFuzzy,
      hargaMinimal: hargaMinimal,
      hargaRekomendasi: hargaRekomendasi,
      statusTawaran: status,
      saranKenaikanPersen: saranKenaikanPersen,
      estimasiPendapatanTawaran: estimasiPendapatanTawaran,
      estimasiPendapatanRekomendasi: estimasiPendapatanRekomendasi,
      selisihBiayaPakanTawaran: estimasiPendapatanTawaran - biayaPakan,
      selisihBiayaPakanRekomendasi: estimasiPendapatanRekomendasi - biayaPakan,
    );
  }
}