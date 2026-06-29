import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';
import '../../data/models/dish_model.dart';

class WaiterMainScreen extends StatelessWidget {
  const WaiterMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<WaiterCubit, WaiterState>(
          builder: (context, state) {
            return Row(
              children: [
                // ЛЕВАЯ ЧАСТЬ (40% экрана для телефона) — Столы и Чек
                Expanded(
                  flex: 4,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.cardBg,
                      border: Border(right: BorderSide(color: AppColors.bg, width: 2)),
                    ),
                    child: Column(
                      children: [
                        _buildWaiterHeader(context),
                        Expanded(child: _buildTablesGrid(context, state)),
                        _buildCurrentOrderZone(context, state),
                      ],
                    ),
                  ),
                ),

                // ПРАВАЯ ЧАСТЬ (60% экрана) — Меню
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      _buildCategoryBar(context, state),
                      Expanded(child: _buildExpressMenu(context, state)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // 1. Компактная шапка для узкой колонки
  Widget _buildWaiterHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.add_box_outlined, color: AppColors.accent, size: 26),
                onPressed: () => _showNewTableDialog(context),
              )
            ],
          ),
          const SizedBox(height: 8),
          const FittedBox(child: Text('Константин', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14))),
          const FittedBox(child: Text('Смена: Дневная', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  // 2. Сетка столов (ОДНА КОЛОНКА для телефона)
  Widget _buildTablesGrid(BuildContext context, WaiterState state) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1, // ОДНА КОЛОНКА
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.5, // Делаем карточки прямоугольными
      ),
      itemCount: state.tables.length,
      itemBuilder: (context, index) {
        final table = state.tables[index];
        final isSelected = state.selectedTableNumber == table.number;

        return GestureDetector(
          onTap: () => context.read<WaiterCubit>().selectTable(table.number),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.bg : AppColors.bg.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.accent : _getStatusColor(table.status).withOpacity(0.4),
                width: isSelected ? 2 : 1,
              ),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Стол ${table.number}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                    Icon(Icons.circle, color: _getStatusColor(table.status), size: 10),
                  ],
                ),
                const SizedBox(height: 4),
                if (table.status != TableStatus.free) ...[
                  Text('👥 ${table.guestsCount} • ${table.minutesElapsed}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                  Text('${table.totalPrice.toInt()} сом', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
                ] else
                  const Text('Свободен', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
        );
      },
    );
  }

  // 5 & 6. Корзина (Тексты обернуты в Expanded, чтобы не вылезать за края)
  Widget _buildCurrentOrderZone(BuildContext context, WaiterState state) {
    final table = state.selectedTable;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text('Стол ${table.number}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13))),
              if (table.status != TableStatus.free)
                GestureDetector(
                  onTap: () => _showPaymentSheet(context, table.totalPrice),
                  child: const Text('Оплата', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                )
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 120),
            child: table.items.isEmpty
                ? const Center(child: Text('Пусто', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)))
                : ListView.builder(
              shrinkWrap: true,
              itemCount: table.items.length,
              itemBuilder: (context, idx) {
                final item = table.items[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text('${item.quantity}x ', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 12)),
                      Expanded(
                        child: Text(
                          item.dish.name,
                          style: TextStyle(color: item.isSentToKitchen ? AppColors.textSecondary : AppColors.textPrimary, fontSize: 11),
                          maxLines: 1, overflow: TextOverflow.ellipsis, // Защита от переполнения текста
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.read<WaiterCubit>().updateQuantity(item.dish.id, -1),
                        child: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 18),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => context.read<WaiterCubit>().updateQuantity(item.dish.id, 1),
                        child: const Icon(Icons.add_circle_outline, color: Colors.green, size: 18),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(color: AppColors.cardBg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Итог:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('${table.totalPrice.toInt()} сом', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: table.items.any((item) => !item.isSentToKitchen)
                  ? () => context.read<WaiterCubit>().sendToKitchen()
                  : null,
              child: const Text('На кухню', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          )
        ],
      ),
    );
  }

  // 4. Панель категорий
  Widget _buildCategoryBar(BuildContext context, WaiterState state) {
    final categories = ['Все', 'Пицца', 'Салаты', 'Напитки'];
    return Container(
      height: 50,
      color: AppColors.cardBg,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: categories.length,
        itemBuilder: (context, idx) {
          final cat = categories[idx];
          final isSelected = state.currentCategory == cat;
          return GestureDetector(
            onTap: () => context.read<WaiterCubit>().changeCategory(cat),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : AppColors.bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(cat, style: TextStyle(color: isSelected ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          );
        },
      ),
    );
  }

  // Сетка меню (ДВЕ КОЛОНКИ для телефона)
  Widget _buildExpressMenu(BuildContext context, WaiterState state) {
    final filteredDishes = state.currentCategory == 'Все'
        ? mockDishes
        : mockDishes.where((d) => d.category == state.currentCategory).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // ДВЕ КОЛОНКИ
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.85, // Сделали карточки чуть выше
      ),
      itemCount: filteredDishes.length,
      itemBuilder: (context, idx) {
        final dish = filteredDishes[idx];
        return GestureDetector(
          onTap: () => context.read<WaiterCubit>().addDishToSelectedTable(dish),
          onLongPress: () => _showModifiersDialog(context, dish),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(dish.icon, color: AppColors.accent, size: 24),
                Text(dish.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text('${dish.price.toInt()} сом', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
        );
      },
    );
  }

  // Окна операций остались без изменений (они всплывающие и не ломают верстку)
  void _showNewTableDialog(BuildContext context) {
    int tableNum = 1;
    int guests = 2;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('Новый стол', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Номер стола', labelStyle: TextStyle(color: AppColors.textSecondary)),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              onChanged: (v) => tableNum = int.tryParse(v) ?? 1,
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Гостей', labelStyle: TextStyle(color: AppColors.textSecondary)),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              onChanged: (v) => guests = int.tryParse(v) ?? 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () {
              context.read<WaiterCubit>().openNewTable(tableNum, guests);
              Navigator.pop(ctx);
            },
            child: const Text('Создать', style: TextStyle(color: AppColors.textPrimary)),
          )
        ],
      ),
    );
  }

  void _showModifiersDialog(BuildContext context, DishModel dish) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text('Модификаторы: ${dish.name}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Комментарий:', style: TextStyle(color: AppColors.textSecondary)),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text('Без лука', style: TextStyle(fontSize: 12)), backgroundColor: AppColors.bg),
                Chip(label: Text('Без соли', style: TextStyle(fontSize: 12)), backgroundColor: AppColors.bg),
                Chip(label: Text('Острое', style: TextStyle(fontSize: 12)), backgroundColor: AppColors.bg),
              ],
            )
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Готово', style: TextStyle(color: AppColors.textPrimary)),
          )
        ],
      ),
    );
  }

  void _showPaymentSheet(BuildContext context, double total) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Оплата: ${total.toInt()} сом', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.money, color: Colors.green),
              title: const Text('Наличные', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () { context.read<WaiterCubit>().closeTable(); Navigator.pop(ctx); },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text('Карта', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () { context.read<WaiterCubit>().closeTable(); Navigator.pop(ctx); },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code, color: AppColors.accent),
              title: const Text('QR-код', style: TextStyle(color: AppColors.textPrimary)),
              onTap: () { context.read<WaiterCubit>().closeTable(); Navigator.pop(ctx); },
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.free: return Colors.green;
      case TableStatus.waiting: return Colors.orange;
      case TableStatus.cooking: return Colors.blue;
      case TableStatus.bill: return Colors.purple;
      case TableStatus.help: return Colors.red;
    }
  }
}