import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dish_model.dart';

// 2. Статусы столов по ТЗ
enum TableStatus { free, waiting, cooking, bill, help }

class WaiterItem {
  final DishModel dish;
  int quantity;
  bool isSentToKitchen; // 7. Для фиксации отправки на кухню
  List<String> modifiers;

  WaiterItem({
    required this.dish,
    this.quantity = 1,
    this.isSentToKitchen = false,
    this.modifiers = const [],
  });
}

class RestaurantTable {
  final int number;
  final int guestsCount;
  final String minutesElapsed;
  TableStatus status;
  List<WaiterItem> items;

  RestaurantTable({
    required this.number,
    this.guestsCount = 0,
    required this.minutesElapsed,
    this.status = TableStatus.free,
    required this.items,
  });

  double get totalPrice => items.fold(0, (sum, item) => sum + (item.dish.price * item.quantity));
}

class WaiterState {
  final List<RestaurantTable> tables;
  final int selectedTableNumber;
  final String currentCategory;

  WaiterState({
    required this.tables,
    required this.selectedTableNumber,
    required this.currentCategory,
  });

  RestaurantTable get selectedTable =>
      tables.firstWhere((t) => t.number == selectedTableNumber);
}

class WaiterCubit extends Cubit<WaiterState> {
  WaiterCubit() : super(WaiterState(
    tables: _initTables(),
    selectedTableNumber: 1,
    currentCategory: 'Все',
  ));

  static List<RestaurantTable> _initTables() {
    return List.generate(8, (index) => RestaurantTable(
      number: index + 1,
      minutesElapsed: index == 1 ? '12 мин' : '0 мин',
      status: index == 1 ? TableStatus.cooking : TableStatus.free,
      items: index == 1 ? [
        WaiterItem(dish: mockDishes[0], quantity: 2, isSentToKitchen: true),
        WaiterItem(dish: mockDishes[2], quantity: 1, isSentToKitchen: true),
      ] : [],
    ));
  }

  void selectTable(int tableNumber) {
    emit(WaiterState(tables: state.tables, selectedTableNumber: tableNumber, currentCategory: state.currentCategory));
  }

  void changeCategory(String category) {
    emit(WaiterState(tables: state.tables, selectedTableNumber: state.selectedTableNumber, currentCategory: category));
  }

  // 3. Открытие нового стола
  void openNewTable(int tableNumber, int guests) {
    final updated = state.tables.map((t) {
      if (t.number == tableNumber) {
        return RestaurantTable(
          number: tableNumber,
          guestsCount: guests,
          minutesElapsed: '1 мин',
          status: TableStatus.waiting,
          items: [],
        );
      }
      return t;
    }).toList();
    emit(WaiterState(tables: updated, selectedTableNumber: tableNumber, currentCategory: state.currentCategory));
  }

  // 4. Добавление блюда в одно нажатие
  void addDishToSelectedTable(DishModel dish) {
    final currentTable = state.selectedTable;
    if (currentTable.status == TableStatus.free) return; // Нельзя добавить на пустой стол

    List<WaiterItem> updatedItems = List.from(currentTable.items);
    final existingIndex = updatedItems.indexWhere((item) => item.dish.id == dish.id && !item.isSentToKitchen);

    if (existingIndex >= 0) {
      updatedItems[existingIndex].quantity += 1;
    } else {
      updatedItems.add(WaiterItem(dish: dish));
    }

    _updateTableItems(currentTable.number, updatedItems);
  }

  // Изменение количества в корзине
  void updateQuantity(String dishId, int delta) {
    final currentTable = state.selectedTable;
    List<WaiterItem> updatedItems = List.from(currentTable.items);
    final index = updatedItems.indexWhere((item) => item.dish.id == dishId);

    if (index >= 0) {
      updatedItems[index].quantity += delta;
      if (updatedItems[index].quantity <= 0) {
        updatedItems.removeAt(index);
      }
      _updateTableItems(currentTable.number, updatedItems);
    }
  }

  // 6 & 7. Отправка незафиксированных блюд на кухню
  void sendToKitchen() {
    final currentTable = state.selectedTable;
    final updatedItems = currentTable.items.map((item) {
      item.isSentToKitchen = true;
      return item;
    }).toList();

    final updatedTables = state.tables.map((t) {
      if (t.number == currentTable.number) {
        return RestaurantTable(
          number: t.number,
          guestsCount: t.guestsCount,
          minutesElapsed: t.minutesElapsed,
          status: TableStatus.cooking, // Переводим в статус "Готовят"
          items: updatedItems,
        );
      }
      return t;
    }).toList();

    emit(WaiterState(tables: updatedTables, selectedTableNumber: state.selectedTableNumber, currentCategory: state.currentCategory));
  }

  // Изменить статус стола вручную (например, попросили счет)
  void setTableStatus(TableStatus status) {
    final currentTable = state.selectedTable;
    final updatedTables = state.tables.map((t) {
      if (t.number == currentTable.number) {
        t.status = status;
      }
      return t;
    }).toList();
    emit(WaiterState(tables: updatedTables, selectedTableNumber: state.selectedTableNumber, currentCategory: state.currentCategory));
  }

  // 9. Закрытие и оплата стола
  void closeTable() {
    final currentTable = state.selectedTable;
    final updatedTables = state.tables.map((t) {
      if (t.number == currentTable.number) {
        return RestaurantTable(number: t.number, minutesElapsed: '0 мин', status: TableStatus.free, items: []);
      }
      return t;
    }).toList();
    emit(WaiterState(tables: updatedTables, selectedTableNumber: state.selectedTableNumber, currentCategory: state.currentCategory));
  }

  void _updateTableItems(int tableNumber, List<WaiterItem> items) {
    final updatedTables = state.tables.map((t) {
      if (t.number == tableNumber) {
        return RestaurantTable(
          number: t.number,
          guestsCount: t.guestsCount,
          minutesElapsed: t.minutesElapsed,
          status: t.status == TableStatus.free ? TableStatus.waiting : t.status,
          items: items,
        );
      }
      return t;
    }).toList();
    emit(WaiterState(tables: updatedTables, selectedTableNumber: state.selectedTableNumber, currentCategory: state.currentCategory));
  }
}