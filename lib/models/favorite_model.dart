class FavoriteItem {
  final int id; 
  final int apiId; 
  final String title;
  final String newsSite;
  final String publishedAt;
  final String apiUrl;
  final String menuType; 

  FavoriteItem({
    required this.id,
    required this.apiId,
    required this.title,
    required this.newsSite,
    required this.publishedAt,
    required this.apiUrl,
    required this.menuType,
  });
  
  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      id: map['id'] as int,
      apiId: map['apiId'] as int,
      title: map['title'] as String,
      newsSite: map['newsSite'] as String,
      publishedAt: map['publishedAt'] as String,
      apiUrl: map['apiUrl'] as String,
      menuType: map['menuType'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'apiId': apiId,
      'title': title,
      'newsSite': newsSite,
      'publishedAt': publishedAt,
      'apiUrl': apiUrl,
      'menuType': menuType,
    };
  }
}