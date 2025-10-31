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
  bool _isLoading = false;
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
                top: Constant.SIZE_10,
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
                              Utils.printLog("Edit the Audit calling");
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
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: () async {
                              setState(() => _isLoading = true);

                              String baseUrl =
                                  "efuel/audit/downloadAuditFile?auditId=${data.auditData?.id}";

                              try {
                                final params = {"url": baseUrl};
                                final Uint8List fileBytes = await ref.read(
                                    downloadPurchaseListProvider(params)
                                        .future);

                                if (fileBytes != null) {
                                  await Utils.downloadPdf(
                                      context, fileBytes, "AuditReport");
                                } else {
                                  Utils.showToasts("No data received", context,
                                      ToastGravity.CENTER);
                                }
                              } catch (e) {
                                setState(() => _isLoading = false);
                                Utils.showToasts(
                                    e.toString(),
                                    // ignore: use_build_context_synchronously
                                    context,
                                    ToastGravity.CENTER);
                              }
                            },
                            icon: SvgPicture.asset(
                              ImageAndSvgUtils.DOWNLOAD_IOS,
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
                        decoration: AppStyles.cardContainerDecoration(context),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {},
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: Constant.SIZE_10,
                                        right: Constant.SIZE_10),
                                    child: SizedBox(
                                        height: double.infinity,
                                        width: double.infinity,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              Constant.SIZE_10),
                                          child: (data.auditData
                                                      ?.auditDocName !=
                                                  null)
                                              ? GestureDetector(
                                                  onTap: () => NavUtil
                                                      .navigateToPushScreen(
                                                    context,
                                                    ImagePreviewPage(
                                                        imageUrls: [
                                                          data.auditData
                                                              ?.auditDocName
                                                        ]),
                                                  ),
                                                  child: Container(
                                                    decoration: AppStyles
                                                        .cardContainerDecoration(
                                                            context),
                                                    child:
                                                        _buildImageOrPdfViewer(
                                                            context,
                                                            data.auditData!
                                                                .auditDocName!),
                                                  ),
                                                )
                                              : Image.asset(
                                                  ImageAndSvgUtils.NO_IMAGE_JPG,
                                                  fit: BoxFit.cover,
                                                ),
                                        )),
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
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16)),
                          SizedBox(height: Constant.SIZE_10),
                          Text(data.auditData?.auditRemark ?? "",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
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
            child: const Center(child: ColorLoader3()),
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
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
                color: Constant.transparent,
                child: const Center(child: ColorLoader3())),
          ),
      ],
    );
  }

  Widget _buildImageOrPdfViewer(BuildContext context, String fileName) {
    String fileUrl = "${NetworkUrl.BASE_URL}efuel/auth/pictures/$fileName";
    try {
      final uri = Uri.parse(fileUrl);
      final isPdf = uri.path.toLowerCase().endsWith(".pdf");
      Utils.printLog("ispdf is ? :$isPdf");

      if (isPdf) {
        Utils.printLog('came to if block');
        return SfPdfViewer.network(fileUrl);
      } else {
        return Image.network(
          fileUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Text(
                "Failed to load image",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            );
          },
        );
      }
    } catch (e) {
      return Center(
        child: Text(
          "Invalid file URL",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      );
    }
  }
}
