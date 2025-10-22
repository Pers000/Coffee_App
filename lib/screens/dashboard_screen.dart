import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/screens/menu_screen.dart';
import 'package:kaffy_coffee/screens/counter_screen.dart';
import 'package:kaffy_coffee/screens/more_screen.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool showWelcome = true;
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const MenuScreen(),
    const CounterScreen(),
    const MoreScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      showWelcome = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kaffy Coffee')),
      body: showWelcome
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.coffee, size: 50, color: Colors.brown),
                  SizedBox(height: 10),
                  Text(
                    'Welcome to Kaffy Coffee!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          'Sales: \$${provider.orders.fold(0.0, (double sum, order) {
                        double price = order.product.sizePrices[order.size]! +
                            order.product.tempPrices[order.temperature]!;
                        return sum + (price * order.quantity);
                      }).toStringAsFixed(2)}'),
                      Text('Customer Count: ${provider.orders.length}'),
                    ],
                  ),
                ),
                Expanded(child: _screens[_selectedIndex]),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Menu'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calculate), label: 'Counter'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.brown,
        onTap: _onItemTapped,
      ),
    );
  }
}
