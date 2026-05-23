import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';
import 'dashboard/admin_dashboard.dart';
import 'dashboard/guru_dashboard.dart';
import 'dashboard/siswa_dashboard.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  int _selectedTab = 0; // 0=Admin, 1=Guru, 2=Siswa
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;

  final _roles = ['admin', 'guru', 'siswa'];
  final _tabLabels = ['Admin', 'Guru', 'Siswa'];
  final _tabIcons = [Icons.shield_rounded, Icons.menu_book_rounded, Icons.backpack_rounded];
  final _tabColors = [AppTheme.primary, AppTheme.guruColor, AppTheme.siswaColor];
  final _placeholders = [
    ['Masukkan username admin', 'Masukkan password'],
    ['Masukkan NIP atau username', 'Masukkan password'],
    ['Masukkan NISN atau username', 'Masukkan password'],
  ];
  final _labels = [
    ['Username Admin', 'Password'],
    ['NIP / Username Guru', 'Password'],
    ['NISN / Username Siswa', 'Password'],
  ];
  final _demoAccounts = [
    'Username: admin | Password: admin123',
    'NIP: guru01 | Password: admin123',
    'NISN: siswa01 | Password: admin123',
  ];
  final _buttonLabels = ['Masuk sebagai Admin', 'Masuk sebagai Guru', 'Masuk sebagai Siswa'];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Username dan password harus diisi');
      return;
    }
    setState(() { _isLoading = true; _errorMessage = null; });
    final result = await AuthService.login(_usernameController.text.trim(), _passwordController.text);
    if (!mounted) return;
    if (result['success'] == true) {
      Widget destination;
      switch (AuthService.currentUser!.role) {
        case 'admin': destination = const AdminDashboard(); break;
        case 'guru': destination = const GuruDashboard(); break;
        default: destination = const SiswaDashboard();
      }
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destination));
    } else {
      setState(() { _isLoading = false; _errorMessage = result['message']; });
    }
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
                const SizedBox(height: 20),
                // Back to home area (empty in APK)
                const SizedBox(height: 20),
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
                Text('Sistem Manajemen Sekolah Digital', style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                const SizedBox(height: 32),

                // Login Card
                SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(32),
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
                                onTap: () => setState(() { _selectedTab = i; _errorMessage = null; }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == i ? _tabColors[i] : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: _selectedTab == i ? [BoxShadow(color: _tabColors[i].withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 2))] : null,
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

                        const SizedBox(height: 24),

                        // Error message
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: AppTheme.danger, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_errorMessage!, style: GoogleFonts.inter(fontSize: 13, color: AppTheme.danger))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Username
                        Text(_labels[_selectedTab][0], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(hintText: _placeholders[_selectedTab][0]),
                        ),
                        const SizedBox(height: 16),

                        // Password
                        Text(_labels[_selectedTab][1], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onSubmitted: (_) => _login(),
                          decoration: InputDecoration(
                            hintText: _placeholders[_selectedTab][1],
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppTheme.textMuted, size: 20),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Login Button
                        GradientButton(
                          text: _buttonLabels[_selectedTab],
                          onPressed: _login,
                          isLoading: _isLoading,
                          gradient: LinearGradient(colors: [_tabColors[_selectedTab], _tabColors[_selectedTab].withValues(alpha: 0.8)]),
                        ),

                        const SizedBox(height: 16),

                        // Demo accounts
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.info_outline, size: 14, color: AppTheme.textPrimary),
                                  const SizedBox(width: 4),
                                  Text('Demo:', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(_demoAccounts[_selectedTab], style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Register link
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Belum punya akun? ', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textMuted)),
                              GestureDetector(
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                                child: Text('Daftar di sini', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
}
