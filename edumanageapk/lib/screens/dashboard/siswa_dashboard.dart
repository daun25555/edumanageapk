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
import '../absensi/absensi_siswa_screen.dart';

class SiswaDashboard extends StatefulWidget {
  const SiswaDashboard({super.key});
  @override
  State<SiswaDashboard> createState() => _SiswaDashboardState();
}

class _SiswaDashboardState extends State<SiswaDashboard> {
  int _currentIndex = 0;
  Map<String, int> _absensiMonth = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final bulan = DateFormat('yyyy-MM').format(DateTime.now());
    final absensi = await AbsensiService.getSummary();
    if (!mounted) return;
    setState(() => _absensiMonth = absensi);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final nama = AuthService.currentUser?.nama ?? 'Siswa';
    final pages = [
      _buildDashboard(nama),
      const ProfilSekolahScreen(),
      const JadwalScreen(),
      const NilaiListScreen(),
      const AbsensiSiswaScreen(),
    ];

    return Scaffold(
      drawer: AppDrawer(role: 'siswa', nama: nama, currentPage: 'dashboard'),
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.siswaGradient)),
        title: Text(['Dashboard Siswa', 'Profil Sekolah', 'Jadwal Pelajaran', 'Nilai Saya', 'Kehadiran Saya'][_currentIndex]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppTheme.siswaColor, borderRadius: BorderRadius.circular(20)),
            child: Center(child: Text('Siswa', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: AppTheme.siswaColor,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.school_rounded), label: 'Profil'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Jadwal'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Nilai'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline_rounded), label: 'Kehadiran'),
        ],
      ),
    );
  }

  Widget _buildDashboard(String nama) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat Datang, $nama 👋', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text('${DateFormat('EEEE, dd MMMM yyyy', 'id').format(DateTime.now())} – Pantau jadwal dan nilai akademikmu.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
            const SizedBox(height: 16),

            // Read-only notice
            const InfoBox(text: 'Mode Read-Only: Sebagai siswa, Anda hanya dapat melihat data. Untuk perubahan data, hubungi wali kelas atau admin sekolah.'),
            const SizedBox(height: 20),

            // Stats
            GridView.count(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2, childAspectRatio: 2.2, crossAxisSpacing: 12, mainAxisSpacing: 12,
              children: [
                StatCard(value: '—', label: 'Kelas Saya', icon: Icons.school_rounded, bgColor: const Color(0xFFE3F0FF), iconColor: AppTheme.primary),
                StatCard(value: '—', label: 'Rata-rata Nilai', icon: Icons.bar_chart_rounded, bgColor: const Color(0xFFE8F5E9), iconColor: AppTheme.success),
                StatCard(value: '—', label: '% Kehadiran', icon: Icons.check_circle_outline_rounded, bgColor: const Color(0xFFFFF3E0), iconColor: const Color(0xFFE65100)),
                StatCard(value: '—', label: 'Mata Pelajaran', icon: Icons.menu_book_rounded, bgColor: const Color(0xFFF3E5F5), iconColor: const Color(0xFF7B1FA2)),
              ],
            ),
            const SizedBox(height: 20),

            // Jadwal Hari Ini
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.calendar_today_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Jadwal Hari Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 8),
                  const EmptyState(message: 'Jadwal belum tersedia.', icon: Icons.inbox_rounded),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Nilai Terbaru
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.bar_chart_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Nilai Terbaru', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 8),
                  const EmptyState(message: 'Nilai belum diinput oleh guru.', icon: Icons.inbox_rounded),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rekap Kehadiran Bulan Ini
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Rekap Kehadiran Bulan Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    StatusBadge(status: 'Hadir', label: 'Hadir: ${_absensiMonth['hadir']} hari'),
                    StatusBadge(status: 'Sakit', label: 'Sakit: ${_absensiMonth['sakit']} hari'),
                    StatusBadge(status: 'Izin', label: 'Izin: ${_absensiMonth['izin']} hari'),
                    StatusBadge(status: 'Alfa', label: 'Alfa: ${_absensiMonth['alfa']} hari'),
                  ]),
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
