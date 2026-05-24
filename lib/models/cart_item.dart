import 'product.dart';

class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': product.id,
        'quantity': quantity,
      };

  static CartItem? fromJson(
    Map<String, dynamic> json,
    Product? Function(String id) findProduct,
  ) {
    final id = json['productId'] as String?;
    if (id == null) return null;
    final p = findProduct(id);
    if (p == null) return null;
    return CartItem(
      product: p,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
