import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsService {
  // API KEY kamu
  static const String _apiKey = "06377f28b2454e4bb32f19e8a7177320";

  Future<List<Article>> fetchTopHeadlines() async {
    if (_apiKey.isEmpty || _apiKey == "YOUR_NEWSAPI_ORG_KEY") {
      return [
        Article(
          title: "Tambahkan API key untuk melihat berita nyata",
          description: "Kamu belum memasukkan API key NewsAPI.org.",
          url: null,
          urlToImage: "https://picsum.photos/400/250",
          source: "Local",
        )
      ];
    }

    final Uri newsUri = Uri.parse(
      "https://newsapi.org/v2/top-headlines"
      "?country=id"
      "&category=general" // <-- FIX UTAMA: pasti ada data
      "&pageSize=10"
      "&apiKey=$_apiKey"
    );

    final res = await http.get(newsUri);

    if (res.statusCode != 200) {
      return [
        Article(
          title: "Koneksi gagal (${res.statusCode})",
          description: "Tidak dapat mengambil berita.",
          url: null,
          urlToImage: "https://picsum.photos/400/250",
          source: "Network",
        )
      ];
    }

    final json = jsonDecode(res.body);

    if (json['status'] != 'ok') {
      return [
        Article(
          title: "Gagal memuat berita",
          description: json['message'] ?? "Unknown error",
          url: null,
          urlToImage: "https://picsum.photos/400/250",
          source: "NewsAPI",
        )
      ];
    }

    final List articles = json['articles'] ?? [];

    // Jika NewsAPI mengembalikan 0 data → beri dummy
    if (articles.isEmpty) {
      return [
        Article(
          title: "Tidak ada berita tersedia saat ini",
          description: "Coba lagi nanti.",
          url: null,
          urlToImage: "https://picsum.photos/400/250",
          source: "Local",
        )
      ];
    }

    return articles.map((a) => Article.fromJson(a)).toList();
  }
}
