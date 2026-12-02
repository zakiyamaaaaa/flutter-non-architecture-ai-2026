import 'package:flutter/material.dart';

import 'cart/cart.dart';
import 'screens/product_list_screen.dart';

void main() {
  runApp(ShopApp(cart: Cart()));
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    // MaterialApp の外側に置き、すべての画面（ルート）からカートを参照できるようにする。
    return CartScope(
      cart: cart,
      child: MaterialApp(
        title: '簡易ショップ',
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: const ProductListScreen(),
      ),
    );
  }
}
