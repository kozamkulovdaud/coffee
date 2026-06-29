import 'package:flutter/material.dart';

class DishModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final IconData icon;
  final List<String> sizes;
  final List<Map<String, dynamic>> ingredients;

  DishModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.icon,
    required this.sizes,
    required this.ingredients,
  });
}

// Фейковые данные для теста (наш расширенный список блюд)
final List<DishModel> mockDishes = [
  DishModel(
    id: '1',
    name: 'Пицца Пепперони',
    category: 'Пицца',
    description: 'Классическая пицца с пикантной пепперони, моцареллой и фирменным томатным соусом.',
    price: 649.00,
    icon: Icons.local_pizza,
    sizes: ['Маленькая', 'Средняя', 'Большая'],
    ingredients: [
      {'name': 'Грибы', 'price': 89},
      {'name': 'Оливки', 'price': 69},
      {'name': 'Сыр', 'price': 119},
    ],
  ),
  DishModel(
    id: '2',
    name: 'Пицца Маргарита',
    category: 'Пицца',
    description: 'Традиционное итальянское сочетание моцареллы, томатов и соуса песто.',
    price: 549.00,
    icon: Icons.local_pizza,
    sizes: ['Маленькая', 'Средняя', 'Большая'],
    ingredients: [
      {'name': 'Томаты', 'price': 59},
      {'name': 'Сыр', 'price': 119},
    ],
  ),
  DishModel(
    id: '3',
    name: 'Салат Цезарь',
    category: 'Салаты',
    description: 'Хрустящие листья салата, сочная куриная грудка, сухарики и пармезан.',
    price: 419.00,
    icon: Icons.bento,
    sizes: ['Стандарт'],
    ingredients: [
      {'name': 'Гренки', 'price': 29},
      {'name': 'Соус', 'price': 49},
    ],
  ),
  DishModel(
    id: '4',
    name: 'Кола со льдом',
    category: 'Напитки',
    description: 'Освежающий классический напиток с кубиками льда и лимоном.',
    price: 149.00,
    icon: Icons.local_drink,
    sizes: ['0.33л', '0.5л'],
    ingredients: [],
  ),
];