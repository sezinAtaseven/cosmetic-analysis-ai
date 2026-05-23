/// Alternatif ürün modeli.

class ProductModel {
  final String name;
  final String brand;
  final String category;
  final double score;
  final int ingredientCount;
  final List<String> keyIngredients;

  ProductModel({
    required this.name,
    required this.brand,
    required this.category,
    required this.score,
    this.ingredientCount = 0,
    this.keyIngredients = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      ingredientCount: json['ingredient_count'] ?? 0,
      keyIngredients: List<String>.from(json['key_ingredients'] ?? []),
    );
  }
}
