import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article_model.dart';
import '../services/api_service.dart';
import '../services/favorite_db_service.dart';
import '../models/favorite_model.dart';

class DetailScreen extends StatefulWidget {
  final String menuType;
  final int id;
  final String displayTitle;

  const DetailScreen({
    super.key,
    required this.menuType,
    required this.id,
    required this.displayTitle,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  final FavoriteDbService _favService = FavoriteDbService();
  bool _isFavorited = false;
  Article? _article;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }
  
  // Cek status favorite saat init
  Future<void> _checkFavoriteStatus() async {
    final status = await _favService.isFavorite(widget.id, widget.menuType);
    setState(() {
      _isFavorited = status;
    });
  }

  // Toggle Favorite
  void _toggleFavorite() async {
    if (_article == null || !mounted) return;

    if (_isFavorited) {
      // Hapus berdasarkan API ID dan Menu Type
      await _favService.deleteFavoriteByApiId(_article!.id, widget.menuType);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dihapus dari Favorite!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.redAccent));
    } else {
      // Tambah
      final favItem = FavoriteItem(
        id: 0, 
        apiId: _article!.id,
        title: _article!.title,
        newsSite: _article!.newsSite,
        publishedAt: _article!.publishedAt,
        apiUrl: _article!.url,
        menuType: widget.menuType,
      );
      await _favService.insertFavorite(favItem);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ditambahkan ke Favorite!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.cyan));
    }
    
    _checkFavoriteStatus(); // Update status
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak bisa membuka link: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Detail Page', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1a1a2e),
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          // Ikon Favorite di Appbar Detail
          IconButton(
            icon: Icon(
              _isFavorited ? Icons.favorite : Icons.favorite_border,
              color: _isFavorited ? Colors.redAccent : Colors.white70,
            ),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: FutureBuilder<Article>(
        future: _apiService.fetchDetailData(widget.menuType, widget.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.cyan));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Detail tidak ditemukan.', style: TextStyle(color: Colors.grey)));
          }

          _article = snapshot.data; 
          final article = _article!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar
                Container(
                  height: 250,
                  width: double.infinity,
                  color: Colors.white.withOpacity(0.1),
                  child: article.imageUrl.isNotEmpty
                      ? Image.network(article.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.error, color: Colors.red))
                      : const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title, 
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        article.newsSite, 
                        style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMMM dd, yyyy').format(DateTime.parse(article.publishedAt)), 
                        style: TextStyle(fontSize: 14, color: Colors.cyan.shade400),
                      ),
                      const Divider(height: 30, color: Colors.white10),
                      // Summary/Content
                      Text(
                        article.summary, //
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                        textAlign: TextAlign.justify,
                      ),
                      const SizedBox(height: 20),
                      // Text(
                      //   'Baca selengkapnya di sumber aslinya.', 
                      //   style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_article != null) {
            _launchUrl(_article!.url); // Mengarahkan ke halaman web sumber
          }
        },
        label: const Text('Read more..', style: TextStyle(color: Colors.white)), 
        icon: const Icon(Icons.public, color: Colors.white),
        backgroundColor: Colors.cyan,
      ),
    );
  }
}