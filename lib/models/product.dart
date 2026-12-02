/// 商品カテゴリ。
enum ProductCategory {
  appliance('家電'),
  food('食品'),
  book('書籍');

  const ProductCategory(this.label);

  final String label;
}

/// 商品。
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
    this.description = '',
  });

  final String id;
  final String name;

  /// 税込価格（円）。
  final int price;
  final ProductCategory category;

  /// 在庫数。
  final int stock;
  final String description;

  bool get isInStock => stock > 0;
}
