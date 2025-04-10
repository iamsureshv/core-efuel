import 'package:efuelsoft/Screens/admin/approval_screens/credit_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/view_advance_salary_approval_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AdminApprovalScreen extends ConsumerStatefulWidget {
  const AdminApprovalScreen({super.key});

  @override
  ConsumerState<AdminApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen> {
  int selectedTabIndex = 0;
  List allOrders = [];
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  String? selectedLeaveType;

  final List<String> tabTitles = [
    'Other',
    'Credit',
    'Advance Salary',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shiftListAsync = ref.watch(getApprovalListProvider(""));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: StringsUtil.APPROVAL_TEXT,
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: _buildTabButtons(),
                ),
                const SizedBox(height: 15),
                Expanded(child: _buildTabContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Method to build tab buttons for switching
  Widget _buildTabButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: tabTitles.map((title) {
          int index = tabTitles.indexOf(title);
          return _buildTabButton(title, index);
        }).toList(),
      ),
    );
  }

  // Method to build individual tab button
  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        ref.invalidate(getCreditAndSalaryApprovalListProvider);
        setState(() {
          selectedTabIndex = index;
        });
      },
      child: Container(
        margin: EdgeInsets.only(left: 4),
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: const Color(0xFFC6C6C6),
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14),
        ),
      ),
      // Padding(
      //   padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
      //   child: Container(
      //     padding: EdgeInsets.symmetric(
      //         horizontal: Constant.CONTAINER_SIZE_13,
      //         vertical: Constant.SIZE_08),
      //     decoration: BoxDecoration(
      //         color: isSelected
      //             ? Constant.BLACK_PRIMARY
      //             : Constant.WHITE_SECONDARY,
      //         borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
      //         border: Border.all(
      //             width: Constant.SIZE_01, color: Constant.BLACK_PRIMARY)),
      //     child: Text(
      //       title,
      //       style: AppStyles.customTextStyle(
      //           context,
      //           isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
      //           FontWeight.w400,
      //           Constant.CONTAINER_SIZE_14),
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildTabContent() {
    switch (selectedTabIndex) {
      case 0:
        return OtherApprovalScreen();
      case 1:
        return CreditApprovalList();
      case 2:
        return _buildAdvanceSalaryContent();
      default:
        return Center(child: Text("Select a tab"));
    }
  }

  Widget _buildAdvanceSalaryContent() {
    final getCreditListAsync =
        ref.watch(getCreditAndSalaryApprovalListProvider(''));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          Expanded(
            child: getCreditListAsync.when(
              data: (creditList) {
                print("Data loaded successfully: ${creditList.length} items");

                // ✅ Filter only Advance Salary items
                final advanceSalaryList = creditList
                    .where((item) => item.requestedAmount != null)
                    .toList();

                if (advanceSalaryList.isEmpty) {
                  return Center(
                    child: Text(
                      'No advance salary requests available.',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: advanceSalaryList.length,
                  itemBuilder: (context, index) {
                    final item = advanceSalaryList[index];

                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.SIZE_08,
                      ),
                      child: Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        child: ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.customerName?.isNotEmpty == true
                                    ? item.customerName!
                                    : 'Advance Salary',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_18,
                                ),
                              ),
                              Text(
                                item.requestedByUser?.isNotEmpty == true
                                    ? item.requestedByUser!
                                    : item.createdBy ?? '',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                              Text(
                                item.createdDate ?? '',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            ],
                          ),
                          trailing: SizedBox(
                            width: Constant.CONTAINER_SIZE_100,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  item.creditRequestedType ?? '',
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_SECONDARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                                SizedBox(width: Constant.CONTAINER_SIZE_10),
                                SvgPicture.asset(
                                    ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              ],
                            ),
                          ),
                          onTap: () {
                            ref.invalidate(getFuelCreditDetailsProvider);
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                      Constant.CONTAINER_SIZE_16),
                                ),
                              ),
                              builder: (context) {
                                return ViewAdvanceSalaryApprovalBottomSheet(
                                    requestData: item);
                              },
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                  child: Text(
                    err.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              // error: (err, _) => Center(child: Text('Error: $err')),
              // loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }

  // // Content for "Advance Salary" tab
  // Widget _buildAdvanceSalaryContent() {
  //   final getCreditListAsync =
  //       ref.watch(getCreditAndSalaryApprovalListProvider(''));
  //   return Container(
  //     color: Constant.WHITE_SECONDARY,
  //     child: Column(
  //       children: [
  //         Expanded(
  //           child: getCreditListAsync.when(
  //             data: (creditList) {
  //               // Debug: Check if data is received
  //               print("Data loaded successfully: ${creditList.length} items");
  //               print("Loaded Data: ${creditList.toString()}");

  //               // Check if creditList is empty
  //               if (creditList.isEmpty) {
  //                 return Center(
  //                   child: Text(
  //                     'No credit approval data available.',
  //                     style: AppStyles.customTextStyle(
  //                       context,
  //                       Constant.BLACK_PRIMARY,
  //                       FontWeight.w500,
  //                       Constant.CONTAINER_SIZE_16,
  //                     ),
  //                   ),
  //                 );
  //               }

  //               return ListView.builder(
  //                 itemCount: creditList.length,
  //                 itemBuilder: (context, index) {
  //                   final item = creditList[index];

  //                   return Padding(
  //                     padding: EdgeInsets.symmetric(
  //                         horizontal: Constant.CONTAINER_SIZE_12,
  //                         vertical: Constant.SIZE_08),
  //                     child: Container(
  //                       decoration:
  //                           AppStyles.listCardContainerDecoration(context),
  //                       child: ListTile(
  //                         title: Column(
  //                           children: [
  //                             (item.customerName != null &&
  //                                     item.customerName!.isNotEmpty)
  //                                 ? Align(
  //                                     alignment: Alignment.centerLeft,
  //                                     child: Text(
  //                                       item.customerName ?? '',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_PRIMARY,
  //                                           Constant.FONT_WEIGHT_500,
  //                                           Constant.CONTAINER_SIZE_18),
  //                                     ),
  //                                   )
  //                                 : Align(
  //                                     alignment: Alignment.centerLeft,
  //                                     child: Text(
  //                                       'Advance Salary',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_PRIMARY,
  //                                           Constant.FONT_WEIGHT_500,
  //                                           Constant.CONTAINER_SIZE_18),
  //                                     ),
  //                                   ),
  //                             (item.requestedByUser != null &&
  //                                     item.requestedByUser!.isNotEmpty)
  //                                 ? Align(
  //                                     alignment: Alignment.centerLeft,
  //                                     child: Text(
  //                                       item.requestedByUser ?? '',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_SECONDARY,
  //                                           Constant.FONT_WEIGHT_400,
  //                                           Constant.CONTAINER_SIZE_14),
  //                                     ),
  //                                   )
  //                                 : Align(
  //                                     alignment: Alignment.centerLeft,
  //                                     child: Text(
  //                                       item.createdBy ?? '',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_SECONDARY,
  //                                           Constant.FONT_WEIGHT_400,
  //                                           Constant.CONTAINER_SIZE_14),
  //                                     ),
  //                                   ),
  //                             Align(
  //                               alignment: Alignment.centerLeft,
  //                               child: Text(
  //                                 item.date ?? '',
  //                                 style: AppStyles.customTextStyle(
  //                                     context,
  //                                     Constant.BLACK_SECONDARY,
  //                                     Constant.FONT_WEIGHT_400,
  //                                     Constant.CONTAINER_SIZE_14),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                         trailing: SizedBox(
  //                           width: Constant.CONTAINER_SIZE_100,
  //                           child: Row(
  //                             mainAxisAlignment: MainAxisAlignment.end,
  //                             children: [
  //                               (item.creditRequestedType != null &&
  //                                       item.creditRequestedType!.isNotEmpty)
  //                                   ? Text(
  //                                       item.creditRequestedType ?? '',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_SECONDARY,
  //                                           Constant.FONT_WEIGHT_400,
  //                                           Constant.CONTAINER_SIZE_14),
  //                                     )
  //                                   : Text(
  //                                       item.requestedAmount.toString() ?? '',
  //                                       style: AppStyles.customTextStyle(
  //                                           context,
  //                                           Constant.BLACK_SECONDARY,
  //                                           Constant.FONT_WEIGHT_400,
  //                                           Constant.CONTAINER_SIZE_14),
  //                                     ),
  //                               SizedBox(
  //                                 width: Constant.CONTAINER_SIZE_10,
  //                               ),
  //                               SvgPicture.asset(
  //                                   ImageAndSvgUtils.ARROW_FORWARD_IOS),
  //                             ],
  //                           ),
  //                         ),
  //                         onTap: () {
  //                           ref.invalidate(getFuelCreditDetailsProvider);
  //                           if (item.creditRequestedType == "NON_FUEL") {
  //                             NavUtil.navigateToPushScreen(
  //                               context,
  //                               NonFuelCreditApprovalDetailScreen(
  //                                 id: item.customerId ?? 0,
  //                               ),
  //                             );
  //                           } else if (item.creditRequestedType == "FUEL") {
  //                             NavUtil.navigateToPushScreen(
  //                               context,
  //                               FuelCreditApprovalDetailScreen(
  //                                 id: item.customerId ?? 0,
  //                               ),
  //                             );
  //                           } else {
  //                             // showRejectionBottomSheet(
  //                             //     BuildContext context, int id, requestData) {
  //                             showModalBottomSheet(
  //                               context: context,
  //                               isScrollControlled: true,
  //                               shape: RoundedRectangleBorder(
  //                                 borderRadius: BorderRadius.vertical(
  //                                     top: Radius.circular(
  //                                         Constant.CONTAINER_SIZE_16)),
  //                               ),
  //                               builder: (context) {
  //                                 return ViewAdvanceSalaryApprovalBottomSheet(
  //                                     requestData: item);
  //                               },
  //                             );
  //                           }
  //                         },
  //                       ),
  //                     ),
  //                   );
  //                 },
  //               );
  //             },

  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  //   // ListView.builder(
  //   //   itemCount: Constant.MAX_LINE_5,
  //   //   itemBuilder: (context, index) {
  //   //     return ListTile(
  //   //       title: Text('Advance Salary Request #${index + 1}'),
  //   //       subtitle: Text('Details of advance salary #${index + 1}'),
  //   //     );
  //   //   },
  //   // );
  // }
}
