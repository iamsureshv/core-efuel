import 'package:flutter/material.dart';

class FuelAndExpenseScreen extends StatelessWidget {
  const FuelAndExpenseScreen({super.key});

  Widget _buildInfoRow(String title, String value, {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          const Text(":", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                isCurrency ? "₹ $value" : value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...children,
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return 
    
     
       ListView(
        children: [
          _buildCard("DG Fuel", [
            _buildInfoRow("Volume", "10"),
            _buildInfoRow("HSD", "800", isCurrency: true),
          ]),
          _buildCard("Expense", [
            _buildInfoRow("Sweets for Diwali", "2,000", isCurrency: true),
          ]),
        ],
      );
    
  }
}
