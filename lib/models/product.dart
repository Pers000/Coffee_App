class Product {
  final String name;
  final double basePrice;
  final Map<String, double>
      sizePrices; // e.g., {'Small': 3.0, 'Medium': 4.0, 'Large': 5.0}
  final Map<String, double> tempPrices; // e.g., {'Hot': 0.0, 'Cold': 0.5}
  final Map<String, double>
      ingredients; // e.g., {'coffee': 10.0, 'sweetener': 5.0}

  Product({
    required this.name,
    required this.basePrice,
    required this.sizePrices,
    required this.tempPrices,
    required this.ingredients,
  });
}
