import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/inventory_item.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  void _addEditItem(BuildContext context, {InventoryItem? item}) async {
    final nameController = TextEditingController(text: item?.productName ?? '');
    final quantityController =
        TextEditingController(text: (item?.quantity ?? 0.0).toStringAsFixed(2));
    final unitsController =
        TextEditingController(text: '1'); // Simplified initial value
    String unitOfMeasurement = item?.unit ?? 'g';
    DateTime? expiryDate = item?.expiryDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(item == null ? 'Add Item' : 'Edit Item'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Item Name'),
                    ),
                    TextField(
                      controller: quantityController,
                      decoration:
                          const InputDecoration(labelText: 'Quantity per Unit'),
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                    ),
                    // Fixed overflow by using Expanded and Flexible
                    SizedBox(
                      height: 80, // Fixed height for the row
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: TextField(
                              controller: unitsController,
                              decoration: const InputDecoration(
                                  labelText: 'Number of Units'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Flexible(
                            child: Text('Unit of Measurement: '),
                          ),
                          Expanded(
                            flex: 1,
                            child: DropdownButton<String>(
                              value: unitOfMeasurement,
                              items: ['g', 'ml', 'l', 'kl']
                                  .map((u) => DropdownMenuItem(
                                      value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => unitOfMeasurement = value!),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: expiryDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setState(() => expiryDate = picked);
                      },
                      child: Text(expiryDate != null
                          ? 'Expiry: ${DateFormat('yyyy-MM-dd').format(expiryDate!)}'
                          : 'Set Expiry Date (Optional)'),
                    ),
                  ],
                ),
              ),
              actions: [
                CustomButton(
                  text: 'Save',
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      double quantityPerUnit =
                          double.tryParse(quantityController.text) ?? 0.0;
                      int numberOfUnits =
                          int.tryParse(unitsController.text) ?? 1;
                      double totalQuantity = quantityPerUnit * numberOfUnits;
                      if (totalQuantity > 0) {
                        Provider.of<AppProvider>(context, listen: false)
                            .updateInventory(
                          nameController.text,
                          totalQuantity - (item?.quantity ?? 0.0),
                          unit: unitOfMeasurement,
                          expiryDate: expiryDate,
                        );
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Total quantity must be greater than 0')));
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _viewItem(BuildContext context, String productName) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final records = provider.getInventoryRecords(productName);

    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No records found for this item.')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$productName Records'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: records
                .map((record) => ListTile(
                      title: Text(
                          '${record.quantity.toStringAsFixed(2)} ${record.unit}'),
                      subtitle: Text(record.expiryDate != null
                          ? DateFormat('yyyy-MM-dd').format(record.expiryDate!)
                          : 'No Expiry'),
                      trailing: record.expiryDate != null &&
                              record.expiryDate!.isBefore(DateTime.now())
                          ? const Icon(Icons.warning, color: Colors.red)
                          : null,
                      onTap: () => _addEditItem(context, item: record),
                    ))
                .toList(),
          ),
        ),
        actions: [
          CustomButton(
            text: 'Close',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final inventory = provider.inventory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, '/menu', (route) => false),
        ),
      ),
      body: inventory.isEmpty
          ? const Center(
              child: Text('No items in inventory. Add an item to start.'))
          : ListView.builder(
              itemCount: inventory.length,
              itemBuilder: (context, index) {
                final item = inventory[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text(
                      '${item.quantity.toStringAsFixed(2)} ${item.unit}${item.expiryDate != null ? ', Expiry: ${DateFormat('yyyy-MM-dd').format(item.expiryDate!)}' : ''}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomButton(
                        text: 'View',
                        onPressed: () => _viewItem(context, item.productName),
                      ),
                      CustomButton(
                        text: 'Edit',
                        onPressed: () => _addEditItem(context, item: item),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: CustomButton(
        text: 'Add Item',
        onPressed: () => _addEditItem(context),
      ),
    );
  }
}
