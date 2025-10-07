class Product {
  final String name;
  final String category;
  final String image;
  final double price;

  Product({
    required this.name,
    required this.category,
    required this.image,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['name'],
      category: json['category'],
      image: json['image'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'image': image,
    'price': price,
  };
}
