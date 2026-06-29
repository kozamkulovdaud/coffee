import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // 1. Импортируем bloc
import '../core/theme/app_colors.dart';
import '../cubits/cart/cart_cubit.dart'; // 2. Импортируем кубит корзины
import '../data/models/dish_model.dart';

class DetailScreen extends StatefulWidget {
  final DishModel dish;
  const DetailScreen({super.key, required this.dish});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  String selectedSize = '';
  List<String> selectedIngredients = [];

  @override
  void initState() {
    super.initState();
    if (widget.dish.sizes.isNotEmpty) {
      selectedSize = widget.dish.sizes[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Крупное изображение/иконка блюда вверху
          Container(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            color: AppColors.bg,
            child: Center(
              child: Icon(widget.dish.icon, size: 120, color: AppColors.accent),
            ),
          ),

          // Кнопка назад и Избранное
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle),
                    child: const Icon(Icons.favorite_border, color: AppColors.accent, size: 20),
                  ),
                ],
              ),
            ),
          ),

          // Нижняя закругленная карточка с контентом
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.6,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.dish.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('₽${widget.dish.price.toInt()}', style: const TextStyle(color: AppColors.accent, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(widget.dish.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.4)),
                  const SizedBox(height: 20),

                  // Выбор размера
                  const Text('Размер', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: widget.dish.sizes.map((size) {
                      final isSelected = selectedSize == size;
                      return GestureDetector(
                        onTap: () => setState(() => selectedSize = size),
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.transparent : AppColors.bg,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected ? Border.all(color: AppColors.accent, width: 1.5) : null,
                          ),
                          child: Text(size, style: TextStyle(color: isSelected ? AppColors.accent : AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        ),
                      );
                    }).toList(),
                  ),

                  const Spacer(),

                  // Кнопка добавления в корзину
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      // 3. Добавляем реальный вызов логики корзины при нажатии
                      onPressed: () {
                        context.read<CartCubit>().addDish(widget.dish);

                        // Показываем красивое всплывающее уведомление сверху или снизу экрана
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.cardBg,
                            content: Text(
                              '${widget.dish.name} добавлен в корзину!',
                              style: const TextStyle(color: AppColors.textPrimary),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Добавить в корзину', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('₽${widget.dish.price.toInt()}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}