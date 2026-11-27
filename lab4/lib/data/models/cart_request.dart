import '../../domain/entities/cart_item.dart';

class CartRequest {
  const CartRequest(this.item);
  final CartItem item;

  Map<String, dynamic> toJson() => {
    'userId': 1,
    'title': item.name,
    'body': '${item.color}, ${item.size}',
    'productId': item.productId,
    'color': item.color,
    'size': item.size,
    'quantity': 1,
  };
}
