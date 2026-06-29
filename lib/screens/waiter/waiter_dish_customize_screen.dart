import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';
import '../../data/models/dish_model.dart';

class WaiterDishCustomizeScreen extends StatefulWidget {
  final DishModel dish;
  const WaiterDishCustomizeScreen({super.key, required this.dish});

  @override
  State<WaiterDishCustomizeScreen> createState() => _WaiterDishCustomizeScreenState();
}

class _WaiterDishCustomizeScreenState extends State<WaiterDishCustomizeScreen> {
  int _quantity = 1;
  final Map<String, bool> _extras = {
    'Дополнительный сыр (+50 сом)': false,
    'Грибы (+40 сом)': false,
    'Острый соус (+30 сом)': false,
  };

  @override
  Widget build(BuildContext context) {
    double basePrice = widget.dish.price;
    // Рассчитываем итоговую стоимость с учетом выбранных добавок
    if (_extras['Дополнительный сыр (+50 сом)'] == true) basePrice += 50;
    if (_extras['Грибы (+40 сом)'] == true) basePrice += 40;
    if (_extras['Острый соус (+30 сом)'] == true) basePrice += 30;

    double totalPrice = basePrice * _quantity;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // Верхняя визуальная часть с большой иконкой/картинкой блюда
          Stack(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Center(
                  child: Icon(widget.dish.icon, size: 80, color: const Color(0xFFD4A373)),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Название блюда
                  Text(
                    widget.dish.name,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Управление количеством (- 1 +)
                  const Text('Количество', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: AppColors.textSecondary, size: 28),
                        onPressed: () { if (_quantity > 1) setState(() => _quantity--); },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('$_quantity', style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD4A373), size: 28),
                        onPressed: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Текстовое поле для особых инструкций поварам
                  const Text('Особые инструкции кухне', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 12),
                  TextField(
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Например: Без лука, соус отдельно...',
                      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      filled: true,
                      fillColor: AppColors.cardBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Список доступных модификаторов/добавок
                  const Text('Добавить к блюду', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  const SizedBox(height: 8),
                  Column(
                    children: _extras.keys.map((String key) {
                      return CheckboxListTile(
                        title: Text(key, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                        value: _extras[key],
                        activeColor: const Color(0xFFD4A373),
                        checkColor: AppColors.bg,
                        contentPadding: EdgeInsets.zero,
                        // СТАЛО (правильно):
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? value) {
                          setState(() { _extras[key] = value ?? false; });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Закрепленная в самом низу кнопка добавления в заказ
          Container(
            padding: const EdgeInsets.all(24),
            color: AppColors.cardBg,
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4A373),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  // Добавляем блюдо нужное количество раз в Cubit текущего стола
                  for (int i = 0; i < _quantity; i++) {
                    context.read<WaiterCubit>().addDishToSelectedTable(widget.dish);
                  }
                  // Возвращаемся обратно на экран стола
                  Navigator.pop(context); // закрывает кастомизацию
                  Navigator.pop(context); // закрывает меню и возвращает в корзину стола
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Добавить в заказ', style: TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${totalPrice.toInt()} сом', style: const TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}