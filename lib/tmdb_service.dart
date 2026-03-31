import 'dart:convert';
import 'package:http/http.dart' as http;

class TMDBService {
  // ضع مفتاح الـ API الخاص بك هنا
  final String _apiKey = '5c7fe879866b3185c29ff42de85ff131'; 
  final String _baseUrl = 'https://api.themoviedb.org/3';

  // تحويل رمز اللغة من تنسيق التطبيق إلى تنسيق TMDB
  String _getLangCode(String language) => language == 'ar' ? 'ar-SA' : 'en-US';

  // 1. جلب الأفلام الشائعة حسب اللغة
  Future<List<dynamic>> getPopularMovies(String language) async {
    final lang = _getLangCode(language);
    final response = await http.get(Uri.parse('$_baseUrl/movie/popular?api_key=$_apiKey&language=$lang'));
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }

  // 2. جلب التفاصيل الكاملة للفيلم حسب اللغة
  Future<Map<String, dynamic>?> getMovieDetails(int movieId, String language) async {
    final lang = _getLangCode(language);
    final response = await http.get(Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=$lang'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    return null;
  }

  // 3. البحث عن الأفلام حسب اللغة
  Future<List<dynamic>> searchMovies(String query, String language) async {
    final lang = _getLangCode(language);
    final response = await http.get(
      Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&query=$query&language=$lang'),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body)['results'];
    }
    return [];
  }
}