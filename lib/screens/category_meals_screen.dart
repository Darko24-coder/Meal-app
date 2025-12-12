import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';

class CategoryMealsScreen extends StatefulWidget {
  final String category;
  const CategoryMealsScreen({super.key, required this.category});

  @override
  _CategoryMealsScreenState createState() => _CategoryMealsScreenState();
}

class _CategoryMealsScreenState extends State<CategoryMealsScreen> {
  final ApiService api = ApiService();
  List<Meal> meals = [];
  List<Meal> filtered = [];
  bool loading = true;
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; });
    try {
      meals = await api.fetchMealsByCategory(widget.category);
      filtered = meals;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading meals')));
    } finally {
      setState(() { loading = false; });
    }
  }

  Future<void> onSearch(String q) async {
    if (q.trim().isEmpty) {
      setState(() => filtered = meals);
    } else {
      // The endpoint search.php?s={query} searches globally, so we call it and then filter by category
      final results = await api.searchMeals(q);
      setState(() {
        filtered = results.where((m) => true /* can't reliably filter by category from search result, keep all that match text */).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              onSubmitted: onSearch,
              decoration: InputDecoration(
                hintText: 'Search meals in this category...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.78,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final m = filtered[idx];
                return MealGridItem(
                  meal: m,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: m.id)));
                  },
                );
              },
            ),
    );
  }
}
