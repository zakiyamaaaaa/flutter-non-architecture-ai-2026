import 'package:flutter/material.dart';

import '../cart/cart.dart';
import '../utils/format.dart';

/// カート画面。
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final items = cart.items;

    return Scaffold(
      appBar: AppBar(title: const Text('カート')),
      // 下部パネルを body 内に置き、キーボード表示時もクーポン入力欄が隠れないようにする。
      body: Column(
        children: [
          Expanded(
            child:
                cart.isEmpty
                    ? const Center(child: Text('カートに商品がありません'))
                    : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder:
                          (context, index) =>
                              _CartItemTile(cart: cart, item: items[index]),
                    ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!cart.isEmpty) ...[
                    _CouponSection(cart: cart),
                    const SizedBox(height: 12),
                  ],
                  _PriceSummary(cart: cart),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// クーポンコードの入力・適用・解除。
class _CouponSection extends StatefulWidget {
  const _CouponSection({required this.cart});

  final Cart cart;

  @override
  State<_CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<_CouponSection> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final error = widget.cart.applyCoupon(_controller.text);
    setState(() => _error = error);
    if (error == null) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final coupon = cart.appliedCoupon;
    final result = cart.couponResult;
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('coupon-input'),
                controller: _controller,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _apply(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'クーポンコード',
                  isDense: true,
                  border: const OutlineInputBorder(),
                  errorText: _error,
                  errorMaxLines: 3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _apply, child: const Text('適用')),
          ],
        ),
        if (coupon != null && result != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                result.isValid ? Icons.check_circle : Icons.error_outline,
                size: 20,
                color: result.isValid ? colors.primary : colors.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.isValid
                      ? '${coupon.code} 適用中：${coupon.description}'
                      : '${coupon.code} は現在のカート内容では利用できません：'
                          '${result.error}',
                  key: const Key('coupon-status'),
                  style: TextStyle(color: result.isValid ? null : colors.error),
                ),
              ),
              TextButton(
                onPressed: () {
                  cart.removeCoupon();
                  setState(() => _error = null);
                },
                child: const Text('解除'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 割引前金額・割引額・最終支払金額の表示。
class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SummaryRow(
          label: '小計（${cart.totalQuantity}点・割引前）',
          value: formatPrice(cart.totalPrice),
          valueKey: const Key('cart-subtotal'),
        ),
        _SummaryRow(
          label: '割引',
          value: formatPrice(-cart.discount),
          valueKey: const Key('cart-discount'),
          valueStyle:
              cart.discount > 0
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
        ),
        const Divider(),
        _SummaryRow(
          label: 'お支払い金額',
          value: formatPrice(cart.finalPrice),
          valueKey: const Key('cart-total'),
          valueStyle: textTheme.headlineSmall,
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Key valueKey;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(value, key: valueKey, style: valueStyle),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.cart, required this.item});

  final Cart cart;
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name),
                Text(
                  '${formatPrice(product.price)} × ${item.quantity} = '
                  '${formatPrice(item.subtotal)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '数量を減らす',
            onPressed:
                item.quantity > 1 ? () => cart.decrement(product.id) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${item.quantity}'),
          IconButton(
            tooltip: '数量を増やす',
            onPressed: cart.canAdd(product) ? () => cart.add(product) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            tooltip: '削除',
            onPressed: () => cart.remove(product.id),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
