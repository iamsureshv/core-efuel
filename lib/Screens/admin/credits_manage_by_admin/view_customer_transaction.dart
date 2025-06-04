import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/credit_status_and_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/fuel_credit_request_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/non_fuel_credit_request_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/add_credit_customer.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/confirm_payment_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_customer_details.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_received_payment_bottom_sheet.dart';
import 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/get_all_givien_credit_model.dart';
import 'package:efuelsoft/model/view_credit_customer_profile_model.dart';
import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

enum PaymentTab { givenCredit, paymentReceived }

class TransactionDetailsScreen extends ConsumerStatefulWidget {
  const TransactionDetailsScreen({super.key, required this.customerData});

  final CreditApprovalListModel customerData;
  @override
  ConsumerState<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState
    extends ConsumerState<TransactionDetailsScreen> {
  PaymentTab selectedTab = PaymentTab.givenCredit;

  String? selectedMonth;
  bool _isLoading = false;
  bool viewSelected = false;
  @override
  Widget build(BuildContext context) {
    // params =

    var params = jsonEncode({
      'customerId': widget.customerData.id,
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.viewCreditCustomerUrl,
    });

    final creditCustomerData =
        ref.watch(getCreditCustomerDetailsProvider(params));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Center(
          child: Text(
            "Transactions Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: Utils.buildPopupMenus(
              context: context,
              color: Constant.BLACK_PRIMARY,
              menuItems: [
                PopupMenuEntryData(
                  label: 'Edit',
                  iconAsset: ImageAndSvgUtils.EDIT_SVG,
                  value: 'edit',
                  onTap: () {
                    creditCustomerData.whenOrNull(
                      data: (data) {
                        NavUtil.navigateToPushScreen(
                          context,
                          AddCreditCustomerScreen(
                            isEdit: true,
                            customerDate: data.profileData,
                          ),
                        );
                      },
                    );
                  },
                ),
                PopupMenuEntryData(
                  label: 'Remove',
                  iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                  value: 'remove',
                  onTap: () {
                    Utils.showCustomDialogueBox(
                      context: context,
                      title: "Remove User",
                      message: "Are you sure want to remove",
                      onConfirm: () async {
                        if (mounted) setState(() => _isLoading = true);
                        final params = {
                          'selectedId': widget.customerData.id,
                          'partUrl': NetworkUrl.deleteCreditCustomerUrl
                        };

                        final responseData = await ref
                            .read(deleteCreditCustomerProvider(params).future);

                        final message = responseData.message?.isNotEmpty == true
                            ? responseData.message
                            : responseData.error;

                        if (message != null && message.isNotEmpty) {
                          if (mounted) {
                            Utils.showToasts(
                              message,
                              // ignore: use_build_context_synchronously
                              context,
                              ToastGravity.CENTER,
                            );
                            ref.invalidate(getCreditCustomerListProvider);
                            setState(() => _isLoading = false);
                            // ignore: use_build_context_synchronously
                            NavUtil.onBackPressed(context);
                          }
                        } else {
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            Column(
              children: [
                // Always show the customer card
                _buildCustomerCard(creditCustomerData),
                const SizedBox(height: 12),

                // Conditionally show either the customer details or the full transaction UI
                if (viewSelected)
                  // Show only customer details (maybe a more detailed container)
                  CustomerDetailsScreen(
                      creditCustomerData:
                          creditCustomerData) // you can define this
                else ...[
                  _buildActionButtons(),
                  const SizedBox(height: 16),
                  _buildPaymentStatusTabs(),
                  SizedBox(height: Constant.CONTAINER_SIZE_10),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Constant.WHITE_PRIMARY,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(
                                  () => selectedTab = PaymentTab.givenCredit);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedTab == PaymentTab.givenCredit
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Given Credit',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedTab == PaymentTab.givenCredit
                                    ? Constant.WHITE_PRIMARY
                                    : Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(() =>
                                  selectedTab = PaymentTab.paymentReceived);
                              Utils.printLog("selectedTab: $selectedTab");
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedTab == PaymentTab.paymentReceived
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              'Payment Received',
                              style: AppStyles.customTextStyle(
                                context,
                                selectedTab == PaymentTab.paymentReceived
                                    ? Constant.WHITE_PRIMARY
                                    : Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_10),

                  // Main transaction list
                  Expanded(
                    child: selectedTab == PaymentTab.givenCredit
                        ? _buildTransactions()
                        : _buildTransactions(),
                  ),
                ],
              ],
            ),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard(
    AsyncValue<ViewCreditCustomerProfileModel> creditCustomerData,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 130,
      child: creditCustomerData.when(
        data: (data) {
          final customerData = data.profileData;
          if (customerData == null) {
            return Center(
              child: Text(
                "No Customer Data Found",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            );
          }

          return Stack(
            children: [
              // 🔹 Background image
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    ImageAndSvgUtils.CREDIT_CARD,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🔹 Foreground customer details
              Positioned.fill(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black
                        .withOpacity(0.5), // semi-transparent overlay
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left side details
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            customerData.name ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Current Balance',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_SECONDARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹ ${customerData.currentBalance ?? ""}',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_SECONDARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ],
                      ),
                      // Right side details
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                viewSelected = true;
                              });
                            },
                            child: Text(
                              'View Details',
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_SECONDARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            customerData.endDate ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_SECONDARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: ColorLoader3()),
        error: (error, _) => Center(
          child: Text(
            "Error loading data",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      ),
    );
  }

  final List<String> creditRequestList = [
    "Fuel",
    "Non Fuel",
  ];
  String? selectedCreditRequest;

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                showCreditStatusAndRequestBottomSheet(
                  context: context,
                  title: "Credit Request",
                  items: creditRequestList,
                  selectedValue: selectedCreditRequest,
                  selectedFilter: selectedCreditRequest != null ? true : false,
                  onItemSelected: (value) {
                    Utils.printLog("Selected Credit Request $value");

                    // ref.read(selectedFilterProvider.notifier).state =
                    //     value;
                    setState(() {
                      selectedCreditRequest = value;
                    });
                    Utils.printLog(
                        "selectedCreditRequest $selectedCreditRequest");
                    ref.invalidate(fuelAndNonFuelProvider);

                    // ref.read(selectedCreditCustomerProvider.notifier).state =
                    //     item;

                    Future.delayed(const Duration(milliseconds: 50), () {
                      if (selectedCreditRequest == "Fuel") {
                        NavUtil.navigateToPushScreen(context,
                            const FuelCreditRequestScreen(isEdit: false));
                      } else {
                        NavUtil.navigateToPushScreen(
                          context,
                          const NonFuelCreditRequestScreen(isEdit: false),
                        );
                      }
                    });
                  },
                );
              },
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
                side: const BorderSide(
                  color: Constant.GREEN_PRIMARY,
                ),
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.SIZE_05,
                    vertical: Constant.CONTAINER_SIZE_12),
              ),
              child: Text(
                'Raise Credit Request',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                Utils.showAnimatedBottomDialog(
                  context: context,
                  header: "Confirm Payment",
                  child: ConfirmPaymentBottomSheet(
                    header: "Confirm Payment",
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
                side: const BorderSide(
                  color: Constant.GREEN_PRIMARY,
                ),
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.SIZE_05,
                    vertical: Constant.CONTAINER_SIZE_12),
              ),
              child: Text(
                'Confirm Payment',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatusTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Payment Status',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
        ),
        Container(
          height: Constant.CONTAINER_SIZE_40,
          margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
          child: _buildSelectionField(
            context: context,
            title: "Select Month",
            items: ListUtil.monthList,
            selectedValue: selectedMonth,
            selectedFilter: selectedMonth != null ? true : false,
            onItemSelected: (value) {
              Utils.printLog("Selected Month $value");
              setState(() {
                selectedMonth = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return GestureDetector(
      onTap: () {
        showSelectionBottomSheet(
          context: context,
          title: title,
          items: items,
          selectedFilter: selectedFilter,
          selectedValue: selectedValue,
          onItemSelected: onItemSelected,
        );
      },
      child: Container(
        height: 30,
        width: 130,
        margin: const EdgeInsets.only(right: 10),
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? const Color(0xFFEAF7F1)
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(selectedValue ?? title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis),
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMonth = null;
                      });
                    },
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      showSelectionBottomSheet(
                        context: context,
                        title: title,
                        items: items,
                        selectedFilter: selectedFilter,
                        selectedValue: selectedValue,
                        onItemSelected: onItemSelected,
                      );
                    },
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
          ],
        ),
      ),
    );
  }

  Widget _buildTransactions() {
    final params = jsonEncode({
      'petrolPumpId': 2,
      'customerId': widget.customerData.id ?? "0",
      'partUrl': selectedTab == PaymentTab.givenCredit
          ? NetworkUrl.getGivenCreditUrl
          : NetworkUrl.addReceivedPaymentUrl,
    });

    final provider = selectedTab == PaymentTab.givenCredit
        ? givienCreditProvider
        : getAllTransactionProvider;

    final paymentData = ref.watch(provider(params));

    return paymentData.when(
      data: (data) {
        if (selectedTab == PaymentTab.givenCredit) {
          // Handle Given Credit
          final givenCreditData = data as GetAllGivenCreditModel;
          final rawList = givenCreditData.data ?? [];

          if (rawList.isEmpty) return _buildEmptyState();

          return ListView.builder(
            itemCount: rawList.length,
            itemBuilder: (context, index) {
              final monthData = rawList[index];
              final month = monthData.month ?? "Unknown";
              final creditList = monthData.credits ?? [];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration:
                        AppStyles.listCardHeaderContainerDecoration(context),
                    child: Text(
                      month,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                  ),
                  ...creditList.map((credit) {
                    final createdDate = credit.createdDate ?? "N/A";
                    final createdBy = credit.createdBy ?? "";
                    final amount = credit.totalAmount ?? 0;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 10),
                      child: GestureDetector(
                        onTap: () {
                          // Show detail if needed
                        },
                        child: Container(
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          child: ListTile(
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "₹ $amount",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                                Text(
                                  createdDate,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                                ...?credit.productDetails
                                    ?.map((product) => Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            "${product.productName} - Qty: ${product.givenQuantity}, Price: ₹${product.price}",
                                            style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_400,
                                              Constant.CONTAINER_SIZE_14,
                                            ),
                                          ),
                                        )),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  createdBy,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SvgPicture.asset(
                                    ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          );
        } else {
          // Handle Payment Received
          final receivedData = data as AllCreditCustomerTransactionModel;
          final rawList = receivedData.paymentReciveList ?? [];

          final Map<String, List<Map<String, dynamic>>> groupedData = {};

          for (var item in rawList) {
            final itemMonth = item.monthYear ?? "Unknown";
            if (selectedMonth == null || itemMonth == selectedMonth) {
              groupedData.putIfAbsent(itemMonth, () => []).add({
                'amount': item.amount ?? 0.0,
                'date': item.date ?? "N/A",
                'paymentType': item.paymentType ?? "",
                'fullName': item.fullName ?? "",
                'transactionNumber': item.transactionNumber ?? "",
                'remark': item.remark ?? "",
              });
            }
          }

          if (groupedData.isEmpty) return _buildEmptyState();

          return ListView.builder(
            itemCount: groupedData.length,
            itemBuilder: (context, index) {
              final month = groupedData.keys.elementAt(index);
              final items = groupedData[month]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration:
                        AppStyles.listCardHeaderContainerDecoration(context),
                    child: Text(
                      month,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                  ),
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 10),
                      child: GestureDetector(
                        onTap: () {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: ViewReceivedPaymentBottomSheet(
                              header: "",
                              transactionData: item,
                            ),
                          );
                        },
                        child: Container(
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          child: ListTile(
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "₹ ${item['amount']}",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                                Text(
                                  item['date'],
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item['fullName'] ?? "",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SvgPicture.asset(
                                    ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          );
        }
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, _) => Center(
        child: Text(
          "Error loading data",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        selectedMonth == null
            ? "No transactions available"
            : "No transactions in $selectedMonth",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }
}
