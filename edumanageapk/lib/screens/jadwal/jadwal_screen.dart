import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});
  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  final _hariList = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];
  final _kelasList = ['X DKV 1','X DKV 2','XI DKV 1','XI DKV 2','XII DKV 1','XII DKV 2','X Animasi 1','XI Animasi 1','XII Animasi 1','X PPLG 1','X PPLG 2','XI PPLG 1','XI PPLG 2','XII PPLG 1','XII PPLG 2','X TJKT 1','XI TJKT 1','XII TJKT 1'];
  String _filterKelas = '';
  List<Map<String, dynamic>> _jadwalList = [];
  bool _isLoading = true;

  // Form controllers
  final _mapelCtrl = TextEditingController();
  final _guruCtrl = TextEditingController();
  final _ruangCtrl = TextEditingController();
  final _jamMulaiCtrl = TextEditingController();
  final _jamSelesaiCtrl = TextEditingController();
  String _formKelas = '';
  String _formHari = 'Senin';

  @override
  void initState() {
    super.initState();
    _loadJadwal();
  }

  @override
  void dispose() {
    _mapelCtrl.dispose(); _guruCtrl.dispose(); _ruangCtrl.dispose();
    _jamMulaiCtrl.dispose(); _jamSelesaiCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJadwal() async {
    setState(() => _isLoading = true);
    final data = await JadwalService.getAll(kelas: _filterKelas.isEmpty ? null : _filterKelas);
    if (!mounted) return;
    setState(() { _jadwalList = data; _isLoading = false; });
  }

  Future<void> _addJadwal() async {
    if (_formKelas.isEmpty || _mapelCtrl.text.isEmpty || _jamMulaiCtrl.text.isEmpty || _jamSelesaiCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }
    await JadwalService.create({
      'kelas': _formKelas, 'hari': _formHari, 'mapel': _mapelCtrl.text.trim(),
      'nama_guru': _guruCtrl.text.trim(), 'ruang': _ruangCtrl.text.trim(),
      'jam_mulai': _jamMulaiCtrl.text.trim(), 'jam_selesai': _jamSelesaiCtrl.text.trim(),
      'semester': 'Genap 2024/2025',
    });
    _mapelCtrl.clear(); _guruCtrl.clear(); _ruangCtrl.clear();
    _jamMulaiCtrl.clear(); _jamSelesaiCtrl.clear();
    Navigator.pop(context);
    _loadJadwal();
  }

  void _showAddDialog() {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah Jadwal', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _label('Kelas'),
              DropdownButtonFormField<String>(value: _formKelas.isEmpty ? null : _formKelas, decoration: const InputDecoration(hintText: '-- Pilih Kelas --'), items: _kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(), onChanged: (v) => _formKelas = v ?? ''),
              const SizedBox(height: 12),
              _label('Hari'),
              DropdownButtonFormField<String>(value: _formHari, items: _hariList.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(), onChanged: (v) => _formHari = v ?? 'Senin'),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Jam Mulai'), TextField(controller: _jamMulaiCtrl, decoration: const InputDecoration(hintText: '07:00'))])),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Jam Selesai'), TextField(controller: _jamSelesaiCtrl, decoration: const InputDecoration(hintText: '07:45'))])),
              ]),
              const SizedBox(height: 12),
              _label('Mata Pelajaran'), TextField(controller: _mapelCtrl, decoration: const InputDecoration(hintText: 'Nama mata pelajaran')),
              const SizedBox(height: 12),
              _label('Nama Guru'), TextField(controller: _guruCtrl, decoration: const InputDecoration(hintText: 'Nama guru pengajar')),
              const SizedBox(height: 12),
              _label('Ruang'), TextField(controller: _ruangCtrl, decoration: const InputDecoration(hintText: 'Ruang kelas')),
              const SizedBox(height: 20),
              GradientButton(text: 'Simpan Jadwal', onPressed: _addJadwal, icon: Icons.save_rounded),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _loadJadwal,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jadwal Pelajaran', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Atur jadwal pelajaran mingguan per kelas.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
              const SizedBox(height: 16),

              // Filter
              DropdownButtonFormField<String>(
                value: _filterKelas.isEmpty ? null : _filterKelas,
                decoration: const InputDecoration(hintText: '-- Semua Kelas --', prefixIcon: Icon(Icons.filter_list_rounded)),
                items: [const DropdownMenuItem(value: '', child: Text('Semua Kelas')), ..._kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k)))],
                onChanged: (v) { _filterKelas = v ?? ''; _loadJadwal(); },
              ),
              const SizedBox(height: 16),

              if (_isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              else if (_jadwalList.isEmpty)
                const EmptyState(message: 'Belum ada jadwal. Tambahkan jadwal baru.', icon: Icons.calendar_today_rounded)
              else
                ..._hariList.map((hari) {
                  final jadwalHari = _jadwalList.where((j) => j['hari'] == hari).toList();
                  if (jadwalHari.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionDivider(title: hari),
                      ...jadwalHari.map((j) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFE3F0FF), Color(0xFFBBDEFB)]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(j['mapel'] ?? '-', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryDark)),
                                  const SizedBox(height: 2),
                                  Text('${j['jam_mulai']} – ${j['jam_selesai']}  •  ${j['kelas']}  •  ${j['nama_guru'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                                  if (j['ruang'] != null && (j['ruang'] as String).isNotEmpty)
                                    Text('Ruang: ${j['ruang']}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20),
                              onPressed: () async { await JadwalService.delete(j['id']); _loadJadwal(); },
                            ),
                          ],
                        ),
                      )),
                    ],
                  );
                }),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
  );
}
