import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/screens/login_screen.dart';
import 'package:kaffy_coffee/screens/menu_screen.dart';
import 'package:kaffy_coffee/screens/counter_screen.dart';
import 'package:kaffy_coffee/screens/inventory_screen.dart';
import 'package:kaffy_coffee/screens/administration_screen.dart';
import 'package:kaffy_coffee/screens/attendance_screen.dart';
import 'package:kaffy_coffee/screens/all_customers_screen.dart';
import 'package:kaffy_coffee/models/order.dart'; // Added import for Order type

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaffy Coffee',
      theme: ThemeData(primarySwatch: Colors.brown),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/menu': (context) => const MenuScreen(),
        '/counter': (context) => const CounterScreen(),
        '/inventory': (context) => const InventoryScreen(),
        '/administration': (context) => const AdministrationScreen(),
        '/attendance': (context) => const AttendanceScreen(),
        '/all_customers': (context) => AllCustomersScreen(
              orders:
                  ModalRoute.of(context)?.settings.arguments as List<Order>? ??
                      [],
            ),
      },
    );
  }
}
