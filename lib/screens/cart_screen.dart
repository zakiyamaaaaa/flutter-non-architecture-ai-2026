import 'package:flutter/material.dart';

import '../cart/cart.dart';
import '../utils/format.dart';

/// カート画面。
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final items = cart.items;

    return Scaffold(
      appBar: AppBar(title: const Text('カート')),
      body:
          cart.isEmpty
              ? const Center(child: Text('カートに商品がありません'))
              : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder:
                    (context, index) =>
                        _CartItemTile(cart: cart, item: items[index]),
              ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('合計（${cart.totalQuantity}点）'),
              const Spacer(),
              Text(
                formatPrice(cart.totalPrice),
                key: const Key('cart-total'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.cart, required this.item});

  final Cart cart;
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name),
                Text(
                  '${formatPrice(product.price)} × ${item.quantity} = '
                  '${formatPrice(item.subtotal)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '数量を減らす',
            onPressed:
                item.quantity > 1 ? () => cart.decrement(product.id) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${item.quantity}'),
          IconButton(
            tooltip: '数量を増やす',
            onPressed: cart.canAdd(product) ? () => cart.add(product) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            tooltip: '削除',
            onPressed: () => cart.remove(product.id),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
