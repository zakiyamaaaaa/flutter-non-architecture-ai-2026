import 'package:flutter/material.dart';

import '../api/mock_product_api.dart';
import '../models/product.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_tile.dart';
import '../wishlist/wishlist.dart';

/// お気に入り一覧画面。お気に入り登録した商品だけを登録が新しい順に表示する。
///
/// お気に入りには商品IDのみ保存しているため、商品情報はAPIから取得して突き合わせる。
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key, this.api = const MockProductApi()});

  final MockProductApi api;

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = widget.api.fetchProducts();
  }

  void _reload() {
    setState(() => _productsFuture = widget.api.fetchProducts());
  }

  @override
  Widget build(BuildContext context) {
    // WishlistScope に依存しているので、どの画面で切り替えても即座に再ビルドされる。
    final wishlist = WishlistScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('お気に入り'),
        actions: const [CartIconButton()],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('商品の取得に失敗しました'),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _reload, child: const Text('再読み込み')),
                ],
              ),
            );
          }

          final byId = {
            for (final p in snapshot.data ?? const <Product>[]) p.id: p,
          };
          // 取り扱い終了などでAPIに存在しなくなった商品は表示しない。
          final favorites = [
            for (final id in wishlist.productIds)
              if (byId[id] case final product?) product,
          ];

          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 48),
                  SizedBox(height: 8),
                  Text('お気に入りに登録した商品はありません'),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: favorites.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder:
                (context, index) => ProductTile(
                  key: ValueKey(favorites[index].id),
                  product: favorites[index],
                ),
          );
        },
      ),
    );
  }
}
