import 'package:flutter/material.dart';

import '../api/mock_product_api.dart';
import '../models/product.dart';
import '../utils/format.dart';
import '../widgets/cart_icon_button.dart';
import 'product_detail_screen.dart';

/// 商品一覧画面。
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.api = const MockProductApi()});

  final MockProductApi api;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('商品一覧'),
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
          final products = snapshot.data ?? const <Product>[];
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _productsFuture;
            },
            child: ListView.separated(
              itemCount: products.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder:
                  (context, index) => _ProductTile(product: products[index]),
            ),
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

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
      trailing: Text(
        formatPrice(product.price),
        style: theme.textTheme.titleMedium,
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
