import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/view_cso_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CSOReportsList extends ConsumerStatefulWidget {
  const CSOReportsList({super.key});
  @override
  ConsumerState<CSOReportsList> createState() => _CSOReportsListState();
}

class _CSOReportsListState extends ConsumerState<CSOReportsList> {
  int? petrolPumpId;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.csoReportsUrl,
    });

    final csoReports = ref.watch(getCSOReportsProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.navigateToWithReplacement(
              context, const DashboardScreen()),
        ),
        title: "CSO Reports",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: csoReports.when(
        loading: () => Center(child: ColorLoader3()),
        error: (error, _) => _buildErrorText(context, error),
        data: (data) => _buildReportList(context, data),
      ),
    );
  }

  Widget _buildReportList(
      BuildContext context, List<CSOReportsListModel> data) {
    if (data.isEmpty) {
      return _buildMessageText(context, "No Data Found");
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final month = data[index];
        return _buildMonthCard(context, month);
      },
    );
  }

  Widget _buildMonthCard(BuildContext context, CSOReportsListModel month) {
    final serialNo = month.serialNos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: GestureDetector(
        onTap: () => _handleMonthTap(context, month.month ?? "", serialNo),
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context),
          child: ListTile(
            title: Text(
              month.month ?? "",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ),
        ),
      ),
    );
  }

  void _handleMonthTap(
      BuildContext context, String month, SerialNos? serialNos) {
    if (serialNos == null ||
        (serialNos.firstHalf == null && serialNos.secondHalf == null)) {
      // No report exists for this month, navigate to add screen
      NavUtil.navigateToPushScreen(
        context,
        CSOReportTabScreen(
          isEdit: false,
          selectedMonth: month,
        ),
      );
    } else {
      // Determine which tab to use
      late ViewReportPeriod selectedTab;
      late String serialNo;

      if (serialNos.firstHalf != null) {
        selectedTab = ViewReportPeriod.firstHalf;
        serialNo = serialNos.firstHalf!;
      } else if (serialNos.secondHalf != null) {
        selectedTab = ViewReportPeriod.secondHalf;
        serialNo = serialNos.secondHalf!;
      } else {
        return;
      }

      ref.invalidate(viewCSOReportsProvider);
      NavUtil.navigateToPushScreen(
        context,
        ViewCsoReportScreen(
          isEdit: true,
          serialNo: serialNo,
          selectedMonth: month,
          selectedTab: selectedTab,
        ),
      );
    }
  }

  // void _handleMonthTap(BuildContext context, String month, String serialNo) {
  //   Utils.printLog("Selected Serial No: $serialNo");
  //   if (serialNo == "0") {
  //     NavUtil.navigateToPushScreen(
  //       context,
  //       CSOReportTabScreen(
  //         isEdit: false,
  //         selectedMonth: month,
  //       ),
  //     );
  //   } else {
  //     ref.invalidate(viewCSOReportsProvider);
  //     NavUtil.navigateToPushScreen(
  //       context,
  //       ViewCsoReportScreen(
  //         isEdit: false,
  //         serialNo: serialNo,
  //         selectedMonth: month,
  //       ),
  //     );
  //   }
  // }

  Widget _buildMessageText(BuildContext context, String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildErrorText(BuildContext context, Object error) {
    Utils.printLog("CSO Report Error: $error");
    return _buildMessageText(context, "Error loading data");
  }
}



// import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
// import 'package:efuelsoft/Screens/admin/cso_reports/view_cso_reports.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// class CSOReoprtsList extends ConsumerStatefulWidget {
//   const CSOReoprtsList({super.key});

//   CSOReoprtsListState createState() => CSOReoprtsListState();
// }

// class CSOReoprtsListState extends ConsumerState<CSOReoprtsList> {
//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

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
//     var params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.csoReportsUrl,
//     });

//     final nonFuelSaleDetails = ref.watch(getCSOReportsProvider(params));

//     return Scaffold(
//       appBar: CustomAppBar(
//         leading: IconButton(
//           onPressed: () {
//             NavUtil.navigateToWithReplacement(context, DashboardScreen());
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         title: "CSO Reports",
//         backgroundColor: Constant.WHITE_SECONDARY,
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: Column(
//           children: [
//             Expanded(
//               child: nonFuelSaleDetails.when(
//                 data: (data) {
//                   debugPrint("fuelCreditDetails data: $data");

//                   if (data == null) {
//                     return Center(
//                       child: Text(
//                         "No Data Found",
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_18),
//                       ),
//                     );
//                   }

//                   return ListView.builder(
//                     itemCount: data.length,
//                     padding: EdgeInsets.only(
//                         top: Constant.SIZE_08, left: 5, right: 5),
//                     itemBuilder: (context, monthIndex) {
//                       final month = data[monthIndex];
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.symmetric(
//                                 vertical: 4.0, horizontal: Constant.SIZE_08),
//                             child: GestureDetector(
//                               onTap: () {
//                                 final serialNo = (month.serialNos == null ||
//                                         month.serialNos!.isEmpty)
//                                     ? "0"
//                                     : month.serialNos!.first;

//                                 Utils.printLog(serialNo);

//                                 if (serialNo == "0") {
//                                   NavUtil.navigateToPushScreen(
//                                     context,
//                                     CSOReportTabScreen(
//                                         isEdit: false,
//                                         selectedMonth: month.month ?? ""
//                                         // isSelected: StockTab.firstHalf,
//                                         ),
//                                   );
//                                 } else {
//                                   ref.invalidate(viewCSOReportsProvider);

//                                   NavUtil.navigateToPushScreen(
//                                     context,
//                                     ViewCsoReportScreen(
//                                         isEdit: false,
//                                         serialNo: serialNo,
//                                         selectedMonth: month.month ?? ""),
//                                   );
//                                 }
//                               },
//                               child: Container(
//                                 decoration:
//                                     AppStyles.listCardContainerDecoration(
//                                         context),
//                                 child: ListTile(
//                                   title: Text(
//                                     month.month ?? "",
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_16,
//                                     ),
//                                   ),
//                                   trailing: SvgPicture.asset(
//                                       ImageAndSvgUtils.ARROW_FORWARD_IOS),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   );
//                 },
//                 loading: () => Center(child: ColorLoader3()),
//                 error: (error, stackTrace) => Center(
//                   child: Text(
//                     "Error loading data",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
