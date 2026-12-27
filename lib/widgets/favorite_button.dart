import 'package:flutter/material.dart';

import '../models/product.dart';
import '../wishlist/wishlist.dart';

/// お気に入り登録・解除を切り替えるハートアイコンボタン。
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final wishlist = WishlistScope.of(context);
    final isFavorite = wishlist.contains(product.id);
    return IconButton(
      key: Key('favorite-${product.id}'),
      tooltip: isFavorite ? 'お気に入りから削除' : 'お気に入りに追加',
      isSelected: isFavorite,
      color: isFavorite ? Colors.pink : null,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: const Icon(Icons.favorite),
      onPressed: () => wishlist.toggle(product.id),
    );
  }
}
