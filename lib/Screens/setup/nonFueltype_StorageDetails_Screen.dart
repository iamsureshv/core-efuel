// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class NonFuelStockForm extends ConsumerStatefulWidget {
//   @override
//   _NonFuelStockFormState createState() => _NonFuelStockFormState();
// }

// class _NonFuelStockFormState extends ConsumerState<NonFuelStockForm> {
//   String? selectedCategory;
//   String? selectedBrand;
//   DateTime? expirationDate;

//   final productTypeController = TextEditingController();
//   final stockQuantityController = TextEditingController();
//   final priceController = TextEditingController();

//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2023),
//       lastDate: DateTime(2035),
//     );
//     if (picked != null && picked != expirationDate) {
//       setState(() {
//         expirationDate = picked;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Container(
       
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
           
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   'What types of non fuel stock do you need to store?',
//                 ),
//               ),
//               SizedBox(height: 12),
//               Row(
//                 children: [
//                   Expanded(
//                     child: DropdownButtonFormField<String>(
//                       value: selectedCategory,
//                       decoration: InputDecoration(
//                         labelText: 'Product Category',
//                         border: OutlineInputBorder(),
//                       ),
//                       items: ['Category A', 'Category B']
//                           .map((e) =>
//                               DropdownMenuItem(value: e, child: Text(e)))
//                           .toList(),
//                       onChanged: (val) => setState(() => selectedCategory = val),
//                     ),
//                   ),
//                   SizedBox(width: 10),
//                   Expanded(
//                     child: DropdownButtonFormField<String>(
//                       value: selectedBrand,
//                       decoration: InputDecoration(
//                         labelText: 'Brand',
//                         border: OutlineInputBorder(),
//                       ),
//                       items: ['Brand X', 'Brand Y']
//                           .map((e) =>
//                               DropdownMenuItem(value: e, child: Text(e)))
//                           .toList(),
//                       onChanged: (val) => setState(() => selectedBrand = val),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: productTypeController,
//                 maxLength: 32,
//                 decoration: InputDecoration(
//                   labelText: 'Product Type',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               SizedBox(height: 12),
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextFormField(
//                       controller: stockQuantityController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         labelText: 'Current Stock Quantity',
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 10),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () => _selectDate(context),
//                       child: AbsorbPointer(
//                         child: TextFormField(
//                           decoration: InputDecoration(
//                             labelText: 'Expiration Date',
//                             hintText: expirationDate == null
//                                 ? 'Enter Date'
//                                 : '${expirationDate!.toLocal()}'.split(' ')[0],
//                             border: OutlineInputBorder(),
//                             suffixIcon: Icon(Icons.calendar_today),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: priceController,
//                 decoration: InputDecoration(
//                   labelText: 'Price',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               SizedBox(height: 16),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   // Add logic here
//                 },
//                 icon: Icon(Icons.add),
//                 label: Text("Add"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green.shade50,
//                   foregroundColor: Colors.green,
//                   side: BorderSide(color: Colors.green),
//                   minimumSize: Size(double.infinity, 40),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

class NonFuelStockForm extends StatefulWidget {
  @override
  _NonFuelStockFormState createState() => _NonFuelStockFormState();
}

class _NonFuelStockFormState extends State<NonFuelStockForm> {
  List<NonFuelStockItem> items = [NonFuelStockItem()];

  void _addNewItem() {
    setState(() {
      items.add(NonFuelStockItem());
    });
  }

  void _removeItem(int index) {
    setState(() {
      items.removeAt(index);
    });
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        items[index].expirationDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            NonFuelStockItem item = entry.value;

            return Container(
           
              child: Stack(
                children: [
                     if(index>0)  SizedBox(height: Constant.CONTAINER_SIZE_10,),
                 if(index>0)   Divider(),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        // Align(
                        //   alignment: Alignment.centerLeft,
                        //   child: Text(
                        //     '${index + 1}. Non-fuel Stock',
                        //     style: TextStyle(
                        //         fontWeight: FontWeight.bold, fontSize: 16),
                        //   ),
                        // ),
                        
                          if(index>0)    SizedBox(height: Constant.SIZE_10,),
                        SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'What types of non fuel stock do you need to store?',
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: item.selectedCategory,
                                decoration: InputDecoration(
                                  labelText: 'Product Category',
                                  border: OutlineInputBorder(),
                                ),
                                items: ['Category A', 'Category B']
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) => setState(
                                    () => item.selectedCategory = val),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: item.selectedBrand,
                                decoration: InputDecoration(
                                  labelText: 'Brand',
                                  border: OutlineInputBorder(),
                                ),
                                items: ['Brand X', 'Brand Y']
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => item.selectedBrand = val),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          controller: item.productTypeController,
                          maxLength: 32,
                          decoration: InputDecoration(
                            labelText: 'Product Type',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: item.stockQuantityController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Current Stock Quantity',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectDate(context, index),
                                child: AbsorbPointer(
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: 'Expiration Date',
                                      hintText: item.expirationDate == null
                                          ? 'Enter Date'
                                          : '${item.expirationDate!.toLocal()}'
                                              .split(' ')[0],
                                      border: OutlineInputBorder(),
                                      suffixIcon:
                                          Icon(Icons.calendar_today),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          controller: item.priceController,
                          decoration: InputDecoration(
                            labelText: 'Price',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  /// Remove icon top right
               if(index>0)   Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        _removeItem(index);
                      },
                    ),
                  ),
                
                ],
              ),
            );
          }).toList(),
SizedBox(height: Constant.CONTAINER_SIZE_10,),
          /// Add button at bottom
          ElevatedButton(
            onPressed: _addNewItem,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.WHITE_SECONDARY,
              // foregroundColor: Constant.transparent,
              side: BorderSide(color: Constant.GREEN_PRIMARY , ),
              minimumSize: Size(double.infinity, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
            ),
            child: Text("Add"  ,style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, FontWeight.w500, Constant.CONTAINER_SIZE_14),),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class NonFuelStockItem {
  String? selectedCategory;
  String? selectedBrand;
  DateTime? expirationDate;

  final TextEditingController productTypeController = TextEditingController();
  final TextEditingController stockQuantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
}

