import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'waiter_login_screen.dart'; // Для выхода из аккаунта

class WaiterProfileScreen extends StatelessWidget {
  const WaiterProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context), // Возврат на главный экран столов
        ),
        title: const Text('Профиль', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Аватарка
            const SizedBox(height: 16),
            const CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.cardBg,
              child: Icon(Icons.person, size: 48, color: Color(0xFFD4A373)),
            ),
            const SizedBox(height: 16),

            // Имя и роль
            const Text(
              'Константин',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Официант',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Блок статистики (Смена, Заказы, Продажи)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildStatRow('Текущая смена', '09:00 – 22:00'),
                  const Divider(color: AppColors.bg, height: 24),
                  _buildStatRow('Обслужено заказов', '24'),
                  const Divider(color: AppColors.bg, height: 24),
                  _buildStatRow('Продажи', '112 450 сом'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Меню: Уведомления, Настройки, Выход
            _buildMenuItem(
              icon: Icons.notifications_none_rounded,
              title: 'Уведомления',
              trailing: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFD4A373),
                  shape: BoxShape.circle,
                ),
                child: const Text('3', style: TextStyle(color: AppColors.bg, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              onTap: () {},
            ),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.settings_outlined,
              title: 'Настройки',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            _buildMenuItem(
              icon: Icons.logout_rounded,
              title: 'Выйти',
              iconColor: Colors.redAccent,
              textColor: Colors.redAccent,
              onTap: () {
                // Возврат на экран авторизации
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const WaiterLoginScreen()),
                      (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Вспомогательный виджет для строк статистики
  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // Вспомогательный виджет для кнопок меню
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    Color iconColor = AppColors.textSecondary,
    Color textColor = AppColors.textPrimary,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w500)),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}