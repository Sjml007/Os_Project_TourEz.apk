// lib/features/home_screen/attraction_story_item.dart
import 'package:flutter/material.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/utils/attraction_model.dart';
// ⭐️ Removed unused import: 'package:mohan/data/attraction_data.dart';

class AttractionStoryItem extends StatelessWidget {
  final Attraction attraction;
  final String distance;
  final VoidCallback onTap;

  const AttractionStoryItem({
    super.key,
    required this.attraction,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage(attraction.imageUrl),
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 8),
            Text(
              attraction.name,
              style: AppTextStyle.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                distance,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodySmall,
                  Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
