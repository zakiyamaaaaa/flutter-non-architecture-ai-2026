import 'package:flutter/material.dart';
import 'package:flutter_non_architecture_ai/cart/cart.dart';
import 'package:flutter_non_architecture_ai/main.dart';
import 'package:flutter_non_architecture_ai/models/product.dart';
import 'package:flutter_non_architecture_ai/utils/format.dart';
import 'package:flutter_non_architecture_ai/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('formatPrice', () {
    test('3桁区切りで整形する', () {
      expect(formatPrice(0), '¥0');
      expect(formatPrice(980), '¥980');
      expect(formatPrice(12800), '¥12,800');
      expect(formatPrice(1234567), '¥1,234,567');
    });
  });

  group('Cart', () {
    const product = Product(
      id: 'X',
      name: 'テスト',
      price: 100,
      category: ProductCategory.food,
      stock: 2,
    );

    test('在庫数を超えて追加できない', () {
      final cart = Cart();
      expect(cart.add(product), isTrue);
      expect(cart.add(product), isTrue);
      expect(cart.add(product), isFalse);
      expect(cart.quantityOf('X'), 2);
      expect(cart.totalPrice, 200);
    });

    test('数量は1未満にならず、削除で消える', () {
      final cart = Cart()..add(product);
      cart.decrement('X');
      expect(cart.quantityOf('X'), 1);
      cart.remove('X');
      expect(cart.isEmpty, isTrue);
    });
  });

  group('クーポン', () {
    const food = Product(
      id: 'F',
      name: '食品',
      price: 1000,
      category: ProductCategory.food,
      stock: 10,
    );
    const book = Product(
      id: 'B',
      name: '本',
      price: 1500,
      category: ProductCategory.book,
      stock: 10,
    );

    Cart cartWith(Map<Product, int> items) {
      final cart = Cart();
      items.forEach((product, qty) {
        for (var i = 0; i < qty; i++) {
          cart.add(product);
        }
      });
      return cart;
    }

    test('SAVE10: 5,000円未満はエラー（境界値 4,999円）', () {
      const item4999 = Product(
        id: 'F4999',
        name: '4,999円の食品',
        price: 4999,
        category: ProductCategory.food,
        stock: 1,
      );
      final cart = cartWith({item4999: 1});
      expect(
        cart.applyCoupon('SAVE10'),
        'SAVE10はカートの合計金額が¥5,000以上の場合に利用できます（現在 ¥4,999）',
      );
      expect(cart.appliedCoupon, isNull);
      expect(cart.discount, 0);
      expect(cart.finalPrice, 4999);
    });

    test('SAVE10: 5,000円以上で10%割引（境界値 5,000円）', () {
      final cart = cartWith({food: 5});
      expect(cart.applyCoupon('SAVE10'), isNull);
      expect(cart.discount, 500);
      expect(cart.finalPrice, 4500);
    });

    test('SAVE10: 書籍は合計金額には含むが割引対象外', () {
      final cart = cartWith({food: 2, book: 2}); // 2,000 + 3,000 = 5,000
      expect(cart.applyCoupon('SAVE10'), isNull);
      expect(cart.discount, 200);
      expect(cart.finalPrice, 4800);
    });

    test('SAVE10: 書籍のみなら5,000円以上でもエラー', () {
      final cart = cartWith({book: 4}); // 6,000
      expect(cart.applyCoupon('SAVE10'), contains('割引対象商品がありません'));
      expect(cart.appliedCoupon, isNull);
      expect(cart.discount, 0);
    });

    test('SAVE10: 適用後に条件を満たさなくなると割引0円', () {
      final cart = cartWith({food: 5});
      expect(cart.applyCoupon('SAVE10'), isNull);
      expect(cart.discount, 500);
      cart.decrement('F');
      expect(cart.couponResult!.isValid, isFalse);
      expect(cart.discount, 0);
      expect(cart.finalPrice, 4000);
    });

    test('コードの前後の空白と大文字・小文字の違いは無視する', () {
      final cart = cartWith({food: 5});
      expect(cart.applyCoupon(' save10 '), isNull);
      expect(cart.appliedCoupon!.code, 'SAVE10');
    });

    test('WELCOME500: 500円引き、2回目は利用不可', () {
      final cart = cartWith({food: 1});
      expect(cart.applyCoupon('WELCOME500'), isNull);
      expect(cart.discount, 500);
      expect(cart.finalPrice, 500);
      cart.removeCoupon();
      expect(cart.applyCoupon('WELCOME500'), contains('初回利用時のみ'));
      expect(cart.appliedCoupon, isNull);
      expect(cart.discount, 0);
      expect(cart.finalPrice, 1000);
    });

    test('無効なコード・空入力はエラー', () {
      final cart = cartWith({food: 1});
      expect(cart.applyCoupon('FOO'), contains('無効なクーポンコード'));
      expect(cart.applyCoupon('  '), contains('入力してください'));
      expect(cart.appliedCoupon, isNull);
      expect(cart.finalPrice, 1000);
    });
  });

  testWidgets('一覧→詳細→カート追加→カートで数量変更・削除', (tester) async {
    await tester.pumpWidget(
      ShopApp(
        cart: Cart(),
        wishlist: Wishlist(storage: InMemoryWishlistStorage()),
      ),
    );

    // モックAPIの1秒遅延中はローディング表示。
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('ワイヤレスイヤホン'), findsOneWidget);

    // 詳細画面へ遷移してカートに追加。
    await tester.tap(find.text('ワイヤレスイヤホン'));
    await tester.pumpAndSettle();
    expect(find.text('商品詳細'), findsOneWidget);
    await tester.tap(find.text('カートに追加'));
    await tester.pump();

    // カート画面へ。
    await tester.tap(find.byTooltip('カート'));
    await tester.pumpAndSettle();
    Text total() => tester.widget<Text>(find.byKey(const Key('cart-total')));
    expect(total().data, '¥12,800');

    await tester.tap(find.byTooltip('数量を増やす'));
    await tester.pump();
    expect(total().data, '¥25,600');

    await tester.tap(find.byTooltip('数量を減らす'));
    await tester.pump();
    expect(total().data, '¥12,800');

    await tester.tap(find.byTooltip('削除'));
    await tester.pump();
    expect(find.text('カートに商品がありません'), findsOneWidget);
    expect(total().data, '¥0');
  });

  group('Wishlist', () {
    test('登録・解除を切り替え、変更のたびに保存する', () async {
      final storage = InMemoryWishlistStorage();
      final wishlist = Wishlist(storage: storage);
      var notified = 0;
      wishlist.addListener(() => notified++);

      expect(wishlist.toggle('A'), isTrue);
      expect(wishlist.toggle('B'), isTrue);
      expect(wishlist.contains('A'), isTrue);
      expect(wishlist.productIds, ['B', 'A']); // 新しい順
      await Future<void>.delayed(Duration.zero);
      expect(storage.savedIds, ['A', 'B']);

      expect(wishlist.toggle('A'), isFalse);
      expect(wishlist.contains('A'), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(storage.savedIds, ['B']);
      expect(notified, 3);
    });

    test('保存済みの状態を復元できる（再起動相当）', () async {
      final storage = InMemoryWishlistStorage();
      Wishlist(storage: storage).toggle('P001');
      await Future<void>.delayed(Duration.zero);

      final restored = await Wishlist.load(storage);
      expect(restored.contains('P001'), isTrue);
      expect(restored.count, 1);
    });

    test('SharedPreferences に保存・復元できる', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = SharedPreferencesWishlistStorage();
      await storage.save(['P002', 'P005']);
      expect(await storage.load(), ['P002', 'P005']);
    });
  });

  testWidgets('一覧・詳細・お気に入り一覧でお気に入り状態が同期する', (tester) async {
    final wishlist = Wishlist(storage: InMemoryWishlistStorage());
    await tester.pumpWidget(ShopApp(cart: Cart(), wishlist: wishlist));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    IconButton heart() =>
        tester.widget<IconButton>(find.byKey(const Key('favorite-P001')).last);

    // 一覧で登録 → バッジ表示。
    await tester.tap(find.byKey(const Key('favorite-P001')));
    await tester.pump();
    expect(heart().isSelected, isTrue);
    expect(wishlist.contains('P001'), isTrue);

    // 詳細でも登録済みとして表示され、解除すると一覧にも反映される。
    await tester.tap(find.text('ワイヤレスイヤホン'));
    await tester.pumpAndSettle();
    expect(heart().isSelected, isTrue);
    await tester.tap(find.byKey(const Key('favorite-P001')).last);
    await tester.pump();
    expect(heart().isSelected, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(heart().isSelected, isFalse);

    // 詳細で再登録 → お気に入り一覧に表示される。
    await tester.tap(find.text('ワイヤレスイヤホン'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('favorite-P001')).last);
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('お気に入り一覧'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('お気に入り'), findsOneWidget);
    expect(find.text('ワイヤレスイヤホン'), findsOneWidget);
    expect(find.text('電気ケトル 1.0L'), findsNothing);

    // お気に入り一覧で解除 → 一覧から消え、戻った商品一覧でも未登録になる。
    await tester.tap(find.byKey(const Key('favorite-P001')).last);
    await tester.pump();
    expect(find.text('お気に入りに登録した商品はありません'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(heart().isSelected, isFalse);
  });
}
