import 'package:flutter/material.dart';

import '../cart/cart.dart';
import '../screens/cart_screen.dart';

/// AppBar用のカートボタン。カート内点数をバッジ表示し、タップでカート画面へ遷移する。
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = CartScope.of(context).totalQuantity;
    return IconButton(
      tooltip: 'カート',
      onPressed:
          () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const CartScreen())),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
