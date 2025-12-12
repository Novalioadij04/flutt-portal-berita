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
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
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

                SliverAppBar(
                  expandedHeight: 120,
                  pinned: true,
                  backgroundColor: Colors.deepOrange.shade700,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'News Feed',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.deepOrange.shade700,
                            Colors.orange.shade600,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // News List
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                      if (i >= list.length) return null;
                      final item = list[i];
                      final imageUrl = item.gambar;
                      final hasImage = imageUrl != null && imageUrl.isNotEmpty;
                      final isImageRight =
                          i % 2 ==
                          0; // Ganjil (0,2,4...) foto kanan, Genap (1,3,5...) foto kiri

                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NewsDetailScreen(newsId: item.id),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Jika isImageRight false, tampilkan image di kiri
                              if (!isImageRight) ...[
                                if (hasImage)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey.shade300,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: Colors.deepOrange.shade200,
                                          child: Icon(
                                            Icons.image,
                                            size: 32,
                                            color: Colors.deepOrange.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.deepOrange.shade300,
                                            Colors.orange.shade500,
                                          ],
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.image,
                                        size: 32,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 12),
                              ],
                              // Content (Left or Center)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title
                                    Text(
                                      item.judul,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                        height: 1.3,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    // Description
                                    Text(
                                      item.isi,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                        height: 1.4,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 10),
      
                                    Text(
                                      _formatDate(item.createdAt),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
         
                              if (isImageRight) ...[
                                const SizedBox(width: 12),
                                if (hasImage)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey.shade300,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: Colors.deepOrange.shade200,
                                          child: Icon(
                                            Icons.image,
                                            size: 32,
                                            color: Colors.deepOrange.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.deepOrange.shade300,
                                            Colors.orange.shade500,
                                          ],
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.image,
                                        size: 32,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }, childCount: list.length),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrange.shade600,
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
        label: const Text('Tambah'),
      ),
    );
  }
}
