import 'package:dotted_border/dotted_border.dart';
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

class DispensingUnitFormScreen extends StatefulWidget {
  const DispensingUnitFormScreen({super.key});

  @override
  State<DispensingUnitFormScreen> createState() =>
      _DispensingUnitFormScreenState();
}

class _DispensingUnitFormScreenState extends State<DispensingUnitFormScreen> {
  final TextEditingController serialNumberController = TextEditingController();
  final List<NozzleInput> nozzleInputs = [NozzleInput()];
  final TextEditingController despensingUnitController =
      TextEditingController();
  final TextEditingController nozzelNumberController = TextEditingController();
  String? fuelType;
  void addNozzleInput() {
    setState(() {
      nozzleInputs.add(NozzleInput());
    });
  }

  void removeNozzleInput(int index) {
    setState(() {
      nozzleInputs.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: const Color(0xffF8F8F8),
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   title: const Text(
      //     'Dispensing Unit',
      //     style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
      //   ),
      //   centerTitle: true,
      //   elevation: 0,
      //   actions: const [
      //     Padding(
      //       padding: EdgeInsets.only(right: 16),
      //       child: Icon(Icons.add, color: Colors.green),
      //     ),
      //   ],
      // ),

      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Dispensing Unit",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.add, color: Constant.GREEN_PRIMARY),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: ListView(
            padding: const EdgeInsets.all(10),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: AppStyles.listCardContainerDecoration(context),
                child: Column(
                  children: [
                    Text(
                      "Dispensing Unit Image",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20),
                    ),
                    const SizedBox(height: 16),
                    DottedBoxCaptureButton(),
                    const SizedBox(height: 10),
                    FileNameTile(),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Dispensing Unit SNo*",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: despensingUnitController,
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
                  // Default Border
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF666666),
                      width: 0.3, // Reduce border width here
                    ),
                  ),

                  // Focused Border (When clicked)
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

                  // Error Border
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.red, // Error color
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              for (int i = 0; i < nozzleInputs.length; i++) ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Nozzle number*",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: nozzelNumberController,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(
                                  StringsUtil.EMOJI_DENY_REGEX)
                            ],
                            keyboardType: TextInputType
                                .visiblePassword, // Removes language switcher
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              hintText: "Enter Number",
                              hintStyle: AppStyles.customTextStyle(
                                context,
                                const Color(0xFFC6C6C6),
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              // Default Border
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF666666),
                                  width: 0.3, // Reduce border width here
                                ),
                              ),

                              // Focused Border (When clicked)
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(
                                      0xFF007A4D), // Green Border when focused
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

                              // Error Border
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.red, // Error color
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: buildDropdownField(
                        context,
                        label: "Fuel Type*",
                        selectedValue: fuelType ?? "",
                        selecedType: "fuel_type",
                        onSelected: (val) {
                          setState(() => fuelType = val);
                        },
                      ),
                    ),
                    if (nozzleInputs.length > 1)
                      IconButton(
                        onPressed: () => removeNozzleInput(i),
                        icon: const Icon(Icons.close, color: Colors.black54),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              ElevatedButton(
                onPressed: addNozzleInput,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.green,
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 20),
                    SizedBox(width: 4),
                    Text("Add More Nozzle"),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // Floating Action Button
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_08),
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_15,
              ),
            ),
            child: Text(
              'Submit',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected}) {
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
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: false,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                onSelected: onSelected,
              ),
            );
            // }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Color(0xFF666666),
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DottedBoxCaptureButton extends StatelessWidget {
  const DottedBoxCaptureButton({super.key});

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "Kindly upload a clear image of the dispensing unit.\nMake sure the photo size is below 1MB before uploading.",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
              label: Text(
                "Capture",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14),
              ),
              style: AppStyles.outlineButtonStyle(),
            )
          ],
        ),
      ),
    );
  }
}

class FileNameTile extends StatelessWidget {
  const FileNameTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.image, color: Colors.black54),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "IMG20241232_23232",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
            ),
          ),
          Icon(Icons.more_vert),
        ],
      ),
    );
  }
}

class NozzleInput {
  TextEditingController numberController = TextEditingController();
  String? fuelType;
}
