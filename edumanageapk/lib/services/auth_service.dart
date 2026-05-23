import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'database_helper.dart';

class AuthService {
  static const String _userIdKey = 'user_id';
  static const String _roleKey = 'user_role';
  static const String _namaKey = 'user_nama';
  static const String _usernameKey = 'user_username';

  static User? _currentUser;
  static User? get currentUser => _currentUser;

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final db = DatabaseHelper();
    final result = await db.loginUser(username, password);

    if (result != null) {
      _currentUser = User.fromMap(result);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_userIdKey, _currentUser!.id!);
      await prefs.setString(_roleKey, _currentUser!.role);
      await prefs.setString(_namaKey, _currentUser!.nama);
      await prefs.setString(_usernameKey, _currentUser!.username);
      return {'success': true, 'message': 'Login berhasil'};
    }

    return {'success': false, 'message': 'Username atau password salah'};
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final db = DatabaseHelper();

    // Check username exists
    final exists = await db.usernameExists(data['username']);
    if (exists) {
      return {'success': false, 'message': 'Username sudah digunakan'};
    }

    // Validate password
    if ((data['password'] as String).length < 6) {
      return {'success': false, 'message': 'Password minimal 6 karakter'};
    }

    try {
      await db.registerUser(data);
      return {'success': true, 'message': 'Akun berhasil dibuat! Silakan login.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal menyimpan data. Coba lagi.'};
    }
  }

  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_userIdKey);
    if (userId != null) {
      final role = prefs.getString(_roleKey) ?? '';
      final nama = prefs.getString(_namaKey) ?? '';
      final username = prefs.getString(_usernameKey) ?? '';
      _currentUser = User(id: userId, username: username, role: role, nama: nama);
      return true;
    }
    return false;
  }
}
