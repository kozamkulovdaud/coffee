import 'package:flutter/material.dart';
import 'package:restaurantchain/screens/profile/addresses_screen.dart';
import 'package:restaurantchain/screens/profile/order_history_screen.dart';
import 'package:restaurantchain/screens/profile/payment_methods_screen.dart';
import 'package:restaurantchain/screens/profile/personal_data_screen.dart';
import 'package:restaurantchain/screens/profile/settings_screen.dart';
import 'package:restaurantchain/screens/waiter/waiter_login_screen.dart';
import 'package:restaurantchain/screens/waiter/waiter_main_screen.dart'; // 1. ДОБАВИЛИ ИМПОРТ ЭКРАНА ОФИЦИАНТА
import '../core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Профиль',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),

              // Карточка пользователя
              _buildUserCard(),
              const SizedBox(height: 24),

              // Набор пунктов меню
              _buildProfileMenu(
                title: 'Личные данные',
                icon: Icons.person_outline,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonalDataScreen())),
              ),
              _buildProfileMenu(
                title: 'История заказов',
                icon: Icons.history,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen())),
              ),
              _buildProfileMenu(
                title: 'Способы оплаты',
                icon: Icons.credit_card,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsScreen())),
              ),
              _buildProfileMenu(
                title: 'Адреса доставки',
                icon: Icons.location_on_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressesScreen())),
              ),
              _buildProfileMenu(
                title: 'Настройки',
                icon: Icons.settings_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),

              const SizedBox(height: 24),

              // 2. ВОТ СЮДА ВСТАВИЛИ: Кнопка перехода в режим официанта
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.accent, width: 1),
                    ),
                  ),
                  icon: const Icon(Icons.assignment_ind_outlined, color: AppColors.accent),
                  label: const Text(
                    'Режим официанта',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WaiterLoginScreen()),
                    );
                  },
                ),
              ),

              // Кнопка выхода
              _buildLogoutButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Виджет карточки пользователя
  Widget _buildUserCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.bg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: AppColors.accent,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Константин',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Gourmet Member',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.bg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_outlined,
              color: AppColors.textSecondary,
              size: 18,
            ),
          )
        ],
      ),
    );
  }

  // Конструктор строки меню
  Widget _buildProfileMenu({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.accent, size: 22),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: AppColors.textSecondary,
          size: 14,
        ),
      ),
    );
  }

  // Кнопка выхода
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {},
        child: const Text(
          'Выйти из аккаунта',
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}