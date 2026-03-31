import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tmdb_service.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TMDBService _tmdbService = TMDBService();
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isLoading = false;

  void _search(String query) async {
    // إذا كان مربع البحث فارغ، امسح النتائج
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    
    final userLang = Supabase.instance.client.auth.currentUser?.userMetadata?['language'] ?? 'en';
    final results = await _tmdbService.searchMovies(query, userLang);
    
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userLang = Supabase.instance.client.auth.currentUser?.userMetadata?['language'] ?? 'en';
    final isArabic = userLang == 'ar';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.amber,
          iconTheme: const IconThemeData(color: Colors.black),
          title: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.black),
            decoration: InputDecoration(
              hintText: isArabic ? 'ابحث عن فيلم...' : 'Search for a movie...',
              hintStyle: const TextStyle(color: Colors.black54),
              border: InputBorder.none,
            ),
            // رجعنا الـ onChanged حتى يبحث ويا كل حرف تكتبه
            onChanged: _search, 
            onSubmitted: _search,
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.amber))
            : _searchResults.isEmpty && _searchController.text.isNotEmpty
                ? Center(child: Text(isArabic ? 'لا توجد نتائج' : 'No results found', style: const TextStyle(color: Colors.white54)))
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final movie = _searchResults[index];
                      return ListTile(
                        leading: movie['poster_path'] != null
                            ? Image.network('https://image.tmdb.org/t/p/w92${movie['poster_path']}')
                            : const Icon(Icons.movie, color: Colors.amber),
                        title: Text(movie['title'] ?? '', style: const TextStyle(color: Colors.white)),
                        subtitle: Text('⭐ ${movie['vote_average']}', style: const TextStyle(color: Colors.amber)),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: movie))),
                      );
                    },
                  ),
      ),
    );
  }
}