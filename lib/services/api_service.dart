import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class ApiService {
  final String baseUrl = 'https://api.spaceflightnewsapi.net/v4';

  Future<List<Article>> fetchListData(String menuType) async {
    final response = await http.get(Uri.parse('$baseUrl/$menuType/'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<dynamic> results = data['results'];
      return results.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load $menuType: ${response.statusCode}');
    }
  }

  Future<Article> fetchDetailData(String menuType, int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$menuType/$id/'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Article.fromJson(data);
    } else {
      throw Exception('Failed to load detail for $menuType/$id: ${response.statusCode}');
    }
  }
}