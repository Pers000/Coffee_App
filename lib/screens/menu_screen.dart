import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/product.dart';
import 'package:kaffy_coffee/models/order.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({Key? key}) : super(key: key);

  void _showOrderDialog(BuildContext context, Product product) async {
    String size = 'Small';
    int sweetness = 100;
    String temperature = 'Hot';
    int quantity = 1;
    bool isTakeOut = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Order ${product.name}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.2,
                          child: const Text(
                            'size',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: ['Small', 'Medium', 'Large']
                              .map((s) => CustomButton(
                                    text: s,
                                    onPressed: () => setState(() => size = s),
                                    color: size == s
                                        ? Colors.orange
                                        : const Color(0xFF6F4E37),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    minSize: const Size(70, 30),
                                  ))
                              .toList()
                              .cast<Widget>(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.2,
                          child: const Text(
                            'sweetness',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          alignment: WrapAlignment.center,
                          children: [25, 50, 75, 100, 125, 150]
                              .map((s) => CustomButton(
                                    text: '$s%',
                                    onPressed: () =>
                                        setState(() => sweetness = s),
                                    color: sweetness == s
                                        ? Colors.orange
                                        : const Color(0xFF6F4E37),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    minSize: const Size(40, 30),
                                  ))
                              .toList()
                              .cast<Widget>(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.2,
                          child: const Text(
                            'temperature',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: ['Hot', 'Cold']
                              .map((t) => CustomButton(
                                    text: t,
                                    onPressed: () =>
                                        setState(() => temperature = t),
                                    color: temperature == t
                                        ? Colors.orange
                                        : const Color(0xFF6F4E37),
                                  ))
                              .toList()
                              .cast<Widget>(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: 0.2,
                          child: const Text(
                            'quantity',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove), // Verified icon
                              onPressed: quantity > 1
                                  ? () => setState(() => quantity--)
                                  : null,
                            ),
                            Container(
                              width: 50,
                              child: TextField(
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                controller: TextEditingController(
                                    text: quantity.toString()),
                                onChanged: (value) {
                                  int newValue = int.tryParse(value) ?? 1;
                                  setState(
                                      () => quantity = newValue.clamp(1, 20));
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add), // Verified icon
                              onPressed: quantity < 20
                                  ? () => setState(() => quantity++)
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        CustomButton(
                          text: isTakeOut ? 'Take Out (On)' : 'Take Out (Off)',
                          onPressed: () => setState(() => isTakeOut = true),
                          color: isTakeOut
                              ? Colors.green
                              : const Color(0xFF6F4E37),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          minSize: const Size(80, 30),
                        ),
                        const SizedBox(width: 5),
                        CustomButton(
                          text: !isTakeOut ? 'Dine In (On)' : 'Dine In (Off)',
                          onPressed: () => setState(() => isTakeOut = false),
                          color: !isTakeOut
                              ? Colors.green
                              : const Color(0xFF6F4E37),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          minSize: const Size(80, 30),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomButton(
                      text: 'Add to Order',
                      onPressed: () {
                        Provider.of<AppProvider>(context, listen: false)
                            .addOrder(Order(
                          product: product,
                          size: size,
                          sweetness: sweetness,
                          temperature: temperature,
                          quantity: quantity,
                          isTakeOut: isTakeOut,
                        ));
                        Navigator.pop(context);
                        _showConfirmation(context);
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showConfirmation(BuildContext context) {
    final orders = Provider.of<AppProvider>(context, listen: false).orders;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Confirmation'),
        content: SingleChildScrollView(
          child: Column(
            children: orders
                .map((order) => Text(
                    '${order.quantity}x ${order.product.name} (${order.size}, ${order.sweetness}%, ${order.temperature}, ${order.isTakeOut ? 'Take Out' : 'Dine In'})'))
                .toList(),
          ),
        ),
        actions: [
          CustomButton(
            text: 'OK',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = Provider.of<AppProvider>(context).products;
    return products.isEmpty
        ? const Center(
            child:
                Text('No products available. Add products in Product Manager.'))
        : ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product.name),
                subtitle: Text('\$${product.basePrice.toStringAsFixed(2)}'),
                onTap: () => _showOrderDialog(context, product),
              );
            },
          );
  }
}
