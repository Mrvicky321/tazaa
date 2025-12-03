import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../models/news_model.dart';
import '../services/news_service.dart';
import 'news_detail_screen.dart';

class CategoryNewsScreen extends StatefulWidget {
  final String category;

  const CategoryNewsScreen({super.key, required this.category});

  @override
  State<CategoryNewsScreen> createState() => _CategoryNewsScreenState();
}

class _CategoryNewsScreenState extends State<CategoryNewsScreen> {
  final NewsService _newsService = NewsService();
  late Future<List<NewsArticle>> _newsFuture;
  List<NewsArticle> _savedArticles = [];

  @override
  void initState() {
    super.initState();
    _newsFuture = _newsService.fetchNewsByCategory(widget.category);
    _loadSavedArticles();
  }

  Future<void> _loadSavedArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final savedArticlesString = prefs.getStringList('saved_articles') ?? [];
    if (mounted) {
      setState(() {
        _savedArticles = savedArticlesString
            .map((json) => NewsArticle.fromJson(jsonDecode(json)))
            .toList();
      });
    }
  }

  Future<void> _toggleSavedArticle(NewsArticle news) async {
    final prefs = await SharedPreferences.getInstance();
    if (_savedArticles.any((article) => article.title == news.title)) {
      _savedArticles.removeWhere((article) => article.title == news.title);
    } else {
      _savedArticles.add(news);
    }

    final savedArticlesString =
        _savedArticles.map((article) => jsonEncode(article.toJson())).toList();
    await prefs.setStringList('saved_articles', savedArticlesString);

    setState(() {});
  }

  bool _isArticleSaved(NewsArticle news) {
    return _savedArticles.any((article) => article.title == news.title);
  }

  Future<void> _refreshNews() async {
    final newNews = await _newsService.fetchNewsByCategory(widget.category);
    await _loadSavedArticles(); 
    setState(() {
      _newsFuture = Future.value(newNews);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1A3C71),
        title: Text(widget.category),
      ),
      body: FutureBuilder<List<NewsArticle>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No news found!"));
          }

          final newsList = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refreshNews,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                final isSaved = _isArticleSaved(news);
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NewsDetailScreen(news: news),
                      ),
                    );
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15),
                          ),
                          child: (news.image != null && news.image!.isNotEmpty)
                              ? Image.network(
                                  news.image!,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    height: 180,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.broken_image, size: 60),
                                  ),
                                )
                              : Container(
                                  height: 180,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.image, size: 60),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                news.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      news.publishedAt,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => _toggleSavedArticle(news),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
