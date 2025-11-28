import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; 
import '../services/db_service.dart';
import '../utils/hasher_util.dart';
import '../utils/shared_prefs_util.dart';

// Helper class untuk Custom AppBar
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const GradientAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF1a1a2e), const Color(0xFF0f3460)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class EditProfileScreen extends StatefulWidget {
  final String activeUsername;
  const EditProfileScreen({super.key, required this.activeUsername});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final DbService _dbService = DbService();
  
  // Controllers
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // State variables
  String? _currentPhotoPath;
  int? _userId;
  String? _originalUsername;
  String? _originalEmail;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Ambil data user dari SQLite
  Future<void> _loadUserData() async {
    final userData = await _dbService.getUserByUsername(widget.activeUsername);
    if (userData != null && mounted) {
      setState(() {
        _userId = userData['id'] as int;
        _usernameController.text = userData['username'] as String;
        _emailController.text = userData['email'] as String;
        _currentPhotoPath = userData['photo_path'] as String?;
        _originalUsername = userData['username'] as String?;
        _originalEmail = userData.containsKey('email') ? userData['email'] as String? : null;
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat data pengguna.')),
      );
      Navigator.pop(context);
    }
  }

  // --- Image Picker Logic ---
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null && mounted) {
      setState(() {
        _currentPhotoPath = pickedFile.path;
      });
    }
  }

  Future<void> _showImageSourceActionSheet(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Container(
          color: const Color(0xFF16213e), // Warna background bottom sheet
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white70),
                title: const Text('Ambil Foto (Kamera)', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white70),
                title: const Text('Pilih dari Galeri', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Save Profile Logic ---
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _userId == null) return;

    String newUsername = _usernameController.text;
    String newEmail = _emailController.text;
    String? newHashedPassword;
    
    // Cek duplikasi hanya jika username atau email diubah
    if (newUsername != _originalUsername || newEmail != _originalEmail) {
       if (await _dbService.isUsernameOrEmailExist(newUsername, newEmail)) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Username atau Email sudah digunakan oleh pengguna lain.')),
          );
          return;
       }
    }
    
    // Cek apakah password diubah
    if (_passwordController.text.isNotEmpty) {
      newHashedPassword = HasherUtil.hashPassword(_passwordController.text);
    }

    try {
      final rowsAffected = await _dbService.updateUserProfile(
        id: _userId!,
        newUsername: newUsername,
        newEmail: newEmail,
        newHashedPassword: newHashedPassword,
        newPhotoPath: _currentPhotoPath,
      );

      if (rowsAffected > 0 && mounted) {
        // Update SharedPrefs jika username berubah
        await SharedPrefsUtil.saveLoginSession(newUsername); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.cyan),
        );
        Navigator.pop(context, true); // Kembali ke HomeScreen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui profil. Tidak ada perubahan atau ada masalah database.')),
        );
      }
    } catch (e) {
      print('EDIT PROFILE ERROR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saat menyimpan: Cek konsol log.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return const Scaffold(
        appBar: GradientAppBar(title: 'Edit Profil'),
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
        backgroundColor: Color(0xFF1a1a2e),
      );
    }

    return Scaffold(
      appBar: const GradientAppBar(title: 'Edit Profil'),
      backgroundColor: const Color(0xFF1a1a2e),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- Photo Picker ---
              GestureDetector(
                onTap: () => _showImageSourceActionSheet(context),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white24,
                    border: Border.all(color: Colors.blue.shade400, width: 3),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Gambar Profil
                      if (_currentPhotoPath != null && File(_currentPhotoPath!).existsSync())
                        ClipOval(
                          child: Image.file(
                            File(_currentPhotoPath!),
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        const Icon(Icons.person, size: 60, color: Colors.white70),
                      
                      // Ikon Edit kecil di sudut
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.cyan.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.edit, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- Username ---
              TextFormField(
                controller: _usernameController,
                style: const TextStyle(color: Colors.white),
                validator: (v) => v!.isEmpty ? 'Username wajib diisi' : null,
                decoration: _inputDecoration('Username', Icons.person),
              ),
              const SizedBox(height: 16),

              // --- Email ---
              TextFormField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                validator: (v) => v!.isEmpty || !v.contains('@') ? 'Email tidak valid' : null,
                decoration: _inputDecoration('Email', Icons.email),
              ),
              const SizedBox(height: 16),

              // --- Password (Biarkan kosong jika tidak ingin diubah) ---
              TextFormField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Password Baru (Kosongkan jika tidak diubah)',
                  labelStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                  border: const OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.cyan.shade400, width: 2)),
                  suffixIcon: IconButton(
                    icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
                // Tidak perlu validator karena boleh kosong
              ),
              const SizedBox(height: 30),

              // --- Save Button ---
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: Colors.cyan.shade600,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Helper for Input Decoration
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade400),
      prefixIcon: Icon(icon, color: Colors.grey),
      border: const OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(5),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.cyan.shade400, width: 2),
        borderRadius: BorderRadius.circular(5),
      ),
      errorStyle: const TextStyle(color: Colors.redAccent),
    );
  }
}