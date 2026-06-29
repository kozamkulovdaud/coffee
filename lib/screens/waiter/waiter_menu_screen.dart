import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';
import '../../data/models/dish_model.dart';
import 'waiter_dish_customize_screen.dart'; // Следующий экран кастомизации

class WaiterMenuScreen extends StatefulWidget {
  const WaiterMenuScreen({super.key});

  @override
  State<WaiterMenuScreen> createState() => _WaiterMenuScreenState();
}

class _WaiterMenuScreenState extends State<WaiterMenuScreen> {
  String _activeCategory = 'Популярное';

  final List<String> _categories = [
    'Популярное',
    'Пицца',
    'Бургеры',
    'Салаты',
    'Паста',
    'Напитки',
    'Десерты'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Меню', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: AppColors.textPrimary), onPressed: () {}),
        ],
      ),
      body: Row(
        children: [
          // Левая колонка выбора категорий
          Container(
            width: 100,
            color: AppColors.cardBg.withOpacity(0.5),
            child: ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _activeCategory == category;

                return GestureDetector(
                  onTap: () => setState(() => _activeCategory = category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.cardBg : Colors.transparent,
                      border: isSelected ? const Border(
                        left: BorderSide(color: Color(0xFFD4A373), width: 3),
                      ) : null,
                    ),
                    child: Text(
                      category,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFFD4A373) : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Правая колонка со списком блюд выбранной категории
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mockDishes.length, // Используем твой мок-список блюд
              itemBuilder: (context, index) {
                final dish = mockDishes[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // Иконка или плейсхолдер картинки блюда
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(dish.icon, color: const Color(0xFFD4A373), size: 30),
                      ),
                      const SizedBox(width: 14),

                      // Название и цена
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dish.name,
                              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${dish.price.toInt()} сом',
                              style: const TextStyle(color: Color(0xFFD4A373), fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),

                      // Кнопка "+" открывает карточку кастомизации и добавления модификаторов
                      IconButton(
                        icon: const Icon(Icons.add_box_rounded, color: Color(0xFFD4A373), size: 32),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WaiterDishCustomizeScreen(dish: dish),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
