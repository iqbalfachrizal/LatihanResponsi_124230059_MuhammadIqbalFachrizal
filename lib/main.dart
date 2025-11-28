import 'package:flutter/material.dart';
import 'screens/main_screen_container.dart';
import 'screens/login_screen.dart';
import 'utils/shared_prefs_util.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spaceflight App',
      debugShowCheckedModeBanner: false, // Menghilangkan pita merah "DEBUG"
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        brightness: Brightness.dark,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e), // Base color for dark theme
      ),
      // Cek status login saat aplikasi dimulai
      home: FutureBuilder<bool>(
        future: SharedPrefsUtil.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.cyan)));
          }
          if (snapshot.data == true) {
            return const MainScreenContainer();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}