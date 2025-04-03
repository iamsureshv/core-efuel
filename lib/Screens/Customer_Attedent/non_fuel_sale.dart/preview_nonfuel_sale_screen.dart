import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class NextScreen extends StatefulWidget {
  final List<Map<String, dynamic>> saleItemsJson;

  NextScreen({required this.saleItemsJson});

  @override
  _NextScreenState createState() => _NextScreenState();
}

class _NextScreenState extends State<NextScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: Text("Preview"),
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                ...widget.saleItemsJson.asMap().entries.map((entry) {
                  int index = entry.key;
                  Map<String, dynamic> item = entry.value;
                  return buildPreviewCard(item, index);
                }).toList(),
                SizedBox(height: 20),
              ],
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

  /// 🟢 Builds a Preview Card for Each Sale Item
  Widget buildPreviewCard(Map<String, dynamic> item, int index) {
    return Card(
      color: Constant.WHITE_PRIMARY,
      margin: EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// Close Button at Top Right
            // Align(
            //   alignment: Alignment.topRight,
            //   child: GestureDetector(
            //     onTap: () {
            //       setState(() {
            //         widget.saleItemsJson.removeAt(index);
            //       });
            //     },
            //     child: Icon(Icons.close, color: Colors.red),
            //   ),
            // ),
            /// Category & Brand Dropdowns
            Row(
              children: [
                Expanded(
                    child: buildDropdown(
                        "Product Category*", item['selectedCategory'])),
                SizedBox(width: 8),
                Expanded(child: buildDropdown("Brand*", item['selectedBrand'])),
              ],
            ),
            SizedBox(height: 10),

            /// Product Type & UOM/Qty
            Row(
              children: [
                Expanded(
                    child: buildDropdown(
                        "Product Type*", item['selectedProductType'])),
                SizedBox(width: 8),
                Expanded(child: buildTextField("UOM / Qty*", item['uom'])),
              ],
            ),
            SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                    child: buildDropdown(
                        "Payment Type*", item['selectedPaymentType'])),
                SizedBox(width: 8),
                Expanded(child: buildTotalField()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  ///  **Dropdown Builder** ()
  Widget buildDropdown(String label, String? selectedValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade100, // Light background
          ),
          child: Text(selectedValue ?? "Please Select",
              style: TextStyle(color: Colors.black87)),
        ),
      ],
    );
  }

  ///  **UOM / Qty Field** (Read-Only)
  Widget buildTextField(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade100,
          ),
          child: Text(value ?? "Enter Number",
              style: TextStyle(color: Colors.black87)),
        ),
      ],
    );
  }

  ///  **Total Field (Read-Only)**
  Widget buildTotalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Total*", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade100,
          ),
          child: Text("", style: TextStyle(color: Colors.black87)),
        ),
      ],
    );
  }

  /// ✅ **Submit Button**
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
          // ScaffoldMessenger.of(context).showSnackBar(
          //     SnackBar(content: Text("Preview Submitted Successfully!")));

          Utils.showCustomDialogueBox(
              context: context,
              title: "Confirm Submission?",
              message:
                  "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
              onConfirm: () {
                Utils.showSuccessDialogueBox(
                    context: context,
                    title: ImageAndSvgUtils.SUCESS,
                    message: "The non-fuel item has been issued successfully",
                    buttonLabel: "nonfuelsale");
              });
        },
        child: Text(
          "Submit",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}
