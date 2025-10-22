import 'package:flutter/material.dart';
import 'package:kaffy_coffee/models/employee.dart';
import 'package:kaffy_coffee/models/inventory_item.dart';
import 'package:kaffy_coffee/models/order.dart';
import 'package:kaffy_coffee/models/product.dart';

class AppProvider with ChangeNotifier {
  List<Order> _orders = [];
  List<Product> _products = [
    Product(
      name: 'Latte',
      basePrice: 3.0,
      sizePrices: {'Small': 3.0, 'Medium': 4.0, 'Large': 5.0},
      tempPrices: {'Hot': 0.0, 'Cold': 0.5},
      ingredients: {
        'coffee': 10.0,
        'sweetener': 5.0,
        'large_cold_cup': 1.0,
        'straw': 1.0
      },
    ),
  ];
  List<Employee> _employees = [];
  List<InventoryItem> _inventory = [];
  List<Map<String, dynamic>> _voidedSales = [];

  List<Order> get orders => _orders;
  List<Product> get products => _products;
  List<Employee> get employees => _employees;
  List<InventoryItem> get inventory => _inventory;
  List<Map<String, dynamic>> get voidedSales => _voidedSales;

  void addOrder(Order order) {
    _orders.add(order);
    // Update inventory (simplified for now)
    double multiplier = order.size == 'Small'
        ? 0.5
        : order.size == 'Medium'
            ? 0.75
            : 1.0;
    order.product.ingredients.forEach((ingredient, amount) {
      if (ingredient == 'sweetener') amount *= order.sweetness / 100;
      if (order.temperature == 'Cold' &&
          ingredient == 'large_cold_cup' &&
          order.size == 'Large') {
        updateInventory(ingredient, -1, unit: 'unit', expiryDate: null);
      } else if (order.temperature == 'Cold' && ingredient == 'straw') {
        updateInventory(ingredient, -1, unit: 'unit', expiryDate: null);
      } else {
        updateInventory(ingredient, -amount * multiplier * order.quantity,
            unit: 'g', expiryDate: null);
      }
    });
    if (order.isTakeOut)
      updateInventory('plastic_bag', -1, unit: 'unit', expiryDate: null);
    notifyListeners();
  }

  void updateInventory(String productName, double quantityChange,
      {String unit = 'g', DateTime? expiryDate}) {
    int index = _inventory.indexWhere((item) =>
        item.productName == productName &&
        item.unit == unit &&
        item.expiryDate == expiryDate);
    double newQuantity = (_inventory[index].quantity ?? 0.0) + quantityChange;
    if (index != -1) {
      if (newQuantity <= 0) {
        _inventory.removeAt(index);
      } else {
        _inventory[index] = InventoryItem(
          productName: productName,
          quantity: newQuantity,
          unit: unit,
          expiryDate: expiryDate,
        );
      }
    } else if (quantityChange > 0) {
      _inventory.add(InventoryItem(
        productName: productName,
        quantity: quantityChange,
        unit: unit,
        expiryDate: expiryDate,
      ));
    }
    notifyListeners();
  }

  List<InventoryItem> getInventoryRecords(String productName) {
    return _inventory.where((item) => item.productName == productName).toList();
  }

  void addEmployee(String name, double salary) {
    _employees.add(Employee(
        id: DateTime.now().toString(),
        name: name,
        salary: salary,
        attendance: []));
    notifyListeners();
  }

  void addAttendance(String employeeId, DateTime timeIn, DateTime? timeOut) {
    int index = _employees.indexWhere((e) => e.id == employeeId);
    if (index != -1) {
      _employees[index]
          .attendance
          .add(Attendance(timeIn: timeIn, timeOut: timeOut));
      notifyListeners();
    }
  }

  void voidSale(Order order, String reason) {
    _orders.remove(order);
    _voidedSales
        .add({'order': order, 'reason': reason, 'date': DateTime.now()});
    notifyListeners();
  }
}
