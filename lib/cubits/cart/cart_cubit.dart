import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dish_model.dart';

// Модель элемента в корзине (блюдо + количество)
class CartItem {
  final DishModel dish;
  int quantity;

  CartItem({required this.dish, this.quantity = 1});
}

class CartState {
  final List<CartItem> items;
  CartState({required this.items});

  // Быстрый подсчет общей суммы заказа
  double get totalPrice => items.fold(0, (sum, item) => sum + (item.dish.price * item.quantity));
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(items: []));

  // Добавить блюдо в корзину
  void addDish(DishModel dish) {
    final existingIndex = state.items.indexWhere((item) => item.dish.id == dish.id);
    List<CartItem> updatedItems = List.from(state.items);

    if (existingIndex >= 0) {
      updatedItems[existingIndex].quantity += 1;
    } else {
      updatedItems.add(CartItem(dish: dish));
    }
    emit(CartState(items: updatedItems));
  }

  // Увеличить количество
  void incrementQuantity(String dishId) {
    List<CartItem> updatedItems = List.from(state.items);
    final index = updatedItems.indexWhere((item) => item.dish.id == dishId);
    if (index >= 0) {
      updatedItems[index].quantity += 1;
      emit(CartState(items: updatedItems));
    }
  }

  // Уменьшить количество (или удалить, если дошло до 0)
  void decrementQuantity(String dishId) {
    List<CartItem> updatedItems = List.from(state.items);
    final index = updatedItems.indexWhere((item) => item.dish.id == dishId);

    if (index >= 0) {
      if (updatedItems[index].quantity > 1) {
        updatedItems[index].quantity -= 1;
      } else {
        updatedItems.removeAt(index);
      }
      emit(CartState(items: updatedItems));
    }
  }
}