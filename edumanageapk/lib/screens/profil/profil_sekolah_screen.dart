import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../services/auth_service.dart';
import '../../models/models.dart';
import '../../widgets/custom_widgets.dart';

class ProfilSekolahScreen extends StatefulWidget {
  const ProfilSekolahScreen({super.key});
  @override
  State<ProfilSekolahScreen> createState() => _ProfilSekolahScreenState();
}

class _ProfilSekolahScreenState extends State<ProfilSekolahScreen> {
  ProfilSekolah? _profil;
  bool _isLoading = true;

  // Form Controllers for Editing
  final _namaSekolahCtrl = TextEditingController();
  final _npsnCtrl = TextEditingController();
  final _jenisSekolahCtrl = TextEditingController();
  final _akreditasiCtrl = TextEditingController();
  final _tahunBerdiriCtrl = TextEditingController();
  final _kurikulumCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _faxCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _jamOperasionalCtrl = TextEditingController();
  final _visiCtrl = TextEditingController();
  final _misiCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  @override
  void dispose() {
    _namaSekolahCtrl.dispose();
    _npsnCtrl.dispose();
    _jenisSekolahCtrl.dispose();
    _akreditasiCtrl.dispose();
    _tahunBerdiriCtrl.dispose();
    _kurikulumCtrl.dispose();
    _alamatCtrl.dispose();
    _teleponCtrl.dispose();
    _faxCtrl.dispose();
    _emailCtrl.dispose();
    _websiteCtrl.dispose();
    _jamOperasionalCtrl.dispose();
    _visiCtrl.dispose();
    _misiCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfil() async {
    final profil = await ProfilService.get();
    if (!mounted) return;
    setState(() { 
      _profil = profil; 
      _isLoading = false; 
      if (profil != null) {
        _populateControllers(profil);
      }
    });
  }

  void _populateControllers(ProfilSekolah p) {
    _namaSekolahCtrl.text = p.namaSekolah;
    _npsnCtrl.text = p.npsn ?? '';
    _jenisSekolahCtrl.text = p.jenisSekolah ?? '';
    _akreditasiCtrl.text = p.akreditasi ?? '';
    _tahunBerdiriCtrl.text = p.tahunBerdiri ?? '';
    _kurikulumCtrl.text = p.kurikulum ?? '';
    _alamatCtrl.text = p.alamat ?? '';
    _teleponCtrl.text = p.telepon ?? '';
    _faxCtrl.text = p.fax ?? '';
    _emailCtrl.text = p.email ?? '';
    _websiteCtrl.text = p.website ?? '';
    _jamOperasionalCtrl.text = p.jamOperasional ?? '';
    _visiCtrl.text = p.visi ?? '';
    _misiCtrl.text = p.misi ?? '';
  }

  Future<void> _saveProfil() async {
    if (_namaSekolahCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama sekolah wajib diisi'), backgroundColor: AppTheme.danger),
      );
      return;
    }

    final data = {
      'nama_sekolah': _namaSekolahCtrl.text.trim(),
      'npsn': _npsnCtrl.text.trim(),
      'jenis_sekolah': _jenisSekolahCtrl.text.trim(),
      'akreditasi': _akreditasiCtrl.text.trim(),
      'tahun_berdiri': _tahunBerdiriCtrl.text.trim(),
      'kurikulum': _kurikulumCtrl.text.trim(),
      'alamat': _alamatCtrl.text.trim(),
      'telepon': _teleponCtrl.text.trim(),
      'fax': _faxCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'website': _websiteCtrl.text.trim(),
      'jam_operasional': _jamOperasionalCtrl.text.trim(),
      'visi': _visiCtrl.text.trim(),
      'misi': _misiCtrl.text.trim(),
    };

    await ProfilService.update(data);
    if (!mounted) return;

    Navigator.pop(context); // Close bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil sekolah berhasil diperbarui!'), backgroundColor: AppTheme.success),
    );
    _loadProfil();
  }

  void _showEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Edit Profil Sekolah', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nama Sekolah', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _namaSekolahCtrl, decoration: const InputDecoration(hintText: 'Nama Sekolah')),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('NPSN', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _npsnCtrl, decoration: const InputDecoration(hintText: 'NPSN')),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Akreditasi', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _akreditasiCtrl, decoration: const InputDecoration(hintText: 'Akreditasi (e.g. A)')),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Jenis Sekolah', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _jenisSekolahCtrl, decoration: const InputDecoration(hintText: 'e.g. SMK')),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Tahun Berdiri', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _tahunBerdiriCtrl, decoration: const InputDecoration(hintText: 'Tahun Berdiri')),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Text('Kurikulum', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _kurikulumCtrl, decoration: const InputDecoration(hintText: 'e.g. Kurikulum Merdeka')),
                        const SizedBox(height: 16),

                        Text('Alamat', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _alamatCtrl, maxLines: 2, decoration: const InputDecoration(hintText: 'Alamat Sekolah')),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Telepon', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _teleponCtrl, decoration: const InputDecoration(hintText: 'Nomor Telepon')),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Fax', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  TextField(controller: _faxCtrl, decoration: const InputDecoration(hintText: 'Nomor Fax')),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Text('Email Sekolah', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _emailCtrl, decoration: const InputDecoration(hintText: 'Email')),
                        const SizedBox(height: 16),

                        Text('Website Sekolah', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _websiteCtrl, decoration: const InputDecoration(hintText: 'Website')),
                        const SizedBox(height: 16),

                        Text('Jam Operasional', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _jamOperasionalCtrl, decoration: const InputDecoration(hintText: 'Jam Operasional')),
                        const SizedBox(height: 16),

                        Text('Visi Sekolah', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _visiCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Visi')),
                        const SizedBox(height: 16),

                        Text('Misi Sekolah (Pisahkan baris baru untuk tiap poin)', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        TextField(controller: _misiCtrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Misi')),
                        const SizedBox(height: 24),

                        GradientButton(
                          text: 'Simpan Perubahan',
                          onPressed: _saveProfil,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final p = _profil;
    if (p == null) return const EmptyState(message: 'Data profil sekolah tidak tersedia.');

    final misiList = (p.misi ?? '').split('\n').where((m) => m.trim().isNotEmpty).toList();
    final isAdmin = AuthService.currentUser?.role == 'admin';

    return Scaffold(
      backgroundColor: AppTheme.background,
      floatingActionButton: isAdmin 
          ? FloatingActionButton.extended(
              onPressed: _showEditSheet,
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: Text('Edit Profil', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _loadProfil,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.primaryDark, AppTheme.primaryLight]),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  boxShadow: AppTheme.elevatedShadow,
                ),
                child: Stack(
                  children: [
                    Positioned(top: -40, right: -40, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.school_rounded, color: Colors.white, size: 28),
                          const SizedBox(width: 12),
                          Expanded(child: Text(p.namaSekolah, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white))),
                        ]),
                        const SizedBox(height: 8),
                        Text('Profil dan Informasi Sekolah', style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withValues(alpha: 0.8))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Info Cards
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Informasi Sekolah', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    _infoRow('Nama Sekolah', p.namaSekolah),
                    _infoRow('NPSN', p.npsn ?? '-'),
                    _infoRow('Jenis Sekolah', p.jenisSekolah ?? '-'),
                    _infoRow('Akreditasi', p.akreditasi ?? '-'),
                    _infoRow('Tahun Berdiri', p.tahunBerdiri ?? '-'),
                    _infoRow('Kurikulum', p.kurikulum ?? '-'),
                    _infoRow('Alamat', p.alamat ?? '-'),
                    _infoRow('Telepon', p.telepon ?? '-'),
                    _infoRow('Fax', p.fax ?? '-'),
                    _infoRow('Email', p.email ?? '-'),
                    _infoRow('Website', p.website ?? '-'),
                    _infoRow('Jam Operasional', p.jamOperasional ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Visi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFE3F0FF), Color(0xFFF0F8FF)]),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  border: Border.all(color: AppTheme.border, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.visibility_rounded, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('Visi', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                    ]),
                    const SizedBox(height: 12),
                    Text(p.visi ?? '-', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textPrimary, height: 1.7)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Misi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFE3F0FF), Color(0xFFF0F8FF)]),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  border: Border.all(color: AppTheme.border, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.flag_rounded, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text('Misi', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                    ]),
                    const SizedBox(height: 12),
                    ...misiList.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('✦ ', style: GoogleFonts.inter(color: AppTheme.primary, fontSize: 14)),
                          Expanded(child: Text(m.trim(), style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textPrimary, height: 1.6))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Struktur Organisasi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppTheme.radius), border: Border.all(color: AppTheme.border), boxShadow: AppTheme.cardShadow),
                child: Column(
                  children: [
                    Text('Struktur Organisasi', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 20),
                    _orgNode('Kepala Sekolah', 'Pimpinan Tertinggi', true),
                    _orgConnector(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(child: _orgNode('Wakil Kurikulum', 'Bidang Akademik', false)),
                        const SizedBox(width: 8),
                        Expanded(child: _orgNode('Wakil Kesiswaan', 'Bidang Siswa', false)),
                      ],
                    ),
                    _orgConnector(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(child: _orgNode('Tata Usaha', 'Administrasi', false)),
                        const SizedBox(width: 8),
                        Expanded(child: _orgNode('Guru & Staff', 'Tenaga Pengajar', false)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80), // Extra space for FAB
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMuted))),
          const Text(': ', style: TextStyle(color: AppTheme.textMuted)),
          Expanded(child: Text(value, style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _orgNode(String title, String sub, bool isPrimary) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: isPrimary ? const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]) : const LinearGradient(colors: [Colors.white, Color(0xFFE3F0FF)]),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: isPrimary ? null : Border.all(color: AppTheme.border, width: 1.5),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: isPrimary ? Colors.white : AppTheme.primary), textAlign: TextAlign.center),
          Text(sub, style: GoogleFonts.inter(fontSize: 10, color: isPrimary ? Colors.white.withValues(alpha: 0.8) : AppTheme.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _orgConnector() {
    return Container(width: 2, height: 20, color: AppTheme.border, margin: const EdgeInsets.symmetric(vertical: 4));
  }
}
