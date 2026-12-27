import 'package:flutter/material.dart';

import 'cart/cart.dart';
import 'screens/product_list_screen.dart';
import 'wishlist/wishlist.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 起動前に保存済みのお気に入りを復元しておく。
  final wishlist = await Wishlist.load(
    const SharedPreferencesWishlistStorage(),
  );
  runApp(ShopApp(cart: Cart(), wishlist: wishlist));
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.cart, required this.wishlist});

  final Cart cart;
  final Wishlist wishlist;

  @override
  Widget build(BuildContext context) {
    // MaterialApp の外側に置き、すべての画面（ルート）からカート・お気に入りを参照できるようにする。
    return WishlistScope(
      wishlist: wishlist,
      child: CartScope(
        cart: cart,
        child: MaterialApp(
          title: '簡易ショップ',
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          home: const ProductListScreen(),
        ),
      ),
    );
  }
}
