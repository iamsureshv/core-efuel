import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class AddCreditCustomerScreen extends ConsumerStatefulWidget {
  const AddCreditCustomerScreen(
      {super.key, required this.isEdit, this.customerDate});
  final bool isEdit;
  final ProfileData? customerDate;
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
  final _dueAmountController = TextEditingController();

  final _creditLimitController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _interestRateController = TextEditingController();
  String? selectedRepaymentType;
  bool _isLoading = false;

  File? aadharImage;
  File? bankPassbookImage;

  String? identityFile;
  String? chequeFile;
  int customerID = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit) {
      final profileData = widget.customerDate;
      if (profileData != null) {
        customerID = profileData.customerId ?? 0;
        _customerNameController.text = profileData.name ?? "";
        _companyNameController.text = profileData.companyName ?? "";
        _phoneNumberController.text = profileData.phoneNumber ?? "";
        _dueAmountController.text = profileData.dueAmount?.toString() ?? "";
        _creditLimitController.text = profileData.creditLimit?.toString() ?? "";
        _startDateController.text = profileData.creditTerms?.startDate ?? "";
        _endDateController.text = profileData.creditTerms?.endDate ?? "";
        selectedRepaymentType = profileData.creditTerms?.repaymentTerms ?? "";
        _interestRateController.text =
            profileData.creditTerms?.interestRate.toString() ?? "";
        _addressController.text = profileData.address ?? "";

        identityFile = profileData.identityProof ?? "";
        if (identityFile != null && identityFile!.isNotEmpty) {
          // _base64ToFile(
          //         identityFile!, profileData.identityProof ?? "identity.png")
          //     .then((file) {
          //   setState(() {
          //     aadharImage = file;
          //   });
          // });
        }

        chequeFile = profileData.bankCheque ?? "";
        if (chequeFile != null && chequeFile!.isNotEmpty) {
          // _base64ToFile(
          //         chequeFile!, profileData.identityProof ?? "blank_cheque.png")
          //     .then((file) {
          //   setState(() {
          //     bankPassbookImage = file;
          //   });
          // });
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            vehicleList.clear();
            if (profileData.vehicle != null &&
                profileData.vehicle!.isNotEmpty) {
              for (var vehicle in profileData.vehicle!) {
                vehicleList.add(VehicleList(
                  vehicleId: vehicle.vehicleId,
                  vehicleNumber:
                      TextEditingController(text: vehicle.vehicleNumber),
                  tankCapacity: TextEditingController(
                      text: vehicle.tankCapacity?.toString() ?? ""),
                  fuelType: vehicle.fuelType,
                  vehicleType: vehicle.vehicleType,
                ));
              }
            } else {
              vehicleList.add(VehicleList());
            }
          });
        });
      }
    }
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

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

  bool _hasAnyFieldFilled() {
    bool customerFilled = _customerNameController.text.trim().isNotEmpty;
    bool companyFilled = _companyNameController.text.trim().isNotEmpty;
    bool phoneFilled = _phoneNumberController.text.trim().isNotEmpty;
    bool addressFilled = _addressController.text.trim().isNotEmpty;
    bool dueAmountFilled = _dueAmountController.text.trim().isNotEmpty;
    bool creditLimitFilled = _creditLimitController.text.trim().isNotEmpty;
    bool startDateFilled = _startDateController.text.trim().isNotEmpty;
    bool endDateFilled = _endDateController.text.trim().isNotEmpty;
    bool interestRateFilled = _interestRateController.text.trim().isNotEmpty;

    bool repaymentTypeFilled = selectedRepaymentType != null &&
        selectedRepaymentType!.trim().isNotEmpty;
    bool aadharSelected = aadharImage != null;
    bool passbookSelected = bankPassbookImage != null;
    bool identitySelected =
        identityFile != null && identityFile!.trim().isNotEmpty;
    bool chequeSelected = chequeFile != null && chequeFile!.trim().isNotEmpty;

    bool vehicleFilled = vehicleList.any((v) =>
        v.vehicleNumber.text.trim().isNotEmpty ||
        v.tankCapacity.text.trim().isNotEmpty ||
        (v.fuelType != null && v.fuelType!.trim().isNotEmpty) ||
        (v.vehicleType != null && v.vehicleType!.trim().isNotEmpty));

    return customerFilled ||
        companyFilled ||
        phoneFilled ||
        addressFilled ||
        dueAmountFilled ||
        creditLimitFilled ||
        startDateFilled ||
        endDateFilled ||
        interestRateFilled ||
        repaymentTypeFilled ||
        aadharSelected ||
        passbookSelected ||
        identitySelected ||
        chequeSelected ||
        vehicleFilled;
  }

  String? productType;
  String? productName;
  String? productCategory;

  Future<void> pickImage(String imageType) async {
    final picker = ImagePicker();
    Utils.takePicture(
      context,
      picker,
      showDocument: imageType != "Profile" ? true : false,
      (cropped) {
        final File imageFile = File(cropped.path);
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
      },
      onDocumentPicked: (docFile) async {
        final File imageFile = File(docFile.path);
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(addCreditCustomerFormProvider);

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () async {
            if (!widget.isEdit && _hasAnyFieldFilled()) {
              await Utils.showCustomDialogueBox(
                context: context,
                title: StringsUtil.UNDO_HEADER,
                message: StringsUtil.UNDO_MESSAGE,
                onConfirm: () => NavUtil.onBackPressed(context),
              );
            } else {
              NavUtil.onBackPressed(context);
            }
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Update Credit Customer" : "Add Credit Customer",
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
                          isLastField: false,
                        ),
                        const SizedBox(height: 8),
                        CommonTextFieldWidget(
                          header: "Company Name",
                          placeholder: "Enter Name",
                          errorText: null,
                          controller: _companyNameController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updateCompanyName(value),
                          },
                          isNumberEnable: false,
                          isLastField: false,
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
                          isNumberEnable: true,
                          isLastField: false,
                          maxLength: 10,
                        ),
                        const SizedBox(height: 8),
                        CommonTextFieldWidget(
                          header: "Due Amount*",
                          placeholder: "Enter Amount",
                          errorText: formState.dueAmountError,
                          controller: _dueAmountController,
                          onChanged: (value) => {
                            ref
                                .read(addCreditCustomerFormProvider.notifier)
                                .updateDueAmount(value),
                          },
                          isNumberEnable: true,
                          isLastField: true,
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
                          isLastField: false,
                          maxLines: 5,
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
                      imageFile: (aadharImage==null  || aadharImage!.path.isEmpty)? File(identityFile??"") :aadharImage,
                    ),
                  ),
                  _sectionCard(
                    title: 'Blank Cheque',
                    child: _uploadCard(
                      title: 'Blank Cheque',
                      icon: ImageAndSvgUtils.BLANK_CHECK_SVG,
                      text:
                          'Upload a clear image of the blank cheque for verification.',
                      imageFile: (bankPassbookImage == null || bankPassbookImage!.path.isEmpty)?File(chequeFile??""):bankPassbookImage,
                    ),
                  ),
                  _sectionCard(
                    title: 'Vehicle Information',
                    trailing: IconButton(
                      icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                      onPressed: () {
                        setState(() {
                          vehicleList.add(VehicleList());
                        });
                      },
                    ),
                    child: Column(
                      children: [
                        Column(
                          children: List.generate(vehicleList.length, (i) {
                            return Stack(
                              children: [
                                Column(
                                  children: [
                                    if (vehicleList.length > 1 && i != 0)
                                      SizedBox(
                                          height: Constant.CONTAINER_SIZE_20),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDropdownCard(
                                            context,
                                            title: "Vehicle Type",
                                            items: ListUtil.vehicleTypeList,
                                            selectedValue:
                                                vehicleList[i].vehicleType ??
                                                    "Please Select",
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
                                            header: "Vehicle Number",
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
                                            isLastField: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: buildDropdownField(
                                            context,
                                            label: "Fuel Type",
                                            selectedValue:
                                                vehicleList[i].fuelType ??
                                                    "Please Select",
                                            selecedType: "fuel_type",
                                            errorText: formState
                                                        .fuelTypeErrors.length >
                                                    i
                                                ? formState.fuelTypeErrors[i]
                                                : null,
                                            onSelected: (value) {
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
                                            header: "Tank Capacity ( in Litre)",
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
                                            isNumberEnable: true,
                                            isLastField: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    if (i != vehicleList.length - 1)
                                      const DividerWidget(),
                                  ],
                                ),
                                if (vehicleList.length > 1 && i != 0)
                                  Positioned(
                                    top: -10,
                                    right: -10,
                                    child: IconButton(
                                      onPressed: () => removeNozzleInput(i),
                                      icon: SvgPicture.asset(
                                          ImageAndSvgUtils.CLOSE_SVG,
                                          color: Constant.BLACK_PRIMARY),
                                    ),
                                  ),
                              ],
                            );
                          }),
                        ),
                      ],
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
                      isLastField: false,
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
                                  _selectDate("Start Date*");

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
                                  _selectDate("End Date*");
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
                                title: "Repayment Terms*",
                                items: ListUtil.repaymentTermsList,
                                selectedValue:
                                    selectedRepaymentType ?? "Please Select",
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
                                header: "Interest Rate",
                                placeholder: "Enter Number",
                                errorText: formState.interestRateError,
                                controller: _interestRateController,
                                onChanged: (value) => {
                                  ref
                                      .read(addCreditCustomerFormProvider
                                          .notifier)
                                      .updateInterestRate(value)
                                },
                                isNumberEnable: true,
                                isLastField: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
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
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_15,
                vertical: Constant.SIZE_05),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final formNotifier =
                      ref.read(addCreditCustomerFormProvider.notifier);

                  // final vehicleNumberController = vehicleList
                  //     .map((input) => input.vehicleNumber)
                  //     .toList();

                  // final vehicleType = vehicleList
                  //     .map((input) => input.vehicleType)
                  //     .toList();

                  // final tankCapacityController = vehicleList
                  //     .map((input) => input.tankCapacity)
                  //     .toList();
                  // final fuelTypes =
                  //     vehicleList.map((input) => input.fuelType).toList();

                  final isFormValid = formNotifier.validateForm(
                    customerNameNumber: _customerNameController.text,
                    // companyName: _companyNameController.text,
                    phoneNumber: _phoneNumberController.text,
                    address: _addressController.text,
                    dueAmount: _dueAmountController.text,
                    creditLimitAmount: _creditLimitController.text,
                    startDate: _startDateController.text,
                    endDate: _endDateController.text,
                    repaymentType: selectedRepaymentType ?? "",
                    // vehicleType: vehicleType,
                    // vehicleControllers: vehicleNumberController,
                    // tankCapacityControllers: tankCapacityController,
                    // fuelTypes: fuelTypes,
                  );

                  if (!isFormValid) {
                    Utils.showToasts("Please fill all fields properly", context,
                        ToastGravity.CENTER);
                    return;
                  }

                  Utils.showCustomDialogueBox(
                    context: context,
                    title: widget.isEdit
                        ? "Confirm Update?"
                        : "Confirm Submission?",
                    message: widget.isEdit
                        ? "Changes have been made to the input fields. Would you like to update the information?"
                        : "Do you want to onboard this customer? Make sure all fields are filled accurately before proceeding",
                    onConfirm: () async {
                      if (mounted) {
                        setState(() {
                          _isLoading = true;
                        });
                      }

                      // try {
                      //   final params = {
                      //     'jsonKeyName': "customerDetail",
                      //     'jsonData': getCustomerJsonData(),
                      //     'jsonKeyName2': "vehicles",
                      //     'jsonData2': getVehicleJsonData(),
                      //     'filekeyname1': "identityProofFile",
                      //     'image1': bankPassbookImage,
                      //     'filekeyname2': "blankChequeFile",
                      //     'image2': bankPassbookImage,
                      //     'url': widget.isEdit
                      //         ? NetworkUrl.editCreditCustomerUrl
                      //         : "${NetworkUrl.addCreditCustomerUrl}?userId=$loginUserId",
                      //   };

                      //   final SuccessErrorMessageModel response;
                      //   if (widget.isEdit) {
                      //     response = await ref.read(
                      //         updateCreditCustomerProvider(params).future);
                      //   } else {
                      //     response = await ref
                      //         .read(addCreditCustomerProvider(params).future);
                      //   }

                      //   final message =
                      //       response.message ?? 'Something went wrong';
                      //   final statusCode = response.statusCode ?? 500;

                      //   if (!mounted) return;

                      //   setState(() => _isLoading = false);

                      //   if (statusCode == 200) {
                      //     ref.invalidate(getCreditCustomerListProvider);
                      //     await Utils.showSuccessDialogueBox(
                      //       // ignore: use_build_context_synchronously
                      //       context: context,
                      //       title: ImageAndSvgUtils.SUCESS,
                      //       message: message,
                      //       buttonLabel: "credit",
                      //     );
                      //     // ignore: use_build_context_synchronously
                      //     NavUtil.onBackPressed(context);
                      //     NavUtil.navigateToPushScreen(
                      //         // ignore: use_build_context_synchronously
                      //         context,
                      //         const AdminCreditListScreen());
                      //   } else {
                      //     setState(() => _isLoading = false);
                      //     Utils.showToasts(
                      //       message,
                      //       // ignore: use_build_context_synchronously
                      //       context,
                      //       ToastGravity.CENTER,
                      //     );
                      //   }
                      // } catch (e) {
                      //   if (mounted) {
                      //     setState(() {
                      //       _isLoading = false;
                      //     });
                      //   }
                      // }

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
                          'url': widget.isEdit
                              ? NetworkUrl.editCreditCustomerUrl
                              : "${NetworkUrl.addCreditCustomerUrl}?userId=$loginUserId",
                        };

                        final SuccessErrorMessageModel response;
                        if (widget.isEdit) {
                          response = await ref.read(
                              updateCreditCustomerProvider(params).future);
                        } else {
                          response = await ref
                              .read(addCreditCustomerProvider(params).future);
                        }

                        final message =
                            response.message ?? 'Something went wrong';
                        final statusCode = response.statusCode ?? 500;

                        if (!mounted) return;
                        setState(() => _isLoading = false);

                        if (statusCode == 200) {
                          ref.invalidate(getCreditCustomerListProvider);
                          await Utils.showSuccessDialogueBox(
                            // ignore: use_build_context_synchronously
                            context: context,
                            title: ImageAndSvgUtils.SUCESS,
                            message: message,
                            buttonLabel: "credit",
                          );
                          // ignore: use_build_context_synchronously
                          NavUtil.onBackPressed(context);
                          NavUtil.navigateToPushScreen(
                            // ignore: use_build_context_synchronously
                            context,
                            const AdminCreditListScreen(),
                          );
                        } else {
                          // 🚨 Always show error toast
                          Utils.showToasts(
                            message.isNotEmpty
                                ? message
                                : "Something went wrong",
                            // ignore: use_build_context_synchronously
                            context,
                            ToastGravity.CENTER,
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isLoading = false);
                          Utils.showToasts(
                            "Unexpected error: $e",
                            // ignore: use_build_context_synchronously
                            context,
                            ToastGravity.CENTER,
                          );
                        }
                      }
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  minimumSize:
                      Size(double.infinity, Constant.CONTAINER_SIZE_50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                  ),
                ),
                child: Text(widget.isEdit ? "Update " : 'Submit',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16)),
              ),
            )),
      ),
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    DateTime minDate = DateTime(now.year, now.month - 1, now.day);
    DateTime maxDate = DateTime(now.year + 10, now.month, now.day);

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: minDate,
      maxTime: maxDate,
      showTitleActions: true,
      onConfirm: (date) {
        Utils.printLog('Selected Date: $date');
        Utils.printLog('Selected Label: $label');

        String formattedDate = DateFormat('yyyy-MM-dd').format(date);
        DateFormat formatter = DateFormat('yyyy-MM-dd');

        setState(() {
          if (label == "Start Date*") {
            _startDateController.text = formattedDate;

            // Validate against end date
            if (_endDateController.text.isNotEmpty) {
              DateTime endDate = formatter.parse(_endDateController.text);
              if (date.isAfter(endDate)) {
                Utils.showToasts("Start Date cannot be after End Date", context,
                    ToastGravity.CENTER);
                _startDateController.clear();
              } else if (endDate.difference(date).inDays < 1) {
                Utils.showToasts(
                    "End Date should be at least 1 day after Start Date",
                    context,
                    ToastGravity.CENTER);
                _startDateController.clear();
              }
            }
          } else {
            _endDateController.text = formattedDate;

            // Validate against start date
            if (_startDateController.text.isNotEmpty) {
              DateTime startDate = formatter.parse(_startDateController.text);
              if (date.isBefore(startDate)) {
                Utils.showToasts("End Date cannot be before Start Date",
                    context, ToastGravity.CENTER);
                _endDateController.clear();
              } else if (date.difference(startDate).inDays < 1) {
                Utils.showToasts(
                    "End Date should be at least 1 day after Start Date",
                    context,
                    ToastGravity.CENTER);
                _endDateController.clear();
              }
            }
          }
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
      decoration: AppStyles.cardContainerDecoration(context),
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
    required String selectedValue,
    String? errorText,
    required Function(String) onItemSelected,
    String? selecedType,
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
          onTap: () => {
            if (title == "Fuel Type*")
              {
                Utils.showAnimatedBottomDialog(
                  context: context,
                  header: "",
                  child: CommonDropdownBottomSheet(
                      title: title,
                      selectedType: selecedType ?? "Please Select",
                      initialSelectedValue: selectedValue,
                      onSelected: onItemSelected),
                ),
              }
            else
              {
                showSelectionBottomSheet(
                  context: context,
                  title: title,
                  items: items,
                  selectedFilter: selectedValue != null,
                  selectedValue: selectedValue,
                  onItemSelected: onItemSelected,
                ),
              }
          },
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
                color: Constant.WHITE_PRIMARY,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      errorText != null ? Colors.red : Constant.BLACK_SECONDARY,
                  width: errorText != null ? 1 : 0.3,
                )),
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
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required String? errorText,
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
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "",
              child: CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                initialSelectedValue: selectedValue,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              border: Border.all(
                color:
                    errorText != null ? Colors.red : Constant.BLACK_SECONDARY,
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
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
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
    final isPdf =
        imageFile != null && imageFile.path.toLowerCase().endsWith('.pdf');

    return Column(
      children: [
    (imageFile==null || imageFile!.path.isEmpty) ?Container(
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
        ): GestureDetector(
           onTap: () {
                          if (imageFile != null) {
                            NavUtil.navigateToPushScreen(
                              context,
                              ImagePreviewPage(imageUrls: [imageFile!.path]),
                            );
                          }
                        },
          child: Container(
            decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(10),
                          ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal:   8.0   ) ,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  imageFile != null
                      ? Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only( left:8.0),
                          child: Text(
                                            imageFile.path.split("/").last,
                                            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                                                Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
                                                softWrap: true,
                                          ),
                        ),
                      )
                      : SvgPicture.asset(icon, height: 60, width: 60),
                  const SizedBox(width: 12),
                  Utils.buildPopupMenu(
                    context: context,
                    onRemove: () {
                      if(title=="Identity Proof"){
    setState(() {
      identityFile = null;
      aadharImage=null;
       ref.invalidate(selectedImageProvider);

    });
                      }else{
                        setState(() {
      chequeFile = null;
      bankPassbookImage=null;
       ref.invalidate(selectedImageProvider);

    });
                      }
                  
                     
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
    
        
      ],
    );
  }

  Map<String, dynamic> getCustomerJsonData() {
    Utils.printLog("Adding Customer Details");

    final data = {
      if (widget.isEdit) 'id': customerID,
      "petrolPumpId": petrolPumpId,
      "name": _customerNameController.text,
      "companyName": _companyNameController.text,
      "phoneNumber": _phoneNumberController.text,
      "address": _addressController.text,
      "creditLimitAmount": double.tryParse(_creditLimitController.text),
      "repaymentTerms": selectedRepaymentType,
      "interestRate": _interestRateController.text,
      "creditStartDate": _startDateController.text,
      "creditEndDate": _endDateController.text,
      "dueAmount": double.tryParse(_dueAmountController.text),
      "vehicles": getVehicleJsonData(),
    };
    return data;
  }

  List<Map<String, dynamic>> getVehicleJsonData() {
    Utils.printLog("Adding Vehicle Details");
    List<Map<String, dynamic>> vehicleData = vehicleList
        .map(
            (input) => input.toMap(isEdit: widget.isEdit, pumpId: petrolPumpId))
        .toList();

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
  int? petrolPumpId;

  VehicleList(
      {TextEditingController? vehicleNumber,
      TextEditingController? tankCapacity,
      this.fuelType,
      this.vehicleType,
      this.vehicleId,
      this.petrolPumpId})
      : vehicleNumber = vehicleNumber ?? TextEditingController(),
        tankCapacity = tankCapacity ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false, required int pumpId}) {
    return {
      if (isEdit && vehicleId != null) 'id': vehicleId,
      'vehicleNumber': vehicleNumber.text,
      if (!isEdit) "petrolPumpId": pumpId,
      'vehicleType': vehicleType ?? '',
      'fuelType': fuelType ?? '',
      'tankCapacity': double.tryParse(tankCapacity.text),
    };
  }
}
//989
