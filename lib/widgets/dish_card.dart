import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../data/models/dish_model.dart';
import '../screens/detail_screen.dart';

class DishCard extends StatelessWidget {
  final DishModel dish;

  const DishCard({super.key, required this.dish});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailScreen(dish: dish)),
        );
      },
      child: Container(
        width: 160, // Четко фиксируем ширину элемента внутри скролла
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
              child: Icon(dish.icon, color: AppColors.textSecondary, size: 36),
            ),
            const SizedBox(height: 10),
            Text(
                dish.name,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₽${dish.price.toInt()}', style: const TextStyle(color: AppColors.accent, fontSize: 14, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: AppColors.textPrimary, size: 12),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}