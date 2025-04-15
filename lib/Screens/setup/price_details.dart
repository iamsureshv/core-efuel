import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

class FuelPriceScreen extends StatefulWidget {
  @override
  _FuelPriceScreenState createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends State<FuelPriceScreen> {
  final List<FuelPriceEntry> entries = [FuelPriceEntry()];

  void _addEntry() {
    setState(() {
      entries.add(FuelPriceEntry());
    });
  }

  void _removeEntry(int index) {
    if (entries.length > 1) {
      setState(() {
        entries.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView( // In case entries get long
      // padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        

          /// Fuel Price Entries
          ...entries.asMap().entries.map((entry) {
            int index = entry.key;
            FuelPriceEntry item = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0 , ),
              child: Stack(
                children: [
  
                  Container(
                    padding: const EdgeInsets.only(top: 16.0),
                    // decoration: BoxDecoration(
                    //   border: Border.all(color: Colors.grey.shade300),
                    //   borderRadius: BorderRadius.circular(8),
                    // ),
                    child: Row(
                      children: [
                        /// Fuel Type
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: item.fuelType,
                            decoration: InputDecoration(
                              labelText: 'Fuel Type*',
                              border: OutlineInputBorder(),
                            ),
                            items: ['Petrol', 'Diesel', 'CNG', 'Electric']
                                .map((type) => DropdownMenuItem(
                                      value: type,
                                      child: Text(type),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                item.fuelType = value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 12),
                    
                        /// Price
                        Expanded(
                          child: TextFormField(
                            controller: item.priceController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Price*',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

if (index > Constant.MAX_LINE_0)
  Positioned(
    top: -Constant.CONTAINER_SIZE_18, 
    right: -Constant.SIZE_10,
    child: IconButton(
      icon: Icon(Icons.close, color: Constant.RED_PRIMARY),
      onPressed: () => _removeEntry(index),
    ),
  ),

                ],
              ),
            );
          }),

          /// Add Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _addEntry,
              style: OutlinedButton.styleFrom(
                foregroundColor: Constant.GREEN_PRIMARY,
                side: BorderSide(color: Constant.GREEN_PRIMARY),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
              ),
              child: Text('+ Add' , style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),),
            ),
          ),
        ],
      ),
    );
  }
}

class FuelPriceEntry {
  String? fuelType;
  final TextEditingController priceController = TextEditingController();
}
