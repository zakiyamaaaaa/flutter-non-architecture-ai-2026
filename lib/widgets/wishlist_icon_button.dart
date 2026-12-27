import 'package:flutter/material.dart';

import '../screens/wishlist_screen.dart';
import '../wishlist/wishlist.dart';

/// AppBar用のお気に入りボタン。登録件数をバッジ表示し、タップでお気に入り一覧へ遷移する。
class WishlistIconButton extends StatelessWidget {
  const WishlistIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = WishlistScope.of(context).count;
    return IconButton(
      tooltip: 'お気に入り一覧',
      onPressed:
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const WishlistScreen()),
          ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.favorite_border),
      ),
    );
  }
}
