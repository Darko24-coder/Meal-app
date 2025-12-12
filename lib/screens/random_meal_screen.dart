import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_detail.dart';
import 'meal_detail_screen.dart';

class RandomMealScreen extends StatefulWidget {
  const RandomMealScreen({super.key});

  @override
  _RandomMealScreenState createState() => _RandomMealScreenState();
}

class _RandomMealScreenState extends State<RandomMealScreen> {
  final ApiService api = ApiService();
  MealDetail? meal;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; });
    try {
      meal = await api.fetchRandomMeal();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading random meal')));
    } finally {
      setState(() { loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Random Meal'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: load),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : meal == null
              ? Center(child: Text('No meal'))
              : Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Image.network(meal!.thumb, height: 220, fit: BoxFit.cover),
                      SizedBox(height: 12),
                      Text(meal!.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(meal!.instructions),
                            ],
                          ),
                        ),
                      ),
                      ElevatedButton(
                        child: Text('View full details'),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal!.id)));
                        },
                      )
                    ],
                  ),
                ),
    );
  }
}
