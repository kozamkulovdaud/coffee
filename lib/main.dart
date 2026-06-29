import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:device_preview/device_preview.dart';
import 'package:restaurantchain/screens/main_navigation_screen.dart';
import 'cubits/menu/menu_cubit.dart';
import 'cubits/cart/cart_cubit.dart'; // 1. Импортируем кубит корзины
import 'cubits/waiter/waiter_cubit.dart';
import 'screens/home_screen.dart';
import 'core/theme/app_colors.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. Меняем BlocProvider на MultiBlocProvider
    return MultiBlocProvider(
      providers: [
        BlocProvider<MenuCubit>(
          create: (context) => MenuCubit(),
        ),
        BlocProvider<CartCubit>(
          create: (context) => CartCubit(), // Инициализируем корзину при старте
        ),
        BlocProvider<WaiterCubit>(create: (context) => WaiterCubit()),
      ],
      child: MaterialApp(
        title: 'Premium Food Delivery',
        debugShowCheckedModeBanner: false,

        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,

        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.bg,
          fontFamily: 'Sans-Serif',
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: AppColors.textPrimary, letterSpacing: 0.1),
            bodyMedium: TextStyle(color: AppColors.textSecondary, letterSpacing: 0.1),
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}
