import 'package:flutter/widgets.dart';

import '../models/product.dart';

/// カート内の1行（商品と数量）。
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  int get subtotal => product.price * quantity;
}

/// カートの状態。数量は1以上・在庫数以下に制限する。
class Cart extends ChangeNotifier {
  // 追加順を保持するため LinkedHashMap（Mapリテラルのデフォルト）を使う。
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  /// カート内の商品点数の合計。
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// 合計金額（円）。
  int get totalPrice =>
      _items.values.fold(0, (sum, item) => sum + item.subtotal);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  /// さらに1個追加できるか（在庫数の範囲内か）。
  bool canAdd(Product product) => quantityOf(product.id) < product.stock;

  /// 1個追加する。在庫を超える場合は追加せず false を返す。
  bool add(Product product) {
    if (!canAdd(product)) return false;
    _items[product.id] = CartItem(
      product: product,
      quantity: quantityOf(product.id) + 1,
    );
    notifyListeners();
    return true;
  }

  /// 数量を1減らす。1未満にはしない（削除は [remove] を使う）。
  void decrement(String productId) {
    final item = _items[productId];
    if (item == null || item.quantity <= 1) return;
    _items[productId] = CartItem(
      product: item.product,
      quantity: item.quantity - 1,
    );
    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }
}

/// ウィジェットツリーに [Cart] を提供し、変更時に依存ウィジェットを再ビルドする。
class CartScope extends InheritedNotifier<Cart> {
  const CartScope({super.key, required Cart cart, required super.child})
    : super(notifier: cart);

  static Cart of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope がツリー上に見つかりません');
    return scope!.notifier!;
  }
}
