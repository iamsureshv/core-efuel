import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/admin_credit_list.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/AddCreditCustomerProvider/add_credit_customer_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_datefield.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddCreditCustomerScreen extends ConsumerStatefulWidget {
  const AddCreditCustomerScreen({super.key});

  @override
  ConsumerState<AddCreditCustomerScreen> createState() =>
      _AddCreditCustomerScreenState();
}

class _AddCreditCustomerScreenState
    extends ConsumerState<AddCreditCustomerScreen> {
  final List<VehicleList> vehicleList = [VehicleList()];

  final _customerNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _interestRateController = TextEditingController();
  String selectedRepaymentType = '';
  bool _isLoading = false;

  File? aadharImage;
  File? panImage;
  File? bankPassbookImage;

  void addNozzleInput() {
    setState(() {
      vehicleList.add(VehicleList());
    });
  }

  void removeNozzleInput(int index) {
    setState(() {
      vehicleList.removeAt(index);
    });
  }

  String? productType;
  String? productName;
  String? productCategory;

  Future<void> pickImage(String imageType) async {
    Utils.printLog(imageType);
    final imagePicker = ImagePicker();
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final File imageFile = File(pickedFile.path);
      setState(() {
        switch (imageType) {
          case 'Identity Proof':
            aadharImage = imageFile;
            break;

          case 'Blank Cheque':
            bankPassbookImage = imageFile;
            break;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(addCreditCustomerFormProvider);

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
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionCard(
                    title: 'Customer Information',
                    child: Column(
                      children: [
                        CommonTextFieldWidget(
                          header: "Customer Name*",
                          placeholder: "Enter Name",
                          errorText: formState.customerNameNumberError,
                          controller: _customerNameController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updateCustomerName(value),
                          },
                          isNumberEnable: false,
                        ),
                        const SizedBox(height: 8),
                        CommonTextFieldWidget(
                          header: "Company Name*",
                          placeholder: "Enter Name",
                          errorText: formState.companyNameError,
                          controller: _companyNameController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updateCompanyName(value),
                          },
                          isNumberEnable: false,
                        ),
                        const SizedBox(height: 8),
                        CommonTextFieldWidget(
                          header: "Phone Number*",
                          placeholder: "Enter Number",
                          errorText: formState.phoneNumberError,
                          controller: _phoneNumberController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updatePhoneNumber(value),
                          },
                          isNumberEnable: false,
                        ),
                        const SizedBox(height: 8),
                        CommonTextFieldWidget(
                          header: "Address*",
                          placeholder: "Enter Number",
                          errorText: formState.addressError,
                          controller: _addressController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updateAddress(value),
                          },
                          isNumberEnable: false,
                        ),
                      ],
                    ),
                  ),
                  _sectionCard(
                    title: 'Identity Proof',
                    child: _uploadCard(
                      title: 'Identity Proof',
                      icon: ImageAndSvgUtils.IDENTITY_PROOF_SVG,
                      text:
                          'Attach a clear image of your identity proof for verification',
                      imageFile: bankPassbookImage,
                    ),
                  ),
                  _sectionCard(
                    title: 'Blank Cheque',
                    child: _uploadCard(
                      title: 'Blank Cheque',
                      icon: ImageAndSvgUtils.BLANK_CHECK_SVG,
                      text:
                          'Upload a clear image of the blank cheque for verification.',
                      imageFile: bankPassbookImage,
                    ),
                  ),
                  _sectionCard(
                    title: 'Vehicle Information',
                    child: Column(
                      children: List.generate(vehicleList.length, (i) {
                        return Column(
                          children: [
                            Stack(
                              children: [
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDropdownCard(
                                            context,
                                            title: "Vehicle Type*",
                                            items: ListUtil.vehicleTypeList,
                                            selectedValue:
                                                vehicleList[i].vehicleType ??
                                                    "",
                                            errorText: formState
                                                        .vehicleTypeErrors
                                                        .length >
                                                    i
                                                ? formState.vehicleTypeErrors[i]
                                                : null,
                                            onItemSelected: (value) {
                                              setState(() {
                                                vehicleList[i].vehicleType =
                                                    value;
                                              });
                                              ref
                                                  .read(
                                                      addCreditCustomerFormProvider
                                                          .notifier)
                                                  .updateVehicleTypeAt(
                                                      i, value);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: CommonTextFieldWidget(
                                            header: "Vehicle Number*",
                                            placeholder: "Enter Number",
                                            errorText: formState
                                                        .vehicleNumberErrors
                                                        .length >
                                                    i
                                                ? formState
                                                    .vehicleNumberErrors[i]
                                                : null,
                                            controller:
                                                vehicleList[i].vehicleNumber,
                                            onChanged: (value) => {
                                              ref
                                                  .read(
                                                      addCreditCustomerFormProvider
                                                          .notifier)
                                                  .updateVehicleNumberAt(
                                                      i, value),
                                            },
                                            isNumberEnable: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDropdownCard(
                                            context,
                                            title: "Fuel Type*",
                                            items: ListUtil.vehicleTypeList,
                                            selectedValue:
                                                vehicleList[i].fuelType ?? "",
                                            errorText: formState
                                                        .fuelTypeErrors.length >
                                                    i
                                                ? formState.fuelTypeErrors[i]
                                                : null,
                                            onItemSelected: (value) {
                                              setState(() {
                                                vehicleList[i].fuelType = value;
                                              });
                                              ref
                                                  .read(
                                                      addCreditCustomerFormProvider
                                                          .notifier)
                                                  .updateFuelTypeAt(i, value);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: CommonTextFieldWidget(
                                            header: "Tank Capacity*",
                                            placeholder: "Enter Number",
                                            errorText: formState
                                                        .tankCapacityErrors
                                                        .length >
                                                    i
                                                ? formState
                                                    .tankCapacityErrors[i]
                                                : null,
                                            controller:
                                                vehicleList[i].tankCapacity,
                                            onChanged: (value) => {
                                              ref
                                                  .read(
                                                      addCreditCustomerFormProvider
                                                          .notifier)
                                                  .updateTankCapacityAt(
                                                      i, value),
                                            },
                                            isNumberEnable: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (vehicleList.length > 2 && i != 0 && i != 1)
                                  Positioned(
                                    top: -17,
                                    right: -10,
                                    child: IconButton(
                                      onPressed: () => removeNozzleInput(i),
                                      icon: const Icon(Icons.close,
                                          color: Constant.BLACK_PRIMARY),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
                        );
                      }),
                    ),
                  ),
                  _sectionCard(
                    title: 'Credit Limit Details',
                    child: CommonTextFieldWidget(
                      header: "Credit Limit Amount*",
                      placeholder: "Enter Number",
                      controller: _creditLimitController,
                      errorText: formState.creditLimitAmountError,
                      onChanged: (value) {
                        ref
                            .read(addCreditCustomerFormProvider.notifier)
                            .updateCreditLimitAmount(value);
                      },
                      isNumberEnable: true,
                    ),
                  ),
                  _sectionCard(
                    title: 'Credit Terms',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CommonDateFieldWidget(
                                header: "Start Date*",
                                controller: _startDateController,
                                errorText: formState.startDateError,
                                onTaped: (label) {
                                  _selectDate(label);

                                  ref
                                      .read(addCreditCustomerFormProvider
                                          .notifier)
                                      .updateStartDate(label);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CommonDateFieldWidget(
                                header: "End Date*",
                                controller: _endDateController,
                                errorText: formState.endDateError,
                                onTaped: (label) {
                                  _selectDate(label);
                                  ref
                                      .read(addCreditCustomerFormProvider
                                          .notifier)
                                      .updateEndDate(label);
                                },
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
                                title: "Repayment Type*",
                                items: ListUtil.designationList,
                                selectedValue: selectedRepaymentType,
                                errorText: formState.repaymentTypeError,
                                onItemSelected: (value) {
                                  setState(() {
                                    selectedRepaymentType = value;
                                  });
                                  ref
                                      .read(addCreditCustomerFormProvider
                                          .notifier)
                                      .updateRepaymentType(value);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CommonTextFieldWidget(
                                header: "Interest Rate*",
                                placeholder: "Enter Number",
                                errorText: formState.interestRateError,
                                controller: _interestRateController,
                                onChanged: (value) => {
                                  ref
                                      .read(addCreditCustomerFormProvider
                                          .notifier)
                                      .updateInterestRate(value)
                                },
                                isNumberEnable: false,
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
                      onPressed: () async {
                        final formNotifier =
                            ref.read(addCreditCustomerFormProvider.notifier);

                        final vehicleNumberController = vehicleList
                            .map((input) => input.vehicleNumber)
                            .toList();

                        final vehicleType = vehicleList
                            .map((input) => input.vehicleType)
                            .toList();

                        final tankCapacityController = vehicleList
                            .map((input) => input.tankCapacity)
                            .toList();
                        final fuelTypes =
                            vehicleList.map((input) => input.fuelType).toList();

                        final isFormValid = formNotifier.validateForm(
                          customerNameNumber: _customerNameController.text,
                          companyName: _companyNameController.text,
                          phoneNumber: _phoneNumberController.text,
                          address: _addressController.text,
                          creditLimitAmount: _creditLimitController.text,
                          startDate: _startDateController.text,
                          endDate: _endDateController.text,
                          repaymentType: selectedRepaymentType,
                          interestRate: _interestRateController.text,
                          vehicleType: vehicleType,
                          vehicleControllers: vehicleNumberController,
                          tankCapacityControllers: tankCapacityController,
                          fuelTypes: fuelTypes,
                        );

                        if (!isFormValid) {
                          Utils.showToasts("Please fill all fields properly",
                              context, ToastGravity.CENTER);
                          return;
                        }

                        if (mounted) {
                          setState(() {
                            _isLoading = true;
                          });
                        }

                        try {
                          final params = {
                            'jsonKeyName': "customerDetail",
                            'jsonData': getCustomerJsonData(),
                            'jsonKeyName2': "vehicles",
                            'jsonData2': getVehicleJsonData(),
                            'filekeyname1': "identityProofFile",
                            'image1': bankPassbookImage,
                            'filekeyname2': "blankChequeFile",
                            'image2': bankPassbookImage,
                            'url':
                                "${NetworkUrl.addCreditCustomerUrl}?userId=1",
                          };
                          Utils.printLog("Json Params $params");

                          final SuccessErrorMessageModel responseData;

                          responseData = await ref
                              .read(addCreditCustomerProvider(params).future);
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
                                ref.invalidate(getCreditCustomerListProvider);
                                NavUtil.navigateToWithReplacement(
                                    context, const AdminCreditListScreen());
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
                      },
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
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              )
          ],
        ),
      ),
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
        Utils.printLog('Selected Date: $date');

        String formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          _startDateController.text = formattedDate;
          _endDateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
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

  Map<String, dynamic> getCustomerJsonData() {
    Utils.printLog("Adding Customer Details");

    final data = {
      "name": _customerNameController.text,
      "companyName": _companyNameController.text,
      "phoneNumber": _phoneNumberController.text,
      "address": _addressController.text,
      "creditLimitAmount": int.tryParse(_creditLimitController.text),
      "repaymentTerms": selectedRepaymentType,
      "interestRate": _interestRateController.text,
      "creditStartDate": _startDateController.text,
      "creditEndDate": _endDateController.text
    };
    return data;
  }

  List<Map<String, dynamic>> getVehicleJsonData() {
    Utils.printLog("Adding Vehicle Details");
    List<Map<String, dynamic>> vehicleData =
        vehicleList.map((input) => input.toMap(isEdit: false)).toList();

    final data = vehicleData;
    return data;
  }
}

class VehicleList {
  TextEditingController vehicleNumber;
  TextEditingController tankCapacity;

  String? fuelType;
  String? vehicleType;
  int? vehicleId;

  VehicleList({
    TextEditingController? vehicleNumber,
    TextEditingController? tankCapacity,
    this.fuelType,
    this.vehicleType,
    this.vehicleId,
  })  : vehicleNumber = vehicleNumber ?? TextEditingController(),
        tankCapacity = tankCapacity ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) {
    return {
      if (isEdit && vehicleId != null) 'customerId': vehicleId,
      'vehicleNumber': vehicleNumber.text,
      'vehicleType': vehicleType ?? '',
      'fuelType': fuelType ?? '',
      'tankCapacity': tankCapacity.text
    };
  }
}
