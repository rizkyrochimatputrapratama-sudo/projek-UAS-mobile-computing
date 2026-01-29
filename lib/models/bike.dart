class Bike {
  final int id;
  final String name;
  final String brand;
  final int price;
  final String description;
  final String imageUrl;
  final String createdAt;

  Bike({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.createdAt,
  });

  factory Bike.fromJson(Map<String, dynamic> json) {
    return Bike(
      id: int.tryParse("${json['id']}") ?? 0,
      name: (json['name'] ?? "").toString(),
      brand: (json['brand'] ?? "").toString(),
      price: int.tryParse("${json['price']}") ?? 0,
      description: (json['description'] ?? "").toString(),
      imageUrl: (json['image_url'] ?? "").toString(),
      createdAt: (json['created_at'] ?? "").toString(),
    );
  }
}
