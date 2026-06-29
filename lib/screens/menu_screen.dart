import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/theme/app_colors.dart';
import '../cubits/menu/menu_cubit.dart';
import '../widgets/dish_card.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Полное меню',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              _buildSearchBar(context),
              const SizedBox(height: 20),
              _buildCategories(),
              const SizedBox(height: 20),

              // Сетка со всеми блюдами выбранной категории
              Expanded(
                child: BlocBuilder<MenuCubit, MenuState>(
                  builder: (context, state) {
                    if (state.filteredDishes.isEmpty) {
                      return const Center(
                        child: Text(
                          'Ничего не найдено',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      );
                    }

                    return GridView.builder(
                      itemCount: state.filteredDishes.length,
                      padding: const EdgeInsets.only(bottom: 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // 2 колонки
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.78, // Соотношение сторон карточки, чтобы текст не влезал на иконку
                      ),
                      itemBuilder: (context, index) {
                        final dish = state.filteredDishes[index];
                        // Переиспользуем нашу готовую карточку, обернув ее, чтобы убрать лишний Row из старого фикса
                        return Row(
                          children: [
                            DishCard(dish: dish),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
      child: TextField(
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        onChanged: (value) => context.read<MenuCubit>().searchDishes(value),
        decoration: const InputDecoration(
          icon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
          hintText: 'Поиск по всему меню...',
          hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ['Все', 'Пицца', 'Салаты', 'Напитки'];

    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) {
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              final bool isActive = state.selectedCategory == category;

              return GestureDetector(
                onTap: () => context.read<MenuCubit>().selectCategory(category),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accent : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}