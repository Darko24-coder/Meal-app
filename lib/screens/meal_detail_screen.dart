import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService api = ApiService();
  MealDetail? detail;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; });
    try {
      detail = await api.fetchMealDetail(widget.mealId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading meal detail')));
    } finally {
      setState(() { loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.name ?? 'Meal'),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : detail == null
              ? Center(child: Text('No details'))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CachedNetworkImage(imageUrl: detail!.thumb, height: 220, width: double.infinity, fit: BoxFit.cover),
                      SizedBox(height: 12),
                      Text(detail!.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('${detail!.category} • ${detail!.area}'),
                      SizedBox(height: 12),
                      Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      SizedBox(height: 6),
                      Text(detail!.instructions),
                      SizedBox(height: 12),
                      Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      SizedBox(height: 6),
                      ...detail!.ingredients.entries.map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical:4.0),
                        child: Text('${e.key} - ${e.value}'),
                      )),
                      SizedBox(height: 12),
                      if (detail!.youtube.isNotEmpty)
                        ElevatedButton.icon(
                          icon: Icon(Icons.play_arrow),
                          label: Text('Open YouTube video'),
                          onPressed: () async {
                            final url = detail!.youtube;
                            if (await canLaunch(url)) {
                              await launch(url);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot open link')));
                            }
                          },
                        ),
                    ],
                  ),
                ),
    );
  }
}
