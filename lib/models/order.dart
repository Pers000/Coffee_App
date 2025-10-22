import 'package:kaffy_coffee/models/product.dart';

class Order {
  final Product product;
  final String size;
  final int sweetness;
  final String temperature;
  final int quantity;
  final bool isTakeOut;

  Order({
    required this.product,
    required this.size,
    required this.sweetness,
    required this.temperature,
    required this.quantity,
    required this.isTakeOut,
  });
}
