import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'category_meals_screen.dart';
import 'random_meal_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService api = ApiService();
  List<Category> categories = [];
  List<Category> filtered = [];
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
      categories = await api.fetchCategories();
      filtered = categories;
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading categories')));
    } finally {
      setState(() { loading = false; });
    }
  }

  void onSearch(String q) {
    if (q.trim().isEmpty) {
      setState(() => filtered = categories);
    } else {
      setState(() {
        filtered = categories
            .where((c) => c.name.toLowerCase().contains(q.toLowerCase()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories'),
        actions: [
          // 🔹 Копче за Favorites
          IconButton(
            icon: Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FavoritesScreen()),
              );
            },
          ),

          // 🔹 Копче за Random meal
          IconButton(
            icon: Icon(Icons.shuffle),
            tooltip: 'Random meal',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RandomMealScreen()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: ListView.builder(
                padding: EdgeInsets.all(8),
                itemCount: filtered.length,
                itemBuilder: (context, idx) {
                  final c = filtered[idx];
                  return CategoryCard(
                    category: c,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryMealsScreen(category: c.name),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}