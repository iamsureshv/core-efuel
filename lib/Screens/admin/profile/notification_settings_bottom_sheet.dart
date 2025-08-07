import 'dart:convert';

import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class NotificationSettingsBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const NotificationSettingsBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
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

  
  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHandle(),
                const SizedBox(height: 16),
                _buildHeader(context),
                const SizedBox(height: 8),
                _buildSubHeader(context),
                const SizedBox(height: 8),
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
                          padding: const EdgeInsets.symmetric(
                              vertical: 8), // Less vertical space
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                option,
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  FontWeight.w500,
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

                                      final message =
                                          responseData.message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error ??
                                                  "Something went wrong";

                                      // ref.invalidate(
                                      //     getAllDgFuelAndExpenseProvider);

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
                                      // NavUtil.onBackPressed(context);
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
                        Divider(height: 1, color: Colors.grey.shade300),
                    ],
                  );
                }).toList(),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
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
        FontWeight.w500,
        Constant.CONTAINER_SIZE_18,
      ),
    );
  }
}
