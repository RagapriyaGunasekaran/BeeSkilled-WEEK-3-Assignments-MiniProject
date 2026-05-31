import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ── Colors ──
const kBg         = Color(0xFF0F0F1A);
const kCard       = Color(0xFF1A1A2E);
const kPurple     = Color(0xFFA78BFA);
const kPurpleDark = Color(0xFF6C63FF);
const kGray       = Color(0xFF6B7280);
const kWhite      = Color(0xFFE5E7EB);
const kRed        = Color(0xFFF87171);

// ── News Article Model ──
class Article {
  final String title;
  final String description;
  final String source;
  final String? imageUrl;
  final String publishedAt;
  final String url;

  Article({
    required this.title,
    required this.description,
    required this.source,
    this.imageUrl,
    required this.publishedAt,
    required this.url,
  });

  // Parse JSON from API
  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title:       json['title'] ?? 'No Title',
      description: json['description'] ?? 'No description available.',
      source:      json['source']['name'] ?? 'Unknown',
      imageUrl:    json['urlToImage'],
      publishedAt: json['publishedAt'] ?? '',
      url:         json['url'] ?? '',
    );
  }
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  // ← Replace with your NewsAPI key
  static const String _apiKey = '5eadf7e3e5b749f6b7cd3c47735361b4';

  static const String _apiUrl =
     'https://newsapi.org/v2/top-headlines?country=us&apiKey=$_apiKey';

  List<Article> _articles = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchNews(); // fetch on app start
  }

  // ── Fetch news from API ──
  Future<void> _fetchNews() async {
  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    debugPrint('Fetching news from: $_apiUrl');
    final response = await http
        .get(Uri.parse(_apiUrl))
        .timeout(const Duration(seconds: 10));

    debugPrint('Response status code: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List? articles = data['articles'];

      if (articles == null || articles.isEmpty) {
        setState(() {
          _error = 'No articles found.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _articles = articles
            .map((a) => Article.fromJson(a))
            .where((a) => a.title != '[Removed]')
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = 'Failed to load news (${response.statusCode}): ${response.reasonPhrase}';
        _isLoading = false;
      });
    }
  } catch (e) {
    debugPrint('Error caught during fetch: $e'); // This prints the true error to your console
    setState(() {
      _error = 'Error: ${e.toString()}';
      _isLoading = false;
    });
  }
}

  String _timeAgo(String publishedAt) {
    try {
      final date = DateTime.parse(publishedAt);
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24)   return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Top Headlines 📰',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w500)),
                      SizedBox(height: 2),
                      Text('Latest news from around the world',
                          style: TextStyle(color: kGray, fontSize: 12)),
                    ],
                  ),
                  // Refresh button
                  GestureDetector(
                    onTap: _fetchNews,
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: kPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.refresh_rounded,
                          color: kPurple, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // ── Body ──
            Expanded(
              child: _isLoading
                  ? _buildLoading()
                  : _error != null
                      ? _buildError()
                      : _buildNewsList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Loading Widget ──
  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: kPurple),
          SizedBox(height: 16),
          Text('Fetching news...',
              style: TextStyle(color: kGray, fontSize: 14)),
        ],
      ),
    );
  }

  // ── Error Widget ──
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: kRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: kRed, size: 32),
            ),
            const SizedBox(height: 16),
            const Text('Something went wrong',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kGray, fontSize: 13),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _fetchNews,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [kPurpleDark, kPurple],
                  ),
                ),
                child: const Text('Try Again',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── News List ──
  Widget _buildNewsList() {
    return RefreshIndicator(
      color: kPurple,
      backgroundColor: kCard,
      onRefresh: _fetchNews,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _articles.length,
        itemBuilder: (context, index) {
          final article = _articles[index];
          return _NewsCard(
            article: article,
            timeAgo: _timeAgo(article.publishedAt),
          );
        },
      ),
    );
  }
}

// ── News Card Widget ──
class _NewsCard extends StatelessWidget {
  final Article article;
  final String timeAgo;
  const _NewsCard({required this.article, required this.timeAgo});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Thumbnail ──
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: article.imageUrl != null
                      ? Image.network(
                          article.imageUrl!,
                          width: 70, height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _placeholderImage(),
                        )
                      : _placeholderImage(),
                ),
                const SizedBox(width: 12),

                // ── Title + Source ──
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kWhite,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: kPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(article.source,
                                style: const TextStyle(
                                    color: kPurple, fontSize: 10)),
                          ),
                          const SizedBox(width: 6),
                          Text(timeAgo,
                              style: const TextStyle(
                                  color: kGray, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ── Description ──
            if (article.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                article.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: kGray, fontSize: 12, height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 70, height: 70,
      decoration: BoxDecoration(
        color: kPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.newspaper_rounded,
          color: kPurple, size: 28),
    );
  }
}