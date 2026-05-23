/// Tek bir INCI bileşeninin analiz sonucu modeli.

class IngredientModel {
  final String inciName;
  final double score;
  final List<String> categories;
  final bool allergen;
  final String irritantLevel;
  final bool vegan;
  final bool organic;
  final String description;
  final bool isFlagged;
  final String? flagReason;

  IngredientModel({
    required this.inciName,
    required this.score,
    this.categories = const [],
    this.allergen = false,
    this.irritantLevel = 'low',
    this.vegan = true,
    this.organic = false,
    this.description = '',
    this.isFlagged = false,
    this.flagReason,
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      inciName: json['inci_name'] ?? '',
      score: (json['score'] ?? 2.5).toDouble(),
      categories: List<String>.from(json['categories'] ?? []),
      allergen: json['allergen'] ?? false,
      irritantLevel: json['irritant_level'] ?? 'low',
      vegan: json['vegan'] ?? true,
      organic: json['organic'] ?? false,
      description: json['description'] ?? '',
      isFlagged: json['is_flagged'] ?? false,
      flagReason: json['flag_reason'],
    );
  }
}
