enum FoodSafetyLevel { safe, moderation, avoid }

class FoodAnalysis {
  final FoodSafetyLevel safetyLevel;
  final String recommendation;
  final String explanation;
  final String? healthierAlternative;
  final List<String> concerns;

  FoodAnalysis({
    required this.safetyLevel,
    required this.recommendation,
    required this.explanation,
    this.healthierAlternative,
    required this.concerns,
  });

  factory FoodAnalysis.fromJson(Map<String, dynamic> json) {
    return FoodAnalysis(
      safetyLevel: _parseSafetyLevel(json['safetyLevel'] ?? 'safe'),
      recommendation: json['recommendation'] ?? '',
      explanation: json['explanation'] ?? '',
      healthierAlternative: json['healthierAlternative'],
      concerns: List<String>.from(json['concerns'] ?? []),
    );
  }

  static FoodSafetyLevel _parseSafetyLevel(String level) {
    switch (level.toLowerCase()) {
      case 'safe':
        return FoodSafetyLevel.safe;
      case 'moderation':
        return FoodSafetyLevel.moderation;
      case 'avoid':
        return FoodSafetyLevel.avoid;
      default:
        return FoodSafetyLevel.safe;
    }
  }
}