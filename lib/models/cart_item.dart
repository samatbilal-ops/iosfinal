import 'product.dart';

/// One line in the cart.
class CartItem {
  final Product product;
  int quantity;
  int? size;

  CartItem({required this.product, this.quantity = 1, this.size});

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        'size': size,
      };

  /// Returns null for a damaged record, so one bad line never breaks the cart.
  static CartItem? tryFromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final productJson = raw['product'];
    if (productJson is! Map<String, dynamic>) return null;
    final product = Product.fromJson(productJson);
    if (product.id.isEmpty) return null;
    final qty = (raw['quantity'] as num?)?.toInt() ?? 1;
    return CartItem(
      product: product,
      quantity: qty < 1 ? 1 : qty,
      size: (raw['size'] as num?)?.toInt(),
    );
  }
}
