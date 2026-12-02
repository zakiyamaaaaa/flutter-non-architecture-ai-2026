import '../models/product.dart';

/// 商品APIのモック。実際の通信は行わず、1秒の遅延後にダミーデータを返す。
class MockProductApi {
  const MockProductApi({this.delay = const Duration(seconds: 1)});

  final Duration delay;

  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(delay);
    return List.unmodifiable(_dummyProducts);
  }
}

const List<Product> _dummyProducts = [
  Product(
    id: 'P001',
    name: 'ワイヤレスイヤホン',
    price: 12800,
    category: ProductCategory.appliance,
    stock: 15,
    description: 'ノイズキャンセリング対応。最大24時間再生。',
  ),
  Product(
    id: 'P002',
    name: '電気ケトル 1.0L',
    price: 3980,
    category: ProductCategory.appliance,
    stock: 8,
    description: '約3分でお湯が沸く、空焚き防止機能付き。',
  ),
  Product(
    id: 'P003',
    name: 'ロボット掃除機',
    price: 39800,
    category: ProductCategory.appliance,
    stock: 0,
    description: 'スマホアプリから操作可能な自動掃除機。',
  ),
  Product(
    id: 'P004',
    name: 'コシヒカリ 5kg',
    price: 2980,
    category: ProductCategory.food,
    stock: 30,
    description: '新潟県産の新米コシヒカリ。',
  ),
  Product(
    id: 'P005',
    name: 'ドリップコーヒー 20袋',
    price: 1280,
    category: ProductCategory.food,
    stock: 50,
    description: '深煎りブレンドのドリップバッグ。',
  ),
  Product(
    id: 'P006',
    name: 'ミックスナッツ 500g',
    price: 1580,
    category: ProductCategory.food,
    stock: 3,
    description: '無塩・素焼きのミックスナッツ。',
  ),
  Product(
    id: 'P007',
    name: 'はじめてのFlutter',
    price: 3300,
    category: ProductCategory.book,
    stock: 12,
    description: 'Flutterでのアプリ開発を基礎から解説する入門書。',
  ),
  Product(
    id: 'P008',
    name: 'Dart実践ガイド',
    price: 3850,
    category: ProductCategory.book,
    stock: 5,
    description: 'Dart言語の文法から非同期処理まで網羅。',
  ),
  Product(
    id: 'P009',
    name: '料理の基本レシピ100',
    price: 1650,
    category: ProductCategory.book,
    stock: 20,
    description: '毎日の献立に使える定番レシピ集。',
  ),
  Product(
    id: 'P010',
    name: '電動歯ブラシ',
    price: 7980,
    category: ProductCategory.appliance,
    stock: 10,
    description: '音波振動で歯垢をしっかり除去。',
  ),
];
