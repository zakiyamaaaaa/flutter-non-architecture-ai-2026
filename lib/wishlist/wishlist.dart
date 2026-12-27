import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// お気に入り商品IDの保存先。
abstract interface class WishlistStorage {
  Future<List<String>> load();
  Future<void> save(List<String> productIds);
}

/// 端末のローカルストレージ（SharedPreferences）に保存する実装。
class SharedPreferencesWishlistStorage implements WishlistStorage {
  const SharedPreferencesWishlistStorage();

  static const _key = 'wishlist_product_ids';

  @override
  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  @override
  Future<void> save(List<String> productIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, productIds);
  }
}

/// メモリ上にだけ保持する実装（テスト用）。
class InMemoryWishlistStorage implements WishlistStorage {
  InMemoryWishlistStorage([List<String> initial = const []])
    : _ids = List.of(initial);

  List<String> _ids;

  List<String> get savedIds => List.unmodifiable(_ids);

  @override
  Future<List<String>> load() async => List.of(_ids);

  @override
  Future<void> save(List<String> productIds) async {
    _ids = List.of(productIds);
  }
}

/// お気に入りの状態。商品IDを登録順に保持し、変更のたびに [WishlistStorage] へ保存する。
///
/// 画面間の同期は、全画面が同じインスタンスを [WishlistScope] 経由で参照し、
/// 変更時に [notifyListeners] で依存ウィジェットを再ビルドすることで実現する。
class Wishlist extends ChangeNotifier {
  Wishlist({
    required WishlistStorage storage,
    Iterable<String> initialIds = const [],
  }) : _storage = storage,
       _ids = {...initialIds};

  /// ストレージから復元したお気に入りで初期化する。
  static Future<Wishlist> load(WishlistStorage storage) async {
    List<String> ids;
    try {
      ids = await storage.load();
    } catch (e) {
      debugPrint('お気に入りの読み込みに失敗しました: $e');
      ids = const [];
    }
    return Wishlist(storage: storage, initialIds: ids);
  }

  final WishlistStorage _storage;

  // 登録順を保持するため LinkedHashSet（Setリテラルのデフォルト）を使う。
  final Set<String> _ids;

  /// お気に入り商品IDの一覧（登録が新しい順）。
  List<String> get productIds => List.unmodifiable(_ids.toList().reversed);

  int get count => _ids.length;

  bool contains(String productId) => _ids.contains(productId);

  /// 登録・解除を切り替える。切り替え後に登録状態なら true を返す。
  bool toggle(String productId) {
    final added = _ids.add(productId);
    if (!added) _ids.remove(productId);
    notifyListeners();
    _persist();
    return added;
  }

  void remove(String productId) {
    if (!_ids.remove(productId)) return;
    notifyListeners();
    _persist();
  }

  void _persist() {
    // UIは即座に更新し、保存は非同期で行う。失敗してもメモリ上の状態は維持する。
    unawaited(
      _storage.save(_ids.toList()).catchError((Object e) {
        debugPrint('お気に入りの保存に失敗しました: $e');
      }),
    );
  }
}

/// ウィジェットツリーに [Wishlist] を提供し、変更時に依存ウィジェットを再ビルドする。
class WishlistScope extends InheritedNotifier<Wishlist> {
  const WishlistScope({
    super.key,
    required Wishlist wishlist,
    required super.child,
  }) : super(notifier: wishlist);

  static Wishlist of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WishlistScope>();
    assert(scope != null, 'WishlistScope がツリー上に見つかりません');
    return scope!.notifier!;
  }
}
