import 'package:flutter/material.dart';
import '../utils/shared_prefs_util.dart';
import '../services/db_service.dart';
import '../utils/hasher_util.dart'; 
import 'main_screen_container.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController(); 
  final TextEditingController _passwordController = TextEditingController();
  final DbService _dbService = DbService(); 

  bool _isPasswordVisible = false;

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

  Future<void> _login(BuildContext context) async {
    final inputIdentifier = _identifierController.text;
    final inputPassword = _passwordController.text;

    if (inputIdentifier.isEmpty || inputPassword.isEmpty) {
       _showSnackbar(context, 'Identifier (Username/Email) dan Password harus diisi.');
       return;
    }
    
    final hashedPassword = HasherUtil.hashPassword(inputPassword);
    
    try {
        final user = await _dbService.getUserByCredentials(inputIdentifier, hashedPassword);

        if (user != null) {
            final activeUsername = user['username'] as String; 
            await SharedPrefsUtil.saveLoginSession(activeUsername);
            if (mounted) { 
                _showSnackbar(context, 'Login Berhasil!', color: Colors.cyan);
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const MainScreenContainer()),
                );
            }
        } else {
            if (mounted) {
                _showSnackbar(context, 'Login Gagal: Identifier atau Password salah.');
            }
        }
    } catch (e) {
        if (mounted) {
            print('LOGIN ERROR TERTANGKAP: $e');
            _showSnackbar(context, 'Login Gagal (Fatal Database Error). Cek konsol log!');
        }
    }
  }

  void _navigateToRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Spaceflight Hub',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.cyan.shade400),
              ),
              const SizedBox(height: 50),
              
              // Input Identifier (Username/Email)
              TextField( 
                controller: _identifierController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Username atau Email', Icons.person),
              ),
              const SizedBox(height: 16),
              
              // Input Password dengan Ikon Mata
              TextField(
                controller: _passwordController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                  border: const OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.cyan.shade400, width: 2)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
                obscureText: !_isPasswordVisible, 
              ),
              const SizedBox(height: 30),
              
              ElevatedButton(
                onPressed: () => _login(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: Colors.cyan.shade400,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Login', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 10),
              
              TextButton(
                onPressed: () => _navigateToRegister(context),
                child: const Text('Buat Akun Baru (Register)', style: TextStyle(color: Colors.cyan)),
              ),
            ],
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
    );
  }
}