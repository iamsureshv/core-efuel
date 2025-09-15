import 'package:efuelsoft/common/app_imports.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final bool isEdit;

  const PreviewScreen({Key? key, required this.data, required this.isEdit})
      : super(key: key);

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final List<dynamic> csoReportDetails =
        widget.data['csoReportDetails'] ?? [];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Preview",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        height: double.infinity,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: AppStyles.cardContainerDecoration(context),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date & S.No',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildDetailRow(
                              'Date From', widget.data['fromDate'] ?? 'N/A'),
                          const Divider(
                            color: Color(0xFFC6C6C6),
                            thickness: 0.5,
                          ),
                          _buildDetailRow(
                              'Date To', widget.data['toDate'] ?? 'N/A'),
                          const Divider(
                            color: Color(0xFFC6C6C6),
                            thickness: 0.5,
                          ),
                          _buildDetailRow('Serial Number',
                              widget.data['serialNumber'] ?? 'N/A'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "CSO Report Details:",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: csoReportDetails.map((item) {
                        return Container(
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['fuelType'],
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_20),
                              ),
                              SizedBox(height: 10.0,),
                              // _buildDetailRow(
                              //     'Fuel Type', item['fuelType'] ?? 'N/A'),
                             // const DividerWidget(),
                              _buildDetailRow('Opening Stock',
                                  item['openingStock'].toString()),
                              const DividerWidget(),
                              _buildDetailRow(
                                  'Receipt During the \n Period', item['receipt'].toString()),
                              const DividerWidget(),
                              _buildDetailRow(
                                  'Total', item['total'].toString()),
                              const DividerWidget(),
                              _buildDetailRow(
                                  'Sale During the Period', item['saleStock'].toString()),
                              const DividerWidget(),
                              _buildDetailRow(
                                  'Balance', item['balance'].toString()),
                              const DividerWidget(),
                              _buildDetailRow(
                                  'Shortage', item['shortage'].toString()),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )
                ],
              ),
            ),
            if (_isLoading)
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SizedBox(child: Center(child: ColorLoader3())),
              ),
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
            onPressed: () async {
              await Utils.showCustomDialogueBox(
                context: context,
                title: widget.isEdit ? 'Confirm Update' : 'Confirm Submission?',
                message: widget.isEdit
                    ? "Do you want to update this data? Make sure all fields are filled accurately before proceeding"
                    : 'Do you want to submit this data? Make sure all fields are filled accurately before proceeding',
                onConfirm: () async {
                  final networkConnected = await ref
                      .read(networkProvider.notifier)
                      .isNetworkAvailable();

                  if (!networkConnected) {
                    Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                    return;
                  } else {
                    try {
                      final String serialNumber = widget.data['serialNumber'];
                      setState(() {
                        _isLoading = true;
                      });

                      final params = {
                        'jsonData': widget.data,
                        'url': widget.isEdit
                            ? "${NetworkUrl.updateCsoReportsUrl}?serialNo=$serialNumber"
                            : NetworkUrl.createCsoReportsUrl,
                      };
                      Utils.printLog("Json Params $params");

                      final SuccessErrorMessageModel responseData;
                      if (widget.isEdit) {
                        responseData = await ref.read(
                            updateCsoReportRequestProvider(params).future);
                      } else {
                        responseData = await ref.read(
                            createCsoReportRequestProvider(params).future);
                      }

                      if (responseData != null) {
                        String? message =
                            responseData.message?.isNotEmpty == true
                                ? responseData.message
                                : responseData.error;

                        Utils.printLog("Final Message: $message");

                        if (message != null && message.isNotEmpty) {
                          Utils.showToasts(
                              message,
                              // ignore: use_build_context_synchronously
                              context,
                              ToastGravity.CENTER);
                          setState(() {
                            _isLoading = false;
                          });
                          // ref.invalidate(getCreditListProvider);
                          ref.invalidate(getCSOReportsProvider);
                          NavUtil.navigateToWithReplacement(
                              // ignore: use_build_context_synchronously
                              context,
                              const CSOReportsList());
                        } else {
                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        }
                      }
                    } catch (e) {
                      setState(() {
                        _isLoading = false;
                      });
                      Utils.printLog('Error in Deletion button onPressed: $e');
                    }
                  }
                },
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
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

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(
            ":",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
