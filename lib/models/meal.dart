class Meal {
  final String id;
  final String name;
  final String thumb;
  bool isFavorite = false;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
    this.isFavorite = false,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
    );
  }

  // When search returns full meal objects
  factory Meal.fromSearchJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
    );
  }
}
