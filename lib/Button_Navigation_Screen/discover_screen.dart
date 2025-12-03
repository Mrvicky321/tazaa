import 'package:flutter/material.dart';
import 'package:tazaa_news/Button_Navigation_Screen/search_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.explore_outlined, color: Colors.red, size: 32),
                      SizedBox(width: 6),
                      Text("Discover",
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.red)),
                    ],
                  ),
                ),
              ),

              // Search Bar (Functional)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SearchScreen()),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: 45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey.shade200,
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 10),
                        Text(
                          "Search people, tags",
                          style: TextStyle(color: Colors.grey),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Hashtags Section (Functional)
              SizedBox(
                height: 35,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: const [
                    _TagChip("#jansamasya"),
                    _TagChip("#national"),
                    _TagChip("#gopalganj"),
                    _TagChip("#breakingnews"),
                    _TagChip("#health"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Category Tiles (Functional)
              SizedBox(
                height: 105,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: const [
                    _CategoryItem("Panchang", "📜"),
                    _CategoryItem("Commodities", "🛍️"),
                    _CategoryItem("Fuel", "⛽"),
                    _CategoryItem("Gold-Silver", "🏅"),
                    _CategoryItem("Weather", "⛅"),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Trending Videos Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: const [
                    Icon(Icons.trending_up, color: Colors.red),
                    SizedBox(width: 6),
                    Text(
                      "Trending Videos",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Trending Videos Grid (Functional)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: const [
                    Expanded(child: _TrendingVideo()),
                    SizedBox(width: 12),
                    Expanded(child: _TrendingVideo()),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Popular Users Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: const [
                    Icon(Icons.alternate_email, color: Colors.red),
                    SizedBox(width: 6),
                    Text(
                      "Popular Users",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // Popular Users Scroll (Functional)
              SizedBox(
                height: 90,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: const [
                    _UserBubble("Acharya"),
                    _UserBubble("India News"),
                    _UserBubble("District Admin"),
                    _UserBubble("Tazaa Reporter"),
                    _UserBubble("Police Dept"),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------- Widgets -------------------------

class _TagChip extends StatelessWidget {
  final String label;

  const _TagChip(this.label);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Searching for $label')),
        );
      },
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(label, style: const TextStyle(color: Colors.black, fontSize: 14)),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String title;
  final String emoji;

  const _CategoryItem(this.title, this.emoji);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening $title')),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.yellow.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 35)),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            )
          ],
        ),
      ),
    );
  }
}

class _TrendingVideo extends StatelessWidget {
  const _TrendingVideo();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Playing video...')),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Username • Follow",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          const Text(
            "Short news description shown here...",
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13),
          )
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String name;

  const _UserBubble(this.name);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Viewing profile of $name')),
        );
      },
      borderRadius: BorderRadius.circular(30),
      child: Container(
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          children: [
            const CircleAvatar(radius: 28, backgroundColor: Colors.grey),
            const SizedBox(height: 5),
            Text(name, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
