import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../cubits/waiter/waiter_cubit.dart';

class WaiterPaymentScreen extends StatefulWidget {
  final int tableId;
  final double totalAmount;

  const WaiterPaymentScreen({
    super.key,
    required this.tableId,
    required this.totalAmount,
  });

  @override
  State<WaiterPaymentScreen> createState() => _WaiterPaymentScreenState();
}

class _WaiterPaymentScreenState extends State<WaiterPaymentScreen> {
  // По умолчанию выбран первый способ оплаты
  String _selectedMethod = 'Cash';

  // Список способов оплаты точно по твоему макету (с иконками)
  final List<Map<String, dynamic>> _methods = [
    {'id': 'Cash', 'title': 'Cash', 'icon': Icons.wallet_rounded},
    {'id': 'Card', 'title': 'Card', 'icon': Icons.credit_card_rounded},
    {'id': 'QRCode', 'title': 'QR Code', 'icon': Icons.qr_code_scanner_rounded},
    {'id': 'Split', 'title': 'Split payment', 'icon': Icons.call_split_rounded},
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
        title: const Text(
          'Payment',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Верхняя плашка с итоговой суммой (как на макете)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total amount',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
                Text(
                  '\$${widget.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            const Text(
              'Payment method',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),

            // Список опций оплаты
            Expanded(
              child: ListView.builder(
                itemCount: _methods.length,
                itemBuilder: (context, index) {
                  final method = _methods[index];
                  final isSelected = _selectedMethod == method['id'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMethod = method['id'];
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected
                            ? Border.all(color: const Color(0xFFD4A373), width: 1.5)
                            : Border.all(color: Colors.transparent, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            method['icon'],
                            color: isSelected ? const Color(0xFFD4A373) : AppColors.textSecondary,
                            size: 24,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            method['title'],
                            style: TextStyle(
                              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          const Spacer(),
                          // Кастомный круглый чекбокс справа (точно как на дизайне)
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? const Color(0xFFD4A373) : Colors.transparent,
                              border: Border.all(
                                color: isSelected ? const Color(0xFFD4A373) : AppColors.textSecondary.withOpacity(0.5),
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, size: 14, color: AppColors.bg)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Большая нижняя кнопка подтверждения закрытия чека
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4A373),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  // Вызываем метод очистки/закрытия стола в Cubit
                  context.read<WaiterCubit>().closeTable();

                  // Показываем красивое системное уведомление об успехе
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color(0xFF2A3B2A),
                      content: Text(
                        'Table ${widget.tableId} successfully closed via $_selectedMethod!',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );

                  // Возвращаем официанта на самый первый экран — к списку столов
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text(
                  'Confirm payment',
                  style: TextStyle(
                    color: AppColors.bg,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}