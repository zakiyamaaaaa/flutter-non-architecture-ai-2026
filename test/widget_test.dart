import 'package:flutter/material.dart';
import 'package:flutter_non_architecture_ai/cart/cart.dart';
import 'package:flutter_non_architecture_ai/main.dart';
import 'package:flutter_non_architecture_ai/models/product.dart';
import 'package:flutter_non_architecture_ai/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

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

    test('SAVE10: 3,000円以上で書籍以外を10%割引', () {
      final cart = cartWith({food: 2, book: 1}); // 2,000 + 1,500 = 3,500
      expect(cart.applyCoupon(' save10 '), isNull);
      expect(cart.discount, 200);
      expect(cart.finalPrice, 3300);
    });

    test('SAVE10: 3,000円未満はエラー', () {
      final cart = cartWith({food: 2});
      expect(cart.applyCoupon('SAVE10'), contains('¥3,000以上'));
      expect(cart.appliedCoupon, isNull);
      expect(cart.finalPrice, 2000);
    });

    test('SAVE10: 書籍のみならエラー', () {
      final cart = cartWith({book: 2});
      expect(cart.applyCoupon('SAVE10'), contains('割引対象商品がありません'));
    });

    test('SAVE10: 適用後に条件を満たさなくなると割引0円', () {
      final cart = cartWith({food: 3});
      expect(cart.applyCoupon('SAVE10'), isNull);
      expect(cart.discount, 300);
      cart.decrement('F');
      expect(cart.couponResult!.isValid, isFalse);
      expect(cart.discount, 0);
      expect(cart.finalPrice, 2000);
    });

    test('WELCOME500: 500円引き、2回目は利用不可', () {
      final cart = cartWith({food: 1});
      expect(cart.applyCoupon('WELCOME500'), isNull);
      expect(cart.discount, 500);
      expect(cart.finalPrice, 500);
      cart.removeCoupon();
      expect(cart.applyCoupon('WELCOME500'), contains('初回利用時のみ'));
      expect(cart.discount, 0);
    });

    test('無効なコード・空入力はエラー', () {
      final cart = cartWith({food: 1});
      expect(cart.applyCoupon('FOO'), contains('無効なクーポンコード'));
      expect(cart.applyCoupon('  '), contains('入力してください'));
    });
  });

  testWidgets('一覧→詳細→カート追加→カートで数量変更・削除', (tester) async {
    await tester.pumpWidget(ShopApp(cart: Cart()));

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
}
