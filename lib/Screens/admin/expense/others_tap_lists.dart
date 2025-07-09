import 'package:efuelsoft/Screens/admin/expense/view_other_expenses_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class OthersTabListsScreen extends ConsumerStatefulWidget {
  const OthersTabListsScreen({super.key});

  @override
  ConsumerState<OthersTabListsScreen> createState() =>
      _OthersTabListsScreenState();
}

class _OthersTabListsScreenState extends ConsumerState<OthersTabListsScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedStatusProvider);

    final params = jsonEncode({
      'id': loginUserId,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.otherExpensesListUrl,
    });

    final expenseList = ref.watch(getExpansesListProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
        child: expenseList.when(
          data: (list) =>
              _buildExpenseList(context, list, selectedMonth, selectedStatus),
          loading: () => Center(child: ColorLoader3()),
          error: (_, __) => _buildNoDataText(context),
        ),
      ),
    );
  }

  Widget _buildExpenseList(
    BuildContext context,
    List<ExpansesList> data,
    String? selectedMonth,
    String? selectedStatus,
  ) {
    final filteredList = data
        .map((monthData) =>
            _filterAndSortMonthData(monthData, selectedMonth, selectedStatus))
        .where((m) => m.expenseList?.isNotEmpty == true)
        .toList();

    if (filteredList.isEmpty) return _buildNoDataText(context);

    return ListView.builder(
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final monthData = filteredList[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(context, monthData.month),
            ...?monthData.expenseList
                ?.map((expense) => _buildExpenseTile(context, expense)),
            SizedBox(height: Constant.SIZE_08),
          ],
        );
      },
    );
  }

  ExpansesList _filterAndSortMonthData(
    ExpansesList data,
    String? month,
    String? status,
  ) {
    final isMonthMatch = month == null || month.trim().isEmpty
        ? true
        : (data.month?.split("-").first.toLowerCase() == month.toLowerCase());

    final filteredExpenses = (data.expenseList ?? []).where((expense) {
      if (!isMonthMatch) return false;

      if (status == null || status.trim().isEmpty) return true;

      final eStatus = expense.status?.toLowerCase() ?? '';
      final sStatus = status.toLowerCase();

      if (sStatus == "approved" ||
          sStatus == "pending" ||
          sStatus == "approved/pending") {
        return eStatus.contains("approved") ||
            eStatus.contains("pending") ||
            eStatus.contains("approved/pending");
      } else {
        return eStatus == sStatus;
      }
    }).toList()
      ..sort((a, b) {
        final dateA =
            DateFormat("dd-MM-yyyy").parse(a.createdDate ?? "01-01-1970");
        final dateB =
            DateFormat("dd-MM-yyyy").parse(b.createdDate ?? "01-01-1970");
        return dateB.compareTo(dateA);
      });

    return data.copyWith(expenseList: filteredExpenses);
  }

  Widget _buildMonthHeader(BuildContext context, String? month) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
      color: Constant.GREEN_SECONDARY,
      child: Text(
        month ?? "Unknown Month",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildExpenseTile(BuildContext context, ExpenseList expense) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            expense.title ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.amount?.toString() ?? "0.0",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
              Text(
                expense.expenseDate ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ],
          ),
          trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          onTap: () {
            ref.invalidate(viewOtherExpansesListProvider);
            showDialog(
              context: context,
              barrierDismissible: false,
              barrierColor: Colors.black54,
              builder: (context) => FuelInputDialog(
                fuelType: 'Ravi',
                child: ViewOtherExpensesBottomSheet(
                  id: expense.expenseId ?? 0,
                  header: "",
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoDataText(BuildContext context) {
    return Center(
      child: Text(
        "No Expenses available",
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



// import 'package:efuelsoft/Screens/admin/expense/view_other_expenses_bottom_sheet.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// class OthersTabListsScreen extends ConsumerStatefulWidget {
//   const OthersTabListsScreen({super.key});

//   @override
//   ConsumerState<OthersTabListsScreen> createState() =>
//       _OthersTabListsScreenState();
// }

// class _OthersTabListsScreenState extends ConsumerState<OthersTabListsScreen> {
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
//       'id': loginUserId,
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.otherExpensesListUrl,
//     });

//     final selectedMonth = ref.watch(selectedFilterProvider);
//     final selectedStatus = ref.watch(selectedStatusProvider);

//     final expenseList = ref.watch(getExpansesListProvider(params));

//     return Scaffold(
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
//         child: expenseList.when(
//           data: (purchaseList) {
//             if (purchaseList.isEmpty) {
//               return Center(
//                 child: Text(
//                   "No Expenses available",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//               );
//             }

//             purchaseList = purchaseList
//                 .map((monthData) {
//                   final useOriginalMonth =
//                       selectedMonth == null || selectedMonth.trim().isEmpty;

//                   final useOriginalStatus =
//                       selectedStatus == null || selectedStatus.trim().isEmpty;

//                   final isMonthMatch = useOriginalMonth ||
//                       (monthData.month?.split("-").first.toLowerCase() ==
//                           selectedMonth.toLowerCase());

//                   final filteredPurchases =
//                       (monthData.expenseList ?? <ExpenseList>[])
//                           .where((expense) {
//                     // Filter by month
//                     if (!isMonthMatch) return false;

//                     // Filter by status
//                     if (useOriginalStatus) return true;

//                     final expenseStatus = expense.status?.toLowerCase() ?? '';
//                     final status = selectedStatus.toLowerCase();

//                     if (status == "approved" || status == "pending") {
//                       return expenseStatus == "approved/pending" ||
//                           expenseStatus == "approved" ||
//                           expenseStatus == "pending";
//                     } else {
//                       return expenseStatus == status;
//                     }
//                   }).toList();

//                   filteredPurchases.sort((a, b) {
//                     DateTime dateA = DateFormat("dd-MM-yyyy")
//                         .parse(a.createdDate ?? "01-01-1970");
//                     DateTime dateB = DateFormat("dd-MM-yyyy")
//                         .parse(b.createdDate ?? "01-01-1970");
//                     return dateB.compareTo(dateA);
//                   });

//                   return monthData.copyWith(expenseList: filteredPurchases);
//                 })
//                 .where((monthData) => monthData.expenseList?.isNotEmpty == true)
//                 .toList();

//             if (purchaseList.isEmpty) {
//               return Center(
//                 child: Text(
//                   "No Expenses available",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//               );
//             }

//             // Build ListView
//             return ListView.builder(
//               itemCount: purchaseList.length,
//               itemBuilder: (context, monthIndex) {
//                 final monthData = purchaseList[monthIndex];

//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Month Header
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(12),
//                       color: Constant.GREEN_SECONDARY,
//                       child: Text(
//                         monthData.month ?? "Unknown Month",
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_18,
//                         ),
//                       ),
//                     ),
//                     // Expenses List
//                     ...monthData.expenseList?.map<Widget>((request) {
//                           return Padding(
//                             padding: EdgeInsets.symmetric(
//                                 vertical: Constant.SIZE_08),
//                             child: Container(
//                               decoration: AppStyles.listCardContainerDecoration(
//                                   context),
//                               child: ListTile(
//                                 title: Text(
//                                   request.title ?? "",
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     Constant.FONT_WEIGHT_500,
//                                     Constant.CONTAINER_SIZE_18,
//                                   ),
//                                 ),
//                                 subtitle: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       "${request.amount.toString()}" ?? "0.0",
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_SECONDARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_18,
//                                       ),
//                                     ),
//                                     Text(
//                                       request.expenseDate ?? "",
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_SECONDARY,
//                                         Constant.FONT_WEIGHT_400,
//                                         Constant.CONTAINER_SIZE_14,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 trailing: SvgPicture.asset(
//                                     ImageAndSvgUtils.ARROW_FORWARD_IOS),
//                                 onTap: () {
//                                   ref.invalidate(viewOtherExpansesListProvider);
//                                   showDialog(
//                                     context: context,
//                                     barrierDismissible: false,
//                                     barrierColor: Colors.black54,
//                                     builder: (context) => FuelInputDialog(
//                                       fuelType: 'Ravi',
//                                       child: ViewOtherExpensesBottomSheet(
//                                         id: request.expenseId ?? 0,
//                                         header: "",
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           );
//                         }).toList() ??
//                         [],
//                     SizedBox(height: Constant.SIZE_08),
//                   ],
//                 );
//               },
//             );
//           },
//           loading: () => Center(child: ColorLoader3()),
//           error: (error, stackTrace) => Center(
//             child: Text(
//               "No Expenses available",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
