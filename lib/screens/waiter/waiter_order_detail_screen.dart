import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';
import 'waiter_menu_screen.dart'; // Экран добавления блюд
import 'waiter_payment_screen.dart'; // 1. ДОБАВИЛИ ИМПОРТ ЭКРАНА ОПЛАТЫ

class WaiterOrderDetailScreen extends StatefulWidget {
  const WaiterOrderDetailScreen({super.key});

  @override
  State<WaiterOrderDetailScreen> createState() => _WaiterOrderDetailScreenState();
}

class _WaiterOrderDetailScreenState extends State<WaiterOrderDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WaiterCubit, WaiterState>(
      builder: (context, state) {
        final table = state.selectedTable;

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Стол ${table.number}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary), onPressed: () {}),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Верхние системные данные стола (Места, Время, Статус)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.people_outline, color: AppColors.textSecondary, size: 18),
                    const SizedBox(width: 4),
                    Text('${table.guestsCount} места', style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, color: AppColors.textSecondary, size: 18),
                    const SizedBox(width: 4),
                    Text(table.minutesElapsed, style: const TextStyle(color: AppColors.textSecondary)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('В процессе', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              // Вкладки: Заказ / Инфо / История из референса
              TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFFD4A373),
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: const [
                  Tab(text: 'Заказ'),
                  Tab(text: 'Инфо'),
                  Tab(text: 'История'),
                ],
              ),

              // Список добавленных блюд
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOrderList(context, table),
                    const Center(child: Text('Информация о бронировании', style: TextStyle(color: AppColors.textSecondary))),
                    const Center(child: Text('История изменений стола', style: TextStyle(color: AppColors.textSecondary))),
                  ],
                ),
              ),

              // Нижний блок Итого + Кнопки действий
              _buildBottomActionPanel(context, table),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderList(BuildContext context, table) {
    if (table.items.isEmpty) {
      return const Center(child: Text('В заказе пока нет блюд', style: TextStyle(color: AppColors.textSecondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: table.items.length,
      itemBuilder: (context, index) {
        final item = table.items[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(item.dish.icon, color: const Color(0xFFD4A373), size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.dish.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${item.dish.price.toInt()} сом', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                    onPressed: () => context.read<WaiterCubit>().updateQuantity(item.dish.id, -1),
                  ),
                  Text('${item.quantity}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                    onPressed: () => context.read<WaiterCubit>().updateQuantity(item.dish.id, 1),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // 2. ПОЛНОСТЬЮ ОБНОВИЛИ ПАНЕЛЬ ДЕЙСТВИЙ
  Widget _buildBottomActionPanel(BuildContext context, table) {
    final hasNewItems = table.items.any((item) => !item.isSentToKitchen);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Итого', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              Text('${table.totalPrice.toInt()} сом', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),

          // Если на столе есть отправленные на кухню блюда и нет новых незафиксированных,
          // показываем удобную большую кнопку перехода к Расчету/Оплате
          if (table.items.isNotEmpty && !hasNewItems)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4A373),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WaiterPaymentScreen(
                        tableId: table.number,
                        totalAmount: table.totalPrice,
                      ),
                    ),
                  );
                },
                child: const Text('Перейти к оплате', style: TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            )
          else
          // В противном случае показываем стандартные кнопки: Добавить / На кухню
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD4A373)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const WaiterMenuScreen()));
                      },
                      child: const Text('Добавить блюда', style: TextStyle(color: Color(0xFFD4A373), fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4A373),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: hasNewItems ? () {
                        context.read<WaiterCubit>().sendToKitchen();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Заказ успешно отправлен на кухню!')),
                        );
                      } : null,
                      child: const Text('На кухню', style: TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            )
        ],
      ),
    );
  }
}