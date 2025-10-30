import 'package:efuelsoft/common/app_imports.dart';

class NotificationSettingsBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String notificationType;

  const NotificationSettingsBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    required this.notificationType,
  });

  @override
  ConsumerState<NotificationSettingsBottomSheet> createState() =>
      _NotificationSettingsBottomSheetState();
}

class _NotificationSettingsBottomSheetState
    extends ConsumerState<NotificationSettingsBottomSheet> {
  bool _isLoading = false;
  final Map<String, bool> toggleStates = {};

  String _selectedOption = 'Every Day';

  final List<String> _notificationOptions = [
    'Every Day',
    'Once in 3 days',
    'Once in 7 days',
  ];

  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    _selectedOption = widget.notificationType.isNotEmpty
        ? widget.notificationType
        : _notificationOptions.first;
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
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(context),
                SizedBox(height: Constant.SIZE_08),
                _buildSubHeader(context),
                SizedBox(height: Constant.SIZE_08),
                ..._notificationOptions.map((option) {
                  return Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _selectedOption = option;
                          });
                        },
                        child: Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: Constant.SIZE_08),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                option,
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_18,
                                ),
                              ),
                              Radio<String>(
                                  value: option,
                                  groupValue: _selectedOption,
                                  onChanged: (value) async {
                                    setState(() {
                                      _selectedOption = value!;
                                    });

                                    final networkConnected = await ref
                                        .read(networkProvider.notifier)
                                        .isNetworkAvailable();

                                    if (!networkConnected) {
                                      Utils.printLog(
                                          StringsUtil.NO_CONNECTION_TEXT);
                                      Utils.showToasts(
                                        StringsUtil.NO_CONNECTION_TEXT,
                                        // ignore: use_build_context_synchronously
                                        context,
                                        ToastGravity.CENTER,
                                      );
                                      return;
                                    }

                                    setState(() {
                                      _isLoading = true;
                                    });
                                    final updateParams = {
                                      'url':
                                          "${NetworkUrl.updateNotificationSettingsUrl}?petrolPumpId=$petrolPumpId&notificationType=$value",
                                    };

                                    Utils.printLog(
                                        "Sending request: $updateParams");

                                    try {
                                      final responseData = await ref.read(
                                          updateTransactionProvider(
                                                  updateParams)
                                              .future);

                                      final message = responseData
                                                  .message?.isNotEmpty ==
                                              true
                                          ? responseData.message
                                          : responseData.error ??
                                              StringsUtil.SOMETHING_WENT_WRONG;

                                      ref.invalidate(getProfileDetailsProvider);

                                      Utils.showToasts(
                                        message!,
                                        // ignore: use_build_context_synchronously
                                        context,
                                        ToastGravity.CENTER,
                                      );

                                      setState(() {
                                        _isLoading = false;
                                      });

                                      // ignore: use_build_context_synchronously
                                      NavUtil.onBackPressed(context);
                                    } catch (e) {
                                      Utils.printLog("API error: $e");
                                      Utils.showToasts(
                                        "Failed to update transaction",
                                        // ignore: use_build_context_synchronously
                                        context,
                                        ToastGravity.CENTER,
                                      );
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }
                                  },
                                  activeColor: Constant.GREEN_PRIMARY),
                            ],
                          ),
                        ),
                      ),
                      if (option != _notificationOptions.last)
                        const DividerWidget()
                    ],
                  );
                }).toList(),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
          if (_isLoading)
            const Positioned.fill(child: Center(child: ColorLoader3())),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildSubHeader(BuildContext context) {
    return Text(
      "Density Register",
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_500,
        Constant.CONTAINER_SIZE_18,
      ),
    );
  }
}
