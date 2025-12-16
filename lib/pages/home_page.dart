import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';
import '../services/news_service.dart';
import '../models/movie.dart';
import '../models/article.dart';
import 'movie_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Movie>> futureMovies;
  late Future<List<Article>> futureNews;

  int currentIndex = 0;
  final ScrollController movieScrollController = ScrollController();

  final gold = const Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    futureMovies = ApiService().fetchMovies();
    futureNews = NewsService().fetchTopHeadlines();
  }

  Future<void> _openUrl(String? url) async {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ===================== APP BAR =====================
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(color: gold, width: 1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: gold, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Cari Film...",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Icon(Icons.person_outline, color: gold, size: 28),
          const SizedBox(width: 12),
          Icon(Icons.notifications_none, color: gold, size: 28),
          const SizedBox(width: 12),
        ],
      ),

      // ===================== BODY =====================
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // ===================== PROMO SLIDER =====================
            CarouselSlider(
              options: CarouselOptions(
                height: 160,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 0.9,
                autoPlayInterval: const Duration(seconds: 4),
              ),
              items: List.generate(
                13,
                (i) => ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    "assets/banner/promo${i + 1}.jpg",
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Sedang Tayang",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: gold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ===================== MOVIE LIST =====================
            FutureBuilder<List<Movie>>(
              future: futureMovies,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (!snap.hasData || snap.data!.isEmpty) {
                  return const Center(child: Text("Tidak ada film tersedia"));
                }

                final movies = snap.data!;

                return Column(
                  children: [
                    SizedBox(
                      height: 330,
                      child: ListView.builder(
                        controller: movieScrollController,
                        scrollDirection: Axis.horizontal,
                        itemCount: movies.length,
                        padding: const EdgeInsets.only(left: 16),
                        itemBuilder: (context, index) {
                          final movie = movies[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      MovieDetailPage(movieId: movie.id),
                                ),
                              );
                            },
                            child: Container(
                              width: 170,
                              margin: const EdgeInsets.only(right: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Poster
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: AspectRatio(
                                      aspectRatio: 2 / 3,
                                      child: CachedNetworkImage(
                                        imageUrl: movie.poster,
                                        fit: BoxFit.cover,
                                        placeholder: (c, s) =>
                                            Container(color: Colors.grey.shade200),
                                        errorWidget: (c, s, e) =>
                                            const Icon(Icons.broken_image, size: 40),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  // Title
                                  Text(
                                    movie.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  // Rating
                                  Row(
                                    children: [
                                      Icon(Icons.star,
                                          color: gold, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        (movie.rating ?? 0.0).toString(),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ===================== SCROLL INDICATOR =====================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            if (currentIndex > 0) {
                              setState(() => currentIndex--);
                              movieScrollController.animateTo(
                                currentIndex * 170,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            }
                          },
                          child: circleBtn(Icons.arrow_back),
                        ),
                        const SizedBox(width: 16),
                        Row(
                          children: List.generate(
                            movies.length,
                            (i) => Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentIndex == i
                                    ? gold
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () {
                            if (currentIndex < movies.length - 1) {
                              setState(() => currentIndex++);
                              movieScrollController.animateTo(
                                currentIndex * 170,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            }
                          },
                          child: circleBtn(Icons.arrow_forward),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                );
              },
            ),

            // ===================== SPOTLIGHT =====================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Spotlight",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: gold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            FutureBuilder<List<Article>>(
              future: futureNews,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final articles = snap.data ?? [];

                return CarouselSlider(
                  options: CarouselOptions(
                    height: 220,
                    autoPlay: true,
                    autoPlayInterval: const Duration(seconds: 4),
                    enlargeCenterPage: true,
                    viewportFraction: 0.92,
                  ),
                  items: articles.map((a) {
                    return GestureDetector(
                      onTap: () => _openUrl(a.url),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: gold, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              // BACKGROUND IMAGE
                              a.urlToImage != null
                                  ? CachedNetworkImage(
                                      imageUrl: a.urlToImage!,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: Colors.grey.shade300,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),

                              // GRADIENT HITAM BAWAH
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black87,
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        a.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        a.source ?? "",
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      // ===================== BOTTOM NAV =====================
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: gold,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: "Beranda"),
          BottomNavigationBarItem(
              icon: Icon(Icons.movie_outlined), label: "Film"),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined), label: "Tiket"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: "Akun"),
        ],
      ),
    );
  }

  Widget circleBtn(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37)),
      ),
      child: Icon(icon, size: 20, color: const Color(0xFFD4AF37)),
    );
  }
}
