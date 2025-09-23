import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employees_list.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_notifier.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
import 'package:efuelsoft/utility/base_image_api.dart';
import 'package:efuelsoft/widgets/dropdown_widget_container.dart';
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
  final _emailIdController = TextEditingController();

  String? _selectedDesignation;
  String? _selectedBloodGroup;
  String? productType;
  bool _isLoading = false;
  File? profileImage;
  File? aadharImage;
  File? editaadharImage;
  File? panImage;
  File? editpanImage;
  File? bankPassbookImage;
  File? editbankPassbookImage;
  File? policeVerificationImage;
  String? baseprofileImage;
  String? baseaadharImage;
  String? basepanImage;
  String? basebankPassbookImage;
  String? basepoliceVerificationImage;


  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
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

        _initFiles(employee, empDoc);

        _aadharController.text = empDoc.aadharResponse?.aadharNo ?? "";
        _panController.text = empDoc.panResponse?.panNo ?? "";

        Utils.printLog(" empDoc.panResponse   ::${empDoc.panResponse?.docName }");
        Utils.printLog(" empDoc.aadharResponse   ::${empDoc.aadharResponse?.docName }");
        Utils.printLog(" empDoc.aadharResponse   ::${empDoc.bankPassbookResponse?.docName }");
      }
    }
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userType = "";

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userType = roles;
    });
  }

  void _initFiles(EmployeeList employee, EmployeeDocList empDoc) async {
    if (employee.profilePicture?.isNotEmpty == true) {
      baseprofileImage =
          BaseApiImage.baseImageUrl(employee.profilePicture ?? "");
      profileImage = File(employee.profilePicture ?? "");
    }
    if (empDoc.aadharResponse?.docName?.isNotEmpty == true) {
      baseaadharImage =
          BaseApiImage.baseImageUrl(empDoc.aadharResponse!.docName ?? "");
      aadharImage = File(empDoc.aadharResponse!.docName ?? "");
    }
    if (empDoc.panResponse?.docName?.isNotEmpty == true) {
      basepanImage =
          BaseApiImage.baseImageUrl(empDoc.panResponse!.docName ?? "");

      panImage = File(empDoc.panResponse!.docName ?? "");
    }
    if (empDoc.bankPassbookResponse?.docName?.isNotEmpty == true) {
      basebankPassbookImage =
          BaseApiImage.baseImageUrl(empDoc.bankPassbookResponse!.docName ?? "");
      bankPassbookImage = File(empDoc.bankPassbookResponse!.docName ?? "");
    }
    if (empDoc.policeVerificationResponse?.docName?.isNotEmpty == true) {
      basepoliceVerificationImage = BaseApiImage.baseImageUrl(
          empDoc.policeVerificationResponse!.docName ?? "");
      policeVerificationImage =
          File(empDoc.policeVerificationResponse!.docName ?? "");
    }

    setState(() {});
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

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
            case 'Profile':
              profileImage = imageFile;
              break;
            case 'aadhar':
              aadharImage = imageFile;
              break;
            case 'pan':
              panImage = imageFile;
              break;
            case 'Bank Pass Book*':
              bankPassbookImage = imageFile;
              break;
            case 'Police Verification':
              policeVerificationImage = imageFile;
              break;
          }
        });
      },
      onDocumentPicked: (docFile) async {
        final File imageFile = File(docFile.path);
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
            case 'Bank Pass Book*':
              bankPassbookImage = imageFile;
              break;
            case 'Police Verification':
              policeVerificationImage = imageFile;
              break;
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(addEmployeeProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.GREEN_PRIMARY,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          widget.isEdit ? "Update Employee" : "Add Employees",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Stack(
          children: [
            Container(
              color: Constant.WHITE_SECONDARY,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: Constant.CONTAINER_SIZE_160,
                    decoration: BoxDecoration(
                      color: Constant.GREEN_PRIMARY,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(Constant.CONTAINER_SIZE_30),
                        bottomRight:
                            Radius.circular(Constant.CONTAINER_SIZE_30),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                          child: (profileImage != null &&
                                  profileImage!.existsSync())
                              ? Image.file(
                                  profileImage!,
                                  fit: BoxFit.cover,
                                  height: Constant.CONTAINER_SIZE_75,
                                  width: Constant.CONTAINER_SIZE_75,
                                )
                              : (baseprofileImage != null &&
                                      baseprofileImage!.isNotEmpty)
                                  ? Image.network(
                                      baseprofileImage!,
                                      fit: BoxFit.cover,
                                      height: Constant.CONTAINER_SIZE_75,
                                      width: Constant.CONTAINER_SIZE_75,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return _fallbackContainer();
                                      },
                                    )
                                  : _fallbackContainer(),
                        ),
                        SizedBox(height: Constant.SIZE_08),
                        ElevatedButton(
                          onPressed: () => pickImage("Profile"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.WHITE_SECONDARY,
                            foregroundColor: Constant.GREEN_SECONDARY,
                            minimumSize: Size(Constant.CONTAINER_SIZE_48,
                                Constant.CONTAINER_SIZE_36),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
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
                  SizedBox(height: Constant.SIZE_08),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: Constant.SIZE_08),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: Constant.CONTAINER_SIZE_16),
                            child: _sectionCard(
                              title: 'Employee Details',
                              child: Column(
                                children: [
                                  DropdownCardWidget(
                                    title: "Designation*",
                                    items: userType == "ADMIN"
                                        ? ListUtil.designationAdminList
                                        : ListUtil.designationManagerList,
                                    selectedValue: _selectedDesignation,
                                    errorText: formState.designationError,
                                    onItemSelected: (value) {
                                      ref
                                          .read(addEmployeeProvider)
                                          .setDesignation(value);
                                      setState(() {
                                        _selectedDesignation = value;
                                      });
                                    },
                                  ),
                                  SizedBox(height: Constant.CONTAINER_SIZE_12),
                                  CommonTextFieldWidget(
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
                                  SizedBox(height: Constant.CONTAINER_SIZE_12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Email ID",
                                          placeholder: StringsUtil.ENTER_TEXT,
                                          errorText: formState.emailError,
                                          controller: _emailIdController,
                                          onChanged: (value) => {
                                            ref
                                                .watch(addEmployeeProvider)
                                                .setEmail(value)
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: Constant.CONTAINER_SIZE_12),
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
                                          maxLength: 10,
                                        ),
                                      ),
                                      SizedBox(
                                          width: Constant.CONTAINER_SIZE_12),
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Secondary Contact",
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
                                          maxLength: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: Constant.CONTAINER_SIZE_12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DropdownCardWidget(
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
                                      SizedBox(
                                          width: Constant.CONTAINER_SIZE_12),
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
                            padding: EdgeInsets.symmetric(
                                horizontal: Constant.CONTAINER_SIZE_16),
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
                                  file: aadharImage,
                                ),
                                _buildUploadSection(
                                    title: "PAN Card",
                                    hint:
                                        "Upload the employee's PAN card for verification",
                                    controller: _panController,
                                    formState: formState,
                                    type: "pan",
                                    onUploadTap: () => pickImage("pan"),
                                    file: panImage),
                                _sectionCard(
                                  title: 'Bank Pass Book*',
                                  child: _uploadCard(
                                      title: 'Bank Pass Book*',
                                      icon: ImageAndSvgUtils.PASS_BOOK_SVG,
                                      text:
                                          'Upload the bank passbook to verify the account details.',
                                      file: bankPassbookImage,
                                      selectedImage: basebankPassbookImage),
                                ),
                                _sectionCard(
                                  title: 'Police Verification',
                                  child: _uploadCard(
                                      title: 'Police Verification',
                                      icon: ImageAndSvgUtils
                                          .POLICE_VERIFICATION_SVG,
                                      text:
                                          'Upload the police verification certificate',
                                      file: policeVerificationImage,
                                      selectedImage:
                                          basepoliceVerificationImage),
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
              FocusScope.of(context).requestFocus(FocusNode());
              bool validation = ref.read(addEmployeeProvider).validateEmployee(
                  context,
                  _selectedDesignation ?? "",
                  _nameController.text,
                  _phoneController.text,
                  _secondaryContactController.text,
                  _selectedBloodGroup ?? "",
                  _dateController.text,
                  _aadharController.text,
                  _emailIdController.text);

              if (validation) {
                if (aadharImage == null) {
                  Utils.showToasts(
                      "Please upload a valid Aadhaar card document.",
                      context,
                      ToastGravity.CENTER);
                  return;
                }

                if (bankPassbookImage == null) {
                  Utils.showToasts("Please upload a valid Passbook document.",
                      context, ToastGravity.CENTER);
                  return;
                }
                Utils.showCustomDialogueBox(
<<<<<<< Updated upstream
                    context: context,
                    title: widget.isEdit
                        ? "Confirm Update?"
                        : StringsUtil.CONFIRM_SUBMISSION,
                    message: widget.isEdit
                        ? "Changes have been made to the input fields. Would you like to update the information?"
                        : "Do you want to add this employee? Make sure all fields are filled accurately before proceeding",
                    onConfirm: () async {
                      setState(() {
                        _isLoading = true;
                      });
                      try {
                        final params = {
                          'employeeKey': "employeedetails",
                          'jsonEmployeeData': addEmployeeJsonData(),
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
                          Utils.printLog("api call add employee in screen");
                          responseData = await ref
                              .read(addEmployeeDetailsProvider(params).future);
                        }

                        final message =
                            responseData.message ?? 'Something went wrong';
                        final statusCode = responseData.statusCode ?? 500;

                        Utils.showToasts(
                          message,
                          // ignore: use_build_context_synchronously
                          context,
                          ToastGravity.CENTER,
                        );

                        setState(() => _isLoading = false);

                        if (statusCode == 200) {
                          ref.invalidate(getEmployeeListProvider);
                          NavUtil.navigateToPushScreen(
                            // ignore: use_build_context_synchronously
                            context,
                            const EmployeesScreen(),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
=======
                  context: context,
                  title: widget.isEdit
                      ? "Confirm Update?"
                      : StringsUtil.CONFIRM_SUBMISSION,
                  message: widget.isEdit
                      ? "Changes have been made to the input fields. Would you like to update the information?"
                      : "Do you want to add this employee? Make sure all fields are filled accurately before proceeding",
                  onConfirm: () async {
                    setState(() {
                      _isLoading = true;
>>>>>>> Stashed changes
                    });

                    try {
                      final params = {
                        'employeeKey': "employeedetails",
                        'jsonEmployeeData': addEmployeeJsonData(),
                        'profileImageKey': 'profileImage',
                        'selectedProfileImage': widget.isEdit
                            ? Utils.getValidFile(profileImage)
                            : profileImage,
                        'panImageKey': 'panImage',
                        'selectedPanImage': widget.isEdit
                            ? Utils.getValidFile(panImage)
                            : panImage,
                        'aadharImageKey': 'aadharImage',
                        'selectedAadharImage': widget.isEdit
                            ? Utils.getValidFile(aadharImage)
                            : aadharImage,
                        'bankPassbookImageKey': 'bankPassbookImage',
                        'selectedPassBookImage': widget.isEdit
                            ? Utils.getValidFile(bankPassbookImage)
                            : bankPassbookImage,
                        'policeVerificationImageKey': 'policeVerificationImage',
                        'selectedVerifiactionImage': widget.isEdit
                            ? Utils.getValidFile(policeVerificationImage)
                            : policeVerificationImage,
                        'url': widget.isEdit
                            ? NetworkUrl.updateEmployeeUrl
                            : NetworkUrl.addEmployeeUrl,
                      };

                      final SuccessErrorMessageModel responseData = widget
                              .isEdit
                          ? await ref.read(
                              updateEmployeeDetailsProvider(params).future)
                          : await ref
                              .read(addEmployeeDetailsProvider(params).future);

                      final message =
                          responseData.message ?? 'Something went wrong';
                      final statusCode = responseData.statusCode ?? 500;

                      Utils.showToasts(message, context, ToastGravity.CENTER);

                      setState(() => _isLoading = false);

                      if (statusCode == 200) {
                        ref.invalidate(getEmployeeListProvider);
                        NavUtil.navigateToPushScreen(
                            context, const EmployeesScreen());
                      }
                    } catch (e, st) {
                      Utils.printLog("onConfirm failed: $e\n$st");
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });
                      }
                    }
                  },
                );
              } else {
                Utils.showToasts("Please fill all mandatory fields", context,
                    ToastGravity.CENTER);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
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

  Widget _fallbackContainer() {
    return Container(
      height: Constant.CONTAINER_SIZE_75,
      width: Constant.CONTAINER_SIZE_75,
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
    );
  }

  Widget _buildUploadSection({
    required String title,
    required String hint,
    required TextEditingController controller,
    required AddEmployeeState formState,
    required String type,
    required VoidCallback onUploadTap,
    File? file,
  }) {
    final isPan = type == 'pan';
    final isPdf = file != null && file.path.toLowerCase().endsWith('.pdf');

    return Container(
      margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: Constant.CONTAINER_SIZE_16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (file != null) {
                      NavUtil.navigateToPushScreen(
                        context,
                        ImagePreviewPage(imageUrls: [file]),
                      );
                    }
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Constant.SIZE_08),
                    child: SizedBox(
                      height: Constant.CONTAINER_SIZE_50,
                      width: Constant.CONTAINER_SIZE_50,
                      child: (file != null && file.existsSync())
                          ? isPdf
                              ? const Icon(Icons.picture_as_pdf,
                                  size: 36, color: Colors.red)
                              : Image.file(
                                  file,
                                  fit: BoxFit.cover,
                                  height: Constant.CONTAINER_SIZE_75,
                                  width: Constant.CONTAINER_SIZE_75,
                                )
                          : (type == "aadhar" &&
                                  baseaadharImage != null &&
                                  baseaadharImage!.isNotEmpty)
                              ? Image.network(
                                  baseaadharImage!,
                                  fit: BoxFit.cover,
                                  height: Constant.CONTAINER_SIZE_75,
                                  width: Constant.CONTAINER_SIZE_75,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _fallbackContainer();
                                  },
                                )
                              : (type == "pan" &&
                                      basepanImage != null &&
                                      basepanImage!.isNotEmpty)
                                  ? Image.network(
                                      basepanImage!,
                                      fit: BoxFit.cover,
                                      height: Constant.CONTAINER_SIZE_75,
                                      width: Constant.CONTAINER_SIZE_75,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return _fallbackContainer();
                                      },
                                    )
                                  : _fallbackContainer(),
                    ),
                  ),
                ),
                SizedBox(width: Constant.CONTAINER_SIZE_10),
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
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            CommonTextFieldWidget(
              header: isPan ? "$title Number" : "$title Number*",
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
              maxLength: isPan ? 10 : 12,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            SizedBox(
              height: Constant.CONTAINER_SIZE_36,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onUploadTap,
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.UPLOAD_SVG,
                  color: Constant.GREEN_PRIMARY,
                  height: Constant.CONTAINER_SIZE_15,
                  width: Constant.CONTAINER_SIZE_15,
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
                  side: const BorderSide(color: Constant.GREEN_PRIMARY),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                  ),
                ),
              ),
            ),
          ],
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
      decoration: AppStyles.cardContainerDecoration(context),
      margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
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
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _uploadCard(
      {required String title,
      required String icon,
      required String text,
      File? file,
      String? selectedImage}) {
    final isPdf = file != null && file.path.toLowerCase().endsWith('.pdf');

    return Column(
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () {
                if (file != null) {
                  NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(imageUrls: [file]),
                  );
                }
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Constant.SIZE_08),
                child: SizedBox(
                  height: Constant.CONTAINER_SIZE_50,
                  width: Constant.CONTAINER_SIZE_50,
                  child: (file != null && file.existsSync())
                      ? isPdf
                          ? const Icon(Icons.picture_as_pdf,
                              size: 36, color: Colors.red)
                          : Image.file(
                              file,
                              fit: BoxFit.cover,
                              height: Constant.CONTAINER_SIZE_75,
                              width: Constant.CONTAINER_SIZE_75,
                            )
                      : (selectedImage != null && selectedImage.isNotEmpty)
                          ? Image.network(
                              selectedImage,
                              fit: BoxFit.cover,
                              height: Constant.CONTAINER_SIZE_75,
                              width: Constant.CONTAINER_SIZE_75,
                              errorBuilder: (context, error, stackTrace) {
                                return _fallbackContainer();
                              },
                            )
                          : _fallbackContainer(),
                ),
              ),
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
              child: Text(
                text,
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
        SizedBox(height: Constant.CONTAINER_SIZE_12),
        SizedBox(
          height: Constant.CONTAINER_SIZE_36,
          child: OutlinedButton.icon(
            onPressed: () => pickImage(title),
            icon: SvgPicture.asset(
              ImageAndSvgUtils.UPLOAD_SVG,
              color: Constant.GREEN_PRIMARY,
              height: Constant.CONTAINER_SIZE_15,
              width: Constant.CONTAINER_SIZE_15,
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
              side: const BorderSide(color: Constant.GREEN_PRIMARY),
              minimumSize: Size.fromHeight(Constant.CONTAINER_SIZE_48),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    DateTime minDate = now.subtract(const Duration(days: 365));
    DateTime maxDate = now.add(const Duration(days: 365));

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

        String formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          _dateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> addEmployeeJsonData() {
    return {
      if (!widget.isEdit) "adminId": loginUserId,
      if (widget.isEdit) "employeeId": employeeId,
      "petrolPumpId": petrolPumpId,
      "fullName": _nameController.text,
      "phone": _phoneController.text,
      "secondaryPhone": _secondaryContactController.text,
      "emailId":
          _emailIdController.text.isNotEmpty ? _emailIdController.text : null,
      "bloodGroup": _selectedBloodGroup,
      "dateOfJoin": _dateController.text,
      "designation": _selectedDesignation,
<<<<<<< Updated upstream
      "profileBase64": "$profileImage",
      "panCardInput": {
        "panNo": _panController.text,
        "panBase64": "$panImage",
      },
      "aadharInput": {
        "addharNo": _aadharController.text,
        "addharBase64": "$aadharImage",
      },
      "bankPassbookInput": {
        "bankPassbookBase64": "$bankPassbookImage",
      },
      "policeVerificationInput": {
        "policeVerificationBase64": policeVerificationImage,
=======
      "profileBase64": null,
      "panCardInput": {
        "panNo": _panController.text,
        "panBase64": null,
      },
      "aadharInput": {
        "addharNo": _aadharController.text,
        "addharBase64": null,
      },
      "bankPassbookInput": {
        "bankPassbookBase64": null,
      },
      "policeVerificationInput": {
        "policeVerificationBase64": null,
>>>>>>> Stashed changes
      }
    };
  }
}
