import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const MovieDetailsScreen({super.key, required this.movie});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  bool _isFavorite = false; // حالة الفيلم: هل هو في المفضلة أم لا؟
  bool _isProcessing = false; // لمنع الضغط المتكرر أثناء الاتصال بقاعدة البيانات
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite(); // التأكد من حالة الفيلم فور فتح الشاشة
  }

  // دالة للتأكد هل الفيلم موجود مسبقاً في مفضلة هذا المستخدم
  Future<void> _checkIfFavorite() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('favorites')
        .select()
        .eq('user_id', user.id)
        .eq('movie_id', widget.movie['id'])
        .maybeSingle();

    if (data != null && mounted) {
      setState(() {
        _isFavorite = true;
      });
    }
  }

  // دالة الإضافة أو الحذف من المفضلة
  Future<void> _toggleFavorite() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first!')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      if (_isFavorite) {
        // إذا كان موجوداً، نقوم بحذفه
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('movie_id', widget.movie['id']);
        
        if (mounted) {
          setState(() => _isFavorite = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from favorites')));
        }
      } else {
        // إذا لم يكن موجوداً، نقوم بإضافته
        await supabase.from('favorites').insert({
          'user_id': user.id,
          'movie_id': widget.movie['id'],
          'title': widget.movie['title'],
          'poster_path': widget.movie['poster_path'],
        });

        if (mounted) {
          setState(() => _isFavorite = true);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites! ❤️')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backdropPath = widget.movie['backdrop_path'];
    final posterPath = widget.movie['poster_path'];
    final imageUrl = backdropPath != null
        ? 'https://image.tmdb.org/t/p/w500$backdropPath'
        : (posterPath != null
            ? 'https://image.tmdb.org/t/p/w500$posterPath'
            : 'https://via.placeholder.com/500x750?text=No+Image');

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.movie['title'] ?? 'Details', style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.amber,
        actions: [
          // زر المفضلة (القلب)
          _isProcessing 
            ? const Padding(padding: EdgeInsets.all(12.0), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)))
            : IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : Colors.black,
                ),
                onPressed: _toggleFavorite,
              ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(imageUrl, fit: BoxFit.cover, width: double.infinity, height: 250),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.movie['title'] ?? '', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      Text(' ${widget.movie['vote_average']} / 10', style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Overview', style: TextStyle(fontSize: 20, color: Colors.amber, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.movie['overview'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}