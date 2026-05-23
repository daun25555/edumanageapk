import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _selectedTab = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Shared controllers
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _password2Controller = TextEditingController();
  // Role-specific
  final _nipController = TextEditingController();
  final _nisnController = TextEditingController();
  String _selectedKelas = '';

  final _tabLabels = ['Admin', 'Guru', 'Siswa'];
  final _tabIcons = [Icons.shield_rounded, Icons.menu_book_rounded, Icons.backpack_rounded];
  final _tabColors = [AppTheme.primary, AppTheme.guruColor, AppTheme.siswaColor];

  final _kelasList = [
    'X DKV 1', 'X DKV 2', 'XI DKV 1', 'XI DKV 2', 'XII DKV 1', 'XII DKV 2',
    'X Animasi 1', 'XI Animasi 1', 'XII Animasi 1',
    'X PPLG 1', 'X PPLG 2', 'XI PPLG 1', 'XI PPLG 2', 'XII PPLG 1', 'XII PPLG 2',
    'X TJKT 1', 'XI TJKT 1', 'XII TJKT 1',
  ];

  double _passwordStrength = 0;
  Color _strengthColor = Colors.transparent;

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _password2Controller.dispose();
    _nipController.dispose();
    _nisnController.dispose();
    super.dispose();
  }

  void _checkStrength(String val) {
    int score = 0;
    if (val.length >= 6) score++;
    if (val.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(val)) score++;
    if (RegExp(r'[0-9]').hasMatch(val)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(val)) score++;
    final colors = [const Color(0xFFE53935), const Color(0xFFFB8C00), const Color(0xFFFDD835), AppTheme.siswaColor, AppTheme.primary];
    setState(() {
      _passwordStrength = val.isEmpty ? 0 : (score / 5).clamp(0.1, 1.0);
      _strengthColor = val.isEmpty ? Colors.transparent : colors[(score - 1).clamp(0, 4)];
    });
  }

  Future<void> _register() async {
    final roles = ['admin', 'guru', 'siswa'];
    if (_namaController.text.isEmpty || _usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() { _errorMessage = 'Semua field wajib diisi.'; _successMessage = null; });
      return;
    }
    if (_passwordController.text.length < 6) {
      setState(() { _errorMessage = 'Password minimal 6 karakter.'; _successMessage = null; });
      return;
    }
    if (_passwordController.text != _password2Controller.text) {
      setState(() { _errorMessage = 'Konfirmasi password tidak cocok.'; _successMessage = null; });
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; _successMessage = null; });

    final data = <String, dynamic>{
      'nama': _namaController.text.trim(),
      'username': _usernameController.text.trim(),
      'password': _passwordController.text,
      'role': roles[_selectedTab],
      'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
    };

    final result = await AuthService.register(data);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _successMessage = result['message'];
        _errorMessage = null;
        _namaController.clear(); _usernameController.clear(); _emailController.clear();
        _passwordController.clear(); _password2Controller.clear();
        _nipController.clear(); _nisnController.clear();
        _passwordStrength = 0;
      } else {
        _errorMessage = result['message'];
        _successMessage = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_rounded, color: Colors.white.withValues(alpha: 0.75), size: 18),
                          const SizedBox(width: 6),
                          Text('Kembali ke Login', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.75))),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Logo
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8))],
                  ),
                  child: const Icon(Icons.school_rounded, size: 30, color: Colors.white),
                ),
                const SizedBox(height: 14),
                RichText(text: TextSpan(children: [
                  TextSpan(text: 'Edu', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                  TextSpan(text: 'Manage', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.accentLight)),
                ])),
                Text('Daftar Akun Baru', style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                const SizedBox(height: 24),

                // Register Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 64, offset: const Offset(0, 24))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Role Tabs
                      Container(
                        decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: List.generate(3, (i) => Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() { _selectedTab = i; _errorMessage = null; _successMessage = null; }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _selectedTab == i ? _tabColors[i] : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: _selectedTab == i ? [BoxShadow(color: _tabColors[i].withValues(alpha: 0.25), blurRadius: 8)] : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(_tabIcons[i], size: 16, color: _selectedTab == i ? Colors.white : AppTheme.textMuted),
                                    const SizedBox(width: 4),
                                    Text(_tabLabels[i], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _selectedTab == i ? Colors.white : AppTheme.textMuted)),
                                  ],
                                ),
                              ),
                            ),
                          )),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Alerts
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFEF9A9A))),
                          child: Text(_errorMessage!, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.danger)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_successMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFA5D6A7))),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_successMessage!, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.success))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Nama Lengkap
                      _fieldLabel('Nama Lengkap'),
                      TextField(controller: _namaController, decoration: InputDecoration(hintText: 'Nama lengkap ${_tabLabels[_selectedTab].toLowerCase()}')),
                      const SizedBox(height: 14),

                      // NIP (Guru only)
                      if (_selectedTab == 1) ...[
                        _fieldLabel('NIP'),
                        TextField(controller: _nipController, decoration: const InputDecoration(hintText: 'Nomor Induk Pegawai')),
                        Text('Digunakan sebagai username jika tidak diisi username', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                        const SizedBox(height: 14),
                      ],

                      // NISN (Siswa only)
                      if (_selectedTab == 2) ...[
                        _fieldLabel('NISN'),
                        TextField(controller: _nisnController, decoration: const InputDecoration(hintText: 'Nomor Induk Siswa Nasional')),
                        const SizedBox(height: 14),
                        // Kelas
                        _fieldLabel('Kelas'),
                        DropdownButtonFormField<String>(
                          value: _selectedKelas.isEmpty ? null : _selectedKelas,
                          decoration: const InputDecoration(hintText: '-- Pilih Kelas --'),
                          items: _kelasList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                          onChanged: (v) => setState(() => _selectedKelas = v ?? ''),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Username
                      _fieldLabel('Username'),
                      TextField(controller: _usernameController, decoration: const InputDecoration(hintText: 'Buat username unik')),
                      Text('Huruf kecil, angka, tanpa spasi', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                      const SizedBox(height: 14),

                      // Email
                      _fieldLabel('Email (opsional)'),
                      TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'email@sekolah.sch.id')),
                      const SizedBox(height: 14),

                      // Password
                      _fieldLabel('Password'),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        onChanged: _checkStrength,
                        decoration: const InputDecoration(hintText: 'Min. 6 karakter'),
                      ),
                      const SizedBox(height: 6),
                      // Strength bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 4,
                          width: MediaQuery.of(context).size.width * _passwordStrength * 0.6,
                          color: _strengthColor,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Konfirmasi Password
                      _fieldLabel('Konfirmasi Password'),
                      TextField(controller: _password2Controller, obscureText: true, decoration: const InputDecoration(hintText: 'Ulangi password')),
                      const SizedBox(height: 20),

                      // Register Button
                      GradientButton(
                        text: 'Daftar sebagai ${_tabLabels[_selectedTab]}',
                        onPressed: _register,
                        isLoading: _isLoading,
                        icon: _tabIcons[_selectedTab],
                        gradient: LinearGradient(colors: [_tabColors[_selectedTab], _tabColors[_selectedTab].withValues(alpha: 0.8)]),
                      ),

                      const SizedBox(height: 16),
                      // Divider
                      Row(
                        children: [
                          Expanded(child: Container(height: 1, color: AppTheme.border)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('atau', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted))),
                          Expanded(child: Container(height: 1, color: AppTheme.border)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Sudah punya akun? ', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textMuted)),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text('Masuk di sini', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('© 2025 EduManage – Sistem Manajemen Sekolah', style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
    );
  }
}
