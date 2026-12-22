import 'package:flutter/cupertino.dart';
import 'package:paw_care/core/sources/local/shared_perfs.dart';

import '../models/cart_item.dart';


class CartItemProvider extends ChangeNotifier {
  List<CartItemModel> cartItems = [];

  void addToCart(CartItemModel newItem) {
    for (var item in cartItems) {
      if (item.name == newItem.name) {
        item.qty += newItem.qty;
        saveData();
        notifyListeners();
        return;
      }
    }

    cartItems.add(newItem);
    saveData();
    notifyListeners();
  }

  void increaseQuantity(CartItemModel item) {
    final cartItem = cartItems.firstWhere(
          (e) => e.name == item.name,
    );

    cartItem.qty++;

    saveData();
    notifyListeners();
  }
  void decreaseQuantity(CartItemModel item) {
    final cartItem = cartItems.firstWhere(
          (e) => e.name == item.name,
    );

    if (cartItem.qty > 1) {
      cartItem.qty--;
    } else {
      cartItems.remove(cartItem);
    }

    saveData();
    notifyListeners();
  }
  void saveData()async {
   await SharedPerfs.SaveCartItems(cartItems);
  }
  Future<void> clearCart() async {
    cartItems.clear();
    await SharedPerfs.SaveCartItems(cartItems); // بتحفظ ليستة فاضية
    notifyListeners();
  }

}
