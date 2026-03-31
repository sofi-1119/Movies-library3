import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tmdb_service.dart';
import 'search_screen.dart';
import 'movie_details_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TMDBService _tmdbService = TMDBService();
  List<dynamic> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final userLang = currentUser?.userMetadata?['language'] ?? 'en';
    
    final movies = await _tmdbService.getPopularMovies(userLang);
    if (mounted) {
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    }
  }

  // دالة جديدة لتغيير اللغة من القائمة الجانبية
  Future<void> _changeLanguage(String newLang) async {
    Navigator.pop(context); // إغلاق القائمة الجانبية
    setState(() => _isLoading = true);

    await Supabase.instance.client.auth.updateUser(
      UserAttributes(data: {'language': newLang}),
    );

    // تحديث الأفلام بعد تغيير اللغة
    _fetchMovies(); 
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AuthScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final userEmail = currentUser?.email ?? 'Unknown Email';
    final userName = currentUser?.userMetadata?['name'] ?? 'IMDb Clone User';
    final userLang = currentUser?.userMetadata?['language'] ?? 'en';
    final isArabic = userLang == 'ar';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(isArabic ? 'الأفلام الشائعة' : 'Popular Movies', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.amber,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.black),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: Colors.black),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen())),
            ),
          ],
        ),
        drawer: Drawer(
          backgroundColor: Colors.grey[900],
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Colors.amber),
                accountName: Text(userName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                accountEmail: Text(userEmail, style: const TextStyle(color: Colors.black87)),
                currentAccountPicture: const CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.person, color: Colors.amber, size: 40)),
              ),
              ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(isArabic ? 'مفضلاتي' : 'My Favorites', style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: Colors.white),
                title: Text(isArabic ? 'حسابي' : 'My Profile', style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())).then((_) {
                    setState(() => _isLoading = true);
                    _fetchMovies();
                  });
                },
              ),
              const Divider(color: Colors.white24),
              
              // --- إضافة خيار تغيير اللغة داخل القائمة الجانبية ---
              ListTile(
                leading: const Icon(Icons.language, color: Colors.amber),
                title: Text(isArabic ? 'لغة التطبيق' : 'App Language', style: const TextStyle(color: Colors.white)),
                trailing: DropdownButton<String>(
                  value: userLang,
                  dropdownColor: Colors.grey[800],
                  underline: const SizedBox(), // لإخفاء الخط تحت القائمة
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.amber),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English', style: TextStyle(color: Colors.white))),
                    DropdownMenuItem(value: 'ar', child: Text('العربية', style: TextStyle(color: Colors.white))),
                  ],
                  onChanged: (value) {
                    if (value != null && value != userLang) {
                      _changeLanguage(value);
                    }
                  },
                ),
              ),
              const Divider(color: Colors.white24),
              // ---------------------------------------------------

              ListTile(
                leading: const Icon(Icons.logout, color: Colors.white),
                title: Text(isArabic ? 'تسجيل الخروج' : 'Logout', style: const TextStyle(color: Colors.white)),
                onTap: _logout,
              ),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.amber))
            : GridView.builder(
                padding: const EdgeInsets.all(8.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.65, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemCount: _movies.length,
                itemBuilder: (context, index) {
                  final movie = _movies[index];
                  final posterPath = movie['poster_path'];
                  final imageUrl = posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : 'https://via.placeholder.com/500x750?text=No+Image';

                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MovieDetailsScreen(movie: movie))),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: GridTile(
                        footer: GridTileBar(
                          backgroundColor: Colors.black87,
                          title: Text(movie['title'] ?? 'No Title', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          subtitle: Text('⭐ ${movie['vote_average']}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.amber)),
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