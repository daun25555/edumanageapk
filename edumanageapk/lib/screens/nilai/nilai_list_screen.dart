import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class NilaiListScreen extends StatefulWidget {
  const NilaiListScreen({super.key});
  @override
  State<NilaiListScreen> createState() => _NilaiListScreenState();
}

class _NilaiListScreenState extends State<NilaiListScreen> {
  final _kelasList = ['X DKV 1','X DKV 2','XI DKV 1','XI DKV 2','XII DKV 1','XII DKV 2','X Animasi 1','XI Animasi 1','XII Animasi 1','X PPLG 1','X PPLG 2','XI PPLG 1','XI PPLG 2','XII PPLG 1','XII PPLG 2','X TJKT 1','XI TJKT 1','XII TJKT 1'];
  final _mapelList = ['Matematika','Bahasa Indonesia','Bahasa Inggris','Fisika','Kimia','Sejarah Indonesia','PPKN','Seni Budaya','PJOK','Produktif Kejuruan'];
  final _jenisList = ['Tugas Harian','Ulangan Harian','UTS (Ujian Tengah Semester)','UAS (Ujian Akhir Semester)','Praktik','Proyek'];
  final _semesterList = ['Ganjil 2024/2025','Genap 2024/2025','Ganjil 2025/2026'];

  // Form
  final _nisnCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _nilaiCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  String _formKelas = '', _formMapel = '', _formJenis = 'Tugas Harian', _formSemester = 'Genap 2024/2025';

  // Filter
  String _filterKelas = '', _filterMapel = '', _filterSemester = '';
  List<Map<String, dynamic>> _nilaiList = [];
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _loadNilai(); }

  @override
  void dispose() { _nisnCtrl.dispose(); _namaCtrl.dispose(); _nilaiCtrl.dispose(); _catatanCtrl.dispose(); super.dispose(); }

  Future<void> _loadNilai() async {
    setState(() => _isLoading = true);
    final data = await NilaiService.getAll(
      kelas: _filterKelas.isEmpty ? null : _filterKelas,
      mapel: _filterMapel.isEmpty ? null : _filterMapel,
      semester: _filterSemester.isEmpty ? null : _filterSemester,
    );
    if (!mounted) return;
    setState(() { _nilaiList = data; _isLoading = false; });
  }

  Future<void> _saveNilai() async {
    if (_formKelas.isEmpty || _formMapel.isEmpty || _nisnCtrl.text.isEmpty || _namaCtrl.text.isEmpty || _nilaiCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }
    final nilai = double.tryParse(_nilaiCtrl.text);
    if (nilai == null || nilai < 0 || nilai > 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nilai harus antara 0–100')));
      return;
    }
    await NilaiService.create({
      'nisn': _nisnCtrl.text.trim(), 'nama_siswa': _namaCtrl.text.trim(),
      'kelas': _formKelas, 'mapel': _formMapel, 'jenis': _formJenis,
      'semester': _formSemester, 'nilai': nilai,
      'tgl_penilaian': DateTime.now().toIso8601String().split('T')[0],
      'catatan': _catatanCtrl.text.trim(),
    });
    _nisnCtrl.clear(); _namaCtrl.clear(); _nilaiCtrl.clear(); _catatanCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nilai berhasil disimpan!'), backgroundColor: Color(0xFF2E7D32)));
    _loadNilai();
  }

  String _getGrade(double val) {
    if (val >= 90) return 'A';
    if (val >= 80) return 'B';
    if (val >= 70) return 'C';
    if (val >= 60) return 'D';
    return 'E';
  }

  Color _getGradeColor(double val) {
    if (val >= 90) return const Color(0xFF2E7D32);
    if (val >= 80) return AppTheme.primary;
    if (val >= 70) return const Color(0xFFF57F17);
    return AppTheme.danger;
  }

  String _getPredikat(double val) {
    if (val >= 90) return 'Sangat Baik';
    if (val >= 80) return 'Baik';
    if (val >= 70) return 'Cukup';
    if (val >= 60) return 'Kurang';
    return 'Tidak Lulus';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Input & Rekap Nilai Siswa', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Input nilai harian, ulangan, UTS, dan UAS siswa per mata pelajaran.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
          const SizedBox(height: 12),
          const InfoBox(text: 'Akses Terbatas: Hanya Admin dan Guru yang dapat mengisi nilai. Siswa hanya dapat melihat (read-only).', icon: Icons.lock_outline_rounded),
          const SizedBox(height: 20),

          // Input Form
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📝 Input Nilai Siswa', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Kelas'), DropdownButtonFormField<String>(value: _formKelas.isEmpty ? null : _formKelas, decoration: const InputDecoration(hintText: '-- Pilih Kelas --'), items: _kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _formKelas = v ?? ''))])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Mata Pelajaran'), DropdownButtonFormField<String>(value: _formMapel.isEmpty ? null : _formMapel, decoration: const InputDecoration(hintText: '-- Pilih Mapel --'), items: _mapelList.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _formMapel = v ?? ''))])),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('NISN Siswa'), TextField(controller: _nisnCtrl, decoration: const InputDecoration(hintText: 'Masukkan NISN'))])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Nama Siswa'), TextField(controller: _namaCtrl, decoration: const InputDecoration(hintText: 'Nama lengkap'))])),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Jenis Penilaian'), DropdownButtonFormField<String>(value: _formJenis, items: _jenisList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _formJenis = v ?? 'Tugas Harian'))])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Semester'), DropdownButtonFormField<String>(value: _formSemester, items: _semesterList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setState(() => _formSemester = v ?? 'Genap 2024/2025'))])),
                ]),
                const SizedBox(height: 12),
                _label('Nilai (0 – 100)'),
                TextField(controller: _nilaiCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Masukkan nilai')),
                const SizedBox(height: 12),
                _label('Catatan (Opsional)'),
                TextField(controller: _catatanCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Catatan tambahan...')),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: GradientButton(text: 'Simpan Nilai', onPressed: _saveNilai, icon: Icons.save_rounded)),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                    onPressed: () { _nisnCtrl.clear(); _namaCtrl.clear(); _nilaiCtrl.clear(); _catatanCtrl.clear(); },
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), side: const BorderSide(color: AppTheme.primary)),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kategori Nilai & Bobot
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📊 Kategori Nilai', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _gradeRow('90–100', 'A', 'Sangat Baik', const Color(0xFF2E7D32)),
                      _gradeRow('80–89', 'B', 'Baik', AppTheme.primary),
                      _gradeRow('70–79', 'C', 'Cukup', const Color(0xFFF57F17)),
                      _gradeRow('60–69', 'D', 'Kurang', AppTheme.danger),
                      _gradeRow('< 60', 'E', 'Tidak Lulus', AppTheme.danger),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📈 Bobot Penilaian', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _bobotRow('Tugas Harian', '20%'),
                      _bobotRow('Ulangan Harian', '20%'),
                      _bobotRow('UTS', '30%'),
                      _bobotRow('UAS', '30%'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Rekap
          const SectionDivider(title: 'Rekap Nilai Siswa'),
          // Filters
          Row(children: [
            Expanded(child: DropdownButtonFormField<String>(value: _filterKelas.isEmpty ? null : _filterKelas, decoration: const InputDecoration(hintText: 'Kelas', isDense: true), items: [const DropdownMenuItem(value: '', child: Text('Semua')), ..._kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12))))], onChanged: (v) { _filterKelas = v ?? ''; _loadNilai(); })),
            const SizedBox(width: 8),
            Expanded(child: DropdownButtonFormField<String>(value: _filterMapel.isEmpty ? null : _filterMapel, decoration: const InputDecoration(hintText: 'Mapel', isDense: true), items: [const DropdownMenuItem(value: '', child: Text('Semua')), ..._mapelList.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 12))))], onChanged: (v) { _filterMapel = v ?? ''; _loadNilai(); })),
            const SizedBox(width: 8),
            Expanded(child: DropdownButtonFormField<String>(value: _filterSemester.isEmpty ? null : _filterSemester, decoration: const InputDecoration(hintText: 'Semester', isDense: true), items: [const DropdownMenuItem(value: '', child: Text('Semua')), ..._semesterList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))], onChanged: (v) { _filterSemester = v ?? ''; _loadNilai(); })),
          ]),
          const SizedBox(height: 12),

          if (_isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
          else if (_nilaiList.isEmpty)
            const EmptyState(message: 'Belum ada data nilai.\nGunakan form di atas untuk mengisi nilai siswa.', icon: Icons.bar_chart_rounded)
          else
            ..._nilaiList.map((n) {
              final val = (n['nilai'] as num?)?.toDouble() ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: _getGradeColor(val).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Text(_getGrade(val), style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: _getGradeColor(val)))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${n['nama_siswa']} (${n['nisn']})', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('${n['mapel']} • ${n['jenis']} • ${n['kelas']}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                          Row(children: [
                            Text('Nilai: ${val.toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: _getGradeColor(val))),
                            const SizedBox(width: 8),
                            StatusBadge(status: _getPredikat(val) == 'Sangat Baik' ? 'hadir' : _getPredikat(val) == 'Baik' ? 'izin' : _getPredikat(val) == 'Cukup' ? 'sakit' : 'alfa', label: _getPredikat(val)),
                          ]),
                        ],
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20), onPressed: () async { await NilaiService.delete(n['id']); _loadNilai(); }),
                  ],
                ),
              );
            }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)));

  Widget _gradeRow(String range, String grade, String predikat, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(width: 55, child: Text(range, style: GoogleFonts.inter(fontSize: 12))),
        SizedBox(width: 25, child: Text(grade, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: color))),
        Expanded(child: Text(predikat, style: GoogleFonts.inter(fontSize: 12, color: color, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _bobotRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12)),
        Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
      ]),
    );
  }
}
