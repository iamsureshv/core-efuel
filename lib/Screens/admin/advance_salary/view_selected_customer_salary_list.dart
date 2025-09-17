import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/approved_advance_salary.dart';

class ViewSelectedUserSalaryScreen extends ConsumerWidget {
  const ViewSelectedUserSalaryScreen({super.key, required this.employee});
  final EmployeeList employee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Advance Salary Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => NavUtil.onBackPressed(context),
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _fetchLoginUserDetails(employee),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: ColorLoader3());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    snapshot.error.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                );
              }

              final details = snapshot.data!;
              final params = jsonEncode({
                "userId": details["userId"],
                "petrolPumpId": details["petrolPumpId"],
                "partUrl": NetworkUrl.approvedAdvanceSalaryUrl,
              });

              final salaryDataAsync =
                  ref.watch(getApprovedAdvanceSalaryListProvider(params));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details["customerName"],
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_24,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    details["customerRole"],
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_18,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Expanded(
                    child: salaryDataAsync.when(
                      data: (salarydata) {
                        final data = salarydata.advanceSalaryList ??
                            <ApprovedAdvanceSalaryList>[];

                        if (data.isEmpty) {
                          return Center(
                            child: Text(
                              "No Data Available",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: EdgeInsets.only(top: Constant.SIZE_08),
                          itemCount: data.length,
                          itemBuilder: (context, index) {
                            final item = data[index];
                            return _SalaryCard(item: item);
                          },
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (err, _) => Center(
                        child: Text(
                          err.toString(),
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchLoginUserDetails(EmployeeList emp) async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    return {
      "userId": emp.id ?? 0,
      "customerName": emp.fullName ?? "",
      "customerRole": emp.designation ?? "",
      "petrolPumpId": pumpId,
    };
  }
}

class _SalaryCard extends StatelessWidget {
  const _SalaryCard({required this.item});
  final ApprovedAdvanceSalaryList item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Utils.showAnimatedBottomDialog(
          context: context,
          header: "",
          child: ViewPendingAdvanceSalaryBottomSheet(
            data: _convertToAdvanceSalaryList(item),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: Constant.SIZE_10),
        padding: EdgeInsets.all(Constant.SIZE_10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.purpose ?? "-",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  if (item.requestedDate != null)
                    Text(
                      Utils.toSlashDateFormat(item.requestedDate!),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  if (item.status != null)
                    Text(
                      item.status!,
                      style: AppStyles.customTextStyle(
                        context,
                        Utils.handleStatusColor(item.status ?? ""),
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                ],
              ),
            ),
            if (item.requestedAmount != null)
              Row(
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.RUPEE_SVG,
                    color: item.status == "Rejected"
                        ? Constant.RED_PRIMARY
                        : Constant.GREEN_PRIMARY,
                    width: Constant.CONTAINER_SIZE_16,
                    height: Constant.CONTAINER_SIZE_16,
                  ),
                  SizedBox(width: Constant.SIZE_04),
                  Text(
                    item.requestedAmount.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      item.status == "Rejected"
                          ? Constant.RED_PRIMARY
                          : Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ],
              ),
            SizedBox(width: Constant.CONTAINER_SIZE_20),
            SvgPicture.asset(
              ImageAndSvgUtils.ARROW_FORWARD_IOS,
              height: Constant.CONTAINER_SIZE_16,
              color: Constant.BLACK_SECONDARY,
            ),
          ],
        ),
      ),
    );
  } 
  static AdvanceSalaryList _convertToAdvanceSalaryList(
      ApprovedAdvanceSalaryList approved) {
    return AdvanceSalaryList(
      purpose: approved.purpose,
      requestedDate: approved.requestedDate,
      requestedAmount: approved.requestedAmount,
      approvedAmount: approved.approvedAmount,
      status: approved.status,
    );
  }
}





// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/approved_advance_salary.dart';

// class ViewSelecteUserSalaryScreen extends ConsumerStatefulWidget {
//   const ViewSelecteUserSalaryScreen({super.key, required this.employess});
//   final EmployeeList employess;

//   @override
//   ConsumerState<ViewSelecteUserSalaryScreen> createState() =>
//       _ViewSelecteUserSalaryScreenState();
// }

// class _ViewSelecteUserSalaryScreenState
//     extends ConsumerState<ViewSelecteUserSalaryScreen> {
//   bool isLoading = true;
//   bool hasMoreData = true;
//   final ScrollController _scrollController = ScrollController();
//   bool _isInitialized = false;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         NavUtil.onBackPressed(context);
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           surfaceTintColor: Constant.transparent,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             "Advance Salary",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios),
//             onPressed: () async {
//               NavUtil.onBackPressed(context);
//             },
//           ),
//         ),
//         body: Container(
//           color: Constant.WHITE_SECONDARY,
//           child: Padding(
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
//             child: Column(
//               children: [
//                 Expanded(
//                   child: _buildAdvanceSalaryList(),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   handleColors(String status) {
//     switch (status) {
//       case "Ongoing":
//         return Constant.BLACK_PRIMARY;
//       case "Present" || "Approved":
//         return const Color(0xFF268F5D);
//       case "Pending":
//         return const Color(0xFFFFC107);
//       case "Approve":
//         return const Color(0xFF268F5D);
//       case "Leave":
//         return const Color(0xFFF44336);
//       case "Rejected":
//         return const Color(0xFFF44336);
//       case "Requested For Leave":
//         return const Color(0xFFFFC107);
//       default:
//         return Constant.BLACK_PRIMARY;
//     }
//   }

//   int petrolPumpId = 0;
//   int userId = 0;
//   String customerName = "";
//   String customerRole = "";

//   fetchLoginUserDetails() async {
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     final empDetails = widget.employess;

//     setState(() {
//       userId = empDetails.id ?? 0;
//       customerName = empDetails.fullName ?? "";
//       customerRole = empDetails.designation ?? "";

//       petrolPumpId = pumpId;
//       _isInitialized = true;
//     });
//   }

//   Widget _buildAdvanceSalaryList() {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }

//     var params = jsonEncode({
//       "userId": userId,
//       "petrolPumpId": petrolPumpId,
//       "partUrl": NetworkUrl.approvedAdvanceSalaryUrl
//     });

//     final salaryDataAsync =
//         ref.watch(getApprovedAdvanceSalaryListProvider(params));

//     return Column(
//       mainAxisAlignment: MainAxisAlignment.start,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           customerName,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w600,
//             Constant.CONTAINER_SIZE_24,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         Text(
//           customerRole,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_18,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         Expanded(
//           child: salaryDataAsync.when(
//             data: (salarydata) {
//               final List<ApprovedAdvanceSalaryList> data =
//                   salarydata.advanceSalaryList ?? [];

//               if (data.isEmpty) {
//                 return Center(
//                   child: Text(
//                     "No Data Available",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_600,
//                       Constant.CONTAINER_SIZE_20,
//                     ),
//                   ),
//                 );
//               }

//               return ListView.builder(
//                 itemCount: data.length,
//                 padding: EdgeInsets.only(top: Constant.SIZE_08),
//                 itemBuilder: (context, index) {
//                   final item = data[index];

//                   return GestureDetector(
//                     onTap: () {
//                       final converted = convertToAdvanceSalaryList(item);

//                       Utils.showAnimatedBottomDialog(
//                         context: context,
//                         header: "",
//                         child: ViewPendingAdvanceSalaryBottomSheet(
//                             data: converted),
//                       );
//                     },
//                     child: Container(
//                       margin: EdgeInsets.only(bottom: Constant.SIZE_10),
//                       padding: EdgeInsets.all(Constant.SIZE_10),
//                       decoration:
//                           AppStyles.listCardContainerDecoration(context),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   item.purpose ?? '-',
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     Constant.FONT_WEIGHT_500,
//                                     Constant.CONTAINER_SIZE_18,
//                                   ),
//                                 ),
//                                 if (item.requestedDate != null)
//                                   Text(
//                                     Utils.toSlashDateFormat(
//                                         item.requestedDate ?? ""),
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_SECONDARY,
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                                 if (item.status != null)
//                                   Text(
//                                     item.status!,
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       handleColors(item.status!),
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                           if (item.requestedAmount != null)
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               children: [
//                                 SvgPicture.asset(
//                                   ImageAndSvgUtils.RUPEE_SVG,
//                                   color: item.status == "Rejected"
//                                       ? Constant.RED_PRIMARY
//                                       : Constant.GREEN_PRIMARY,
//                                   width: Constant.CONTAINER_SIZE_16,
//                                   height: Constant.CONTAINER_SIZE_16,
//                                 ),
//                                 SizedBox(width: Constant.SIZE_04),
//                                 Text(
//                                   item.requestedAmount.toString(),
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     item.status == "Rejected"
//                                         ? Constant.RED_PRIMARY
//                                         : Constant.GREEN_PRIMARY,
//                                     Constant.FONT_WEIGHT_500,
//                                     Constant.CONTAINER_SIZE_18,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           SizedBox(width: Constant.CONTAINER_SIZE_20),
//                           SvgPicture.asset(
//                             ImageAndSvgUtils.ARROW_FORWARD_IOS,
//                             height: Constant.CONTAINER_SIZE_16,
//                             color: Constant.BLACK_SECONDARY,
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               );
//             },
//             loading: () => Center(child: ColorLoader3()),
//             error: (err, stack) => Center(
//               child: Text(
//                 "$err",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_600,
//                   Constant.CONTAINER_SIZE_20,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   AdvanceSalaryList convertToAdvanceSalaryList(
//       ApprovedAdvanceSalaryList approved) {
//     return AdvanceSalaryList(
//       purpose: approved.purpose,
//       requestedDate: approved.requestedDate,
//       requestedAmount: approved.requestedAmount,
//       approvedAmount: approved.approvedAmount,
//       status: approved.status,
//      );
//   }
// }
// // 