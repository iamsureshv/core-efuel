import 'dart:convert';

import 'package:efuelsoft/model/get_credit_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ViewRejectedCreditBottomSheet extends ConsumerStatefulWidget {
  const ViewRejectedCreditBottomSheet({
    super.key,
    required this.shiftList,
  });

  final GetCreditListModel shiftList;
  @override
  _ViewRejectedCreditBottomSheetState createState() =>
      _ViewRejectedCreditBottomSheetState();
}

class _ViewRejectedCreditBottomSheetState
    extends ConsumerState<ViewRejectedCreditBottomSheet> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  String selectedLeaveType = '';
  String? selectedHalfDay;
  DateTime? selectedDate;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    fetchLoginUserDetails();
  }

  int loginUserId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'customerId': widget.shiftList.customerId,
      'creditIds': widget.shiftList.creditIds,
      'partUrl': NetworkUrl.rejectedCreditUrl,
    });

    Utils.printLog("Params : $params");
    final shiftListAsync = ref.watch(viewRejectedCredittProvider(params));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        shiftListAsync.when(
          data: (data) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                color: Colors.white,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text("Remarks",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20)),
                    const SizedBox(height: 10),
                    Text(data.creditRemarks ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16)),
                    SizedBox(height: Constant.CONTAINER_SIZE_10),
                  ],
                ),
              ),
            );
          },
          loading: () => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(height: 330, child: Center(child: ColorLoader3())),
          ),
          error: (err, stack) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(height: 330, child: Center(child: Text("$err"))),
          ),
        ),
        Positioned(
          top: -50,
          right: 12,
          child: GestureDetector(
            onTap: () {
              Utils.printLog("Bottom close button clicked");
              setState(() {
                _fromDateController.clear();
                _toDateController.clear();
                _purposeController.clear();
                selectedLeaveType = '';
              });
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.close,
                size: 24,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> getLeaveJsonData() {
    String modifiedLeaveType = '';
    bool isFullDay = selectedHalfDay == null || selectedHalfDay!.isEmpty;

    if (selectedHalfDay == "First Half" || selectedHalfDay == "Second Half") {
      modifiedLeaveType = 'HALF_DAY';
    } else {
      modifiedLeaveType = 'FULL_DAY';
    }

    final data = {
      "leaveType": modifiedLeaveType,
      "startTime": _fromDateController.text,
      if (isFullDay) "endTime": _toDateController.text,
      "purpose": _purposeController.text,
      "userId": loginUserId,
    };

    return data;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _fromDateController.dispose();
    _toDateController.dispose();
    _purposeController.dispose();
    selectedLeaveType = '';
    super.dispose();
  }
}
