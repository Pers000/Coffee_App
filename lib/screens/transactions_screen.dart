import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/sales_service.dart';
import '../models/sale.dart';
import '../widgets/custom_button.dart';

class TransactionsScreen extends StatefulWidget {
  @override
  _TransactionsScreenState createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final SalesService _salesService = SalesService.instance;
  List<Sale> transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final today = DateTime.now();
    final startDate = DateTime(today.year, today.month, today.day);
    final sales = await _salesService.getSales(startDate: startDate);
    setState(() => transactions = sales);
  }

  Future<void> _voidTransaction(Sale sale, String comment) async {
    await _salesService.voidSale(sale, comment);
    await _loadTransactions();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Transaction voided')));
  }

  void _showVoidDialog(BuildContext context, Sale sale, String userRole) {
    final TextEditingController commentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Void Transaction', style: GoogleFonts.poppins()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reason for voiding:', style: GoogleFonts.poppins()),
            TextField(
              controller: commentController,
              decoration: InputDecoration(labelText: 'Comment'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (commentController.text.trim().isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Comment is required')));
                return;
              }
              Navigator.pop(context);
              _voidTransaction(sale, commentController.text);
            },
            child: Text('Void'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? userRole =
        ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Transactions 📜', style: GoogleFonts.poppins()),
        backgroundColor: Colors.amber[800],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final sale = transactions[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 4),
            color: sale.isVoided ? Colors.red[50] : Colors.white,
            child: ListTile(
              title: Text(
                '${sale.productName} (${sale.temp}, ${sale.sweetness}%, ${sale.size})',
                style: GoogleFonts.poppins(),
              ),
              subtitle: Text(
                'Qty: ${sale.quantity}, Total: ₱${sale.totalPrice.toStringAsFixed(2)}',
              ),
              trailing: userRole == 'admin' && !sale.isVoided
                  ? IconButton(
                      icon: Icon(Icons.cancel, color: Colors.red),
                      onPressed: () =>
                          _showVoidDialog(context, sale, userRole ?? 'admin'),
                    )
                  : sale.isVoided
                  ? Text(
                      'VOID: ${sale.voidComment ?? 'No comment'}',
                      style: TextStyle(color: Colors.red),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
