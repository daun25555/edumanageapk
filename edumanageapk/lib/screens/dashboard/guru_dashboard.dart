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

class GuruDashboard extends StatefulWidget {
  const GuruDashboard({super.key});
  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  int _currentIndex = 0;
  Map<String, int> _absensiToday = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final absensi = await AbsensiService.getSummary(tanggal: today);
    if (!mounted) return;
    setState(() => _absensiToday = absensi);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final nama = AuthService.currentUser?.nama ?? 'Guru';
    final pages = [
      _buildDashboard(nama),
      const ProfilSekolahScreen(),
      const JadwalScreen(),
      const NilaiListScreen(),
      const AbsensiGuruScreen(),
    ];

    return Scaffold(
      drawer: AppDrawer(role: 'guru', nama: nama, currentPage: 'dashboard'),
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.guruGradient)),
        title: Text(['Dashboard Guru', 'Profil Sekolah', 'Jadwal Mengajar', 'Input Nilai', 'Absensi Kelas'][_currentIndex]),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppTheme.guruColor, borderRadius: BorderRadius.circular(20)),
            child: Center(child: Text('Guru', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
          ),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: AppTheme.guruColor,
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
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat Datang, $nama 👋', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Text('${DateFormat('EEEE, dd MMMM yyyy', 'id').format(DateTime.now())} – Kelola nilai dan absensi kelas Anda.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
            const SizedBox(height: 20),

            // Stats
            GridView.count(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2, childAspectRatio: 2.2, crossAxisSpacing: 12, mainAxisSpacing: 12,
              children: [
                StatCard(value: '—', label: 'Kelas Diampu', icon: Icons.school_rounded, bgColor: const Color(0xFFE3F0FF), iconColor: AppTheme.primary),
                StatCard(value: '—', label: 'Mata Pelajaran', icon: Icons.menu_book_rounded, bgColor: const Color(0xFFE8F5E9), iconColor: AppTheme.success),
                StatCard(value: '—', label: 'Total Siswa', icon: Icons.backpack_rounded, bgColor: const Color(0xFFFFF3E0), iconColor: const Color(0xFFE65100)),
                StatCard(value: '—', label: 'Jam Mengajar/Minggu', icon: Icons.assignment_rounded, bgColor: const Color(0xFFF3E5F5), iconColor: const Color(0xFF7B1FA2)),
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
                    Text('Jadwal Mengajar Hari Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 8),
                  const InfoBox(text: 'Jadwal mengajar belum diatur. Hubungi admin untuk pengaturan jadwal.'),
                  const SizedBox(height: 8),
                  const EmptyState(message: 'Belum ada jadwal mengajar.', icon: Icons.inbox_rounded),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Actions + Kehadiran
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Aksi Cepat', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 12),
                  _actionButton('Input Nilai Siswa', Icons.bar_chart_rounded, true, () => setState(() => _currentIndex = 3)),
                  const SizedBox(height: 8),
                  _actionButton('Isi Absensi Kelas', Icons.check_circle_outline_rounded, false, () => setState(() => _currentIndex = 4)),
                  const SizedBox(height: 8),
                  _actionButton('Lihat Jadwal', Icons.calendar_today_rounded, false, () => setState(() => _currentIndex = 2)),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Icon(Icons.bar_chart_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Kehadiran Kelas Hari Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    StatusBadge(status: 'Hadir', label: 'Hadir: ${_absensiToday['hadir']}'),
                    StatusBadge(status: 'Sakit', label: 'Sakit: ${_absensiToday['sakit']}'),
                    StatusBadge(status: 'Izin', label: 'Izin: ${_absensiToday['izin']}'),
                    StatusBadge(status: 'Alfa', label: 'Alfa: ${_absensiToday['alfa']}'),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Nilai Terakhir
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.bar_chart_rounded, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Nilai Terakhir Diinput', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 8),
                  EmptyState(message: 'Belum ada data nilai.', actionLabel: '+ Input nilai', onAction: () => setState(() => _currentIndex = 3)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, bool isPrimary, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          gradient: isPrimary ? const LinearGradient(colors: [AppTheme.primaryLight, AppTheme.primary]) : null,
          color: isPrimary ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: isPrimary ? null : Border.all(color: AppTheme.primary, width: 1.5),
          boxShadow: isPrimary ? [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isPrimary ? Colors.white : AppTheme.primary, size: 18),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: isPrimary ? Colors.white : AppTheme.primary)),
          ],
        ),
      ),
    );
  }
}
