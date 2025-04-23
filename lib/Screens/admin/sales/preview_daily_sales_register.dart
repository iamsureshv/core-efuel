import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PreviewDailySalesScreen extends ConsumerStatefulWidget {
  const PreviewDailySalesScreen({super.key, required this.salesData});

  final List<Map<String, dynamic>> salesData;

  @override
  ConsumerState<PreviewDailySalesScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewDailySalesScreen> {
  String selectedFuel = 'MS';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sales Preview')),
      body: ListView.builder(
        itemCount: widget.salesData.length,
        itemBuilder: (context, index) {
          final item = widget.salesData[index];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sales details
                  Text('Fuel Type: ${item['sales']['fuelType']}'),
                  Text('Testing Quantity: ${item['sales']['testingQuantity']}'),
                  Text('Yesterday Sales: ${item['sales']['yesterdaySales']}'),
                  Text('Today\'s Sales: ${item['sales']['todaysSales']}'),
                  Text('Cumulative Sales: ${item['sales']['cumulativeSales']}'),

                  // Dip Details
                  Text('Dip Details:'),
                  for (var dip in item['dipDetails'])
                    Text(
                        'Tank Number: ${dip['tankNumber']}, Dip: ${dip['dip']}, Water Dip: ${dip['waterDip']}'),

                  // Stock Details
                  Text('Stock Details:'),
                  for (var stock in item['stockDetails'])
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tank Number: ${stock['tankNumber']}'),
                        Text('Current Stock: ${stock['currentStock']}'),
                        Text('Opening Stock: ${stock['openingStock']}'),
                        Text('Closing Stock: ${stock['closingStock']}'),
                        Text('Receipt: ${stock['receipt']}'),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Preview"),
//         leading: const BackButton(),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//       ),
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildFuelTabs(),
//             const SizedBox(height: 20),
//             _buildCard("Dip Details", [
//               _buildDetailRow("Tank 1", isHeader: true),
//               _buildDetailRow("Dip", value: "108.9"),
//               _buildDetailRow("Water Dip", value: "0"),
//               const SizedBox(height: 12),
//               _buildDetailRow("Tank 2", isHeader: true),
//               _buildDetailRow("Dip", value: "149.7"),
//               _buildDetailRow("Water Dip", value: "0"),
//             ]),
//             const SizedBox(height: 12),
//             _buildCard("Stock Details", [
//               _buildDetailRow("Tank 1", isHeader: true),
//               _buildDetailRow("Opening Stock", value: "27,829"),
//               _buildDetailRow("Receipt", value: "0"),
//               _buildDetailRow("Total Stock", value: "27,829"),
//               const SizedBox(height: 12),
//               _buildDetailRow("Tank 2", isHeader: true),
//               _buildDetailRow("Opening Stock", value: "27,829"),
//               _buildDetailRow("Receipt", value: "0"),
//               _buildDetailRow("Total Stock", value: "27,829"),
//             ]),
//             const SizedBox(height: 12),
//             _buildCard("Meter Reading", [
//               _buildDetailRow("Dispensing Unit SNo", value: "3434534"),
//               _buildDetailRow("Nozzle 1", value: "1247140"),
//               _buildDetailRow("Nozzle 2", value: "1402386"),
//               const SizedBox(height: 12),
//               _buildDetailRow("Dispensing Unit SNo", value: "3453455"),
//               _buildDetailRow("Nozzle 3", value: "365445"),
//               _buildDetailRow("Nozzle 4", value: "950614"),
//             ]),
//             const SizedBox(height: 12),
//             _buildCard("Sales Calculations", [
//               _buildDetailRow("Testing Quantity", value: "10"),
//               _buildDetailRow("Sales", value: "3057"),
//               _buildDetailRow("Cumulative Sales", value: "3057"),
//             ]),
//             const SizedBox(height: 12),
//             _buildCard("Image", [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(12),
//                   color: Colors.grey.shade100,
//                 ),
//                 child: Row(
//                   children: const [
//                     Icon(Icons.image, size: 20),
//                     SizedBox(width: 8),
//                     Text("IMG20241232_23232"),
//                   ],
//                 ),
//               )
//             ]),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               onPressed: () {
//                 // Submit action
//               },
//               child: const Center(
//                 child: Text("Submit", style: TextStyle(fontSize: 16)),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFuelTabs() {
//     final fuels = ['MS', 'XP 95', 'HSD', 'XG'];
//     return Row(
//       children: fuels.map((fuel) {
//         final isSelected = selectedFuel == fuel;
//         return Padding(
//           padding: const EdgeInsets.only(right: 8),
//           child: ChoiceChip(
//             label: Text(fuel),
//             selected: isSelected,
//             onSelected: (_) {
//               setState(() => selectedFuel = fuel);
//             },
//             selectedColor: Colors.black,
//             backgroundColor: Colors.grey.shade200,
//             labelStyle: TextStyle(
//               color: isSelected ? Colors.white : Colors.black,
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }

//   Widget _buildCard(String title, List<Widget> children) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style:
//                   const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
//           const SizedBox(height: 12),
//           ...children,
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, {String? value, bool isHeader = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: isHeader
//           ? Text(label,
//               style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))
//           : Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(label,
//                     style: const TextStyle(
//                         fontSize: 14, fontWeight: FontWeight.w500)),
//                 Text(value ?? "-",
//                     style: const TextStyle(
//                         fontSize: 14, fontWeight: FontWeight.w600)),
//               ],
//             ),
//     );
//   }
// }
