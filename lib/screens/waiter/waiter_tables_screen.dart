import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';
import 'waiter_order_detail_screen.dart'; // Экран деталей заказа
import 'waiter_profile_screen.dart';      // Экран профиля

class WaiterTablesScreen extends StatefulWidget {
  const WaiterTablesScreen({super.key});

  @override
  State<WaiterTablesScreen> createState() => _WaiterTablesScreenState();
}

class _WaiterTablesScreenState extends State<WaiterTablesScreen> {
  String _selectedFilter = 'Все';
  int _currentBottomNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      // 1. Верхний бар с навигацией и поиском
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: const Icon(Icons.menu, color: AppColors.textPrimary),
        title: const Center(
          child: Text(
            'Столы',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {},
          )
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<WaiterCubit, WaiterState>(
          builder: (context, state) {
            // Фильтрация столов по статусам
            final filteredTables = state.tables.where((table) {
              if (_selectedFilter == 'Свободные') return table.status == TableStatus.free;
              if (_selectedFilter == 'Активные') return table.status != TableStatus.free;
              return true; // Для 'Все' и 'Мои столы'
            }).toList();

            return Column(
              children: [
                // 2. Горизонтальные быстрые фильтры из референса
                _buildFilterChips(),

                // 3. Сетка столов (Просторная, по 2 в ряд)
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: filteredTables.length,
                    itemBuilder: (context, index) {
                      final table = filteredTables[index];
                      return _buildTableCard(context, table);
                    },
                  ),
                ),

                // 4. Закрепленная кнопка "+ Новый стол" снизу экрана
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4A373), // Песочный премиальный цвет из референса
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.add, color: AppColors.bg),
                      label: const Text(
                        'Новый стол',
                        style: TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onPressed: () => _showNewTableBottomSheet(context),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),

      // 5. Нижнее меню навигации (Столы, Меню, Заказы, Профиль)
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.cardBg,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFD4A373),
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() => _currentBottomNavIndex = index);
          if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const WaiterProfileScreen()));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Столы'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Меню'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Заказы'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профиль'),
        ],
      ),
    );
  }

  // Виджет фильтров
  Widget _buildFilterChips() {
    final filters = ['Все', 'Мои столы', 'Активные', 'Свободные'];
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, idx) {
          final filter = filters[idx];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFD4A373) : AppColors.cardBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? AppColors.bg : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Виджет одной карточки стола
  Widget _buildTableCard(BuildContext context, table) {
    return GestureDetector(
      onTap: () {
        context.read<WaiterCubit>().selectTable(table.number);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const WaiterOrderDetailScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${table.number}',
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.circle, color: _getStatusColor(table.status), size: 12),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (table.status != TableStatus.free) ...[
                  Text('${table.guestsCount} мест', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(table.minutesElapsed, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    '${table.totalPrice.toInt()} сом',
                    style: const TextStyle(color: Color(0xFFD4A373), fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ] else ...[
                  const Text('Свободен', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 18),
                ]
              ],
            )
          ],
        ),
      ),
    );
  }

  // 3. Окно создания нового стола (Выезжает снизу, быстрое заполнение)
  void _showNewTableBottomSheet(BuildContext context) {
    int tableNum = 1;
    int guests = 2;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Открыть новый стол', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Номер стола',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.bg)),
              ),
              onChanged: (v) => tableNum = int.tryParse(v) ?? 1,
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Количество гостей',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.bg)),
              ),
              onChanged: (v) => guests = int.tryParse(v) ?? 2,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4A373)),
                onPressed: () {
                  context.read<WaiterCubit>().openNewTable(tableNum, guests);
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const WaiterOrderDetailScreen()));
                },
                child: const Text('Создать', style: TextStyle(color: AppColors.bg, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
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