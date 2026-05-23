import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class AbsensiGuruScreen extends StatefulWidget {
  const AbsensiGuruScreen({super.key});
  @override
  State<AbsensiGuruScreen> createState() => _AbsensiGuruScreenState();
}

class _AbsensiGuruScreenState extends State<AbsensiGuruScreen> {
  final _kelasList = ['X DKV 1','X DKV 2','XI DKV 1','XI DKV 2','XII DKV 1','XII DKV 2','X Animasi 1','XI Animasi 1','XII Animasi 1','X PPLG 1','X PPLG 2','XI PPLG 1','XI PPLG 2','XII PPLG 1','XII PPLG 2','X TJKT 1','XI TJKT 1','XII TJKT 1'];
  final _statusList = ['Hadir', 'Sakit', 'Izin', 'Alfa'];
  final _jamList = ['Jam 1 (07:00–07:45)','Jam 2 (07:45–08:30)','Jam 3 (08:30–09:15)','Jam 4 (09:30–10:15)','Jam 5 (10:15–11:00)','Jam 6 (11:00–11:45)','Jam 7 (12:30–13:15)','Jam 8 (13:15–14:00)'];

  // Form
  final _nisnCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _keteranganCtrl = TextEditingController();
  String _formKelas = '', _formStatus = 'Hadir', _formJam = 'Jam 1 (07:00–07:45)';
  String _formTanggal = DateFormat('yyyy-MM-dd').format(DateTime.now());

  // Filter
  String _filterKelas = '';
  String _filterBulan = DateFormat('yyyy-MM').format(DateTime.now());
  List<Map<String, dynamic>> _absensiList = [];
  Map<String, int> _summary = {'hadir': 0, 'sakit': 0, 'izin': 0, 'alfa': 0};
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _loadAbsensi(); }
  @override
  void dispose() { _nisnCtrl.dispose(); _namaCtrl.dispose(); _keteranganCtrl.dispose(); super.dispose(); }

  Future<void> _loadAbsensi() async {
    setState(() => _isLoading = true);
    final data = await AbsensiService.getAll(kelas: _filterKelas.isEmpty ? null : _filterKelas, bulan: _filterBulan);
    final summary = await AbsensiService.getSummary(tanggal: _formTanggal, kelas: _filterKelas.isEmpty ? null : _filterKelas);
    if (!mounted) return;
    setState(() { _absensiList = data; _summary = summary; _isLoading = false; });
  }

  Future<void> _saveAbsensi() async {
    if (_formKelas.isEmpty || _nisnCtrl.text.isEmpty || _namaCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }
    await AbsensiService.create({
      'nisn': _nisnCtrl.text.trim(), 'nama_siswa': _namaCtrl.text.trim(),
      'kelas': _formKelas, 'tanggal': _formTanggal, 'status': _formStatus,
      'jam': _formJam, 'keterangan': _keteranganCtrl.text.trim(),
    });
    _nisnCtrl.clear(); _namaCtrl.clear(); _keteranganCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Absensi berhasil disimpan!'), backgroundColor: Color(0xFF2E7D32)));
    _loadAbsensi();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Absensi Siswa', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Input dan rekap data kehadiran siswa per kelas dan per hari.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
          const SizedBox(height: 12),
          const InfoBox(text: 'Akses Terbatas: Hanya Admin dan Guru yang dapat mengisi absensi. Siswa hanya dapat melihat rekap kehadiran mereka sendiri.', icon: Icons.lock_outline_rounded),
          const SizedBox(height: 20),

          // Input Form
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📝 Input Absensi Harian', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _label('Tanggal'),
                    GestureDetector(
                      onTap: () async {
                        final dt = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2027));
                        if (dt != null) setState(() => _formTanggal = DateFormat('yyyy-MM-dd').format(dt));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.border, width: 1.5)),
                        child: Row(children: [Expanded(child: Text(_formTanggal, style: GoogleFonts.inter(fontSize: 14))), const Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.textMuted)]),
                      ),
                    ),
                  ])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Kelas'), DropdownButtonFormField<String>(value: _formKelas.isEmpty ? null : _formKelas, decoration: const InputDecoration(hintText: '-- Pilih Kelas --'), items: _kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _formKelas = v ?? ''))])),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('NISN Siswa'), TextField(controller: _nisnCtrl, decoration: const InputDecoration(hintText: 'Masukkan NISN'))])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Nama Siswa'), TextField(controller: _namaCtrl, decoration: const InputDecoration(hintText: 'Nama lengkap'))])),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Status Kehadiran'), DropdownButtonFormField<String>(value: _formStatus, items: _statusList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => _formStatus = v ?? 'Hadir'))])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Mata Pelajaran / Jam'), DropdownButtonFormField<String>(value: _formJam, items: _jamList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setState(() => _formJam = v ?? _jamList[0]))])),
                ]),
                const SizedBox(height: 12),
                _label('Keterangan'),
                TextField(controller: _keteranganCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Surat dari orang tua / keterangan dokter...')),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: GradientButton(text: 'Simpan Absensi', onPressed: _saveAbsensi, icon: Icons.save_rounded)),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Reset'), onPressed: () { _nisnCtrl.clear(); _namaCtrl.clear(); _keteranganCtrl.clear(); }, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), side: const BorderSide(color: AppTheme.primary))),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Ringkasan Hari Ini
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📊 Ringkasan Kehadiran Hari Ini', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4, childAspectRatio: 0.9, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  children: [
                    _summaryCard('${_summary['hadir']}', 'Hadir', const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                    _summaryCard('${_summary['sakit']}', 'Sakit', const Color(0xFFFFF3E0), const Color(0xFFE65100)),
                    _summaryCard('${_summary['izin']}', 'Izin', const Color(0xFFE3F2FD), const Color(0xFF01579B)),
                    _summaryCard('${_summary['alfa']}', 'Alfa', const Color(0xFFFFEBEE), const Color(0xFFC62828)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Rekap
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🔍 Filter Rekap', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(value: _filterKelas.isEmpty ? null : _filterKelas, decoration: const InputDecoration(hintText: 'Semua Kelas', isDense: true), items: [const DropdownMenuItem(value: '', child: Text('Semua')), ..._kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12))))], onChanged: (v) { _filterKelas = v ?? ''; _loadAbsensi(); })),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _loadAbsensi, child: const Text('Tampilkan')),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Rekap List
          const SectionDivider(title: 'Rekap Absensi Siswa'),
          if (_isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
          else if (_absensiList.isEmpty)
            const EmptyState(message: 'Belum ada data absensi.\nGunakan form di atas untuk mengisi kehadiran siswa.', icon: Icons.check_circle_outline_rounded)
          else
            ..._absensiList.map((a) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${a['nama_siswa']} (${a['nisn']})', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text('${a['kelas']} • ${a['tanggal']} • ${a['jam'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                        if (a['keterangan'] != null && (a['keterangan'] as String).isNotEmpty)
                          Text('Keterangan: ${a['keterangan']}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  StatusBadge(status: a['status'] ?? ''),
                  IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20), onPressed: () async { await AbsensiService.delete(a['id']); _loadAbsensi(); }),
                ],
              ),
            )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)));

  Widget _summaryCard(String value, String label, Color bg, Color fg) {
    return Container(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: fg)),
          Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}
