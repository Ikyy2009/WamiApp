import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/backup_service.dart';
import 'login_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final _namaController = TextEditingController();
  final _namaWarungController = TextEditingController();
  final _alamatController = TextEditingController();
  final _nohpController = TextEditingController();
  final _usernameController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _oldPasswordVisible = false;
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;
  String? _fotoPath;
  bool _isBackingUp = false;
  String _backupStatus = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _namaWarungController.dispose();
    _alamatController.dispose();
    _nohpController.dispose();
    _usernameController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final nama = await AuthService.getNama();
    final username = await AuthService.getUsername();
    final namaWarung = await AuthService.getNamaWarung();
    final alamat = await AuthService.getAlamat();
    final nohp = await AuthService.getNoHp();
    final foto = await AuthService.getFotoProfil();
    setState(() {
      _namaController.text = nama;
      _usernameController.text = username;
      _namaWarungController.text = namaWarung;
      _alamatController.text = alamat;
      _nohpController.text = nohp;
      _fotoPath = foto;
      _isLoading = false;
    });
  }

  Future<void> _pilihFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      await AuthService.saveFotoProfil(picked.path);
      setState(() => _fotoPath = picked.path);
      _showSnackbar('Foto profil berhasil diupdate! 📸');
    }
  }

  Future<void> _simpanProfil() async {
    if (_namaController.text.isEmpty || _namaWarungController.text.isEmpty) {
      _showSnackbar('Nama dan nama warung tidak boleh kosong!', isError: true);
      return;
    }
    setState(() => _isSaving = true);
    await AuthService.updateProfil(
      nama: _namaController.text.trim(),
      namaWarung: _namaWarungController.text.trim(),
      alamat: _alamatController.text.trim(),
      nohp: _nohpController.text.trim(),
    );
    setState(() => _isSaving = false);
    _showSnackbar('Profil berhasil disimpan! ✅');
  }

  Future<void> _gantiPassword() async {
    if (_oldPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackbar('Semua field password harus diisi!', isError: true);
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showSnackbar('Password baru tidak cocok!', isError: true);
      return;
    }
    if (_newPasswordController.text.length < 6) {
      _showSnackbar('Password minimal 6 karakter!', isError: true);
      return;
    }
    final success = await AuthService.gantiPassword(
      oldPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (success) {
      _oldPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      _showSnackbar('Password berhasil diubah! ✅');
    } else {
      _showSnackbar('Password lama salah!', isError: true);
    }
  }

  Future<void> _jalankanBackup() async {
    setState(() {
      _isBackingUp = true;
      _backupStatus = '';
    });
    final result = await BackupService.backup();
    setState(() {
      _isBackingUp = false;
      if (result.success) {
        _backupStatus =
            '✅ Berhasil! ${result.jumlahTransaksi} transaksi disimpan\n'
            '📁 Downloads/WamiApp/';
      } else {
        _backupStatus = '❌ Gagal: ${result.error}';
      }
    });
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFFF97316),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pengaturan Akun',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF97316)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar Section
                  _buildAvatarSection(),
                  const SizedBox(height: 24),

                  // Identitas
                  _buildSectionTitle('👤 Identitas Pemilik'),
                  const SizedBox(height: 12),
                  _buildCard(children: [
                    _buildTextField(
                      controller: _namaController,
                      label: 'Nama Pemilik',
                      hint: 'cth: Pak Budi',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _usernameController,
                      label: 'Username',
                      hint: 'Username untuk login',
                      icon: Icons.alternate_email,
                      enabled: false,
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Info Warung
                  _buildSectionTitle('🏪 Info Warung'),
                  const SizedBox(height: 12),
                  _buildCard(children: [
                    _buildTextField(
                      controller: _namaWarungController,
                      label: 'Nama Warung',
                      hint: 'cth: Warung Bu Ani',
                      icon: Icons.storefront_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _alamatController,
                      label: 'Alamat Warung',
                      hint: 'cth: Jl. Pasar No.5',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _nohpController,
                      label: 'Nomor HP',
                      hint: 'cth: 08123456789',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                  ]),
                  const SizedBox(height: 16),

                  // Simpan Profil
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _simpanProfil,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save_outlined,
                              color: Colors.white),
                      label: Text(
                        _isSaving ? 'Menyimpan...' : 'Simpan Profil',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Keamanan
                  _buildSectionTitle('🔐 Keamanan'),
                  const SizedBox(height: 12),
                  _buildCard(children: [
                    _buildPasswordField(
                      controller: _oldPasswordController,
                      label: 'Password Lama',
                      isVisible: _oldPasswordVisible,
                      onToggle: () => setState(
                          () => _oldPasswordVisible = !_oldPasswordVisible),
                    ),
                    const SizedBox(height: 16),
                    _buildPasswordField(
                      controller: _newPasswordController,
                      label: 'Password Baru',
                      isVisible: _newPasswordVisible,
                      onToggle: () => setState(
                          () => _newPasswordVisible = !_newPasswordVisible),
                    ),
                    const SizedBox(height: 16),
                    _buildPasswordField(
                      controller: _confirmPasswordController,
                      label: 'Konfirmasi Password Baru',
                      isVisible: _confirmPasswordVisible,
                      onToggle: () => setState(() =>
                          _confirmPasswordVisible = !_confirmPasswordVisible),
                    ),
                  ]),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _gantiPassword,
                      icon: const Icon(Icons.lock_outline, color: Colors.white),
                      label: const Text('Ganti Password',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ─── BACKUP SECTION ───
                  _buildSectionTitle('💾 Backup Data'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 6),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0E6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.backup_outlined,
                                  color: Color(0xFFF97316), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Backup Transaksi',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  Text(
                                    'Simpan ke Downloads/WamiApp\ndalam format .xlsx & .csv',
                                    style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Info auto backup
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: Color(0xFF16A34A), size: 16),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Auto backup aktif — file diperbarui otomatis setiap transaksi',
                                  style: TextStyle(
                                      color: Color(0xFF16A34A), fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (_backupStatus.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _backupStatus.startsWith('✅')
                                  ? const Color(0xFFE8F5E9)
                                  : const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _backupStatus,
                              style: TextStyle(
                                fontSize: 12,
                                color: _backupStatus.startsWith('✅')
                                    ? const Color(0xFF16A34A)
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isBackingUp ? null : _jalankanBackup,
                            icon: _isBackingUp
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.download_outlined,
                                    color: Colors.white),
                            label: Text(
                              _isBackingUp ? 'Menyimpan...' : 'Backup Sekarang',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF97316),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                              disabledBackgroundColor: Colors.grey.shade300,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Info Aplikasi
                  _buildSectionTitle('ℹ️ Informasi Aplikasi'),
                  const SizedBox(height: 12),
                  _buildCard(children: [
                    _buildInfoRow('Versi Aplikasi', 'WamiApp v1.0.0'),
                    const Divider(height: 24),
                    _buildInfoRow('Dibuat oleh', 'Tim WamiApp'),
                    const Divider(height: 24),
                    _buildInfoRow('Platform', 'Flutter (Android)'),
                  ]),
                  const SizedBox(height: 28),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _showLogoutDialog,
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text('Keluar dari Aplikasi',
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF97316),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF97316).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _fotoPath != null
                      ? Image.file(File(_fotoPath!),
                          width: 100, height: 100, fit: BoxFit.cover)
                      : const Icon(Icons.person, color: Colors.white, size: 56),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pilihFoto,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade200, width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.camera_alt_outlined,
                        size: 16, color: Color(0xFFF97316)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_namaController.text,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('@${_usernameController.text}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold));
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon: Icon(icon,
                color: enabled ? const Color(0xFFF97316) : Colors.grey),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade50,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFFF97316), width: 2)),
            disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200)),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: !isVisible,
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon:
                const Icon(Icons.lock_outline, color: Color(0xFFF97316)),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.grey,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Color(0xFFF97316), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
