import 'package:flutter/material.dart';

import '../cart/cart.dart';
import '../models/product.dart';
import '../utils/format.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/favorite_button.dart';

/// 商品詳細画面。
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = CartScope.of(context);
    final inCart = cart.quantityOf(product.id);
    final canAdd = cart.canAdd(product);

    return Scaffold(
      appBar: AppBar(
        title: const Text('商品詳細'),
        actions: [FavoriteButton(product: product), const CartIconButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(product.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            formatPrice(product.price),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          _InfoRow(label: '商品ID', value: product.id),
          _InfoRow(label: 'カテゴリ', value: product.category.label),
          _InfoRow(
            label: '在庫数',
            value: product.isInStock ? '${product.stock}' : '在庫切れ',
          ),
          _InfoRow(label: 'カート内', value: '$inCart'),
          if (product.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(product.description, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: canAdd ? () => _addToCart(context, cart) : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(_buttonLabel(canAdd)),
          ),
        ),
      ),
    );
  }

  String _buttonLabel(bool canAdd) {
    if (!product.isInStock) return '在庫切れ';
    if (!canAdd) return '在庫上限までカートに追加済み';
    return 'カートに追加';
  }

  void _addToCart(BuildContext context, Cart cart) {
    if (!cart.add(product)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name}をカートに追加しました')));
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
