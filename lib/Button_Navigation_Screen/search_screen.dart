import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tazaa_news/models/news_model.dart';
import 'package:tazaa_news/screens/news_detail_screen.dart';
import 'package:tazaa_news/services/news_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final NewsService _newsService = NewsService();

  List<NewsArticle> _allNews = [];
  List<NewsArticle> _searchResults = [];
  List<String> _searchHistory = [];
  List<NewsArticle> _savedArticles = [];

  bool _isLoading = false;
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(() {
      if (_searchController.text.isEmpty) {
        setState(() {
          _searchResults.clear();
        });
      }
    });
  }

  Future<void> _loadInitialData() async {
    await _loadSearchHistory();
    await _loadSavedArticles();
    // Fetch all news to be able to search locally
    try {
      final news = await _newsService.fetchNews();
      if (mounted) {
        setState(() {
          _allNews = news;
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });
      }
      // Handle error, maybe show a snackbar
    }
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _searchHistory = prefs.getStringList('search_history') ?? [];
      });
    }
  }

  Future<void> _saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history', _searchHistory);
  }

  void _addToHistory(String term) {
    if (term.isEmpty) return;
    setState(() {
      _searchHistory.remove(term); // Remove if exists to move to top
      _searchHistory.insert(0, term); // Add to the beginning
      if (_searchHistory.length > 15) {
        _searchHistory.removeLast(); // Keep history size manageable
      }
    });
    _saveSearchHistory();
  }

  void _removeFromHistory(String term) {
    setState(() {
      _searchHistory.remove(term);
    });
    _saveSearchHistory();
  }

  void _performSearch(String query) {
    if (query.isEmpty) return;

    _addToHistory(query);
    setState(() {
      _isLoading = true;
    });

    final results = _allNews.where((news) {
      final titleLower = news.title.toLowerCase();
      final queryLower = query.toLowerCase();
      return titleLower.contains(queryLower);
    }).toList();

    setState(() {
      _searchResults = results;
      _isLoading = false;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search for news, topics...',
            border: InputBorder.none,
          ),
          onSubmitted: _performSearch,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _performSearch(_searchController.text),
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_searchController.text.isNotEmpty) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_searchResults.isEmpty) {
        return const Center(child: Text('No results found.'));
      }
      return _buildSearchResults();
    } else {
      if (_isInitialLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return _buildSearchHistory();
    }
  }

  Widget _buildSearchHistory() {
    if (_searchHistory.isEmpty) {
      return const Center(child: Text('Your search history is empty.'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('Recent Searches',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _searchHistory.length,
            itemBuilder: (context, index) {
              final term = _searchHistory[index];
              return ListTile(
                title: Text(term),
                leading: const Icon(Icons.history),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => _removeFromHistory(term),
                ),
                onTap: () {
                  _searchController.text = term;
                  _performSearch(term);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final news = _searchResults[index];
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
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(15)),
                  child: (news.image != null && news.image!.isNotEmpty)
                      ? Image.network(news.image!, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Container(height: 180, color: Colors.grey.shade300, child: const Icon(Icons.broken_image, size: 60)))
                      : Container(height: 180, color: Colors.grey.shade300, child: const Icon(Icons.image, size: 60)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(news.title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text(news.publishedAt,
                                  style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12))),
                          IconButton(
                            icon: Icon(
                                isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: Colors.blue),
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
    );
  }
}
