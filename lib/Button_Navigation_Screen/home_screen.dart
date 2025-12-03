import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

// --- DATA MODEL ---
// Represents a single news article post.
class NewsArticle {
  final String creatorName;
  final String creatorInitial;
  final bool isVerified;
  final String imageUrl;
  final String title;
  final String meta;
  final String url; // For sharing
  int likes; // For liking

  NewsArticle({
    required this.creatorName,
    required this.creatorInitial,
    this.isVerified = false,
    required this.imageUrl,
    required this.title,
    required this.meta,
    required this.url,
    this.likes = 0,
  });
}

// --- MAIN SCREEN WIDGET ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE VARIABLES ---
  final List<String> _tabs = ["For You", "TangyTV", "Pathshala", "Patna", "Nation", "Sports"];
  String _activeTab = "For You";

  // Dummy data for the news feed - now with likes and url
  final List<NewsArticle> _articles = [
    NewsArticle(
      creatorName: "DW English",
      creatorInitial: "DW",
      isVerified: true,
      imageUrl: "https://static.dw.com/image/67329356_6.jpg",
      title: "Female Afghan students live in fear in India",
      meta: "India • Nov 25, 2025",
      url: "https://www.dw.com/",
      likes: 125,
    ),
    NewsArticle(
      creatorName: "BBC News",
      creatorInitial: "BBC",
      isVerified: true,
      imageUrl: "https://ichef.bbci.co.uk/news/976/cpsprodpb/12239/production/_128416707_gettyimages-1246679205.jpg",
      title: "Global economy to slow in 2023, says IMF",
      meta: "World • Nov 24, 2025",
      url: "https://www.bbc.com/news",
      likes: 432,
    ),
    NewsArticle(
      creatorName: "TechCrunch",
      creatorInitial: "TC",
      imageUrl: "https://techcrunch.com/wp-content/uploads/2022/12/GettyImages-1397354999.jpg",
      title: "The latest breakthroughs in AI technology",
      meta: "Technology • Nov 23, 2025",
      url: "https://techcrunch.com/",
      likes: 987,
    ),
  ];

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// TOP TABS (Scrollable)
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _tabs.length,
                itemBuilder: (context, index) {
                  final tabName = _tabs[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeTab = tabName;
                      });
                    },
                    child: _TopTab(
                      tabName,
                      active: _activeTab == tabName,
                      isNew: tabName == "Pathshala",
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 1),

            /// FEED LIST
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: _articles.length,
                itemBuilder: (context, index) {
                  return NewsCard(article: _articles[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ... (rest of the file remains the same)


///--------------------------------------------
/// TOP TAB WIDGET
///--------------------------------------------
class _TopTab extends StatelessWidget {
  final String text;
  final bool active;
  final bool isNew;

  const _TopTab(this.text, {this.active = false, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: active ? Colors.red.shade100 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Row(
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.bold : FontWeight.w500,
                color: Colors.black,
              ),
            ),
            if (isNew)
              const Padding(
                padding: EdgeInsets.only(left: 5),
                child: Text(
                  "New",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

///--------------------------------------------
/// NEWS CARD WIDGET (Now with functional buttons)
///--------------------------------------------
class NewsCard extends StatefulWidget {
  final NewsArticle article;
  const NewsCard({super.key, required this.article});

  @override
  State<NewsCard> createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  bool _isFollowing = false;
  bool _isLiked = false;
  late int _likeCount;
  bool _isSaved = false; // State for save button

  @override
  void initState() {
    super.initState();
    _likeCount = widget.article.likes;
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _likeCount++;
      } else {
        _likeCount--;
      }
    });
  }

  void _shareArticle() {
    Share.share(
      'Check out this article: ${widget.article.title}\n${widget.article.url}',
      subject: widget.article.title,
    );
  }

  void _showComments() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comment section coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleSave() {
    setState(() {
      _isSaved = !_isSaved;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isSaved ? 'Article saved!' : 'Article removed from saved.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _reportArticle() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Article'),
        content: const Text('Are you sure you want to report this article?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Article reported. Thank you.')),
              );
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ... Creator Row ...
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade300,
                child: Text(widget.article.creatorInitial, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              Text(
                widget.article.creatorName,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              if (widget.article.isVerified)
                const Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Icon(Icons.verified, color: Colors.blue, size: 18),
                ),
              const Spacer(),
              InkWell(
                onTap: () {
                  setState(() {
                    _isFollowing = !_isFollowing;
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: _isFollowing ? Colors.grey.shade200 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _isFollowing ? "Following" : "Follow",
                    style: TextStyle(color: _isFollowing ? Colors.black54 : Colors.red, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz),
                onSelected: (value) {
                  switch (value) {
                    case 'save':
                      _toggleSave();
                      break;
                    case 'share':
                      _shareArticle();
                      break;
                    case 'report':
                      _reportArticle();
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'save',
                    child: Row(
                      children: [
                        Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border, color: Colors.black54, size: 20),
                        const SizedBox(width: 12),
                        Text(_isSaved ? 'Unsave' : 'Save'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share_outlined, color: Colors.black54, size: 20),
                        SizedBox(width: 12),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'report',
                    child: Row(
                      children: [
                        Icon(Icons.flag_outlined, color: Colors.black54, size: 20),
                        SizedBox(width: 12),
                        Text('Report'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // ... News Image ...
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            image: DecorationImage(
              image: NetworkImage(widget.article.imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 10),
        // ... Title and Meta ...
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            widget.article.title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            widget.article.meta,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        const SizedBox(height: 12),

        /// ACTION BUTTONS (Now functional)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // LIKE BUTTON
              _ActionButton(
                icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                text: _likeCount.toString(),
                color: _isLiked ? Colors.red : Colors.black,
                onTap: _toggleLike,
              ),
              const SizedBox(width: 20),
              // COMMENT BUTTON
              _ActionButton(
                icon: Icons.chat_bubble_outline,
                text: "Comment",
                onTap: _showComments,
              ),
              const SizedBox(width: 20),
              // SHARE BUTTON
              _ActionButton(
                icon: Icons.share,
                text: "Share",
                onTap: _shareArticle,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

///--------------------------------------------
/// ACTION BUTTON WIDGET (Updated with onTap and color)
///--------------------------------------------
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.text,
    required this.onTap,
    this.color = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
