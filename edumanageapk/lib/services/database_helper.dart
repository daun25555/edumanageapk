import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<dynamic> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'edumanage.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('admin','guru','siswa')),
        nama TEXT NOT NULL,
        email TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime'))
      )
    ''');

    // Siswa table
    await db.execute('''
      CREATE TABLE siswa (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nisn TEXT UNIQUE,
        nis TEXT,
        nama TEXT NOT NULL,
        nama_panggilan TEXT,
        jk TEXT CHECK(jk IN ('Laki-laki','Perempuan')),
        tempat_lahir TEXT,
        tgl_lahir TEXT,
        agama TEXT,
        kelas TEXT,
        tahun_masuk TEXT,
        hp TEXT,
        email TEXT,
        alamat TEXT,
        nama_ayah TEXT,
        nama_ibu TEXT,
        pekerjaan_ortu TEXT,
        hp_ortu TEXT,
        status TEXT DEFAULT 'Aktif' CHECK(status IN ('Aktif','Tidak Aktif','Alumni','Pindah Sekolah')),
        created_at TEXT DEFAULT (datetime('now','localtime'))
      )
    ''');

    // Guru table
    await db.execute('''
      CREATE TABLE guru (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nip TEXT UNIQUE,
        nuptk TEXT,
        nama TEXT NOT NULL,
        jk TEXT CHECK(jk IN ('Laki-laki','Perempuan')),
        tempat_lahir TEXT,
        tgl_lahir TEXT,
        agama TEXT,
        pendidikan TEXT,
        mapel TEXT,
        jabatan TEXT,
        status_kepegawaian TEXT,
        tmt TEXT,
        hp TEXT,
        email TEXT,
        alamat TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime'))
      )
    ''');

    // Jadwal table
    await db.execute('''
      CREATE TABLE jadwal (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kelas TEXT NOT NULL,
        hari TEXT NOT NULL CHECK(hari IN ('Senin','Selasa','Rabu','Kamis','Jumat')),
        jam_mulai TEXT NOT NULL,
        jam_selesai TEXT NOT NULL,
        mapel TEXT NOT NULL,
        guru_id INTEGER,
        nama_guru TEXT,
        ruang TEXT,
        semester TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime')),
        FOREIGN KEY (guru_id) REFERENCES guru(id) ON DELETE SET NULL
      )
    ''');

    // Nilai table
    await db.execute('''
      CREATE TABLE nilai (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        siswa_id INTEGER,
        nisn TEXT,
        nama_siswa TEXT,
        kelas TEXT,
        mapel TEXT,
        jenis TEXT,
        semester TEXT,
        nilai REAL,
        tgl_penilaian TEXT,
        catatan TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime')),
        FOREIGN KEY (siswa_id) REFERENCES siswa(id) ON DELETE SET NULL
      )
    ''');

    // Absensi table
    await db.execute('''
      CREATE TABLE absensi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        siswa_id INTEGER,
        nisn TEXT,
        nama_siswa TEXT,
        kelas TEXT,
        tanggal TEXT NOT NULL,
        status TEXT NOT NULL CHECK(status IN ('Hadir','Sakit','Izin','Alfa')),
        jam TEXT,
        keterangan TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime')),
        FOREIGN KEY (siswa_id) REFERENCES siswa(id) ON DELETE SET NULL
      )
    ''');

    // Kalender table
    await db.execute('''
      CREATE TABLE kalender (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        kegiatan TEXT NOT NULL,
        keterangan TEXT,
        created_at TEXT DEFAULT (datetime('now','localtime'))
      )
    ''');

    // Profil Sekolah table
    await db.execute('''
      CREATE TABLE profil_sekolah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_sekolah TEXT NOT NULL DEFAULT 'SMK Telkom',
        npsn TEXT DEFAULT '12345678',
        jenis_sekolah TEXT DEFAULT 'SMK',
        akreditasi TEXT DEFAULT 'A (Unggul)',
        tahun_berdiri TEXT DEFAULT '1990',
        kurikulum TEXT DEFAULT 'Merdeka Belajar',
        alamat TEXT,
        telepon TEXT DEFAULT '',
        fax TEXT DEFAULT '',
        email TEXT DEFAULT '',
        website TEXT DEFAULT '',
        jam_operasional TEXT DEFAULT 'Senin–Jumat, 07.00–15.00',
        visi TEXT,
        misi TEXT,
        updated_at TEXT DEFAULT (datetime('now','localtime'))
      )
    ''');

    // Seed initial data
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Users
    await db.insert('users', {
      'username': 'admin',
      'password': hashPassword('admin123'),
      'role': 'admin',
      'nama': 'Administrator',
    });
    await db.insert('users', {
      'username': 'guru01',
      'password': hashPassword('admin123'),
      'role': 'guru',
      'nama': 'Guru Demo',
    });
    await db.insert('users', {
      'username': 'siswa01',
      'password': hashPassword('admin123'),
      'role': 'siswa',
      'nama': 'Siswa Demo',
    });

    // Kalender
    final kalenderData = [
      {'tanggal': '2025-04-19', 'kegiatan': "Isra Mi'raj Nabi Muhammad SAW", 'keterangan': 'Libur Nasional'},
      {'tanggal': '2025-05-01', 'kegiatan': 'Hari Buruh Internasional', 'keterangan': 'Libur Nasional'},
      {'tanggal': '2025-05-29', 'kegiatan': 'Kenaikan Yesus Kristus', 'keterangan': 'Libur Nasional'},
      {'tanggal': '2025-06-01', 'kegiatan': 'Hari Lahir Pancasila', 'keterangan': 'Libur Nasional'},
    ];
    for (final k in kalenderData) {
      await db.insert('kalender', k);
    }

    // Profil Sekolah
    await db.insert('profil_sekolah', {
      'nama_sekolah': 'SMK Telkom',
      'npsn': '12345678',
      'jenis_sekolah': 'SMK',
      'akreditasi': 'A (Unggul)',
      'tahun_berdiri': '1990',
      'kurikulum': 'Merdeka Belajar',
      'alamat': 'Jl. Pendidikan No. 1, Kel. Maju, Kec. Jaya, Kota Contoh',
      'telepon': '(021) 1234-5678',
      'fax': '(021) 1234-5679',
      'email': 'info@smkn-contoh.sch.id',
      'website': 'www.smkn-contoh.sch.id',
      'jam_operasional': 'Senin–Jumat, 07.00–15.00',
      'visi': 'Menjadi sekolah kejuruan terdepan yang menghasilkan lulusan berkarakter, kompeten, berdaya saing global, dan berwawasan teknologi pada tahun 2030.',
      'misi': 'Menyelenggarakan pendidikan berkualitas berbasis kompetensi kejuruan.\nMengembangkan karakter siswa yang beriman, berakhlak mulia, dan berdisiplin.\nMembangun kemitraan dengan dunia usaha dan industri.\nMendorong inovasi pembelajaran berbasis teknologi digital.\nMewujudkan lingkungan belajar yang aman, nyaman, dan kondusif.',
    });
  }

  // ============================================
  // WEB IN-MEMORY FALLBACK DATABASE
  // ============================================
  static final List<Map<String, dynamic>> _webUsers = [
    {
      'id': 1,
      'username': 'admin',
      'password': hashPassword('admin123'),
      'role': 'admin',
      'nama': 'Administrator',
    },
    {
      'id': 2,
      'username': 'guru01',
      'password': hashPassword('admin123'),
      'role': 'guru',
      'nama': 'Guru Demo',
    },
    {
      'id': 3,
      'username': 'siswa01',
      'password': hashPassword('admin123'),
      'role': 'siswa',
      'nama': 'Siswa Demo',
    }
  ];

  static final List<Map<String, dynamic>> _webGuru = [
    {
      'id': 1,
      'nip': '198001012005011001',
      'nuptk': '1234567890123456',
      'nama': 'Ahmad Fauzi, S.Pd.',
      'jk': 'Laki-laki',
      'tempat_lahir': 'Jakarta',
      'tgl_lahir': '1980-01-01',
      'agama': 'Islam',
      'pendidikan': 'S1 Pendidikan Informatika',
      'mapel': 'PPLG',
      'jabatan': 'Kepala Program Keahlian',
      'status_kepegawaian': 'PNS',
      'tmt': '2005-01-01',
      'hp': '081234567890',
      'email': 'ahmad.fauzi@school.sch.id',
      'alamat': 'Jl. Kenanga No. 5, Jakarta',
      'created_at': '2025-01-01T08:00:00Z',
    },
    {
      'id': 2,
      'nip': '198505122010012002',
      'nuptk': '2345678901234567',
      'nama': 'Siti Aminah, M.Kom.',
      'jk': 'Perempuan',
      'tempat_lahir': 'Bandung',
      'tgl_lahir': '1985-05-12',
      'agama': 'Islam',
      'pendidikan': 'S2 Ilmu Komputer',
      'mapel': 'PPLG',
      'jabatan': 'Guru Mapel',
      'status_kepegawaian': 'GTT',
      'tmt': '2010-01-01',
      'hp': '082345678901',
      'email': 'siti.aminah@school.sch.id',
      'alamat': 'Jl. Mawar No. 12, Bandung',
      'created_at': '2025-01-01T08:00:00Z',
    }
  ];

  static final List<Map<String, dynamic>> _webSiswa = [
    {
      'id': 1,
      'nisn': '0061234567',
      'nis': '12345',
      'nama': 'Budi Santoso',
      'nama_panggilan': 'Budi',
      'jk': 'Laki-laki',
      'tempat_lahir': 'Jakarta',
      'tgl_lahir': '2006-03-15',
      'agama': 'Islam',
      'kelas': 'XI PPLG 1',
      'tahun_masuk': '2024',
      'hp': '085678901234',
      'email': 'budi.santoso@student.sch.id',
      'alamat': 'Jl. Melati No. 8, Jakarta',
      'nama_ayah': 'Heri Santoso',
      'nama_ibu': 'Susi Susanti',
      'pekerjaan_ortu': 'Wiraswasta',
      'hp_ortu': '085678901235',
      'status': 'Aktif',
      'created_at': '2025-01-01T08:00:00Z',
    },
    {
      'id': 2,
      'nisn': '0077654321',
      'nis': '12346',
      'nama': 'Dewi Lestari',
      'nama_panggilan': 'Dewi',
      'jk': 'Perempuan',
      'tempat_lahir': 'Surabaya',
      'tgl_lahir': '2007-08-20',
      'agama': 'Islam',
      'kelas': 'X PPLG 1',
      'tahun_masuk': '2025',
      'hp': '087890123456',
      'email': 'dewi.lestari@student.sch.id',
      'alamat': 'Jl. Dahlia No. 15, Surabaya',
      'nama_ayah': 'Joko Lestari',
      'nama_ibu': 'Sri Wahyuni',
      'pekerjaan_ortu': 'PNS',
      'hp_ortu': '087890123457',
      'status': 'Aktif',
      'created_at': '2025-01-01T08:00:00Z',
    }
  ];

  static final List<Map<String, dynamic>> _webJadwal = [
    {
      'id': 1,
      'kelas': 'XI PPLG 1',
      'hari': 'Senin',
      'jam_mulai': '08:00',
      'jam_selesai': '10:00',
      'mapel': 'PPLG',
      'nama_guru': 'Ahmad Fauzi, S.Pd.',
      'ruang': 'Lab RPL 1',
      'semester': 'Ganjil',
      'created_at': '2025-01-01T08:00:00Z',
    },
    {
      'id': 2,
      'kelas': 'XI PPLG 1',
      'hari': 'Selasa',
      'jam_mulai': '10:00',
      'jam_selesai': '12:00',
      'mapel': 'Bahasa Inggris',
      'nama_guru': 'Siti Aminah, M.Kom.',
      'ruang': 'R. Teori 2',
      'semester': 'Ganjil',
      'created_at': '2025-01-01T08:00:00Z',
    }
  ];

  static final List<Map<String, dynamic>> _webNilai = [
    {
      'id': 1,
      'siswa_id': 1,
      'nisn': '0061234567',
      'nama_siswa': 'Budi Santoso',
      'kelas': 'XI PPLG 1',
      'mapel': 'PPLG',
      'jenis': 'Tugas',
      'semester': 'Ganjil',
      'nilai': 85.0,
      'tgl_penilaian': '2025-05-10',
      'catatan': 'Bagus, terus tingkatkan!',
      'created_at': '2025-05-10T10:00:00Z',
    },
    {
      'id': 2,
      'siswa_id': 1,
      'nisn': '0061234567',
      'nama_siswa': 'Budi Santoso',
      'kelas': 'XI PPLG 1',
      'mapel': 'PPLG',
      'jenis': 'UTS',
      'semester': 'Ganjil',
      'nilai': 90.0,
      'tgl_penilaian': '2025-05-15',
      'catatan': 'Sangat memuaskan.',
      'created_at': '2025-05-15T10:00:00Z',
    }
  ];

  static final List<Map<String, dynamic>> _webAbsensi = [
    {
      'id': 1,
      'siswa_id': 1,
      'nisn': '0061234567',
      'nama_siswa': 'Budi Santoso',
      'kelas': 'XI PPLG 1',
      'tanggal': '2025-05-20',
      'status': 'Hadir',
      'jam': '07:00',
      'keterangan': 'Tepat waktu',
      'created_at': '2025-05-20T07:00:00Z',
    },
    {
      'id': 2,
      'siswa_id': 2,
      'nisn': '0077654321',
      'nama_siswa': 'Dewi Lestari',
      'kelas': 'X PPLG 1',
      'tanggal': '2025-05-20',
      'status': 'Hadir',
      'jam': '07:05',
      'keterangan': 'Tepat waktu',
      'created_at': '2025-05-20T07:05:00Z',
    }
  ];
  
  static final List<Map<String, dynamic>> _webKalender = [
    {'id': 1, 'tanggal': '2025-04-19', 'kegiatan': "Isra Mi'raj Nabi Muhammad SAW", 'keterangan': 'Libur Nasional'},
    {'id': 2, 'tanggal': '2025-05-01', 'kegiatan': 'Hari Buruh Internasional', 'keterangan': 'Libur Nasional'},
    {'id': 3, 'tanggal': '2025-05-29', 'kegiatan': 'Kenaikan Yesus Kristus', 'keterangan': 'Libur Nasional'},
    {'id': 4, 'tanggal': '2025-06-01', 'kegiatan': 'Hari Lahir Pancasila', 'keterangan': 'Libur Nasional'},
  ];

  static final Map<String, dynamic> _webProfilSekolah = {
    'id': 1,
    'nama_sekolah': 'SMK Telkom',
    'npsn': '12345678',
    'jenis_sekolah': 'SMK',
    'akreditasi': 'A (Unggul)',
    'tahun_berdiri': '1990',
    'kurikulum': 'Merdeka Belajar',
    'alamat': 'Jl. Pendidikan No. 1, Kel. Maju, Kec. Jaya, Kota Contoh',
    'telepon': '(021) 1234-5678',
    'fax': '(021) 1234-5679',
    'email': 'info@smkn-contoh.sch.id',
    'website': 'www.smkn-contoh.sch.id',
    'jam_operasional': 'Senin–Jumat, 07.00–15.00',
    'visi': 'Menjadi sekolah kejuruan terdepan yang menghasilkan lulusan berkarakter, kompeten, berdaya saing global, dan berwawasan teknologi pada tahun 2030.',
    'misi': 'Menyelenggarakan pendidikan berkualitas berbasis kompetensi kejuruan.\nMengembangkan karakter siswa yang beriman, berakhlak mulia, dan berdisiplin.\nMembangun kemitraan dengan dunia usaha dan industri.\nMendorong inovasi pembelajaran berbasis teknologi digital.\nMewujudkan lingkungan belajar yang aman, nyaman, dan kondusif.',
  };

  int _nextId(List<Map<String, dynamic>> list) {
    if (list.isEmpty) return 1;
    int maxId = 0;
    for (final item in list) {
      final id = item['id'] as int?;
      if (id != null && id > maxId) {
        maxId = id;
      }
    }
    return maxId + 1;
  }

  // ============================================
  // USER Operations
  // ============================================
  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    if (kIsWeb) {
      final hashedPassword = hashPassword(password);
      for (final u in _webUsers) {
        if (u['username'] == username && u['password'] == hashedPassword) {
          return u;
        }
      }
      return null;
    }
    final db = await database;
    final hashedPassword = hashPassword(password);
    final results = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashedPassword],
    );
    if (results.isNotEmpty) return results.first;
    return null;
  }

  Future<bool> usernameExists(String username) async {
    if (kIsWeb) {
      return _webUsers.any((u) => u['username'] == username);
    }
    final db = await database;
    final results = await db.query('users', where: 'username = ?', whereArgs: [username]);
    return results.isNotEmpty;
  }

  Future<int> registerUser(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webUsers);
      newData['password'] = hashPassword(newData['password']);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webUsers.add(newData);
      return newData['id'];
    }
    final db = await database;
    data['password'] = hashPassword(data['password']);
    return await db.insert('users', data);
  }

  // ============================================
  // SISWA Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getSiswaAll({String? kelas}) async {
    if (kIsWeb) {
      List<Map<String, dynamic>> result = _webSiswa;
      if (kelas != null && kelas.isNotEmpty) {
        result = _webSiswa.where((s) => s['kelas'] == kelas).toList();
      }
      final sorted = List<Map<String, dynamic>>.from(result);
      sorted.sort((a, b) => (a['nama'] ?? '').toString().compareTo((b['nama'] ?? '').toString()));
      return sorted;
    }
    final db = await database;
    if (kelas != null && kelas.isNotEmpty) {
      return await db.query('siswa', where: 'kelas = ?', whereArgs: [kelas], orderBy: 'nama ASC');
    }
    return await db.query('siswa', orderBy: 'nama ASC');
  }

  Future<List<Map<String, dynamic>>> getSiswaRecent({int limit = 5}) async {
    if (kIsWeb) {
      final sorted = List<Map<String, dynamic>>.from(_webSiswa);
      sorted.sort((a, b) => (b['created_at'] ?? '').toString().compareTo((a['created_at'] ?? '').toString()));
      return sorted.take(limit).toList();
    }
    final db = await database;
    return await db.query('siswa', orderBy: 'created_at DESC', limit: limit);
  }

  Future<int> insertSiswa(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webSiswa);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webSiswa.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('siswa', data);
  }

  Future<int> updateSiswa(int id, Map<String, dynamic> data) async {
    if (kIsWeb) {
      final idx = _webSiswa.indexWhere((s) => s['id'] == id);
      if (idx != -1) {
        final Map<String, dynamic> updated = Map.from(_webSiswa[idx]);
        data.forEach((key, val) => updated[key] = val);
        _webSiswa[idx] = updated;
        return 1;
      }
      return 0;
    }
    final db = await database;
    return await db.update('siswa', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSiswa(int id) async {
    if (kIsWeb) {
      final initialLength = _webSiswa.length;
      _webSiswa.removeWhere((s) => s['id'] == id);
      return initialLength - _webSiswa.length;
    }
    final db = await database;
    return await db.delete('siswa', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countSiswa() async {
    if (kIsWeb) {
      return _webSiswa.length;
    }
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM siswa');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countDistinctKelas() async {
    if (kIsWeb) {
      final classes = _webSiswa.map((s) => s['kelas']).where((k) => k != null && k.toString().isNotEmpty).toSet();
      return classes.length;
    }
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(DISTINCT kelas) as total FROM siswa');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================
  // GURU Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getGuruAll() async {
    if (kIsWeb) {
      final sorted = List<Map<String, dynamic>>.from(_webGuru);
      sorted.sort((a, b) => (a['nama'] ?? '').toString().compareTo((b['nama'] ?? '').toString()));
      return sorted;
    }
    final db = await database;
    return await db.query('guru', orderBy: 'nama ASC');
  }

  Future<int> insertGuru(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webGuru);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webGuru.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('guru', data);
  }

  Future<int> updateGuru(int id, Map<String, dynamic> data) async {
    if (kIsWeb) {
      final idx = _webGuru.indexWhere((g) => g['id'] == id);
      if (idx != -1) {
        final Map<String, dynamic> updated = Map.from(_webGuru[idx]);
        data.forEach((key, val) => updated[key] = val);
        _webGuru[idx] = updated;
        return 1;
      }
      return 0;
    }
    final db = await database;
    return await db.update('guru', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGuru(int id) async {
    if (kIsWeb) {
      final initialLength = _webGuru.length;
      _webGuru.removeWhere((g) => g['id'] == id);
      return initialLength - _webGuru.length;
    }
    final db = await database;
    return await db.delete('guru', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countGuru() async {
    if (kIsWeb) {
      return _webGuru.length;
    }
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as total FROM guru');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countDistinctMapel() async {
    if (kIsWeb) {
      final mapels = _webGuru.map((g) => g['mapel']).where((m) => m != null && m.toString().isNotEmpty).toSet();
      return mapels.length;
    }
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(DISTINCT mapel) as total FROM guru');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============================================
  // JADWAL Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getJadwal({String? kelas, String? hari}) async {
    if (kIsWeb) {
      Iterable<Map<String, dynamic>> res = _webJadwal;
      if (kelas != null && kelas.isNotEmpty) {
        res = res.where((j) => j['kelas'] == kelas);
      }
      if (hari != null && hari.isNotEmpty) {
        res = res.where((j) => j['hari'] == hari);
      }
      final sorted = res.toList();
      sorted.sort((a, b) => (a['jam_mulai'] ?? '').toString().compareTo((b['jam_mulai'] ?? '').toString()));
      return sorted;
    }
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (kelas != null && kelas.isNotEmpty) {
      where += 'kelas = ?';
      args.add(kelas);
    }
    if (hari != null && hari.isNotEmpty) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'hari = ?';
      args.add(hari);
    }
    return await db.query('jadwal', where: where.isEmpty ? null : where, whereArgs: args.isEmpty ? null : args, orderBy: 'jam_mulai ASC');
  }

  Future<int> insertJadwal(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webJadwal);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webJadwal.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('jadwal', data);
  }

  Future<int> deleteJadwal(int id) async {
    if (kIsWeb) {
      final initialLength = _webJadwal.length;
      _webJadwal.removeWhere((j) => j['id'] == id);
      return initialLength - _webJadwal.length;
    }
    final db = await database;
    return await db.delete('jadwal', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================
  // NILAI Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getNilai({String? kelas, String? mapel, String? semester, String? nisn}) async {
    if (kIsWeb) {
      Iterable<Map<String, dynamic>> res = _webNilai;
      if (kelas != null && kelas.isNotEmpty) { res = res.where((n) => n['kelas'] == kelas); }
      if (mapel != null && mapel.isNotEmpty) { res = res.where((n) => n['mapel'] == mapel); }
      if (semester != null && semester.isNotEmpty) { res = res.where((n) => n['semester'] == semester); }
      if (nisn != null && nisn.isNotEmpty) { res = res.where((n) => n['nisn'] == nisn); }
      final sorted = res.toList();
      sorted.sort((a, b) => (b['created_at'] ?? '').toString().compareTo((a['created_at'] ?? '').toString()));
      return sorted;
    }
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (kelas != null && kelas.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'kelas = ?'; args.add(kelas); }
    if (mapel != null && mapel.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'mapel = ?'; args.add(mapel); }
    if (semester != null && semester.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'semester = ?'; args.add(semester); }
    if (nisn != null && nisn.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'nisn = ?'; args.add(nisn); }
    return await db.query('nilai', where: where.isEmpty ? null : where, whereArgs: args.isEmpty ? null : args, orderBy: 'created_at DESC');
  }

  Future<int> insertNilai(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webNilai);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webNilai.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('nilai', data);
  }

  Future<int> updateNilai(int id, Map<String, dynamic> data) async {
    if (kIsWeb) {
      final idx = _webNilai.indexWhere((n) => n['id'] == id);
      if (idx != -1) {
        final Map<String, dynamic> updated = Map.from(_webNilai[idx]);
        data.forEach((key, val) => updated[key] = val);
        _webNilai[idx] = updated;
        return 1;
      }
      return 0;
    }
    final db = await database;
    return await db.update('nilai', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteNilai(int id) async {
    if (kIsWeb) {
      final initialLength = _webNilai.length;
      _webNilai.removeWhere((n) => n['id'] == id);
      return initialLength - _webNilai.length;
    }
    final db = await database;
    return await db.delete('nilai', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================
  // ABSENSI Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getAbsensi({String? kelas, String? tanggal, String? nisn, String? bulan}) async {
    if (kIsWeb) {
      Iterable<Map<String, dynamic>> res = _webAbsensi;
      if (kelas != null && kelas.isNotEmpty) { res = res.where((a) => a['kelas'] == kelas); }
      if (tanggal != null && tanggal.isNotEmpty) { res = res.where((a) => a['tanggal'] == tanggal); }
      if (nisn != null && nisn.isNotEmpty) { res = res.where((a) => a['nisn'] == nisn); }
      if (bulan != null && bulan.isNotEmpty) { res = res.where((a) => (a['tanggal'] ?? '').toString().startsWith(bulan)); }
      final sorted = res.toList();
      sorted.sort((a, b) {
        final compDate = (b['tanggal'] ?? '').toString().compareTo((a['tanggal'] ?? '').toString());
        if (compDate != 0) return compDate;
        return (b['created_at'] ?? '').toString().compareTo((a['created_at'] ?? '').toString());
      });
      return sorted;
    }
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (kelas != null && kelas.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'kelas = ?'; args.add(kelas); }
    if (tanggal != null && tanggal.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'tanggal = ?'; args.add(tanggal); }
    if (nisn != null && nisn.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'nisn = ?'; args.add(nisn); }
    if (bulan != null && bulan.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += "strftime('%Y-%m', tanggal) = ?"; args.add(bulan); }
    return await db.query('absensi', where: where.isEmpty ? null : where, whereArgs: args.isEmpty ? null : args, orderBy: 'tanggal DESC, created_at DESC');
  }

  Future<int> insertAbsensi(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webAbsensi);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webAbsensi.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('absensi', data);
  }

  Future<int> deleteAbsensi(int id) async {
    if (kIsWeb) {
      final initialLength = _webAbsensi.length;
      _webAbsensi.removeWhere((a) => a['id'] == id);
      return initialLength - _webAbsensi.length;
    }
    final db = await database;
    return await db.delete('absensi', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getAbsensiSummary({String? tanggal, String? kelas}) async {
    if (kIsWeb) {
      Iterable<Map<String, dynamic>> res = _webAbsensi;
      if (tanggal != null) { res = res.where((a) => a['tanggal'] == tanggal); }
      if (kelas != null && kelas.isNotEmpty) { res = res.where((a) => a['kelas'] == kelas); }
      int hadir = 0, sakit = 0, izin = 0, alfa = 0;
      for (final a in res) {
        if (a['status'] == 'Hadir') hadir++;
        else if (a['status'] == 'Sakit') sakit++;
        else if (a['status'] == 'Izin') izin++;
        else if (a['status'] == 'Alfa') alfa++;
      }
      return {'hadir': hadir, 'sakit': sakit, 'izin': izin, 'alfa': alfa};
    }
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (tanggal != null) { where += 'tanggal = ?'; args.add(tanggal); }
    if (kelas != null && kelas.isNotEmpty) { if (where.isNotEmpty) where += ' AND '; where += 'kelas = ?'; args.add(kelas); }
    final whereClause = where.isEmpty ? '' : 'WHERE $where';
    final result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN status='Hadir' THEN 1 ELSE 0 END) as hadir,
        SUM(CASE WHEN status='Sakit' THEN 1 ELSE 0 END) as sakit,
        SUM(CASE WHEN status='Izin' THEN 1 ELSE 0 END) as izin,
        SUM(CASE WHEN status='Alfa' THEN 1 ELSE 0 END) as alfa
      FROM absensi $whereClause
    ''', args);
    if (result.isNotEmpty) {
      return {
        'hadir': (result.first['hadir'] as int?) ?? 0,
        'sakit': (result.first['sakit'] as int?) ?? 0,
        'izin': (result.first['izin'] as int?) ?? 0,
        'alfa': (result.first['alfa'] as int?) ?? 0,
      };
    }
    return {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};
  }

  // ============================================
  // KALENDER Operations
  // ============================================
  Future<List<Map<String, dynamic>>> getKalender() async {
    if (kIsWeb) {
      final sorted = List<Map<String, dynamic>>.from(_webKalender);
      sorted.sort((a, b) => (a['tanggal'] ?? '').toString().compareTo((b['tanggal'] ?? '').toString()));
      return sorted;
    }
    final db = await database;
    return await db.query('kalender', orderBy: 'tanggal ASC');
  }

  Future<int> insertKalender(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final Map<String, dynamic> newData = Map.from(data);
      newData['id'] = _nextId(_webKalender);
      newData['created_at'] = DateTime.now().toIso8601String();
      _webKalender.add(newData);
      return newData['id'];
    }
    final db = await database;
    return await db.insert('kalender', data);
  }

  Future<int> deleteKalender(int id) async {
    if (kIsWeb) {
      final initialLength = _webKalender.length;
      _webKalender.removeWhere((k) => k['id'] == id);
      return initialLength - _webKalender.length;
    }
    final db = await database;
    return await db.delete('kalender', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================
  // PROFIL SEKOLAH Operations
  // ============================================
  Future<Map<String, dynamic>?> getProfilSekolah() async {
    if (kIsWeb) {
      return _webProfilSekolah;
    }
    final db = await database;
    final results = await db.query('profil_sekolah', limit: 1);
    if (results.isNotEmpty) return results.first;
    return null;
  }

  Future<int> updateProfilSekolah(Map<String, dynamic> data) async {
    if (kIsWeb) {
      data.forEach((key, val) => _webProfilSekolah[key] = val);
      _webProfilSekolah['updated_at'] = DateTime.now().toIso8601String();
      return 1;
    }
    final db = await database;
    data['updated_at'] = DateTime.now().toIso8601String();
    return await db.update('profil_sekolah', data, where: 'id = 1');
  }
}
