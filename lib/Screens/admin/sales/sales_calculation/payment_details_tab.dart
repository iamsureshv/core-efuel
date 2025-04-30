import 'package:flutter/material.dart';

class PaymentDetailsScreen extends StatelessWidget {
  const PaymentDetailsScreen({super.key});

  final List<Map<String, dynamic>> payments = const [
    {
      "title": "CCMS",
      "amount": "1000",
      "file": "IMG20241232_23232",
    },
    {
      "title": "ITPS",
      "amount": "2000",
      "file": "IMG20241232_67554",
    },
    {
      "title": "Paytm",
      "amount": "2000",
      "file": "IMG20241232_97867",
    },
  ];

  Widget _buildInfoRow(String label, String value, {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const Text(":", style: TextStyle(fontSize: 14)),
          Text(
            isCurrency ? "₹ $value" : value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(String fileName) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.image_outlined, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              fileName,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> payment) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(payment["title"],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          _buildInfoRow("Amount", payment["amount"], isCurrency: true),
          _buildFileAttachment(payment["file"]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return 
  
   ListView(
        children: payments.map(_buildCard).toList(),
      );
    
  }
}
