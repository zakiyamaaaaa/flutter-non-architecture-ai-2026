import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../utils/format.dart';
import 'favorite_button.dart';

/// 商品一覧・お気に入り一覧で使う商品カード。タップで商品詳細へ遷移する。
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(child: Text(product.category.label)),
      title: Text(product.name),
      subtitle: Text(
        '${product.id}・${product.category.label}・'
        '${product.isInStock ? '在庫 ${product.stock}' : '在庫切れ'}',
        style:
            product.isInStock
                ? null
                : TextStyle(color: theme.colorScheme.error),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatPrice(product.price), style: theme.textTheme.titleMedium),
          FavoriteButton(product: product),
        ],
      ),
      onTap:
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          ),
    );
  }
}
