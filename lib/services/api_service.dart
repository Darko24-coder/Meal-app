import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const base = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final url = Uri.parse('$base/categories.php');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = json.decode(res.body);
      final list = map['categories'] as List;
      return list.map((e) => Category.fromJson(e)).toList();
    }
    throw Exception('Failed to load categories');
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final url = Uri.parse('$base/filter.php?c=$category');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = json.decode(res.body);
      final list = map['meals'] as List;
      return list.map((e) => Meal.fromJson(e)).toList();
    }
    throw Exception('Failed to load meals for $category');
  }

  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse('$base/search.php?s=$query');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = json.decode(res.body);
      if (map['meals'] == null) return [];
      final list = map['meals'] as List;
      // note: search returns full meal detail, but reuse Meal minimal model (id, name, thumb)
      return list.map((e) => Meal.fromSearchJson(e)).toList();
    }
    throw Exception('Failed to search meals');
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final url = Uri.parse('$base/lookup.php?i=$id');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = json.decode(res.body);
      final list = map['meals'] as List;
      return MealDetail.fromJson(list.first);
    }
    throw Exception('Failed to load meal detail');
  }

  Future<MealDetail> fetchRandomMeal() async {
    final url = Uri.parse('$base/random.php');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = json.decode(res.body);
      final list = map['meals'] as List;
      return MealDetail.fromJson(list.first);
    }
    throw Exception('Failed to load random meal');
  }
}
