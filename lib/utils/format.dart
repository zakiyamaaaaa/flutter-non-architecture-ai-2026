/// 金額を「¥12,800」の形式に整形する。
String formatPrice(int price) {
  final digits = price.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${price < 0 ? '-' : ''}¥$buffer';
}
