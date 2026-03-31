import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'movie_details_screen.dart';
import 'tmdb_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _supabase = Supabase.instance.client;
  final TMDBService _tmdbService = TMDBService();
  List<dynamic> _favoriteMovies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFavorites();
  }

  Future<void> _fetchFavorites() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      final data = await _supabase.from('favorites').select().eq('user_id', user.id);
      if (mounted) setState(() { _favoriteMovies = data; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userLang = _supabase.auth.currentUser?.userMetadata?['language'] ?? 'en';
    final isArabic = userLang == 'ar';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(isArabic ? 'مفضلاتي ❤️' : 'My Favorites ❤️', style: const TextStyle(color: Colors.black)),
          backgroundColor: Colors.amber,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.amber))
            : _favoriteMovies.isEmpty
                ? Center(child: Text(isArabic ? 'لا توجد مفضلة بعد!' : 'No favorites yet!', style: const TextStyle(color: Colors.white70, fontSize: 18)))
                : GridView.builder(
                    padding: const EdgeInsets.all(8.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.65, crossAxisSpacing: 10, mainAxisSpacing: 10),
                    itemCount: _favoriteMovies.length,
                    itemBuilder: (context, index) {
                      final movie = _favoriteMovies[index];
                      final posterPath = movie['poster_path'];
                      final imageUrl = posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : 'https://via.placeholder.com/500x750?text=No+Image';

                      return GestureDetector(
                        onTap: () async {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isArabic ? 'جاري التحميل...' : 'Loading details...'), duration: const Duration(seconds: 1)));
                          // جلب التفاصيل باللغة المختارة
                          final fullDetails = await _tmdbService.getMovieDetails(movie['movie_id'], userLang);
                          if (fullDetails != null && mounted) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: fullDetails)),
                            ).then((_) => _fetchFavorites()); 
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: GridTile(
                            footer: GridTileBar(
                              backgroundColor: Colors.black87,
                              title: Text(movie['title'] ?? 'No Title', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            ),
                            child: Image.network(imageUrl, fit: BoxFit.cover),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}