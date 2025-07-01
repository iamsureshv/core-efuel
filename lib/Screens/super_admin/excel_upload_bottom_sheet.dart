import 'package:efuelsoft/Screens/super_admin/preview_uploaded_details.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:file_picker/file_picker.dart';

class ExcelUploadBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const ExcelUploadBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<ExcelUploadBottomSheet> createState() =>
      _ExcelUploadBottomSheetState();
}

class _ExcelUploadBottomSheetState
    extends ConsumerState<ExcelUploadBottomSheet> {
  File? excelFile;
  bool _isLoading = false;

  Future<void> _pickExcelFile() async {
    setState(() => _isLoading = true);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xls', 'xlsx'],
    );

    if (result != null && result.files.single.path != null) {
      final pickedFile = File(result.files.single.path!);
      setState(() {
        excelFile = pickedFile;
        _isLoading = false;
      });
      ref.read(selectedImageProvider.notifier).setImage(pickedFile);
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
        Utils.showToasts("No file selected", context, ToastGravity.BOTTOM);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildUploadContent(),
        if (_isLoading)
          SizedBox(
              height: Constant.CONTAINER_SIZE_310,
              child: Center(child: ColorLoader3())),
      ],
    );
  }

  Widget _buildUploadContent() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          Constant.CONTAINER_SIZE_16,
          Constant.CONTAINER_SIZE_10,
          Constant.CONTAINER_SIZE_16,
          Constant.SIZE_00),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHandleBar(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildHeader(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            excelFile != null ? _buildFilePreview() : _buildDottedUpload(),
            SizedBox(height: Constant.CONTAINER_SIZE_30),
            _buildActionButtons(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
          ],
        ),
      ),
    );
  }

  Widget _buildHandleBar() => Center(
        child: Container(
          width: Constant.CONTAINER_SIZE_40,
          height: Constant.SIZE_04,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(Constant.SIZE_02),
          ),
        ),
      );

  Widget _buildHeader() => Text(
        widget.header,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      );

  Widget _buildFilePreview() => Container(
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
        ),
        child: Row(
          children: [
            const Icon(Icons.image, color: Colors.black54),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
              child: Text(
                excelFile!.path.split('/').last,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            Utils.buildPopupMenu(
              context: context,
              onRemove: () {
                setState(() => excelFile = null);
                ref.invalidate(selectedImageProvider);
              },
            ),
          ],
        ),
      );

  Widget _buildDottedUpload() => DottedBoxCaptureButton(
        onPressed: _pickExcelFile,
        title: 'Please upload the Excel',
        buttonText: 'Upload Excel',
      );

  Widget _buildActionButtons() => Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () => NavUtil.onBackPressed(context),
              child: Text('Cancel',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  )),
            ),
          ),
          SizedBox(width: Constant.CONTAINER_SIZE_10),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff06883E),
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                ),
              ),
              onPressed: excelFile != null
                  ? () {
                      NavUtil.navigateToPushScreen(
                          context, PreviewUploadedDetails(file: excelFile));
                    }
                  : null,
              child: Text('Continue',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  )),
            ),
          ),
        ],
      );
}

// class ExcelUploadBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;

//   const ExcelUploadBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//   });

//   @override
//   ConsumerState<ExcelUploadBottomSheet> createState() =>
//       _ExcelUploadBottomSheetState();
// }

// class _ExcelUploadBottomSheetState
//     extends ConsumerState<ExcelUploadBottomSheet> {
//   final TextEditingController volumeController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();

//   File? receiptImage;
//   String? receiptImageFile;
//   int expanceId = 0;
//   bool isModift = true;
//   final ImagePicker picker = ImagePicker();
//   bool _isLoading = false;

//   Future<void> pickExcelFile() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['xls', 'xlsx'],
//     );

//     if (result != null && result.files.single.path != null) {
//       final excelFile = File(result.files.single.path!);

//       setState(() {
//         isModift = false;
//         receiptImage = excelFile;
//       });

//       ref.read(selectedImageProvider.notifier).setImage(excelFile);
//     } else {
//       // User canceled the picker
//       Utils.showToasts("No file selected", context, ToastGravity.BOTTOM);
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(
//             left: 16,
//             right: 16,
//             top: 10,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[400],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   widget.header,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w600,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 receiptImage != null
//                     ? GestureDetector(
//                         onTap: () async {},
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Constant.WHITE_SECONDARY,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.image, color: Colors.black54),
//                               const SizedBox(width: 10),
//                               if (receiptImage != null)
//                                 Expanded(
//                                   child: Text(
//                                     receiptImage!.path.split('/').last,
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_400,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                                 ),
//                               Utils.buildPopupMenu(
//                                 context: context,
//                                 onRemove: () {
//                                   setState(() {
//                                     receiptImage = null;
//                                   });
//                                   ref.invalidate(selectedImageProvider);
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       )
//                     : DottedBoxCaptureButton(
//                         onPressed: pickExcelFile,
//                         title: 'Please upload the Excel',
//                         buttonText: 'Upload Excel',
//                       ),
//                 const SizedBox(height: 32),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         height: 48,
//                         child: OutlinedButton(
//                           style: AppStyles.outlineButtonStyle(),
//                           onPressed: () {
//                             NavUtil.onBackPressed(context);
//                           },
//                           child: Text(
//                             'Cancel',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.GREEN_PRIMARY,
//                               FontWeight.w500,
//                               Constant.CONTAINER_SIZE_16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(
//                       width: 10,
//                     ),
//                     Expanded(
//                       child: SizedBox(
//                         height: 48,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xff06883E),
//                             foregroundColor: Constant.WHITE_PRIMARY,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.CONTAINER_SIZE_10),
//                             ),
//                             padding: EdgeInsets.symmetric(
//                               vertical: Constant.CONTAINER_SIZE_12,
//                             ),
//                           ),
//                           onPressed: () {
//                             NavUtil.navigateToPushScreen(context,
//                                 PreviewUploadedDetails(file: receiptImage));
//                           },
//                           child: Text(
//                             'Continue',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.WHITE_PRIMARY,
//                               FontWeight.w500,
//                               Constant.CONTAINER_SIZE_16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           SizedBox(
//             height: 320,
//             child: Center(
//               child: ColorLoader3(),
//             ),
//           )
//       ],
//     );
//   }
// }
