class Article {
  final String title;
  final String? description;
  final String? url;
  final String? urlToImage;
  final String? source;

  Article({
    required this.title,
    this.description,
    this.url,
    this.urlToImage,
    this.source,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'No Title',
      description: json['description'],
      url: json['url'],
      urlToImage: json['urlToImage'],
      source: json['source']?['name'] ?? 'Unknown',
    );
  }
}
