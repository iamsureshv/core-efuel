import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/preview_nonfuel_sale_screen.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:convert'; // For JSON encoding

class NonFuelSaleScreen extends StatefulWidget {
  @override
  _NonFuelSaleScreenState createState() => _NonFuelSaleScreenState();
}

class _NonFuelSaleScreenState extends State<NonFuelSaleScreen> {
  final _formKey = GlobalKey<FormState>();

  List<SaleItem> saleItems = [SaleItem()]; // Initially one card

  List<String> categories = ["Lubricants", "Car Accessories", "Beverages"];
  List<String> brands = ["Shell", "BP", "Total", "Castrol"];
  List<String> productTypes = ["Engine Oil", "Coolant", "Windshield Washer"];
  List<String> paymentTypes = ["Cash", "Card", "Mobile Payment"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text("Sell Non-Fuel Sale"),
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      //   backgroundColor: Constant.WHITE_SECONDARY,
      //   actions: [
      //     IconButton(
      //       icon: SvgPicture.asset("assets/add_icon.svg"),
      //       onPressed: () => setState(() => saleItems.add(SaleItem())), // Add new sale card
      //     )
      //   ],
      // ),
      appBar: CustomAppBar(title: Text("Sell Non-Fuel Sale"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset("assets/add_icon.svg"),
            onPressed: () => setState(() => saleItems.add(SaleItem())), // Add new sale card
          )
        ],),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: saleItems
                  .asMap()
                  .entries
                  .map((entry) => buildSaleCard(entry.key, entry.value))
                  .toList(),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: buildSubmitButton(),
      ),
    );
  }

  /// Widget for each Sale Item Card
  Widget buildSaleCard(int index, SaleItem saleItem) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      color: Colors.white,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Constant.CONTAINER_SIZE_20,),
                Row(
                  children: [
                    Expanded(
                      child: buildDropdown("Product Category*", categories, saleItem.selectedCategory,
                          (value) => setState(() => saleItem.selectedCategory = value)),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: buildDropdown("Brand*", brands, saleItem.selectedBrand,
                          (value) => setState(() => saleItem.selectedBrand = value)),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: buildDropdown("Product Type*", productTypes, saleItem.selectedProductType,
                          (value) => setState(() => saleItem.selectedProductType = value)),
                    ),
                    SizedBox(width: 4),
                    Expanded(
                      child: buildTextField("UOM / Qty*", saleItem.uomController),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: buildDropdown("Payment Type*", paymentTypes, saleItem.selectedPaymentType,
                          (value) => setState(() => saleItem.selectedPaymentType = value)),
                    ),
                    SizedBox(width: 4),
                    Expanded(child: buildTotalField()),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
          // Delete Button placed inside the Stack
          Positioned(
            top: 5,
            right: 5,
            child: index > 0
                ? IconButton(
                    icon:SvgPicture.asset(ImageAndSvgUtils.CANCEL_ICON),
                    onPressed: () => setState(() => saleItems.removeAt(index)),
                  )
                : Container(),
          ),
        ],
      ),
    );
  }

  /// Dropdown Widget
  Widget buildDropdown(String label, List<String> items, String? selectedValue,
      Function(String?) onChanged) {
    return Column(
      children: [
        Align( alignment: Alignment.centerLeft, child: Text(label)),
        SizedBox(height: Constant.SIZE_05),
        DropdownButtonFormField<String>(
          value: selectedValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          hint: Text("Please Select"),
          items: items.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
          onChanged: onChanged,
          validator: (value) => value == null ? "Please select $label" : null,
        ),
      ],
    );
  }

  /// Text Field for UOM / Quantity
  Widget buildTextField(String label, TextEditingController controller) {
    return Column(
      children: [
        Align( alignment: Alignment.centerLeft,  child: Text(label)),
        SizedBox(height: Constant.SIZE_05),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          validator: (value) => value!.isEmpty ? "Enter a valid number" : null,
        ),
      ],
    );
  }

  /// Read-only Total Field
  Widget buildTotalField() {
    return Column(
      children: [
        Align( alignment: Alignment.centerLeft,  child: Text("Total*")),
        SizedBox(height: Constant.SIZE_05),
        TextFormField(
          readOnly: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            hintText: "Automatically Calculated",
          ),
        ),
      ],
    );
  }

  /// Submit Button
  Widget buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14),
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            // Convert SaleItems data to JSON
            List<Map<String, dynamic>> saleItemsJson = saleItems.map((item) => item.toJson()).toList();
            
            // Navigate to next screen and send the JSON data
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NextScreen(saleItemsJson: saleItemsJson),
              ),
            );
          }
        },
        child: Text(
          "Submit",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}

class SaleItem {
  String? selectedCategory;
  String? selectedBrand;
  String? selectedProductType;
  String? selectedPaymentType;
  TextEditingController uomController = TextEditingController();

  // Convert SaleItem to JSON
  Map<String, dynamic> toJson() {
    return {
      'selectedCategory': selectedCategory,
      'selectedBrand': selectedBrand,
      'selectedProductType': selectedProductType,
      'selectedPaymentType': selectedPaymentType,
      'uom': uomController.text,
    };
  }
}