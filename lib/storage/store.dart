import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';
import '../services/hpp_calculator.dart';

class Store {
  static Database? _db;

  static Future<Database> get db async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'telur.db'),
        version: 1,
        onCreate: (d, _) async {
          await d.execute('CREATE TABLE harian('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, tanggal TEXT NOT NULL, '
              'telur_bisa_dijual INTEGER NOT NULL, pakan_kg REAL NOT NULL, '
              'selesai INTEGER NOT NULL DEFAULT 0)');
          await d.execute('CREATE TABLE pengambilan('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, tanggal TEXT, '
              'harga_karung REAL, berat_karung REAL, permintaan REAL, '
              'tawaran_rata REAL, jumlah_hari INTEGER, total_telur INTEGER, '
              'total_pakan REAL, hpp REAL, harga_fuzzy REAL, '
              'harga_rekomendasi REAL, status TEXT)');
        },
      );

  /// Catatan periode berjalan, terbaru di atas.
  static Future<List<Harian>> periode() async {
    final rows = await (await db)
        .query('harian', where: 'selesai = 0', orderBy: 'tanggal DESC');
    return rows.map(Harian.fromMap).toList();
  }

  /// Menyimpan catatan. [hapusId] dipakai saat edit menimpa tanggal lain.
  static Future<void> simpanHarian(Harian h, {int? id, int? hapusId}) async {
    await (await db).transaction((t) async {
      if (id == null) {
        await t.insert('harian', h.toMap());
      } else {
        await t.update('harian', h.toMap(), where: 'id = ?', whereArgs: [id]);
      }
      if (hapusId != null) {
        await t.delete('harian', where: 'id = ?', whereArgs: [hapusId]);
      }
    });
  }

  static Future<void> hapusHarian(int id) async =>
      (await db).delete('harian', where: 'id = ?', whereArgs: [id]);

  /// Simpan ke riwayat dan tutup periode dalam satu transaksi.
  static Future<void> simpanPengambilan(
      Hasil h, double hargaKarung, double beratKarung, double permintaan) async {
    await (await db).transaction((t) async {
      await t.insert('pengambilan', {
        'tanggal': DateTime.now().toIso8601String().substring(0, 10),
        'harga_karung': hargaKarung,
        'berat_karung': beratKarung,
        'permintaan': permintaan,
        'tawaran_rata': h.tawaran,
        'jumlah_hari': h.jumlahHari,
        'total_telur': h.totalTelur,
        'total_pakan': h.totalPakan,
        'hpp': h.hpp,
        'harga_fuzzy': h.fuzzy,
        'harga_rekomendasi': h.saran,
        'status': h.status,
      });
      await t.update('harian', {'selesai': 1}, where: 'selesai = 0');
    });
  }

  static Future<List<Map<String, Object?>>> riwayat() async =>
      (await db).query('pengambilan', orderBy: 'id DESC');

  static Future<Pengaturan> pengaturan() async {
    final p = await SharedPreferences.getInstance();
    return Pengaturan(
      pakanDefault: p.getDouble('pakanDefault') ?? 50,
      hargaKarung: p.getDouble('hargaKarung') ?? 360000,
      batasHpp: p.getBool('batasHpp') ?? true,
    );
  }

  static Future<void> simpanPengaturan(Pengaturan s) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('pakanDefault', s.pakanDefault);
    await p.setDouble('hargaKarung', s.hargaKarung);
    await p.setBool('batasHpp', s.batasHpp);
  }
}
