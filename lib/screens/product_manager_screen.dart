import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/product.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class ProductManagerScreen extends StatelessWidget {
  const ProductManagerScreen({Key? key}) : super(key: key);

  void _addEditProduct(BuildContext context, {Product? product}) async {
    final nameController = TextEditingController(text: product?.name ?? '');
    double basePrice = product?.basePrice ?? 0.0;
    final sizePrices = Map<String, double>.from(
        product?.sizePrices ?? {'Small': 0.0, 'Medium': 0.0, 'Large': 0.0});
    final tempPrices = Map<String, double>.from(
        product?.tempPrices ?? {'Hot': 0.0, 'Cold': 0.0});
    final selectedIngredients = <String, double>{};
    final inventory = Provider.of<AppProvider>(context, listen: false)
        .inventory
        .map((item) => item.productName)
        .toSet();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(product == null ? 'Add Product' : 'Edit Product'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(labelText: 'Product Name'),
                    ),
                    TextField(
                      decoration:
                          const InputDecoration(labelText: 'Base Price'),
                      keyboardType: TextInputType.number,
                      onChanged: (value) =>
                          basePrice = double.tryParse(value) ?? 0.0,
                    ),
                    const Text('Size Prices:'),
                    ...sizePrices.keys.map((size) => TextField(
                          decoration: InputDecoration(labelText: '$size Price'),
                          keyboardType: TextInputType.number,
                          onChanged: (value) =>
                              sizePrices[size] = double.tryParse(value) ?? 0.0,
                        )),
                    const Text('Temperature Prices:'),
                    ...tempPrices.keys.map((temp) => TextField(
                          decoration: InputDecoration(labelText: '$temp Price'),
                          keyboardType: TextInputType.number,
                          onChanged: (value) =>
                              tempPrices[temp] = double.tryParse(value) ?? 0.0,
                        )),
                    const Text(
                        'Select Ingredients from Inventory (Amount per unit):'),
                    ...inventory.map((ingredient) => Row(
                          children: [
                            Checkbox(
                              value:
                                  selectedIngredients.containsKey(ingredient),
                              onChanged: (value) {
                                setState(() {
                                  if (value!)
                                    selectedIngredients[ingredient] = 1.0;
                                  else
                                    selectedIngredients.remove(ingredient);
                                });
                              },
                            ),
                            Text(ingredient),
                            Expanded(
                              child: TextField(
                                decoration:
                                    const InputDecoration(labelText: 'Amount'),
                                keyboardType: TextInputType.number,
                                onChanged: (value) {
                                  if (selectedIngredients
                                      .containsKey(ingredient)) {
                                    selectedIngredients[ingredient] =
                                        double.tryParse(value) ?? 1.0;
                                  }
                                },
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
              actions: [
                CustomButton(
                  text: 'Save',
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      final newProduct = Product(
                        name: nameController.text,
                        basePrice: basePrice,
                        sizePrices: sizePrices,
                        tempPrices: tempPrices,
                        ingredients: selectedIngredients,
                      );
                      final provider =
                          Provider.of<AppProvider>(context, listen: false);
                      if (product == null) {
                        provider.products.add(newProduct);
                      } else {
                        final index = provider.products.indexOf(product);
                        if (index != -1) provider.products[index] = newProduct;
                      }
                      provider.notifyListeners();
                      Navigator.pop(context);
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

  void _deleteProduct(BuildContext context, Product product) {
    Provider.of<AppProvider>(context, listen: false).products.remove(product);
    Provider.of<AppProvider>(context, listen: false).notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final products = Provider.of<AppProvider>(context).products;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Manager'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/menu'),
        ),
      ),
      body: products.isEmpty
          ? const Center(child: Text('No products added yet.'))
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text(
                      'Base Price: \$${product.basePrice.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomButton(
                        text: 'Edit',
                        onPressed: () =>
                            _addEditProduct(context, product: product),
                      ),
                      CustomButton(
                        text: 'Delete',
                        onPressed: () => _deleteProduct(context, product),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: CustomButton(
        text: 'Add Product',
        onPressed: () => _addEditProduct(context),
      ),
    );
  }
}
