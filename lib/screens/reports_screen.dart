import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/order.dart'; // Added import
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  void _voidSale(BuildContext context, Order order) async {
    String reason = 'Mistake';
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Void Sale'),
          content: DropdownButton<String>(
            value: reason,
            items: ['Mistake', 'Customer Cancelled', 'Other']
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: (value) => reason = value!,
          ),
          actions: [
            CustomButton(
              text: 'Confirm Void',
              onPressed: () {
                Provider.of<AppProvider>(context, listen: false)
                    .voidSale(order, reason);
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          tabs: [
            Tab(text: 'Recent Sales'),
            Tab(text: 'Attendance'),
          ],
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: provider.orders.length,
              itemBuilder: (context, index) {
                final order = provider.orders[index];
                return ListTile(
                  title: Text(
                      '${order.product.name} (${order.size}, ${order.temperature})'),
                  subtitle: Text(
                      'Qty: ${order.quantity}, Total: \$${order.quantity * (order.product.sizePrices[order.size]! + order.product.tempPrices[order.temperature]!)}'),
                  trailing: CustomButton(
                    text: 'Void',
                    onPressed: () => _voidSale(context, order),
                  ),
                );
              },
            ),
            ListView.builder(
              itemCount: provider.employees.length,
              itemBuilder: (context, index) {
                final employee = provider.employees[index];
                return ExpansionTile(
                  title: Text(employee.name),
                  children: employee.attendance
                      .map((att) => ListTile(
                            title: Text(
                                'In: ${DateFormat('hh:mm a').format(att.timeIn)}'),
                            subtitle: Text(att.timeOut != null
                                ? 'Out: ${DateFormat('hh:mm a').format(att.timeOut!)}'
                                : 'Not clocked out'),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
