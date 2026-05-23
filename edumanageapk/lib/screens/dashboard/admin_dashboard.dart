import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';
import '../login_screen.dart';
import '../profil/profil_sekolah_screen.dart';
import '../jadwal/jadwal_screen.dart';
import '../nilai/nilai_list_screen.dart';
import '../absensi/absensi_guru_screen.dart';
import '../data/siswa_list_screen.dart';
import '../data/guru_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;
  int _siswaCount = 0, _guruCount = 0, _kelasCount = 0, _mapelCount = 0;
  List<Map<String, dynamic>> _recentSiswa = [];
  Map<String, int> _absensiToday = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final siswa = await SiswaService.count();
    final guru = await GuruService.count();
    final kelas = await SiswaService.countKelas();
    final mapel = await GuruService.countMapel();
    final recent = await SiswaService.getRecent();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final absensi = await AbsensiService.getSummary(tanggal: today);
    if (!mounted) return;
    setState(() {
      _siswaCount = siswa; _guruCount = guru; _kelasCount = kelas; _mapelCount = mapel;
      _recentSiswa = recent; _absensiToday = absensi;
    });
  }

  void _navigate(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) => _loadStats());
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final nama = AuthService.currentUser?.nama ?? 'Admin';
    final pages = [
      _buildDashboard(nama),
      const ProfilSekolahScreen(),
      const JadwalScreen(),
      const NilaiListScreen(),
      const AbsensiGuruScreen(),
    ];

    return Scaffold(
      drawer: AppDrawer(role: 'admin', nama: nama, currentPage: 'dashboard'),
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.headerGradient)),
        title: Text(['Dashboard Admin', 'Profil Sekolah', 'Jadwal & Kalender', 'Manajemen Nilai', 'Manajemen Absensi'][_currentIndex]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(20)),
            child: Center(child: Text('Admin', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.school_rounded), label: 'Profil'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Jadwal'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Nilai'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline_rounded), label: 'Absensi'),
        ],
      ),
    );
  }

  Widget _buildDashboard(String nama) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome
            Text('Selamat Datang, $nama 👋', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text('${DateFormat('EEEE, dd MMMM yyyy', 'id').format(DateTime.now())} – Kelola seluruh data sekolah dari sini.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
            const SizedBox(height: 20),

            // Notice
            const NoticeCard(title: 'Tahun Ajaran 2024/2025 – Semester Genap', subtitle: 'Saat ini aktif. Harap lengkapi data siswa dan guru sebelum ujian akhir semester.'),
            const SizedBox(height: 20),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                StatCard(value: '$_siswaCount', label: 'Total Siswa', icon: Icons.backpack_rounded, bgColor: const Color(0xFFE3F0FF), iconColor: AppTheme.primary),
                StatCard(value: '$_guruCount', label: 'Total Guru', icon: Icons.people_rounded, bgColor: const Color(0xFFE8F5E9), iconColor: AppTheme.success),
                StatCard(value: '$_kelasCount', label: 'Total Kelas', icon: Icons.grid_view_rounded, bgColor: const Color(0xFFFFF3E0), iconColor: const Color(0xFFE65100)),
                StatCard(value: '$_mapelCount', label: 'Mata Pelajaran', icon: Icons.menu_book_rounded, bgColor: const Color(0xFFF3E5F5), iconColor: const Color(0xFF7B1FA2)),
              ],
            ),
            const SizedBox(height: 8),

            // Quick Access
            const SectionDivider(title: 'Akses Cepat'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              childAspectRatio: 0.95,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                QuickAccessCard(label: 'Data Siswa', desc: 'Tambah & kelola', icon: Icons.backpack_rounded, onTap: () => _navigate(const SiswaListScreen())),
                QuickAccessCard(label: 'Data Guru', desc: 'Tambah & kelola', icon: Icons.people_rounded, onTap: () => _navigate(const GuruListScreen())),
                QuickAccessCard(label: 'Input Nilai', desc: 'Masukkan nilai', icon: Icons.bar_chart_rounded, onTap: () => setState(() => _currentIndex = 3)),
                QuickAccessCard(label: 'Absensi', desc: 'Rekap kehadiran', icon: Icons.check_circle_outline_rounded, onTap: () => setState(() => _currentIndex = 4)),
                QuickAccessCard(label: 'Jadwal', desc: 'Atur jadwal', icon: Icons.calendar_today_rounded, onTap: () => setState(() => _currentIndex = 2)),
                QuickAccessCard(label: 'Profil', desc: 'Info sekolah', icon: Icons.school_rounded, onTap: () => setState(() => _currentIndex = 1)),
              ],
            ),
            const SizedBox(height: 16),

            // Recent Siswa
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.assignment_rounded, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('Siswa Terdaftar Terbaru', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_recentSiswa.isEmpty)
                    EmptyState(message: 'Belum ada data siswa.', actionLabel: '+ Tambah siswa', onAction: () => _navigate(const SiswaListScreen()))
                  else
                    ..._recentSiswa.map((s) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border.withValues(alpha: 0.5)))),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(s['nisn'] ?? '-', style: GoogleFonts.inter(fontSize: 13))),
                          Expanded(flex: 3, child: Text(s['nama'] ?? '-', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(4)),
                            child: Text(s['kelas'] ?? '-', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                          ),
                        ],
                      ),
                    )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Absensi Today
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bar_chart_rounded, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('Statistik Kehadiran Hari Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      StatusBadge(status: 'Hadir', label: 'Hadir: ${_absensiToday['hadir']}'),
                      StatusBadge(status: 'Sakit', label: 'Sakit: ${_absensiToday['sakit']}'),
                      StatusBadge(status: 'Izin', label: 'Izin: ${_absensiToday['izin']}'),
                      StatusBadge(status: 'Alfa', label: 'Alfa: ${_absensiToday['alfa']}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
