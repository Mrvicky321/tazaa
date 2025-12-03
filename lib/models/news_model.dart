import 'package:intl/intl.dart';

class NewsArticle {
  final String title;
  final String? description;
  final String url;
  final String? image; // Changed from urlToImage
  final String publishedAt;

  NewsArticle({
    required this.title,
    this.description,
    required this.url,
    this.image,
    required this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse date
    String _formatDate(String? dateString) {
      if (dateString == null) return 'N/A';
      try {
        // GNews API provides date in UTC, so we parse it as such
        final dateTime = DateTime.parse(dateString).toLocal();
        return DateFormat('MMM d, yyyy').format(dateTime);
      } catch (e) {
        return 'N/A';
      }
    }

    return NewsArticle(
      title: json['title'] ?? 'No Title',
      description: json['description'],
      url: json['url'] ?? '',
      image: json['image'], // Changed from urlToImage
      publishedAt: _formatDate(json['publishedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'url': url,
      'image': image, // Changed from urlToImage
      'publishedAt': publishedAt,
    };
  }
}
