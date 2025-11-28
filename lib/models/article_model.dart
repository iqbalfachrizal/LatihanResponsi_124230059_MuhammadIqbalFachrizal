// article_model.dart (Revisi)

class Article {
  final int id;
  final String title;
  final String url;
  final String imageUrl;
  final String newsSite;
  final String summary;
  final String publishedAt;
  
  // *** TAMBAHAN ***
  bool isFavorite; // Field untuk menyimpan status favorite lokal
  // ****************

  Article({
    required this.id,
    required this.title,
    required this.url,
    required this.imageUrl,
    required this.newsSite,
    required this.summary,
    required this.publishedAt,
    this.isFavorite = false, // Nilai default
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      title: json['title'] as String,
      url: json['url'] as String,
      imageUrl: json['image_url'] as String,
      newsSite: json['news_site'] as String,
      summary: json.containsKey('summary') ? json['summary'] as String : 'No summary available.',
      publishedAt: json['published_at'] as String,
      isFavorite: false, // Default dari API/JSON
    );
  }
  
  // *** FUNGSI copyWith BARU ***
  Article copyWith({
    bool? isFavorite,
  }) {
    return Article(
      id: id,
      title: title,
      url: url,
      imageUrl: imageUrl,
      newsSite: newsSite,
      summary: summary,
      publishedAt: publishedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}