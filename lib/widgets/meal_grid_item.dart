import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/meal.dart';

class MealGridItem extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  MealGridItem({required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: CachedNetworkImage(
              imageUrl: meal.thumb,
              fit: BoxFit.cover,
              width: double.infinity,
              placeholder: (c,s) => Center(child:CircularProgressIndicator()),
              errorWidget: (c,s,e) => Icon(Icons.error),
            ),
          ),
          SizedBox(height: 6),
          Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
