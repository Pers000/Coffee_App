import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/screens/all_customers_screen.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';
import 'package:kaffy_coffee/models/order.dart'; // Ensure Order model is imported

class CounterScreen extends StatelessWidget {
  const CounterScreen({Key? key}) : super(key: key);

  void _showInvoiceDialog(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final List<Order> orders =
        List<Order>.from(provider.orders); // Explicitly type as List<Order>

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invoice'),
        content: SingleChildScrollView(
          child: Column(
            children: orders.isEmpty
                ? [const Text('No orders to display')]
                : orders
                    .map((order) => ListTile(
                          title: Text(
                              '${order.product.name} (${order.size}, ${order.temperature})'),
                          subtitle: Text(
                              'Sweetness: ${order.sweetness}%, Qty: ${order.quantity}'),
                          trailing: CustomButton(
                            text: 'Change',
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, '/menu');
                            },
                          ),
                        ))
                    .toList(),
          ),
        ),
        actions: [
          CustomButton(
            text: 'Confirm Invoice',
            onPressed: () {
              // Move orders to AllCustomersScreen
              provider.orders.clear();
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => AllCustomersScreen(orders: orders),
                  settings: const RouteSettings(name: '/all_customers'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = Provider.of<AppProvider>(context).orders;
    return Scaffold(
      body: orders.isEmpty
          ? const Center(
              child: Text('No orders placed yet. Add orders from Menu.'))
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
      bottomNavigationBar: CustomButton(
        text: 'Generate Invoice',
        onPressed: orders.isEmpty ? () {} : () => _showInvoiceDialog(context),
      ),
    );
  }
}
