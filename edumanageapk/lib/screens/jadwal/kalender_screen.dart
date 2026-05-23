import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../models/models.dart';
import '../../widgets/custom_widgets.dart';

class KalenderScreen extends StatefulWidget {
  const KalenderScreen({super.key});
  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  List<KalenderEvent> _events = [];
  DateTime _currentMonth = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await KalenderService.getAll();
    if (!mounted) return;
    setState(() { _events = events; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(_currentMonth.year, _currentMonth.month);
    final firstWeekday = DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    final eventDates = _events.map((e) => e.tanggal).toSet();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kalender Akademik', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),

          // Month Navigation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(icon: const Icon(Icons.chevron_left_rounded), onPressed: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1))),
                    Text(DateFormat('MMMM yyyy', 'id').format(_currentMonth), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    IconButton(icon: const Icon(Icons.chevron_right_rounded), onPressed: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1))),
                  ],
                ),
                const SizedBox(height: 8),
                // Day headers
                Row(children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'].map((d) => Expanded(
                  child: Center(child: Text(d, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary))),
                )).toList()),
                const SizedBox(height: 8),
                // Calendar grid
                GridView.builder(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
                  itemCount: ((firstWeekday - 1) + daysInMonth),
                  itemBuilder: (ctx, index) {
                    if (index < firstWeekday - 1) return const SizedBox();
                    final day = index - (firstWeekday - 1) + 1;
                    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime(_currentMonth.year, _currentMonth.month, day));
                    final isToday = dateStr == today;
                    final isEvent = eventDates.contains(dateStr);
                    return Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isToday ? AppTheme.primary : isEvent ? AppTheme.accentLight : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: Text('$day', style: GoogleFonts.inter(fontSize: 13, fontWeight: isToday || isEvent ? FontWeight.w700 : FontWeight.w500, color: isToday ? Colors.white : isEvent ? AppTheme.primaryDark : AppTheme.textPrimary))),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Events list
          const SectionDivider(title: 'Agenda Sekolah'),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_events.isEmpty)
            const EmptyState(message: 'Belum ada agenda sekolah.')
          else
            ..._events.map((e) => Container(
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
                        Text(e.tanggal.length >= 10 ? e.tanggal.substring(8, 10) : '-', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                        Text(e.tanggal.length >= 7 ? DateFormat('MMM').format(DateTime.parse(e.tanggal)) : '', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.kegiatan, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                        if (e.keterangan != null && e.keterangan!.isNotEmpty)
                          Text(e.keterangan!, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
