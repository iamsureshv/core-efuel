import 'package:efuelsoft/Screens/admin/audit_reports/add_audit_report_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final String date;

  const ViewAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.date,
  });

  @override
  ConsumerState<ViewAuditReportBottomSheet> createState() =>
      _ViewAuditReportBottomSheetState();
}

class _ViewAuditReportBottomSheetState
    extends ConsumerState<ViewAuditReportBottomSheet> {
  bool _showImage = true;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'date': widget.date,
      'petrolPumpId': petrolPumpId,
      'auditReportType': widget.header,
      'partUrl': NetworkUrl.viewAuditReportUrl
    });
    final auditDetails = ref.watch(viewAuditReportDetailsProvider(params));
    return Stack(
      children: [
        auditDetails.when(
          data: (data) {
            return Padding(
              padding: EdgeInsets.only(
                left: Constant.CONTAINER_SIZE_16,
                right: Constant.CONTAINER_SIZE_16,
                top: Constant.CONTAINER_SIZE_10,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DragIndicatorWidget(),
                    SizedBox(height: Constant.CONTAINER_SIZE_16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            data.auditData?.date ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: () {
                              NavUtil.onBackPressed(context);
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                barrierColor: Colors.black54,
                                builder: (context) => FuelInputDialog(
                                  fuelType: '',
                                  child: AddAuditReportBottomSheet(
                                      header: widget.header,
                                      isEdit: true,
                                      data: data.auditData),
                                ),
                              );
                            },
                            icon: SvgPicture.asset(
                              ImageAndSvgUtils.EDIT_SVG,
                              color: Constant.GREEN_PRIMARY,
                              width: Constant.CONTAINER_SIZE_20,
                              height: Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        )
                      ],
                    ),
                    if (_showImage)
                      Container(
                        width: double.infinity,
                        height: Constant.CONATAINER_SIZE_400,
                        color: Constant.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {},
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: Constant.CONTAINER_SIZE_10,
                                        right: Constant.CONTAINER_SIZE_10),
                                    child: SizedBox(
                                      height: double.infinity,
                                      width: double.infinity,
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              Constant.SIZE_10),
                                          child: (data.auditData?.base64Image !=
                                                  null)
                                              ? Image.memory(
                                                  base64Decode(data.auditData
                                                          ?.base64Image ??
                                                      ""),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                      color: Colors.grey[200],
                                                      child: Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          color: Colors.grey,
                                                          size: Constant
                                                              .CONTAINER_SIZE_50,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                )
                                              : Image.asset(
                                                  ImageAndSvgUtils.NO_IMAGE_JPG,
                                                  fit: BoxFit.cover,
                                                )),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Remarks",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF000000),
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16)),
                          SizedBox(height: Constant.CONTAINER_SIZE_10),
                          Text(data.auditData?.auditRemark ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF666666),
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14)),
                        ],
                      ),
                    SizedBox(height: Constant.CONTAINER_SIZE_30),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: Constant.CONTAINER_SIZE_48,
                              child: ElevatedButton(
                                style: AppStyles.alertBoxButtonStyle(),
                                onPressed: () {
                                  setState(() {
                                    _showImage = !_showImage;
                                  });
                                },
                                child: Text(
                                  _showImage ? 'View Remarks' : 'View Image',
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.WHITE_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ]),
                    SizedBox(height: Constant.CONTAINER_SIZE_20),
                  ],
                ),
              ),
            );
          },
          loading: () => SizedBox(
            height: Constant.CONTAINER_SIZE_220,
            child: Center(child: ColorLoader3()),
          ),
          error: (error, stack) => Center(
            child: Text(
              "$error",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        )
      ],
    );
  }
}
