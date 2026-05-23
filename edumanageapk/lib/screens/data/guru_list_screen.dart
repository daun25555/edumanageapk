import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/custom_widgets.dart';

class GuruListScreen extends StatefulWidget {
  const GuruListScreen({super.key});
  @override
  State<GuruListScreen> createState() => _GuruListScreenState();
}

class _GuruListScreenState extends State<GuruListScreen> {
  final _jkList = ['Laki-laki', 'Perempuan'];
  final _agamaList = ['Islam', 'Kristen', 'Katolik', 'Hindu', 'Budha', 'Konghucu'];
  final _pendidikanList = ['S1', 'S2', 'S3', 'D3', 'D4'];
  final _statusKepegawaianList = ['PNS', 'PPPK', 'Honorer', 'GTY', 'GTT'];

  List<Map<String, dynamic>> _guruList = [];
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await GuruService.getAll();
    if (!mounted) return;
    setState(() { _guruList = data; _isLoading = false; });
  }

  List<Map<String, dynamic>> get _filtered {
    if (_searchQuery.isEmpty) return _guruList;
    final q = _searchQuery.toLowerCase();
    return _guruList.where((g) =>
      (g['nama'] ?? '').toString().toLowerCase().contains(q) ||
      (g['nip'] ?? '').toString().toLowerCase().contains(q) ||
      (g['mapel'] ?? '').toString().toLowerCase().contains(q)
    ).toList();
  }

  void _showForm({Map<String, dynamic>? existing}) {
    final isEdit = existing != null;
    final namaCtrl = TextEditingController(text: existing?['nama'] ?? '');
    final nipCtrl = TextEditingController(text: existing?['nip'] ?? '');
    final nuptkCtrl = TextEditingController(text: existing?['nuptk'] ?? '');
    final tmptLahirCtrl = TextEditingController(text: existing?['tempat_lahir'] ?? '');
    final tglLahirCtrl = TextEditingController(text: existing?['tgl_lahir'] ?? '');
    final mapelCtrl = TextEditingController(text: existing?['mapel'] ?? '');
    final jabatanCtrl = TextEditingController(text: existing?['jabatan'] ?? '');
    final tmtCtrl = TextEditingController(text: existing?['tmt'] ?? '');
    final hpCtrl = TextEditingController(text: existing?['hp'] ?? '');
    final emailCtrl = TextEditingController(text: existing?['email'] ?? '');
    final alamatCtrl = TextEditingController(text: existing?['alamat'] ?? '');
    String jk = existing?['jk'] ?? 'Laki-laki';
    String agama = existing?['agama'] ?? 'Islam';
    String pendidikan = existing?['pendidikan'] ?? 'S1';
    String statusKepegawaian = existing?['status_kepegawaian'] ?? 'PNS';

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
                Text(isEdit ? 'Edit Guru' : 'Tambah Guru Baru', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                _lbl('Nama Lengkap *'), TextField(controller: namaCtrl, decoration: const InputDecoration(hintText: 'Nama lengkap guru')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('NIP'), TextField(controller: nipCtrl, decoration: const InputDecoration(hintText: 'NIP'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('NUPTK'), TextField(controller: nuptkCtrl, decoration: const InputDecoration(hintText: 'NUPTK'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Jenis Kelamin'), DropdownButtonFormField<String>(value: jk, items: _jkList.map((j) => DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => jk = v ?? 'Laki-laki'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Agama'), DropdownButtonFormField<String>(value: agama, items: _agamaList.map((a) => DropdownMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => agama = v ?? 'Islam'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Tempat Lahir'), TextField(controller: tmptLahirCtrl, decoration: const InputDecoration(hintText: 'Kota'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Tanggal Lahir'), TextField(controller: tglLahirCtrl, decoration: const InputDecoration(hintText: 'yyyy-mm-dd'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Pendidikan'), DropdownButtonFormField<String>(value: pendidikan, items: _pendidikanList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => setModalState(() => pendidikan = v ?? 'S1'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Status Kepegawaian'), DropdownButtonFormField<String>(value: statusKepegawaian, items: _statusKepegawaianList.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(), onChanged: (v) => setModalState(() => statusKepegawaian = v ?? 'PNS'))])),
                ]),
                const SizedBox(height: 10),
                _lbl('Mata Pelajaran'), TextField(controller: mapelCtrl, decoration: const InputDecoration(hintText: 'Mata pelajaran diampu')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Jabatan'), TextField(controller: jabatanCtrl, decoration: const InputDecoration(hintText: 'Jabatan'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('TMT'), TextField(controller: tmtCtrl, decoration: const InputDecoration(hintText: 'yyyy-mm-dd'))])),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('No. HP'), TextField(controller: hpCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '08xx'))])),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Email'), TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'email@'))])),
                ]),
                const SizedBox(height: 10),
                _lbl('Alamat'), TextField(controller: alamatCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Alamat lengkap')),
                const SizedBox(height: 20),
                GradientButton(
                  text: isEdit ? 'Update Guru' : 'Simpan Guru',
                  icon: Icons.save_rounded,
                  onPressed: () async {
                    if (namaCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama wajib diisi')));
                      return;
                    }
                    final data = {
                      'nip': nipCtrl.text.trim(), 'nuptk': nuptkCtrl.text.trim(), 'nama': namaCtrl.text.trim(),
                      'jk': jk, 'tempat_lahir': tmptLahirCtrl.text.trim(), 'tgl_lahir': tglLahirCtrl.text.trim(),
                      'agama': agama, 'pendidikan': pendidikan, 'mapel': mapelCtrl.text.trim(),
                      'jabatan': jabatanCtrl.text.trim(), 'status_kepegawaian': statusKepegawaian,
                      'tmt': tmtCtrl.text.trim(), 'hp': hpCtrl.text.trim(), 'email': emailCtrl.text.trim(),
                      'alamat': alamatCtrl.text.trim(),
                    };
                    if (isEdit) {
                      await GuruService.update(existing['id'], data);
                    } else {
                      await GuruService.create(data);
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
        title: const Text('Data Guru'),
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
              Text('Data Guru', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800)),
              Text('Kelola data guru dan tenaga pengajar.', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textMuted)),
              const SizedBox(height: 16),

              // Search
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(hintText: 'Cari nama / NIP / mapel...', prefixIcon: const Icon(Icons.search_rounded, size: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm))),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
                child: Text('${list.length} guru ditemukan', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.success)),
              ),
              const SizedBox(height: 12),

              if (_isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
              else if (list.isEmpty)
                EmptyState(message: 'Belum ada data guru.', actionLabel: '+ Tambah guru', onAction: () => _showForm(), icon: Icons.people_rounded)
              else
                ...list.map((g) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [AppTheme.guruColor, Color(0xFF039BE5)])),
                        child: Center(child: Text((g['nama'] ?? '?')[0].toUpperCase(), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g['nama'] ?? '-', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                            Text('NIP: ${g['nip'] ?? '-'} • ${g['mapel'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                            Text('${g['jabatan'] ?? '-'} • ${g['status_kepegawaian'] ?? '-'}', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.edit_rounded, color: AppTheme.primary, size: 20), onPressed: () => _showForm(existing: g)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 20),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                            title: const Text('Hapus Guru?'),
                            content: Text('Yakin ingin menghapus ${g['nama']}?'),
                            actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppTheme.danger)))],
                          ));
                          if (confirm == true) { await GuruService.delete(g['id']); _load(); }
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
