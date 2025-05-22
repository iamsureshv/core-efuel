import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employees_list.dart';
import 'package:efuelsoft/model/employee_list_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_employee_details_model.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_notifier.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/Avtar_screen.dart';
import 'package:efuelsoft/widgets/common_datefield.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class AddEmployeeScreen extends ConsumerStatefulWidget {
  const AddEmployeeScreen(
      {super.key,
      required this.isEdit,
      this.employeeDetails,
      this.employeeDoc});
  final bool isEdit;
  final EmployeeList? employeeDetails;
  final ViewEmployeeDetailsModel? employeeDoc;

  @override
  _AddEmployeeScreenState createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends ConsumerState<AddEmployeeScreen> {
  int employeeId = 0;
  final _dateController = TextEditingController();
  final _aadharController = TextEditingController();
  final _panController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _secondaryContactController = TextEditingController();
  String? _selectedDesignation;
  String? _selectedBloodGroup;
  String? productType;
  bool _isLoading = false;
  File? profileImage;
  File? aadharImage;
  File? panImage;
  File? bankPassbookImage;
  File? policeVerificationImage;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      final employee = widget.employeeDetails;
      final empDoc = widget.employeeDoc?.employeeDocList;
      if (employee != null && empDoc != null) {
        employeeId = employee.id ?? 0;

        _dateController.text = employee.dateOfJoining ?? "";
        _nameController.text = employee.fullName ?? "";
        _phoneController.text = employee.primaryContact ?? "";
        _secondaryContactController.text = employee.secondaryContact ?? "";
        _selectedBloodGroup = employee.bloodGroup ?? "";
        _selectedDesignation = employee.designation ?? "";

        // Convert base64 to File asynchronously
        _initFiles(employee, empDoc);

        _aadharController.text = empDoc.aadharResponse?.aadharNo ?? "";
        _panController.text = empDoc.panResponse?.panNo ?? "";
      }
    }
  }

  void _initFiles(EmployeeList employee, EmployeeDocList empDoc) async {
    if (employee.base64Image?.isNotEmpty == true) {
      profileImage = await _base64ToFile(employee.base64Image!, "profile.png");
    }
    if (empDoc.aadharResponse?.aadharBase64?.isNotEmpty == true) {
      aadharImage = await _base64ToFile(
          empDoc.aadharResponse!.aadharBase64!, "aadhar.png");
    }
    if (empDoc.panResponse?.panBase64?.isNotEmpty == true) {
      panImage = await _base64ToFile(empDoc.panResponse!.panBase64!, "pan.png");
    }
    if (empDoc.bankPassbookResponse?.bankBase64?.isNotEmpty == true) {
      bankPassbookImage = await _base64ToFile(
          empDoc.bankPassbookResponse!.bankBase64!, "passbook.png");
    }
    if (empDoc.policeVerificationResponse?.policeVerificationDoc?.isNotEmpty ==
        true) {
      policeVerificationImage = await _base64ToFile(
          empDoc.policeVerificationResponse!.policeVerificationDoc!,
          "police.png");
    }

    setState(() {}); // Refresh UI after async conversions
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> pickImage(String imageType) async {
    Utils.printLog(imageType);
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final File imageFile = File(pickedFile.path);
      setState(() {
        switch (imageType) {
          case 'Profile':
            profileImage = imageFile;
            break;
          case 'aadhar':
            aadharImage = imageFile;
            break;
          case 'pan':
            panImage = imageFile;
            break;
          case 'Bank Pass Book':
            bankPassbookImage = imageFile;
            break;
          case 'Police Verification':
            policeVerificationImage = imageFile;
            break;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(addEmployeeProvider);
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        title: Text(
          widget.isEdit ? "Update Employee" : "Add Employees",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        backgroundColor: Constant.GREEN_PRIMARY,
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Stack(
          children: [
            Container(
              color: Constant.WHITE_SECONDARY,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 160,
                    decoration: const BoxDecoration(
                      color: Constant.GREEN_PRIMARY,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: (profileImage != null)
                              ? Image.file(
                                  profileImage!,
                                  fit: BoxFit.cover,
                                  height: 75,
                                  width: 75,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 75,
                                      width: 75,
                                      decoration: AppStyles
                                          .listCardHeaderContainerDecoration(
                                              context),
                                    );
                                  },
                                )
                              : Container(
                                  height: 75,
                                  width: 75,
                                  decoration: AppStyles
                                      .listCardHeaderContainerDecoration(
                                          context),
                                ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => pickImage("Profile"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.WHITE_SECONDARY,
                            foregroundColor: Constant.GREEN_SECONDARY,
                            minimumSize: const Size(48, 36),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(10), // Custom radius
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            "Upload Photo",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.GREEN_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _sectionCard(
                              title: 'Employee Details',
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdownCard(
                                          context,
                                          title: "Designation*",
                                          items: ListUtil.designationList,
                                          selectedValue: _selectedDesignation,
                                          errorText: formState.designationError,
                                          onItemSelected: (value) {
                                            setState(() {
                                              _selectedDesignation = value;
                                            });
                                            ref
                                                .read(addEmployeeProvider)
                                                .setDesignation(value);
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Full Name*",
                                          placeholder: "Enter Name",
                                          errorText: formState.fullNameError,
                                          controller: _nameController,
                                          onChanged: (value) => {
                                            ref
                                                .watch(addEmployeeProvider)
                                                .setFullName(value)
                                          },
                                          isNumberEnable: false,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Phone Number*",
                                          placeholder: "Enter Number",
                                          errorText: formState.phoneNumberError,
                                          controller: _phoneController,
                                          onChanged: (value) => {
                                            ref
                                                .watch(addEmployeeProvider)
                                                .setPhoneNumber(value)
                                          },
                                          isNumberEnable: true,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Secondary Contact*",
                                          placeholder: "Enter Number",
                                          errorText:
                                              formState.secondaryContactError,
                                          controller:
                                              _secondaryContactController,
                                          onChanged: (value) => {
                                            ref
                                                .watch(addEmployeeProvider)
                                                .setsecondaryContact(value)
                                          },
                                          isNumberEnable: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdownCard(
                                          context,
                                          title: "Blood Group*",
                                          items: ListUtil.bloodGroupList,
                                          selectedValue: _selectedBloodGroup,
                                          errorText: formState.bloodGroupError,
                                          onItemSelected: (value) {
                                            setState(() {
                                              _selectedBloodGroup = value;
                                            });
                                            ref
                                                .read(addEmployeeProvider)
                                                .setbloodGroup(value);
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CommonDateFieldWidget(
                                          header: "Date of Joining*",
                                          controller: _dateController,
                                          errorText: formState.dateOfJoinError,
                                          onTaped: (label) {
                                            _selectDate(label);
                                            ref
                                                .watch(addEmployeeProvider)
                                                .setdateOfJoin(label);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                _buildUploadSection(
                                  title: "Aadhar Card",
                                  hint:
                                      "Upload the employee's Aadhar card for verification",
                                  controller: _aadharController,
                                  formState: formState,
                                  type: "aadhar",
                                  onUploadTap: () => pickImage("aadhar"),
                                  image: aadharImage != null
                                      ? Image.file(aadharImage!,
                                          fit: BoxFit.cover)
                                      : null,
                                ),

                                _buildUploadSection(
                                  title: "PAN Card",
                                  hint:
                                      "Upload the employee's PAN card for verification",
                                  controller: _panController,
                                  formState: formState,
                                  type: "pan",
                                  onUploadTap: () => pickImage("pan"),
                                  image: panImage != null
                                      ? Image.file(panImage!, fit: BoxFit.cover)
                                      : null,
                                ),

                              
                                _sectionCard(
                                  title: 'Bank Pass Book',
                                  child: _uploadCard(
                                    title: 'Bank Pass Book',
                                    icon: ImageAndSvgUtils.PASS_BOOK_SVG,
                                    text:
                                        'Upload the bank passbook to verify the account details.',
                                    imageFile: bankPassbookImage,
                                  ),
                                ),
                                _sectionCard(
                                  title: 'Police Verification',
                                  child: _uploadCard(
                                    title: 'Police Verification',
                                    icon: ImageAndSvgUtils
                                        .POLICE_VERIFICATION_SVG,
                                    text:
                                        'Upload the police verification certificate',
                                    imageFile: policeVerificationImage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              SizedBox(
                child: Center(
                  child: ColorLoader3(),
                ),
              )
          ],
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              bool validation = ref.read(addEmployeeProvider).validateEmployee(
                  context,
                  _selectedDesignation ?? "",
                  _nameController.text,
                  _phoneController.text,
                  _secondaryContactController.text,
                  _selectedBloodGroup ?? "",
                  _dateController.text);

              if (validation) {
                Utils.showCustomDialogueBox(
                    context: context,
                    title: widget.isEdit
                        ? "Confirm Update?"
                        : "Confirm Submission?",
                    message: widget.isEdit
                        ? "Changes have been made to the input fields. Would you like to update the information?"
                        : "Do you want to add this employee? Make sure all fields are filled accurately before proceeding",
                    onConfirm: () async {
                      try {
                        final params = {
                          'employeeKey': "employeedetails",
                          'jsonEmployeeData': addFuelTypeJsonData(),
                          'url': widget.isEdit
                              ? NetworkUrl.updateEmployeeUrl
                              : NetworkUrl.addEmployeeUrl,
                        };
                        Utils.printLog("Json Params $params");
                        final SuccessErrorMessageModel responseData;
                        if (widget.isEdit) {
                          responseData = await ref.read(
                              updateEmployeeDetailsProvider(params).future);
                        } else {
                          responseData = await ref
                              .read(addEmployeeDetailsProvider(params).future);
                        }

                        if (responseData != null) {
                          String? message =
                              responseData.message?.isNotEmpty == true
                                  ? responseData.message
                                  : responseData.error;

                          Utils.printLog("Final Message: $message");

                          if (message != null && message.isNotEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Utils.showToasts(
                                  message, context, ToastGravity.CENTER);
                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                              ref.invalidate(getEmployeeListProvider);
                              NavUtil.navigateToPushScreen(
                                  context, EmployeesScreen());
                              // NavUtil.onBackPressed(context);
                            });
                          }
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    });
                Utils.printLog("Success");
              } else {
                Utils.printLog("Error");
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_12,
              ),
            ),
            child: Text(
              widget.isEdit ? "Update" : "Submit",
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadSection({
    required String title,
    required String hint,
    required TextEditingController controller,
    required AddEmployeeState formState,
    required String type, // 'aadhar' or 'pan'
    required VoidCallback onUploadTap,
    Widget? image,
  }) {
    final isPan = type == 'pan';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 50,
                    width: 50,
                    child: image ??
                        SvgPicture.asset(
                          ImageAndSvgUtils.IDENTITY_PROOF_SVG,
                          height: 100,
                          width: 100,
                        ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hint,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            CommonTextFieldWidget(
              header: "$title Number*",
              placeholder: "Enter Number",
              controller: controller,
              errorText: isPan
                  ? formState.panNumberError
                  : formState.aadharNumberError,
              onChanged: (value) {
                if (isPan) {
                  ref.read(addEmployeeProvider).setPanNumber(value);
                } else {
                  ref.read(addEmployeeProvider).setAadharNumber(value);
                }
              },
              isNumberEnable: !isPan,  
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              width: 
              double.infinity,
              child: OutlinedButton.icon(
                onPressed: onUploadTap,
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
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildUploadSection(String title, String hint,
  //     TextEditingController controller, AddEmployeeState formState,
  //     {Widget? image}) {
  //   return Container(
  //     margin: const EdgeInsets.symmetric(vertical: 10),
  //     decoration: AppStyles.listCardContainerDecoration(context),
  //     child: Padding(
  //       padding: const EdgeInsets.all(16.0),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             title,
  //             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //           ),
  //           Row(
  //             children: [
  //               ClipRRect(
  //                 borderRadius: BorderRadius.circular(8),
  //                 child: SizedBox(
  //                   height: 50,
  //                   width: 50,
  //                   child: image ??
  //                       SvgPicture.asset(
  //                         ImageAndSvgUtils.IDENTITY_PROOF_SVG,
  //                         height: 100,
  //                         width: 100,
  //                       ),
  //                 ),
  //               ),
  //               const SizedBox(
  //                 width: 10,
  //               ),
  //               Expanded(
  //                   child: Text(
  //                 hint,
  //                 style: AppStyles.customTextStyle(
  //                     context,
  //                     Constant.BLACK_PRIMARY,
  //                     Constant.FONT_WEIGHT_400,
  //                     Constant.CONTAINER_SIZE_14),
  //               )),
  //             ],
  //           ),
  //           CommonTextFieldWidget(
  //             header: "$title Number*",
  //             placeholder: "Enter Number",
  //             errorText: title == "Pan"
  //                 ? formState.panNumberError
  //                 : formState.aadharNumberError,
  //             controller: controller,
  //             onChanged: (value) => {
  //               if (title == "Pan")
  //                 {ref.watch(addEmployeeProvider).setPanNumber(value)}
  //               else
  //                 {ref.watch(addEmployeeProvider).setAadharNumber(value)}
  //             },
  //             isNumberEnable: title == "Pan" ? false : true,
  //           ),
  //           const SizedBox(height: 10),
  //           Container(
  //             height: 36,
  //             child: OutlinedButton.icon(
  //               onPressed: () => pickImage(title),
  //               icon: SvgPicture.asset(
  //                 ImageAndSvgUtils.UPLOAD_SVG,
  //                 color: Constant.GREEN_PRIMARY,
  //                 height: 15,
  //                 width: 15,
  //               ),
  //               label: Text(
  //                 'Upload',
  //                 style: AppStyles.customTextStyle(
  //                   context,
  //                   Constant.GREEN_PRIMARY,
  //                   Constant.FONT_WEIGHT_500,
  //                   Constant.CONTAINER_SIZE_14,
  //                 ),
  //               ),
  //               style: OutlinedButton.styleFrom(
  //                 side: const BorderSide(color: Colors.green),
  //                 minimumSize: const Size.fromHeight(48),
  //                 shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(10)),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildDropdownCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String? selectedValue,
    String? errorText,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedFilter: selectedValue != null,
            selectedValue: selectedValue,
            onItemSelected: onItemSelected,
          ),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: errorText != null
                      ? Colors.grey.shade300
                      : Constant.RED_PRIMARY),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue ?? "Please Select",
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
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

  Widget _uploadCard({
    required String title,
    required String icon,
    required String text,
    File? imageFile,
  }) {
    return Column(
      children: [
        Row(
          children: [
            imageFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      imageFile,
                      height: 50,
                      width: 50,
                      fit: BoxFit.cover,
                    ),
                  )
                : SvgPicture.asset(icon, height: 60, width: 60),
            // SvgPicture.asset(icon),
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
        Container(
          height: 36,
          child: OutlinedButton.icon(
            onPressed: () => pickImage(title),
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
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: DateTime(1900, 1, 1),
      maxTime: now,
      showTitleActions: true,
      onConfirm: (date) {
        print('Selected Date: $date');

        String formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          _dateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> addFuelTypeJsonData() {
    return {
      if (!widget.isEdit) "adminId": 1,
      if (widget.isEdit) "employeeId": employeeId,
      "petrolPumpId": 2,
      "fullName": _nameController.text,
      "phone": _phoneController.text,
      "secondaryPhone": _secondaryContactController.text,
      "bloodGroup": _selectedBloodGroup,
      "dateOfJoin": _dateController.text,
      "designation": _selectedDesignation,
      "profileBase64": convertToBase64(profileImage),
      "panCardInput": {
        "panNo": _panController.text,
        "panBase64": convertToBase64(panImage),
      },
      "aadharInput": {
        "addharNo": _aadharController.text,
        "addharBase64": convertToBase64(aadharImage),
      },
      "bankPassbookInput": {
        "bankPassbookBase64": convertToBase64(bankPassbookImage),
      },
      "policeVerificationInput": {
        "policeVerificationBase64": convertToBase64(policeVerificationImage),
      }
    };
  }

  String? convertToBase64(File? file) {
    if (file == null) return null;
    final bytes = file.readAsBytesSync();
    final base64Str = base64Encode(bytes);
    // final mimeType = 'image/${file.path.split('.').last}';
    return base64Str;
  }
}
