import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/news.dart';
import 'news_detail.dart';
import 'add_news.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final ApiService api = ApiService();
  late Future<List<News>> futureNews;

  @override
  void initState() {
    super.initState();
    futureNews = api.fetchNews();
  }

  Future<void> _refresh() async {
    setState(() {
      futureNews = api.fetchNews();
    });
    await futureNews;
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<News>>(
        future: futureNews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final list = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              slivers: [
                // Header Banner
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text('Portal Berita', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.blue.shade800, Colors.blue.shade600, Colors.blue.shade400],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -30,
                            right: -30,
                            child: Container(width: 150, height: 150, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle)),
                          ),
                          Positioned(
                            bottom: -40,
                            left: -40,
                            child: Container(width: 180, height: 180, decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), shape: BoxShape.circle)),
                          ),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.newspaper, size: 48, color: Colors.white.withOpacity(0.8)),
                                const SizedBox(height: 8),
                                Text('Berita Terkini', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  backgroundColor: Colors.blue.shade800,
                  elevation: 0,
                ),
                // News List
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        if (i >= list.length) return null;
                        final item = list[i];
                        final author = item.user?['name'] ?? 'Admin';
                        final imageUrl = item.gambar;
                        final hasImage = imageUrl != null && imageUrl.isNotEmpty;

                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => NewsDetailScreen(newsId: item.id)),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Material(
                                color: Colors.white,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Article Image
                                    if (hasImage)
                                      Stack(
                                        children: [
                                          Container(
                                            height: 200,
                                            width: double.infinity,
                                            color: Colors.grey.shade300,
                                            child: Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => Container(
                                                color: Colors.grey.shade300,
                                                child: Icon(Icons.image, size: 48, color: Colors.grey.shade600),
                                              ),
                                            ),
                                          ),
                                          // Category Badge
                                          Positioned(
                                            top: 12,
                                            left: 12,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade600,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: const Text(
                                                'Terbaru',
                                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    else
                                      Container(
                                        height: 150,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [Colors.blue.shade300, Colors.blue.shade600],
                                          ),
                                        ),
                                        child: Icon(Icons.image, size: 48, color: Colors.white.withOpacity(0.5)),
                                      ),
                                    // Article Content
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Title
                                          Text(
                                            item.judul,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 10),
                                          // Metadata
                                          Row(
                                            children: [
                                              Icon(Icons.person, size: 16, color: Colors.blue.shade600),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  author,
                                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                                              const SizedBox(width: 6),
                                              Text(
                                                _formatDate(item.createdAt),
                                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          // Description
                                          Text(
                                            item.isi,
                                            style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 12),
                                          // Footer with stats
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(Icons.comment, size: 16, color: Colors.blue.shade600),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${item.komentar.length} Komentar',
                                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade50,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: Colors.blue.shade200),
                                                ),
                                                child: Text(
                                                  'Baca Selengkapnya',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.blue.shade600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: list.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push<bool?>(
            context,
            MaterialPageRoute(builder: (_) => const AddNewsScreen()),
          );
          if (added == true) {
            await _refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Berita'),
      ),
    );
  }
}
