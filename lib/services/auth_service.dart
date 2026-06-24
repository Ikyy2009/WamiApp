import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _usernameKey = 'username';
  static const String _namaKey = 'nama_pemilik';
  static const String _namaWarungKey = 'nama_warung';
  static const String _alamatKey = 'alamat_warung';
  static const String _nohpKey = 'nohp_warung';
  static const String _passwordKey = 'password';
  static const String _fotoProfilKey = 'foto_profil';
  static const String _targetHarianKey = 'target_harian';

  static const String _defaultUsername = 'admin';
  static const String _defaultPassword = 'warung123';
  static const String _defaultNama = 'Pak Budi';
  static const String _defaultNamaWarung = 'Warung Bu Ani';
  static const String _defaultAlamat = 'Jl. Pasar No.5';
  static const String _defaultNoHp = '08123456789';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString(_passwordKey) ?? _defaultPassword;
    final savedUsername = prefs.getString(_usernameKey) ?? _defaultUsername;
    if (username == savedUsername && password == savedPassword) {
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_usernameKey, username);
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
  }

  static Future<String> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_namaKey) ?? _defaultNama;
  }

  static Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey) ?? _defaultUsername;
  }

  static Future<String> getNamaWarung() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_namaWarungKey) ?? _defaultNamaWarung;
  }

  static Future<String> getAlamat() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_alamatKey) ?? _defaultAlamat;
  }

  static Future<String> getNoHp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nohpKey) ?? _defaultNoHp;
  }

  static Future<String?> getFotoProfil() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fotoProfilKey);
  }

  static Future<void> saveFotoProfil(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fotoProfilKey, path);
  }

  static Future<int> getTargetHarian() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_targetHarianKey) ?? 0;
  }

  static Future<void> saveTargetHarian(int target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_targetHarianKey, target);
  }

  static Future<void> updateProfil({
    required String nama,
    required String namaWarung,
    required String alamat,
    required String nohp,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_namaKey, nama);
    await prefs.setString(_namaWarungKey, namaWarung);
    await prefs.setString(_alamatKey, alamat);
    await prefs.setString(_nohpKey, nohp);
  }

  static Future<bool> gantiPassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPassword = prefs.getString(_passwordKey) ?? _defaultPassword;
    if (oldPassword == savedPassword) {
      await prefs.setString(_passwordKey, newPassword);
      return true;
    }
    return false;
  }
}
