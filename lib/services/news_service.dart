import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  // 1. Replace with your actual API endpoint and base URL
  final String _apiKey = 'YOUR_API_KEY_IF_NEEDED'; // Replace if your API needs a key
  final String _baseUrl = 'https://tazaa-news.onrender.com';

  // This function will fetch all news posts
  Future<List<NewsArticle>> fetchNews() async {
    // 2. Replace '/posts' with your actual endpoint for all news
    final String endpoint = '/posts'; 
    final String url = '$_baseUrl$endpoint';

    return _fetchNewsFromApi(url);
  }

  // This function will fetch news for a specific category
  Future<List<NewsArticle>> fetchNewsByCategory(String category) async {
    if (category.toLowerCase() == 'all') {
      return fetchNews();
    }
    // 3. Replace '/posts?category=' with your actual category endpoint
    final String endpoint = '/posts?category=${category.toLowerCase()}'; 
    final String url = '$_baseUrl$endpoint';

    return _fetchNewsFromApi(url);
  }

  // This is the main function that makes the API call
  Future<List<NewsArticle>> _fetchNewsFromApi(String url) async {
    try {
      final uri = Uri.parse(url);
      
      // 4. If you need to send an API key in the header, it would look like this:
      // final response = await http.get(uri, headers: {
      //   'Authorization': 'Bearer $_apiKey',
      // });

      // If no header is needed, the call is simple:
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 5. This part is CRUCIAL. We need to know your JSON structure.
        // Does your data come inside a key like 'articles' or 'data'?
        // For example, if it's in 'data', this line would be:
        // List articles = data['data'];

        List articles = data; // Assuming the root is a list of articles

        return articles.map((article) => NewsArticle.fromJson(article)).toList();
      } else {
        throw Exception('Failed to load news (Status code: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }
}
