import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class SiswaListScreen extends StatefulWidget {
  const SiswaListScreen({super.key});
  @override
  State<SiswaListScreen> createState() => _SiswaListScreenState();
}

class _SiswaListScreenState extends State<SiswaListScreen> {
  final _kelasList = ['X DKV 1','X DKV 2','XI DKV 1','XI DKV 2','XII DKV 1','XII DKV 2','X Animasi 1','XI Animasi 1','XII Animasi 1','X PPLG 1','X PPLG 2','XI PPLG 1','XI PPLG 2','XII PPLG 1','XII PPLG 2','X TJKT 1','XI TJKT 1','XII TJKT 1'];
  final _jkList = ['Laki-laki', 'Perempuan'];
  final _agamaList = ['Islam', 'Kristen', 'Katolik', 'Hindu', 'Budha', 'Konghucu'];
  final _statusList = ['Aktif', 'Tidak Aktif', 'Alumni', 'Pindah Sekolah'];

  List<Map<String, dynamic>> _siswaList = [];
  String _filterKelas = '';
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await SiswaService.getAll(kelas: _filterKelas.isEmpty ? null : _filterKelas);
    if (!mounted) return;
    setState(() { _siswaList = data; _isLoading = false; });
  }

  List<Map<String, dynamic>> get _filtered {
    if (_searchQuery.isEmpty) return _siswaList;
    final q = _searchQuery.toLowerCase();
    return _siswaList.where((s) =>
      (s['nama'] ?? '').toString().toLowerCase().contains(q) ||
      (s['nisn'] ?? '').toString().toLowerCase().contains(q) ||
      (s['nis'] ?? '').toString().toLowerCase().contains(q)
    ).toList();
  }

  void _showForm({Map<String, dynamic>? existing}) {
    final isEdit = existing != null;
    final namaCtrl = TextEditingController(text: existing?['nama'] ?? '');
    final nisnCtrl = TextEditingController(text: existing?['nisn'] ?? '');
    final nisCtrl = TextEditingController(text: existing?['nis'] ?? '');
    final panggilanCtrl = TextEditingController(text: existing?['nama_panggilan'] ?? '');
    final tmptLahirCtrl = TextEditingController(text: existing?['tempat_lahir'] ?? '');
    final tglLahirCtrl = TextEditingController(text: existing?['tgl_lahir'] ?? '');
    final hpCtrl = TextEditingController(text: existing?['hp'] ?? '');
    final emailCtrl = TextEditingController(text: existing?['email'] ?? '');
    final alamatCtrl = TextEditingController(text: existing?['alamat'] ?? '');
    final ayahCtrl = TextEditingController(text: existing?['nama_ayah'] ?? '');
    final ibuCtrl = TextEditingController(text: existing?['nama_ibu'] ?? '');
    final pekerjaanCtrl = TextEditingController(text: existing?['pekerjaan_ortu'] ?? '');
    final hpOrtuCtrl = TextEditingController(text: existing?['hp_ortu'] ?? '');
    final thnMasukCtrl = TextEditingController(text: existing?['tahun_masuk'] ?? '');
    String kelas = existing?['kelas'] ?? '';
    String jk = existing?['jk'] ?? 'Laki-laki';
    String agama = existing?['agama'] ?? 'Islam';
    String status = existing?['status'] ?? 'Aktif';

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa Baru', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                _lbl('Nama Lengkap *'), TextField(controller: namaCtrl, decoration: const InputDecoration(hintText: 'Nama lengkap siswa')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('NISN'), TextField(controller: nisnCtrl, decoration: const InputDecoration(hintText: 'NISN'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('NIS'), TextField(controller: nisCtrl, decoration: const InputDecoration(hintText: 'NIS'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Kelas'), DropdownButtonFormField<String>(value: kelas.isEmpty ? null : kelas, decoration: const InputDecoration(hintText: 'Pilih'), items: _kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => kelas = v ?? ''))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Jenis Kelamin'), DropdownButtonFormField<String>(value: jk, items: _jkList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => jk = v ?? 'Laki-laki'))])),
                ]),
                const SizedBox(height: 10),
                _lbl('Nama Panggilan'), TextField(controller: panggilanCtrl, decoration: const InputDecoration(hintText: 'Nama panggilan')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Tempat Lahir'), TextField(controller: tmptLahirCtrl, decoration: const InputDecoration(hintText: 'Kota'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Tanggal Lahir'), TextField(controller: tglLahirCtrl, decoration: const InputDecoration(hintText: 'yyyy-mm-dd'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Agama'), DropdownButtonFormField<String>(value: agama, items: _agamaList.map((a) => DropdownMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => agama = v ?? 'Islam'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Tahun Masuk'), TextField(controller: thnMasukCtrl, decoration: const InputDecoration(hintText: '2024'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('No. HP'), TextField(controller: hpCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '08xx'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Email'), TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'email@'))])),
                ]),
                const SizedBox(height: 10),
                _lbl('Alamat'), TextField(controller: alamatCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Alamat lengkap')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Nama Ayah'), TextField(controller: ayahCtrl, decoration: const InputDecoration(hintText: 'Nama ayah'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Nama Ibu'), TextField(controller: ibuCtrl, decoration: const InputDecoration(hintText: 'Nama ibu'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Pekerjaan Ortu'), TextField(controller: pekerjaanCtrl, decoration: const InputDecoration(hintText: 'Pekerjaan'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('HP Orang Tua'), TextField(controller: hpOrtuCtrl, decoration: const InputDecoration(hintText: '08xx'))])),
                ]),
                const SizedBox(height: 10),
                _lbl('Status'),
                DropdownButtonFormField<String>(value: status, items: _statusList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setModalState(() => status = v ?? 'Aktif')),
                const SizedBox(height: 20),
                GradientButton(
                  text: isEdit ? 'Update Siswa' : 'Simpan Siswa',
                  icon: Icons.save_rounded,
                  onPressed: () async {
                    if (namaCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama wajib diisi')));
                      return;
                    }
                    final data = {
                      'nisn': nisnCtrl.text.trim(), 'nis': nisCtrl.text.trim(), 'nama': namaCtrl.text.trim(),
                      'nama_panggilan': panggilanCtrl.text.trim(), 'jk': jk, 'tempat_lahir': tmptLahirCtrl.text.trim(),
                      'tgl_lahir': tglLahirCtrl.text.trim(), 'agama': agama, 'kelas': kelas,
                      'tahun_masuk': thnMasukCtrl.text.trim(), 'hp': hpCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                      'alamat': alamatCtrl.text.trim(), 'nama_ayah': ayahCtrl.text.trim(), 'nama_ibu': ibuCtrl.text.trim(),
                      'pekerjaan_ortu': pekerjaanCtrl.text.trim(), 'hp_ortu': hpOrtuCtrl.text.trim(), 'status': status,
                    };
                    if (isEdit) {
                      await SiswaService.update(existing['id'], data);
                    } else {
                      await SiswaService.create(data);
                    }
                    Navigator.pop(context);
                    _load();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppTheme.headerGradient)),
        title: const Text('Data Siswa'),
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(), backgroundColor: AppTheme.primary, child: const Icon(Icons.add_rounded, color: Colors.white)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Data Siswa', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
              Text('Kelola data siswa sekolah.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
              const SizedBox(height: 16),

              // Search + Filter
              Row(children: [
                Expanded(child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(hintText: 'Cari nama / NISN...', prefixIcon: const Icon(Icons.search_rounded, size: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm))),
                )),
                const SizedBox(width: 8),
                SizedBox(
                  width: 140,
                  child: DropdownButtonFormField<String>(
                    value: _filterKelas.isEmpty ? null : _filterKelas,
                    decoration: const InputDecoration(hintText: 'Kelas', isDense: true),
                    items: [const DropdownMenuItem(value: '', child: Text('Semua')), ..._kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontSize: 12))))],
                    onChanged: (v) { _filterKelas = v ?? ''; _load(); },
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              // Count
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFE3F0FF), borderRadius: BorderRadius.circular(20)),
                child: Text('${list.length} siswa ditemukan', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary)),
              ),
              const SizedBox(height: 12),

              if (_isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              else if (list.isEmpty)
                EmptyState(message: 'Belum ada data siswa.', actionLabel: '+ Tambah siswa', onAction: () => _showForm(), icon: Icons.backpack_rounded)
              else
                ...list.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent])),
                        child: Center(child: Text((s['nama'] ?? '?')[0].toUpperCase(), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s['nama'] ?? '-', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                            Text('NISN: ${s['nisn'] ?? '-'} • ${s['kelas'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                            Text('${s['jk'] ?? '-'} • ${s['status'] ?? 'Aktif'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20), onPressed: () => _showForm(existing: s)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                            title: const Text('Hapus Siswa?'),
                            content: Text('Yakin ingin menghapus ${s['nama']}?'),
                            actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppTheme.danger)))],
                          ));
                          if (confirm == true) { await SiswaService.delete(s['id']); _load(); }
                        },
                      ),
                    ],
                  ),
                )),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lbl(String text) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(text, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)));
}
