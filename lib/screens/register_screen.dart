import 'package:flutter/material.dart';
import '../utils/shared_prefs_util.dart';
import '../services/db_service.dart';
import '../utils/hasher_util.dart';
import 'main_screen_container.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>(); 
  
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final DbService _dbService = DbService();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  void _showSnackbar(BuildContext context, String message, {Color color = Colors.redAccent}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _register(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      _showSnackbar(context, 'Mohon perbaiki isian form yang salah.');
      return;
    }
    
    final inputUsername = _usernameController.text;
    final inputEmail = _emailController.text;
    final inputPassword = _passwordController.text;

    try {
      if (await _dbService.isUsernameOrEmailExist(inputUsername, inputEmail)) {
          _showSnackbar(context, 'Register Gagal: Username atau Email sudah terdaftar.');
          return;
      }

      final hashedPassword = HasherUtil.hashPassword(inputPassword);
      final id = await _dbService.registerUser(inputUsername, inputEmail, hashedPassword);

      if (id != -1) {
        await SharedPrefsUtil.saveLoginSession(inputUsername);
        if (mounted) { 
          _showSnackbar(context, 'Register Berhasil! Selamat datang!', color: Colors.cyan);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainScreenContainer()),
          );
        }
      } else {
         _showSnackbar(context, 'Register Gagal (Error Database). Coba lagi.');
      }
    } catch (e) {
      if (mounted) {
          print('REGISTER ERROR TERTANGKAP: $e');
          _showSnackbar(context, 'Register Gagal Total (Fatal Database Error). Cek konsol log!');
      }
    }
  }
  
  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Format email tidak valid';
    return null;
  }
  
  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) return 'Wajib diisi';
    return null;
  }
  
  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) return 'Wajib diisi';
    if (value != _passwordController.text) return 'Konfirmasi password tidak cocok';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun Baru'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form( 
            key: _formKey, 
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Buat Akun',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.cyan.shade400),
                ),
                const SizedBox(height: 30),
                
                // --- Input Username ---
                TextFormField(
                  controller: _usernameController,
                  validator: _requiredValidator,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Username Baru', Icons.person),
                ),
                const SizedBox(height: 16),
                
                // --- Input Email (Validasi Khusus) ---
                TextFormField(
                  controller: _emailController,
                  validator: _emailValidator,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('Email', Icons.email),
                ),
                const SizedBox(height: 16),
                
                // --- Input Password ---
                TextFormField(
                  controller: _passwordController,
                  validator: _requiredValidator,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Password Baru',
                    labelStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.cyan.shade400, width: 2)),
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                      onPressed: () { setState(() { _isPasswordVisible = !_isPasswordVisible; }); },
                    ),
                  ),
                  obscureText: !_isPasswordVisible, 
                ),
                const SizedBox(height: 16),
                
                // --- Input Konfirmasi Password ---
                TextFormField(
                  controller: _confirmPasswordController,
                  validator: _confirmPasswordValidator,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Password',
                    labelStyle: TextStyle(color: Colors.grey.shade400),
                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.cyan.shade400, width: 2)),
                    suffixIcon: IconButton(
                      icon: Icon(_isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                      onPressed: () { setState(() { _isConfirmPasswordVisible = !_isConfirmPasswordVisible; }); },
                    ),
                  ),
                  obscureText: !_isConfirmPasswordVisible,
                ),
                
                const SizedBox(height: 30),
                
                // --- Tombol Register ---
                ElevatedButton(
                  onPressed: () => _register(context),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 55),
                    backgroundColor: Colors.cyan.shade400,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Register dan Login', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(height: 10),
                
                TextButton(
                  onPressed: () { Navigator.pop(context); },
                  child: const Text('Sudah punya akun? (Login)', style: TextStyle(color: Colors.cyan)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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