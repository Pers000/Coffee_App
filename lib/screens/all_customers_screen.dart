import 'package:flutter/material.dart';
import 'package:kaffy_coffee/models/order.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class AllCustomersScreen extends StatelessWidget {
  final List<Order> orders;

  const AllCustomersScreen({Key? key, required this.orders}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Customers'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/menu'),
        ),
      ),
      body: orders.isEmpty
          ? const Center(child: Text('No orders to display.'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return ListTile(
                  title: Text(
                      '${order.product.name} (${order.size}, ${order.temperature})'),
                  subtitle: Text(
                      'Sweetness: ${order.sweetness}%, Qty: ${order.quantity}, ${order.isTakeOut ? 'Take Out' : 'Dine In'}'),
                );
              },
            ),
    );
  }
}
