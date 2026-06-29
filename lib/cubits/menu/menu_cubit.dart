import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dish_model.dart';

class MenuState {
  final String selectedCategory;
  final String searchQuery;
  final List<DishModel> filteredDishes;

  MenuState({
    required this.selectedCategory,
    required this.searchQuery,
    required this.filteredDishes,
  });
}

class MenuCubit extends Cubit<MenuState> {
  MenuCubit() : super(MenuState(selectedCategory: 'Все', searchQuery: '', filteredDishes: mockDishes));

  String _currentCategory = 'Все';
  String _currentQuery = '';

  // Фильтрация по категории
  void selectCategory(String category) {
    _currentCategory = category;
    _applyFilter();
  }

  // Фильтрация по поисковому запросу
  void searchDishes(String query) {
    _currentQuery = query.toLowerCase();
    _applyFilter();
  }

  void _applyFilter() {
    List<DishModel> results = mockDishes;

    // 1. Применяем категорию
    if (_currentCategory != 'Все') {
      results = results.where((dish) => dish.category == _currentCategory).toList();
    }

    // 2. Применяем поиск по буквам
    if (_currentQuery.isNotEmpty) {
      results = results.where((dish) => dish.name.toLowerCase().contains(_currentQuery)).toList();
    }

    emit(MenuState(
      selectedCategory: _currentCategory,
      searchQuery: _currentQuery,
      filteredDishes: results,
    ));
  }
}