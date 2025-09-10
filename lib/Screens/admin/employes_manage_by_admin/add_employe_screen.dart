import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employees_list.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_notifier.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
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
  File? panImage;
  File? bankPassbookImage;
  File? policeVerificationImage;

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

        // _emailIdController.text =
        _selectedBloodGroup = employee.bloodGroup ?? "";
        _selectedDesignation = employee.designation ?? "";

        // Convert base64 to File asynchronously
        _initFiles(employee, empDoc);

        _aadharController.text = empDoc.aadharResponse?.aadharNo ?? "";
        _panController.text = empDoc.panResponse?.panNo ?? "";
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

    setState(() {});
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
            case 'Bank Pass Book':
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
            case 'Bank Pass Book':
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
        centerTitle: true,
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
                          child: (profileImage != null)
                              ? Image.file(
                                  profileImage!,
                                  fit: BoxFit.cover,
                                  height: Constant.CONTAINER_SIZE_75,
                                  width: Constant.CONTAINER_SIZE_75,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: Constant.CONTAINER_SIZE_75,
                                      width: Constant.CONTAINER_SIZE_75,
                                      decoration: AppStyles
                                          .listCardHeaderContainerDecoration(
                                              context),
                                    );
                                  },
                                )
                              : Container(
                                  height: Constant.CONTAINER_SIZE_75,
                                  width: Constant.CONTAINER_SIZE_75,
                                  decoration: AppStyles
                                      .listCardHeaderContainerDecoration(
                                          context),
                                ),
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
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdownCard(
                                          context,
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
                                      ),
                                      SizedBox(
                                          width: Constant.CONTAINER_SIZE_12),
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
                                  title: 'Bank Pass Book',
                                  child: _uploadCard(
                                    title: 'Bank Pass Book',
                                    icon: ImageAndSvgUtils.PASS_BOOK_SVG,
                                    text:
                                        'Upload the bank passbook to verify the account details.',
                                    file: bankPassbookImage,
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
                                    file: policeVerificationImage,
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
                    });
                Utils.printLog("Success");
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

  Widget _buildUploadSection({
    required String title,
    required String hint,
    required TextEditingController controller,
    required AddEmployeeState formState,
    required String type,
    required VoidCallback onUploadTap,
    File? file, // <-- Accepts any file (image or PDF)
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
                      child: file == null
                          ? SvgPicture.asset(
                              ImageAndSvgUtils.IDENTITY_PROOF_SVG,
                              height: Constant.CONTAINER_SIZE_100,
                              width: Constant.CONTAINER_SIZE_100,
                            )
                          : isPdf
                              ? const Icon(Icons.picture_as_pdf,
                                  size: 36, color: Colors.red)
                              : Image.file(file, fit: BoxFit.cover),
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
        SizedBox(height: Constant.SIZE_05),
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
            height: Constant.CONTAINER_SIZE_48,
            padding:
                EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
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
                  height: Constant.CONTAINER_SIZE_14,
                  width: Constant.CONTAINER_SIZE_14,
                  child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                ),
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

  Widget _uploadCard({
    required String title,
    required String icon,
    required String text,
    File? file,
  }) {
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
                  child: file == null
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.IDENTITY_PROOF_SVG,
                          height: Constant.CONTAINER_SIZE_100,
                          width: Constant.CONTAINER_SIZE_100,
                        )
                      : isPdf
                          ? const Icon(Icons.picture_as_pdf,
                              size: 36, color: Colors.red)
                          : Image.file(file, fit: BoxFit.cover),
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
    return base64Str;
  }
}
//944
