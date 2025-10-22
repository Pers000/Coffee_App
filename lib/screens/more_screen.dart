import 'package:flutter/material.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      children: [
        _buildTile(context, 'Attendance', '/attendance'),
        _buildTile(context, 'All Customers', '/all_customers'),
        _buildTile(context, 'Inventory', '/inventory'),
        _buildTile(context, 'Reports', '/reports'),
        _buildTile(context, 'Product Manager', '/product_manager'),
        _buildTile(context, 'Administration', '/administration'),
      ],
    );
  }

  Widget _buildTile(BuildContext context, String title, String route) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Center(child: Text(title, style: const TextStyle(fontSize: 18))),
      ),
    );
  }
}
