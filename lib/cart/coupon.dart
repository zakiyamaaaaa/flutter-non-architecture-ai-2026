import '../models/product.dart';
import '../utils/format.dart';
import 'cart.dart';

/// クーポン判定の結果。[error] が null なら [discount] 円の割引が有効。
class CouponResult {
  const CouponResult.success(this.discount) : error = null;
  const CouponResult.failure(this.error) : discount = 0;

  final int discount;
  final String? error;

  bool get isValid => error == null;
}

/// クーポンの種類。
sealed class Coupon {
  const Coupon(this.code);

  final String code;

  /// 入力されたコードに対応するクーポンを返す。存在しなければ null。
  /// 前後の空白と大文字・小文字の違いは無視する。
  static Coupon? fromCode(String input) {
    final code = input.trim().toUpperCase();
    for (final coupon in all) {
      if (coupon.code == code) return coupon;
    }
    return null;
  }

  static const List<Coupon> all = [Save10Coupon(), Welcome500Coupon()];

  /// 画面に表示する割引内容の説明。
  String get description;

  /// 1回だけ（初回利用時のみ）使えるクーポンか。
  bool get isFirstUseOnly => false;

  /// 現在のカート内容で割引額を計算する。
  CouponResult evaluate(List<CartItem> items);
}

/// 合計 3,000円以上で 10% 割引（「書籍」カテゴリは割引対象外）。
class Save10Coupon extends Coupon {
  const Save10Coupon() : super('SAVE10');

  static const int minimumTotal = 3000;
  static const int percent = 10;
  static const Set<ProductCategory> excludedCategories = {ProductCategory.book};

  @override
  String get description => '$percent%割引（書籍を除く）';

  @override
  CouponResult evaluate(List<CartItem> items) {
    final total = items.fold(0, (sum, item) => sum + item.subtotal);
    if (total < minimumTotal) {
      return CouponResult.failure(
        '$codeはカートの合計金額が${formatPrice(minimumTotal)}以上の場合に利用できます'
        '（現在 ${formatPrice(total)}）',
      );
    }
    final eligible = items
        .where((item) => !excludedCategories.contains(item.product.category))
        .fold(0, (sum, item) => sum + item.subtotal);
    if (eligible == 0) {
      return CouponResult.failure('$codeの割引対象商品がありません（書籍は対象外です）');
    }
    // 1円未満は切り捨て。
    return CouponResult.success(eligible * percent ~/ 100);
  }
}

/// 初回利用時のみ 500円引き。
class Welcome500Coupon extends Coupon {
  const Welcome500Coupon() : super('WELCOME500');

  static const int amount = 500;

  @override
  String get description => '${formatPrice(amount)}引き（初回限定）';

  @override
  bool get isFirstUseOnly => true;

  @override
  CouponResult evaluate(List<CartItem> items) {
    final total = items.fold(0, (sum, item) => sum + item.subtotal);
    if (total == 0) {
      return CouponResult.failure('カートに商品がありません');
    }
    // 合計金額を超えて割り引かない。
    return CouponResult.success(total < amount ? total : amount);
  }
}
