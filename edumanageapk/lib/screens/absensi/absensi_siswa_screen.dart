import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class AbsensiSiswaScreen extends StatefulWidget {
  const AbsensiSiswaScreen({super.key});
  @override
  State<AbsensiSiswaScreen> createState() => _AbsensiSiswaScreenState();
}

class _AbsensiSiswaScreenState extends State<AbsensiSiswaScreen> {
  Map<String, int> _summary = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};
  List<Map<String, dynamic>> _absensiList = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    final summary = await AbsensiService.getSummary();
    final data = await AbsensiService.getAll();
    if (!mounted) return;
    setState(() { _summary = summary; _absensiList = data; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kehadiran Saya', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
            Text('Rekap kehadiran bulan ini.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
            const SizedBox(height: 16),

            const InfoBox(text: 'Mode Read-Only: Data kehadiran hanya bisa dilihat. Untuk koreksi data, hubungi wali kelas.'),
            const SizedBox(height: 16),

            // Summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rekap Kehadiran Bulan ${DateFormat('MMMM yyyy', 'id').format(DateTime.now())}', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4, childAspectRatio: 0.9, crossAxisSpacing: 8, mainAxisSpacing: 8,
                    children: [
                      _card('${_summary['hadir']}', 'Hadir', const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                      _card('${_summary['sakit']}', 'Sakit', const Color(0xFFFFF3E0), const Color(0xFFE65100)),
                      _card('${_summary['izin']}', 'Izin', const Color(0xFFE3F2FD), const Color(0xFF01579B)),
                      _card('${_summary['alfa']}', 'Alfa', const Color(0xFFFFEBEE), const Color(0xFFC62828)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // History
            const SectionDivider(title: 'Riwayat Kehadiran'),
            if (_isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else if (_absensiList.isEmpty)
              const EmptyState(message: 'Belum ada riwayat kehadiran.', icon: Icons.check_circle_outline_rounded)
            else
              ..._absensiList.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: const Color(0xFFE3F0FF), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(a['tanggal'] != null && (a['tanggal'] as String).length >= 10 ? (a['tanggal'] as String).substring(8, 10) : '-', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                          Text(a['tanggal'] != null && (a['tanggal'] as String).length >= 7 ? DateFormat('MMM').format(DateTime.parse(a['tanggal'])) : '', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['tanggal'] ?? '-', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('${a['jam'] ?? '-'} • ${a['kelas'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                          if (a['keterangan'] != null && (a['keterangan'] as String).isNotEmpty)
                            Text(a['keterangan'], style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                        ],
                      ),
                    ),
                    StatusBadge(status: a['status'] ?? ''),
                  ],
                ),
              )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _card(String value, String label, Color bg, Color fg) {
    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: fg)),
          Text('$label hari', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}
