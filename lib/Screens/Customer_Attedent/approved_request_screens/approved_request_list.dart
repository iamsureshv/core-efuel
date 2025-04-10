import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_details_fuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_details_nonfuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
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

class ApprovedRequestList extends ConsumerStatefulWidget {
  const ApprovedRequestList({super.key});

  @override
  ApprovedRequestListState createState() => ApprovedRequestListState();
}

class ApprovedRequestListState extends ConsumerState<ApprovedRequestList> {
  @override
  Widget build(BuildContext context) {
    final selectedDataAsync = ref.watch(getApproved_request_list_Provider(""));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(
                context, CustomerAttendentDashboardScreen());
            // NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: selectedDataAsync.when(
            data: (data) {
              debugPrint("fuelCreditDetails data: $data");

              if (data == null || data.isEmpty) {
                debugPrint("No Data Available condition met!");
                return Center(
                  child: Text(
                    "No Data Available",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                );
              }

              debugPrint("Data found, displaying UI...");

              return ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, monthIndex) {
                  final monthData = data[monthIndex];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Month Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        color: Constant.GREEN_SECONDARY,
                        child: Text(
                          monthData.month ?? "Unknown Month",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_18),
                        ),
                      ),
                      // Display Requests for the Month
                      ...monthData.approvedRequests?.map<Widget>((request) {
                            return RequestCard(
                                creditId: request.creditId ?? 0,
                                customerId: request.customerId ?? 0,
                                name:
                                    request.customerName ?? "Unknown Customer",
                                role: request.approvedBy ?? "Unknown",
                                date: request.approvedDate ?? "Unknown Date",
                                category:
                                    request.creditRequestType == "NON_FUEL"
                                        ? "Non-fuel"
                                        : "Fuel",
                                status: request.customerName ?? "");
                          }).toList() ??
                          [],

                      SizedBox(height: Constant.SIZE_08),
                    ],
                  );
                },
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (error, stackTrace) => Center(
              child: Text(
                "Error loading data",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget for Each Request Card
class RequestCard extends ConsumerWidget {
  final int creditId;
  final int customerId;
  final String name;
  final String role;
  final String date;
  final String category;
  final String status;

  const RequestCard({
    required this.creditId,
    required this.customerId,
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    required this.status,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_10),
      child: Container(
        // margin: const EdgeInsets.symmetric( vertical: 10),
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            name,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14),
              ),
              Text(
                date,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
              ),
            ],
          ),
          trailing: SizedBox(
            width: 100.0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  category,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(
                  width: Constant.CONTAINER_SIZE_20,
                ),
                SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
              ],
            ),
          ),
          onTap: () {
            if (category == "Non-fuel") {
              ref.invalidate(getNonFuelCreditDetailsProvider);

              NavUtil.navigateToPushScreen(
                  context,
                  ApprovedRequestDetails(
                    creditId: creditId,
                    customerId: customerId,
                    name: name,
                    role: role,
                    date: date,
                    category: category,
                    status: status,
                  ));
            } else {
              ref.invalidate(getFuelCreditDetailsProvider);
              NavUtil.navigateToPushScreen(
                  context,
                  ApprovedRequestFuelDetails(
                    creditId: creditId,
                    customerId: customerId,
                    name: name,
                    role: role,
                    date: date,
                    category: category,
                  ));
            }
          },
        ),
      ),
    );
  }
}
