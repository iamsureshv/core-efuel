import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';

class AddCreditCustomerScreen extends ConsumerStatefulWidget {
  const AddCreditCustomerScreen({super.key});

  @override
  ConsumerState<AddCreditCustomerScreen> createState() =>
      _AddCreditCustomerScreenState();
}

class _AddCreditCustomerScreenState
    extends ConsumerState<AddCreditCustomerScreen> {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Add Credit Customer",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                title: 'Customer Information',
                child: Column(
                  children: [
                    _buildTextField(
                      "Customer Name*",
                      _customerNameController,
                      null,
                      onChanged: (value) => {},
                    ),
                    _buildTextField(
                      "Company Name*",
                      _companyNameController,
                      null,
                      onChanged: (value) => {},
                    ),
                    _buildTextField(
                      "Phone Number*",
                      _phoneNumberController,
                      null,
                      onChanged: (value) => {},
                    ),
                    _buildTextField(
                      "Address*",
                      _addressController,
                      null,
                      onChanged: (value) => {},
                    ),
                  ],
                ),
              ),
              // _sectionCard(
              //   title: 'Identity Proof',
              //   child: _uploadCard(
              //     icon: ImageAndSvgUtils.IDENTITY_PROOF_SVG,
              //     text:
              //         'Attach a clear image of your identity proof for verification',
              //   ),
              // ),
              // _sectionCard(
              //   title: 'Blank Cheque',
              //   child: _uploadCard(
              //     icon: ImageAndSvgUtils.BLANK_CHECK_SVG,
              //     text:
              //         'Upload a clear image of the blank cheque for verification.',
              //   ),
              // ),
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text('Submit',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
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
            ref.invalidate(searchQueryProvider);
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
}
