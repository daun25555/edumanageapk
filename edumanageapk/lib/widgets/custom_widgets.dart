import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ========== GRADIENT BUTTON ==========
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final IconData? icon;
  final Gradient? gradient;

  const GradientButton({super.key, required this.text, required this.onPressed, this.isLoading = false, this.icon, this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: gradient ?? const LinearGradient(colors: [AppTheme.primaryLight, AppTheme.primary]),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.30), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                      Text(text, style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ========== STAT CARD ==========
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  const StatCard({super.key, required this.value, required this.label, required this.icon, this.bgColor = const Color(0xFFE3F0FF), this.iconColor = AppTheme.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ========== QUICK ACCESS CARD ==========
class QuickAccessCard extends StatelessWidget {
  final String label;
  final String desc;
  final IconData icon;
  final VoidCallback onTap;

  const QuickAccessCard({super.key, required this.label, required this.desc, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(color: AppTheme.border, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppTheme.primary),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary), textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(desc, style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ========== NOTICE CARD ==========
class NoticeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const NoticeCard({super.key, required this.title, required this.subtitle, this.icon = Icons.campaign_rounded});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 2),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ========== INFO BOX ==========
class InfoBox extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;

  const InfoBox({super.key, required this.text, this.icon = Icons.info_outline_rounded, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFE3F0FF), Color(0xFFEEF4FF)]),
        border: Border.all(color: AppTheme.border, width: 1.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? AppTheme.primaryDark, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: AppTheme.primaryDark, height: 1.5))),
        ],
      ),
    );
  }
}

// ========== STATUS BADGE ==========
class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;

  const StatusBadge({super.key, required this.status, this.label});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    IconData icon;
    switch (status.toLowerCase()) {
      case 'hadir':
        bg = const Color(0xFFE8F5E9); fg = const Color(0xFF2E7D32); icon = Icons.check_circle_outline; break;
      case 'sakit':
        bg = const Color(0xFFFFF3E0); fg = const Color(0xFFE65100); icon = Icons.sick_outlined; break;
      case 'izin':
        bg = const Color(0xFFE3F2FD); fg = const Color(0xFF01579B); icon = Icons.assignment_outlined; break;
      case 'alfa':
        bg = const Color(0xFFFFEBEE); fg = const Color(0xFFC62828); icon = Icons.close_rounded; break;
      default:
        bg = const Color(0xFFF0F6FF); fg = AppTheme.primary; icon = Icons.info_outline; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 14),
          const SizedBox(width: 4),
          Text(label ?? status, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

// ========== SECTION DIVIDER ==========
class SectionDivider extends StatelessWidget {
  final String title;

  const SectionDivider({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1.5, color: AppTheme.border)),
        ],
      ),
    );
  }
}

// ========== APP DRAWER ==========
class AppDrawer extends StatelessWidget {
  final String role;
  final String nama;
  final String currentPage;

  const AppDrawer({super.key, required this.role, required this.nama, this.currentPage = ''});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.primaryDark, AppTheme.primary],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Logo
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Colors.white, Color(0xFF90CAF9)]),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 12)],
                      ),
                      child: const Icon(Icons.school_rounded, size: 22, color: AppTheme.primaryDark),
                    ),
                    const SizedBox(height: 10),
                    Text('EduManage', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(
                      role == 'admin' ? 'Manajemen Sekolah' : role == 'guru' ? 'Portal Guru' : 'Portal Siswa',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.accentLight, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
              // Nav items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _navLabel('Utama'),
                    _navItem(context, 'Dashboard', Icons.home_rounded, 'dashboard'),
                    _navItem(context, 'Profil Sekolah', Icons.school_rounded, 'profil'),
                    _navItem(context, role == 'siswa' ? 'Jadwal Pelajaran' : role == 'guru' ? 'Jadwal Mengajar' : 'Jadwal & Kalender', Icons.calendar_today_rounded, 'jadwal'),
                    _navLabel('Akademik'),
                    _navItem(context, role == 'siswa' ? 'Nilai Saya' : role == 'guru' ? 'Input Nilai' : 'Nilai Siswa', Icons.bar_chart_rounded, 'nilai'),
                    _navItem(context, role == 'siswa' ? 'Kehadiran Saya' : role == 'guru' ? 'Absensi Kelas' : 'Absensi', Icons.check_circle_outline_rounded, 'absensi'),
                    if (role == 'admin') ...[
                      _navLabel('Data'),
                      _navItem(context, 'Data Siswa', Icons.people_outline_rounded, 'data-siswa'),
                      _navItem(context, 'Data Guru', Icons.person_outline_rounded, 'data-guru'),
                    ],
                  ],
                ),
              ),
              // User info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
                child: Row(
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: role == 'siswa' ? [AppTheme.siswaColor, const Color(0xFF66BB6A)] : [AppTheme.accent, AppTheme.accentLight]),
                      ),
                      child: Center(child: Text(nama.isNotEmpty ? nama[0].toUpperCase() : '?', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(role[0].toUpperCase() + role.substring(1), style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withValues(alpha: 0.55))),
                          Text(nama, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 6),
      child: Text(text, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.45), letterSpacing: 1.5)),
    );
  }

  Widget _navItem(BuildContext context, String title, IconData icon, String page) {
    final isActive = currentPage == page;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: isActive ? AppTheme.accentLight : Colors.transparent, width: 3)),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.78), size: 20),
        title: Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.78))),
        onTap: () => Navigator.pop(context),
      ),
    );
  }
}

// ========== EMPTY STATE ==========
class EmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  const EmptyState({super.key, required this.message, this.actionLabel, this.onAction, this.icon = Icons.inbox_rounded});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppTheme.textMuted.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text(message, style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel!, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primary)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
