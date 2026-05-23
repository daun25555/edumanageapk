import '../models/models.dart';
import 'database_helper.dart';

// ============================================
// Siswa Service
// ============================================
class SiswaService {
  static final _db = DatabaseHelper();

  static Future<List<Map<String, dynamic>>> getAll({String? kelas}) async {
    return await _db.getSiswaAll(kelas: kelas);
  }

  static Future<List<Map<String, dynamic>>> getRecent({int limit = 5}) async {
    return await _db.getSiswaRecent(limit: limit);
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertSiswa(data);
  }

  static Future<int> update(int id, Map<String, dynamic> data) async {
    return await _db.updateSiswa(id, data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteSiswa(id);
  }

  static Future<int> count() async {
    return await _db.countSiswa();
  }

  static Future<int> countKelas() async {
    return await _db.countDistinctKelas();
  }
}

// ============================================
// Guru Service
// ============================================
class GuruService {
  static final _db = DatabaseHelper();

  static Future<List<Map<String, dynamic>>> getAll() async {
    return await _db.getGuruAll();
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertGuru(data);
  }

  static Future<int> update(int id, Map<String, dynamic> data) async {
    return await _db.updateGuru(id, data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteGuru(id);
  }

  static Future<int> count() async {
    return await _db.countGuru();
  }

  static Future<int> countMapel() async {
    return await _db.countDistinctMapel();
  }
}

// ============================================
// Jadwal Service
// ============================================
class JadwalService {
  static final _db = DatabaseHelper();

  static Future<List<Map<String, dynamic>>> getAll({String? kelas, String? hari}) async {
    return await _db.getJadwal(kelas: kelas, hari: hari);
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertJadwal(data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteJadwal(id);
  }
}

// ============================================
// Nilai Service
// ============================================
class NilaiService {
  static final _db = DatabaseHelper();

  static Future<List<Map<String, dynamic>>> getAll({String? kelas, String? mapel, String? semester, String? nisn}) async {
    return await _db.getNilai(kelas: kelas, mapel: mapel, semester: semester, nisn: nisn);
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertNilai(data);
  }

  static Future<int> update(int id, Map<String, dynamic> data) async {
    return await _db.updateNilai(id, data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteNilai(id);
  }
}

// ============================================
// Absensi Service
// ============================================
class AbsensiService {
  static final _db = DatabaseHelper();

  static Future<List<Map<String, dynamic>>> getAll({String? kelas, String? tanggal, String? nisn, String? bulan}) async {
    return await _db.getAbsensi(kelas: kelas, tanggal: tanggal, nisn: nisn, bulan: bulan);
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertAbsensi(data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteAbsensi(id);
  }

  static Future<Map<String, int>> getSummary({String? tanggal, String? kelas}) async {
    return await _db.getAbsensiSummary(tanggal: tanggal, kelas: kelas);
  }
}

// ============================================
// Kalender Service
// ============================================
class KalenderService {
  static final _db = DatabaseHelper();

  static Future<List<KalenderEvent>> getAll() async {
    final results = await _db.getKalender();
    return results.map((e) => KalenderEvent.fromMap(e)).toList();
  }

  static Future<int> create(Map<String, dynamic> data) async {
    return await _db.insertKalender(data);
  }

  static Future<int> delete(int id) async {
    return await _db.deleteKalender(id);
  }
}

// ============================================
// Profil Sekolah Service
// ============================================
class ProfilService {
  static final _db = DatabaseHelper();

  static Future<ProfilSekolah?> get() async {
    final result = await _db.getProfilSekolah();
    if (result != null) return ProfilSekolah.fromMap(result);
    return null;
  }

  static Future<int> update(Map<String, dynamic> data) async {
    return await _db.updateProfilSekolah(data);
  }
}
