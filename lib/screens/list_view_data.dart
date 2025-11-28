// list_view_data.dart (Revisi Lengkap)

import 'package:latihanresponsiiqbal/screens/detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/article_model.dart';
import '../models/favorite_model.dart'; // Pastikan path ini benar! (Asumsi FavoriteItem ada di sini)
import '../services/api_service.dart';
import '../services/favorite_db_service.dart'; // Pastikan path ini benar!

// Hapus fungsi _buildListItem top-level yang lama!

class ListViewData extends StatefulWidget {
  final String menuType;
  const ListViewData({super.key, required this.menuType});

  @override
  State<ListViewData> createState() => _ListViewDataState();
}

class _ListViewDataState extends State<ListViewData> {
  final ApiService _apiService = ApiService();
  final FavoriteDbService _favService = FavoriteDbService();
  
  // Future yang akan di-build, tipe datanya List<Article> yang sudah dimodifikasi
  late Future<List<Article>> _futureArticles;
  
  @override
  void initState() {
    super.initState();
    _futureArticles = _fetchData();
  }
  
  // --- FUNGSI BARU: Fetch Data + Cek Status Favorite ---
  Future<List<Article>> _fetchData() async {
    // 1. Ambil data artikel dari API
    final List<Article> articles = await _apiService.fetchListData(widget.menuType);
    final updatedArticles = <Article>[];

    // 2. Cek status favorite untuk setiap artikel dari DB lokal
    for (var article in articles) {
      final status = await _favService.isFavorite(article.id, widget.menuType);
      // Buat objek baru dengan status favorite yang sudah diperbarui
      updatedArticles.add(article.copyWith(isFavorite: status));
    }
    
    return updatedArticles;
  }

  // --- FUNGSI BARU: Toggle Favorite di List ---
  void _toggleFavoriteFromList(Article article, int index) async {
    final bool isCurrentlyFavorited = article.isFavorite;
    final String title = article.title;

    if (isCurrentlyFavorited) {
      // Hapus dari Favorite DB
      await _favService.deleteFavoriteByApiId(article.id, widget.menuType);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Dihapus dari Favorite: $title', style: const TextStyle(color: Colors.white)), 
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 1),
      ));
    } else {
      // Tambahkan ke Favorite DB
      // Pastikan FavoriteItem diimport dan konstruktornya sesuai
      final favItem = FavoriteItem( 
        id: 0, 
        apiId: article.id,
        title: article.title,
        newsSite: article.newsSite,
        publishedAt: article.publishedAt,
        apiUrl: article.url,
        menuType: widget.menuType,
      );
      await _favService.insertFavorite(favItem);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Ditambahkan ke Favorite: $title', style: const TextStyle(color: Colors.white)), 
      backgroundColor: Colors.cyan,
      duration: const Duration(seconds: 1),
      ));
    }
    
    // Refresh FutureBuilder agar icon berubah status
    setState(() {
      _futureArticles = _fetchData();
    });
  }
  
  // --- Navigasi ke Detail (dengan Refresh) ---
  void _navigateToDetail(Article article) async {
    // Navigasi ke DetailScreen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          menuType: widget.menuType,
          id: article.id,
          displayTitle: article.title,
        ),
      ),
    );
    
    // Setelah kembali dari DetailScreen (status mungkin berubah), refresh list
    setState(() {
      _futureArticles = _fetchData();
    });
  }

  // --- FUNGSI BARU: Item List (Menggantikan _buildListItem Top-Level) ---
  Widget _buildListItem(BuildContext context, Article article, int index) {
    return GestureDetector(
      onTap: () => _navigateToDetail(article),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Placeholder/Thumbnail
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withOpacity(0.1),
                image: article.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(article.imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: article.imageUrl.isEmpty ? const Icon(Icons.image, color: Colors.grey) : null,
            ),
            const SizedBox(width: 12),
            
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title, 
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.newsSite, 
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('MMMM dd, yyyy').format(DateTime.parse(article.publishedAt)), 
                    style: TextStyle(fontSize: 12, color: Colors.cyan.shade400),
                  ),
                ],
              ),
            ),
            
            // *** TOMBOL FAVORITE YANG BERFUNGSI ***
            IconButton(
              icon: Icon(
                // Ikon akan berubah berdasarkan status isFavorite
                article.isFavorite ? Icons.favorite : Icons.favorite_border, 
                color: article.isFavorite ? Colors.redAccent : Colors.grey,
              ),
              // Panggil fungsi toggle dengan artikel dan index
              onPressed: () => _toggleFavoriteFromList(article, index),
            ),
            // *************************************
          ],
        ),
      ),
    );
  }

  // --- Widget Build Utama ---
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: _futureArticles, // Gunakan future yang sudah dimodifikasi
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.cyan));
        }
        if (snapshot.hasError) {
          return Center(
              child: Text('Error memuat data: ${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent)));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
              child: Text('Tidak ada data ditemukan.',
                  style: TextStyle(color: Colors.grey)));
        }

        final articles = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final article = articles[index];
            return _buildListItem(context, article, index); // Panggil fungsi item list yang baru
          },
        );
      },
    );
  }
}