import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class AddEmployeeScreen extends StatefulWidget {
  @override
  _AddEmployeeScreenState createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedDesignation;
  DateTime? _selectedDate;
  final TextEditingController _dateController = TextEditingController();

  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _tankCapacityController = TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  String? productType;
  String? productName;
  String? productCategory;
  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Widget _buildUploadSection(String title, String hint, {Widget? image}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image != null)
              SizedBox(height: 100, child: image)
            else
              const SizedBox(height: 0),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(hint),
            const SizedBox(height: 10),
            TextFormField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter Number',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload),
              label: const Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        title:
            const Text("Add Employees", style: TextStyle(color: Colors.white)),
        backgroundColor: Constant.GREEN_PRIMARY,
      ),
      body: Container(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 160,
                color: Constant.GREEN_PRIMARY,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green,
                      ),
                      child: const Text("Upload Photo"),
                    )
                  ],
                ),
              ),

              _sectionCard(
                title: 'Vehicle Information',
                trailing: IconButton(
                  icon: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS,
                      color: Colors.green),
                  onPressed: () {},
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Fuel Type*",
                            selectedValue: productType ?? "",
                            selecedType: "fuel_type",
                            onSelected: (val) {
                              setState(() => productType = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            "Vehicle Number*",
                            _vehicleNumberController,
                            null,
                            onChanged: (value) => {},
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Fuel Type*",
                            selectedValue: productType ?? "",
                            selecedType: "fuel_type",
                            onSelected: (val) {
                              setState(() => productType = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            "Tank Capacity*",
                            _tankCapacityController,
                            null,
                            onChanged: (value) => {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.all(16.0),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       const Text("Employee Details",
              //           style: TextStyle(
              //               fontSize: 18, fontWeight: FontWeight.bold)),
              //       const SizedBox(height: 16),
              //       Row(
              //         children: [
              //           Expanded(
              //             child: DropdownButtonFormField<String>(
              //               decoration: const InputDecoration(
              //                   labelText: 'Designation*'),
              //               value: _selectedDesignation,
              //               items: ['Manager', 'Staff']
              //                   .map((e) =>
              //                       DropdownMenuItem(value: e, child: Text(e)))
              //                   .toList(),
              //               onChanged: (value) =>
              //                   setState(() => _selectedDesignation = value),
              //             ),
              //           ),
              //           const SizedBox(width: 10),
              //           const Expanded(
              //             child: TextField(
              //               decoration:
              //                   InputDecoration(labelText: 'Full Name*'),
              //             ),
              //           ),
              //         ],
              //       ),
              //       const SizedBox(height: 10),
              //       Row(
              //         children: const [
              //           Expanded(
              //             child: TextField(
              //               keyboardType: TextInputType.phone,
              //               decoration:
              //                   InputDecoration(labelText: 'Phone Number*'),
              //             ),
              //           ),
              //           SizedBox(width: 10),
              //           Expanded(
              //             child: TextField(
              //               keyboardType: TextInputType.phone,
              //               decoration: InputDecoration(
              //                   labelText: 'Secondary Contact*'),
              //             ),
              //           ),
              //         ],
              //       ),
              //       const SizedBox(height: 10),
              //       Row(
              //         children: [
              //           const Expanded(
              //             child: TextField(
              //               decoration:
              //                   InputDecoration(labelText: 'Blood Group*'),
              //             ),
              //           ),
              //           const SizedBox(width: 10),
              //           Expanded(
              //             child: TextField(
              //               controller: _dateController,
              //               readOnly: true,
              //               decoration: const InputDecoration(
              //                 labelText: 'Date of joining*',
              //                 suffixIcon: Icon(Icons.calendar_today),
              //               ),
              //               onTap: _pickDate,
              //             ),
              //           ),
              //         ],
              //       ),
              //     ],
              //   ),
              // ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _sectionCard(
                      title: 'Bank Pass Book',
                      child: _uploadCard(
                        icon: ImageAndSvgUtils.PASS_BOOK_SVG,
                        text:
                            'Upload the bank passbook to verify the account details.',
                      ),
                    ),

                    _sectionCard(
                      title: 'Police Verification',
                      child: _uploadCard(
                        icon: ImageAndSvgUtils.POLICE_VERIFICATION_SVG,
                        text: 'Upload the police verification certificate',
                      ),
                    ),
                    // _buildUploadSection("Aadhar Card",
                    //     "Upload the employee's aadhar card for verification",
                    //     image:
                    //         SvgPicture.asset(ImageAndSvgUtils.AADHAR_CARD_SVG)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Submit", style: TextStyle(fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20)),
                if (trailing != null) trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _uploadCard({required String icon, required String text}) {
    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(icon),
            const SizedBox(width: 12),
            Expanded(
                child: Text(
              text,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
            )),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {},
          icon: SvgPicture.asset(
            ImageAndSvgUtils.UPLOAD_SVG,
            color: Constant.GREEN_PRIMARY,
            height: 15,
            width: 15,
          ),
          label: Text(
            'Upload',
            style: AppStyles.customTextStyle(
              context,
              Constant.GREEN_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.green),
            minimumSize: const Size.fromHeight(48),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected,
      bool isDisabled = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () {
            // ref.invalidate(searchQueryProvider);
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : const Color(0xFF666666),
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue.isEmpty ? "Please Select" : selectedValue,
                    style: AppStyles.customTextStyle(
                      context,
                      isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                Icon(Icons.arrow_drop_down,
                    color: isDisabled ? Colors.grey : Colors.black),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    controller,
    String? errorText, {
    // bool isReadOnly = false,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          ],
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "Enter Number",
            hintStyle: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: errorText,
            // Default Border
            // border: const OutlineInputBorder(),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.3, // Reduce border width here
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF007A4D), // Green Border when focused
                width: 1.5,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.2, // Reduced width
              ),
            ),

            errorStyle: const TextStyle(
              color: Colors.transparent,
              fontSize: 0,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}






// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// class AddEmployeeScreen extends ConsumerStatefulWidget{
// _AddEmployeeState createState() => _AddEmployeeState();
// }
// class _AddEmployeeState extends ConsumerState<AddEmployeeScreen> {


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Add Employee'),
//         leading: const BackButton(),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const CircleAvatar(
//               radius: 40,
//               backgroundColor: Colors.grey,
//               child: Icon(Icons.person, size: 40, color: Colors.white),
//             ),
//             const SizedBox(height: 8),
//             ElevatedButton(
//               onPressed: () {},
//               child: const Text('Upload Photo'),
//             ),
//             const SizedBox(height: 24),

//             // Employee Details
//             Card(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               elevation: 3,
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Employee Details', style: TextStyle(fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       items: ['Manager', 'Staff'].map((e) {
//                         return DropdownMenuItem(value: e, child: Text(e));
//                       }).toList(),
//                       onChanged: (value) {},
//                       decoration: const InputDecoration(labelText: 'Designation'),
//                     ),
//                     const SizedBox(height: 12),
//                     const TextField(decoration: InputDecoration(labelText: 'Full Name')),
//                     const SizedBox(height: 12),
//                     const TextField(decoration: InputDecoration(labelText: 'Phone Number')),
//                     const SizedBox(height: 12),
//                     const TextField(decoration: InputDecoration(labelText: 'Secondary Contact')),
//                     const SizedBox(height: 12),
//                     const TextField(decoration: InputDecoration(labelText: 'Email Address')),
//                     const SizedBox(height: 12),
//                     TextField(
//                       decoration: const InputDecoration(
//                         labelText: 'Date of Joining',
//                         suffixIcon: Icon(Icons.calendar_today),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),

//             // Upload Sections
//             UploadSection(title: 'Pan Card', hint: 'Upload the employee\'s PAN card file'),
//             UploadSection(title: 'Aadhar Card', hint: 'Upload the employee\'s aadhar card file'),
//             UploadSection(title: 'Bank Pass Book', hint: 'Upload bank passbook or info file'),
//             UploadSection(title: 'Police Verification', hint: 'Upload police verification certificate'),

//             const SizedBox(height: 24),
//             ElevatedButton(
//               onPressed: () {},
//               style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
//               child: const Text('Submit'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class UploadSection extends StatelessWidget {
//   final String title;
//   final String hint;

//   const UploadSection({super.key, required this.title, required this.hint});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Text(hint, style: const TextStyle(color: Colors.grey)),
//             const SizedBox(height: 12),
//             ElevatedButton.icon(
//               onPressed: () {},
//               icon: const Icon(Icons.upload),
//               label: const Text('Upload'),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
