import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/theme/app_colors.dart';
import '../cubits/menu/menu_cubit.dart';
import '../widgets/dish_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      // ПОЧИНЕНО: Убрали bottomNavigationBar отсюда, теперь им рулит общая навигация
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(),
              const SizedBox(height: 24),
              _buildGreeting(),
              const SizedBox(height: 20),
              _buildSearchBar(context),
              const SizedBox(height: 24),
              _buildHotDealsBanner(),
              const SizedBox(height: 24),
              _buildCategories(),
              const SizedBox(height: 24),
              _buildPopularHeader(),
              const SizedBox(height: 16),

              SizedBox(
                height: 200,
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
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.filteredDishes.length,
                      itemBuilder: (context, index) {
                        final dish = state.filteredDishes[index];
                        return Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 16),
                          child: Row(
                            children: [
                              DishCard(dish: dish),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle),
          child: const Icon(Icons.menu, color: AppColors.textPrimary, size: 20),
        ),
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle),
          child: const Icon(Icons.person_outline, color: AppColors.textPrimary, size: 20),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Добрый вечер',
          style: TextStyle(color: AppColors.accent, fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: 0.5),
        ),
        SizedBox(height: 6),
        Text(
          'Что вы хотите\nзаказать?',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2, letterSpacing: -0.5),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
            child: TextField(
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              onChanged: (value) => context.read<MenuCubit>().searchDishes(value),
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                hintText: 'Поиск блюд...',
                hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.tune, color: AppColors.textSecondary, size: 20),
        ),
      ],
    );
  }

  Widget _buildHotDealsBanner() {
    return Container(
      width: double.infinity,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  children: [
                    Icon(Icons.local_fire_department, color: AppColors.accent, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Горячие предложения',
                      style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Острая лапша\nс курицей',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.bold, height: 1.2),
                ),
                const SizedBox(height: 8),
                const Text(
                  '₽389',
                  style: TextStyle(color: AppColors.accent, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(color: AppColors.bg, shape: BoxShape.circle),
                child: const Icon(Icons.fastfood, color: AppColors.textSecondary, size: 40),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: AppColors.textPrimary, shape: BoxShape.circle),
                child: const Icon(Icons.add, color: AppColors.bg, size: 16),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ['Все', 'Пицца', 'Салаты', 'Напитки'];

    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) {
        return SizedBox(
          height: 45,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final category = categories[index];
              final bool isActive = state.selectedCategory == category;

              return GestureDetector(
                onTap: () => context.read<MenuCubit>().selectCategory(category),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accent : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                        fontSize: 14,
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

  Widget _buildPopularHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Популярные блюда',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.3),
        ),
        Text(
          'Смотреть все',
          style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}