import 'package:latihanresponsiiqbal/screens/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import '../utils/shared_prefs_util.dart';
import 'list_view_data.dart';
import 'login_screen.dart';
import '../services/db_service.dart'; 
import 'dart:io'; 

class HomeListScreen extends StatefulWidget {
  const HomeListScreen({super.key});

  @override
  State<HomeListScreen> createState() => _HomeListScreenState();
}

class _HomeListScreenState extends State<HomeListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _menuTabs = ['Articles', 'Blogs', 'Reports'];
  final DbService _dbService = DbService(); 

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _menuTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<String?> _getUsername() async {
    return SharedPrefsUtil.getActiveUsername();
  }

  void _navigateToEditProfile(BuildContext context) async {
    final activeUsername = await _getUsername();
    if (activeUsername != null) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditProfileScreen(activeUsername: activeUsername),
        ),
      );
      if (result == true) {
        setState(() {});
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              backgroundColor: const Color(0xFF1a1a2e),
              title: const Text('Logout', style: TextStyle(color: Colors.white)),
              content: const Text('Anda yakin ingin logout?', style: TextStyle(color: Colors.white70)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal', style: TextStyle(color: Colors.cyan))),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout', style: TextStyle(color: Colors.redAccent))),
              ],
            ));

    if (shouldLogout == true) {
      await SharedPrefsUtil.clearLoginSession();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  // Helper untuk Avatar
  Widget _buildUserAvatar(String activeUsername) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _dbService.getUserByUsername(activeUsername),
      builder: (context, snapshot) {
        final photoPath = snapshot.data?['photo_path'] as String?;
        final hasImage = photoPath != null && File(photoPath).existsSync();

        return CircleAvatar(
          radius: 20,
          backgroundColor: Colors.white24,
          backgroundImage: hasImage ? FileImage(File(photoPath)) : null,
          child: Stack(
            children: [
              if (!hasImage)
                const Icon(Icons.person, size: 24, color: Colors.white70),
            ],
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Selamat Datang [username], Edit & Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // --- KOREKSI FOKUS DI SINI ---
                  Expanded( // Memberikan ruang maksimal pada teks
                    child: FutureBuilder<String?>(
                      future: _getUsername(),
                      builder: (context, snapshot) {
                        final username = snapshot.data ?? 'Guest';
                        return Row(
                          children: [
                            _buildUserAvatar(username),
                            const SizedBox(width: 12),
                            // Bagian ini sekarang menggunakan COLUMN untuk memecah teks
                            Expanded( 
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selamat datang,',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                  Text(
                                    username, // Nama pengguna di baris bawah
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis, // Pastikan nama panjang terpotong
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  // --- END KOREKSI FOKUS ---
                  
                  // ROW Tombol Edit dan Logout
                  Row(
                    mainAxisSize: MainAxisSize.min, 
                    children: [
                      // Tombol Edit
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.cyan),
                        onPressed: () => _navigateToEditProfile(context),
                        tooltip: 'Edit Profil',
                      ),
                      // Tombol Logout
                      IconButton(
                        icon: const Icon(Icons.logout, color: Colors.redAccent),
                        onPressed: () => _logout(context),
                        tooltip: 'Logout',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Tab Bar (Menu)
            TabBar(
              controller: _tabController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              isScrollable: true,
              indicatorColor: Colors.cyan,
              labelColor: Colors.cyan,
              unselectedLabelColor: Colors.grey,
              tabs: _menuTabs.map((title) => Tab(text: title)).toList(),
            ),
            
            // Tab View Content (List Data)
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  ListViewData(menuType: 'articles', key: const PageStorageKey('articles')),
                  ListViewData(menuType: 'blogs', key: const PageStorageKey('blogs')),
                  ListViewData(menuType: 'reports', key: const PageStorageKey('reports')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}