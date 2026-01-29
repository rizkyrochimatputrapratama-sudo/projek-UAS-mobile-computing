class Article {
  final int id;
  final String title;
  final String content;
  final String imageUrl;
  final String createdAt;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.createdAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: int.tryParse("${json['id']}") ?? 0,
      title: (json['title'] ?? "").toString(),
      content: (json['content'] ?? "").toString(),
      imageUrl: (json['image_url'] ?? "").toString(),
      createdAt: (json['created_at'] ?? "").toString(),
    );
  }
}
