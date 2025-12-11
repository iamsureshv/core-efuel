import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/confirm_payment_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_customer_details.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_given_credit_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/view_received_payment_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/get_all_givien_credit_model.dart';

enum PaymentTab { givenCredit, paymentReceived }

class TransactionDetailsScreen extends ConsumerStatefulWidget {
  const TransactionDetailsScreen(
      {super.key,
      required this.customerId,
      required this.customerName,
      required this.idViewOnly});

  final int customerId;
  final String customerName;
  final bool idViewOnly;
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
  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;
  String userRole = '';
  @override
  void initState() {
    super.initState();

    fetchLoginUserDetails();

    if (widget.idViewOnly) {
      viewSelected = true;
    }
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userRole = role;
      _isInitialized = true;
    });
    Utils.printLog("$userRole");
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'customerId': widget.customerId,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.viewCreditCustomerUrl,
    });

    final creditCustomerData =
        ref.watch(getCreditCustomerDetailsProvider(params));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          viewSelected
              ? StringsUtil.CREDIT_CUSTOMER_DETAILS
              : StringsUtil.TRANSACTION_DETAILS,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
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
            child: viewSelected &&
                    !widget.idViewOnly &&
                    userRole == StringsUtil.ROLE_ADMIN
                ? Utils.buildPopupMenus(
                    context: context,
                    color: Constant.BLACK_PRIMARY,
                    menuItems: [
                      PopupMenuEntryData(
                        label: StringsUtil.EDIT_KEY,
                        iconAsset: ImageAndSvgUtils.EDIT_SVG,
                        value: StringsUtil.EDIT_VALUE,
                        onTap: () {
                          creditCustomerData.whenOrNull(
                            data: (data) {
                              ref.invalidate(addCreditCustomerFormProvider);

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
                        label: StringsUtil.DELETE_KEY,
                        iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                        value: StringsUtil.REMOVE_VALUE,
                        onTap: () {
                          Utils.showCustomDialogueBox(
                            context: context,
                            title: "Delete Credit Customer",
                            message:
                                "Are you sure you want to remove ${widget.customerName} credit customer?",
                            isYesbutton: true,
                            onConfirm: () async {
                              if (mounted) setState(() => _isLoading = true);
                              final params = {
                                'selectedId': widget.customerId,
                                'partUrl': NetworkUrl.deleteCreditCustomerUrl
                              };

                              final responseData = await ref.read(
                                  deleteCreditCustomerProvider(params).future);

                              final message =
                                  responseData.message?.isNotEmpty == true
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
                  )
                : const IconButton(
                    icon: SizedBox.shrink(),
                    onPressed: null,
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
                _buildCustomerCard(creditCustomerData),
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                if (viewSelected)
                  CustomerDetailsScreen(creditCustomerData: creditCustomerData)
                else ...[
                  _buildActionButtons(),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                  _buildPaymentStatusTabs(),
                  SizedBox(height: Constant.SIZE_10),

                  Container(
                    margin: EdgeInsets.symmetric(
                        horizontal: Constant.CONTAINER_SIZE_16),
                    decoration: BoxDecoration(
                      color: Constant.TAB_COLOR,
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: Constant.SIZE_04),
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
                                  borderRadius: BorderRadius.circular(
                                      Constant.CONTAINER_SIZE_25),
                                ),
                              ),
                              child: Text(
                                StringsUtil.GIVEN_CREDIT_TAB,
                                style: AppStyles.customTextStyle(
                                  context,
                                  selectedTab == PaymentTab.givenCredit
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setState(() =>
                                  selectedTab = PaymentTab.paymentReceived);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedTab == PaymentTab.paymentReceived
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    Constant.CONTAINER_SIZE_25),
                              ),
                            ),
                            child: Text(
                              StringsUtil.PAYMENT_RECEIVED_TAB,
                              style: AppStyles.customTextStyle(
                                context,
                                selectedTab == PaymentTab.paymentReceived
                                    ? Constant.WHITE_PRIMARY
                                    : Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),
                  // Main transaction list
                  Expanded(
                    child: selectedTab == PaymentTab.givenCredit
                        ? _buildTransactions()
                        : _buildTransactions(),
                  ),
                ],
              ],
            ),
            if (_isLoading) Center(child: ColorLoader3())
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard(
    AsyncValue<ViewCreditCustomerProfileModel> creditCustomerData,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      height: Constant.CONTAINER_SIZE_130,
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
                  Constant.FONT_WEIGHT_500,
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
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_16),
                  child: Image.asset(
                    ImageAndSvgUtils.CREDIT_CARD,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🔹 Foreground customer details
              Positioned.fill(
                child: Container(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_16),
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
                            'Current Dues',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_SECONDARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹ ${Utils.formatAmountWithComma(customerData.dueAmount) ?? 0}',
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
                          if (!widget.idViewOnly && !viewSelected)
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
        loading: () => Center(
          child: Stack(
            children: [
              // 🔹 Background image
              Positioned.fill(
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_16),
                  child: Image.asset(
                    ImageAndSvgUtils.CREDIT_CARD,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🔹 Foreground customer details
              Positioned.fill(child: ColorLoader3()),
            ],
          ),
        ),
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
    return SizedBox(
      height: Constant.CONTAINER_SIZE_38,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  showSelectionBottomSheet(
                    context: context,
                    title: "Credit Request",
                    items: creditRequestList,
                    selectedValue: selectedCreditRequest,
                    selectedFilter:
                        selectedCreditRequest != null ? true : false,
                    onItemSelected: (value) {
                      Utils.printLog("Selected Credit Request $value");

                      setState(() {
                        selectedCreditRequest = value;
                      });
                      Utils.printLog(
                          "selectedCreditRequest $selectedCreditRequest");
                      ref.invalidate(fuelAndNonFuelProvider);

                      Future.delayed(const Duration(milliseconds: 50), () {
                        if (selectedCreditRequest == "Fuel") {
                          NavUtil.navigateToPushScreen(
                              context,
                              FuelCreditRequestScreen(
                                isEdit: false,
                                customerID: widget.customerId ?? 0,
                                customerName: widget.customerName ?? "",
                              ));
                        } else {
                          NavUtil.navigateToPushScreen(
                            context,
                            NonFuelCreditRequestScreen(
                              isEdit: false,
                              customerID: widget.customerId ?? 0,
                              customerName: widget.customerName ?? "",
                            ),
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
                      vertical: (Platform.isIOS)
                          ? Constant.CONTAINER_SIZE_10
                          : Constant.CONTAINER_SIZE_12),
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
            SizedBox(width: Constant.SIZE_08),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  ref.invalidate(commonFormFieldsValidationProvider);
                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "Confirm Payment",
                    child: ConfirmPaymentBottomSheet(
                      header: "Confirm Payment",
                      customerId: widget.customerId,
                      isEdit: false,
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
                      vertical: (Platform.isIOS)
                          ? Constant.CONTAINER_SIZE_10
                          : Constant.CONTAINER_SIZE_12),
                ),
                child: Text(
                  'Confirm Payment',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStatusTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Text(
            'Payment Status',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
        ),
        Container(
          height: Constant.CONTAINER_SIZE_40,
          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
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
        height: Constant.CONTAINER_SIZE_30,
        width: Constant.CONTAINER_SIZE_130,
        margin: EdgeInsets.only(right: Constant.SIZE_10),
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? Constant.GREEN_SECONDARY
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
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
                      height: Constant.SIZE_10,
                      width: Constant.SIZE_10,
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
                      child: SvgPicture.asset(
                        ImageAndSvgUtils.ARROW_DOWN_SVG,
                      ),
                    ),
                  )
          ],
        ),
      ),
    );
  }

  Widget _buildTransactions() {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'customerId': widget.customerId,
      'partUrl': selectedTab == PaymentTab.givenCredit
          ? NetworkUrl.getGivenCreditUrl
          : NetworkUrl.getReceivedPaymentUrl,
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

          String selectedMonthYear = "$selectedMonth-2025";

          final filteredList = selectedMonth == null
              ? rawList
              : rawList
                  .where((item) => item.month == selectedMonthYear)
                  .toList();

          if (filteredList.isEmpty) return _buildEmptyState();

          return ListView.builder(
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final monthData = filteredList[index];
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
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_16,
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
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: ViewGivenCreditBottomSheet(
                                header: "",
                                givenCreditData: credit,
                                customerId: widget.customerId),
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
                                  "₹ $amount",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                                Text(
                                  Utils.toSlashDateFormat(createdDate),
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                                ...credit.productDetails?.isNotEmpty == true
                                    ? credit.productDetails!.map(
                                        ((product) => Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4),
                                              child: Text(
                                                "${product.productName} - Qty: ${product.givenQuantity}, Price: ₹${product.price}",
                                                style:
                                                    AppStyles.customTextStyle(
                                                  context,
                                                  Constant.BLACK_PRIMARY,
                                                  Constant.FONT_WEIGHT_400,
                                                  Constant.CONTAINER_SIZE_14,
                                                ),
                                              ),
                                            )),
                                      )
                                    : []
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
            String selectedMonthYear = "$selectedMonth-2025";
            if (selectedMonth == null || itemMonth == selectedMonthYear) {
              groupedData.putIfAbsent(itemMonth, () => []).add({
                'amount': item.amount ?? 0.0,
                'paymentId': item.paymentId ?? 0,
                'status': item.status ?? "",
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
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_16,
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
                                customerId: widget.customerId),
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
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_20,
                                  ),
                                ),
                                Text(
                                  Utils.toSlashDateFormat(item['date']),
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
                                item['status'] == "Pending"
                                    ? Text(
                                        "Waiting for admin approval",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      )
                                    : Text(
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
