/// Tam analiz sonucu modeli — tüm bileşenler, puanlar, alternatifler.

import 'ingredient_model.dart';
import 'product_model.dart';

class AnalysisResultModel {
  final List<IngredientModel> ingredients;
  final double overallScore;
  final double organicRatio;
  final double syntheticRatio;
  final bool vegan;
  final List<String> allergenWarnings;
  final List<String> unknownIngredients;
  final List<ProductModel> alternatives;
  final String summary;

  AnalysisResultModel({
    required this.ingredients,
    required this.overallScore,
    required this.organicRatio,
    required this.syntheticRatio,
    required this.vegan,
    this.allergenWarnings = const [],
    this.unknownIngredients = const [],
    this.alternatives = const [],
    this.summary = '',
  });

  factory AnalysisResultModel.fromJson(Map<String, dynamic> json) {
    return AnalysisResultModel(
      ingredients: (json['ingredients'] as List? ?? [])
          .map((e) => IngredientModel.fromJson(e))
          .toList(),
      overallScore: (json['overall_score'] ?? 0).toDouble(),
      organicRatio: (json['organic_ratio'] ?? 0).toDouble(),
      syntheticRatio: (json['synthetic_ratio'] ?? 0).toDouble(),
      vegan: json['vegan'] ?? false,
      allergenWarnings: List<String>.from(json['allergen_warnings'] ?? []),
      unknownIngredients: List<String>.from(json['unknown_ingredients'] ?? []),
      alternatives: (json['alternatives'] as List? ?? [])
          .map((e) => ProductModel.fromJson(e))
          .toList(),
      summary: json['summary'] ?? '',
    );
  }
}
