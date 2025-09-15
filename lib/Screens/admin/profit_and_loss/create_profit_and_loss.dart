import 'package:efuelsoft/Screens/admin/profit_and_loss/preview_profit_and_loss.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/profit_and_loss_by_month_model.dart' as monthly;
import 'package:efuelsoft/model/view_profit_and_loss_model.dart' as view;
import 'package:efuelsoft/provider/CreateProfitAndLossProvider/create_profit_loss_provider.dart';

class CreatetProfitAndLossScreen extends ConsumerStatefulWidget {
  const CreatetProfitAndLossScreen(
      {super.key,
      required this.isEdit,
      this.selectedMonth,
      this.profitAndLossData});

  final bool isEdit;
  final String? selectedMonth;
  final view.ViewProfitAndLossModel? profitAndLossData;

  @override
  ConsumerState<CreatetProfitAndLossScreen> createState() =>
      _CreatetProfitAndLossScreenState();
}

class _CreatetProfitAndLossScreenState
    extends ConsumerState<CreatetProfitAndLossScreen> {
  bool isFuelSelected = true;
  final TextEditingController serialNumberController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController dealerMarginController = TextEditingController();
  int currentYear = DateTime.now().year;

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, TextEditingController> _expenseControllers = {};

  final _totalFuelRevenueController = TextEditingController();
  final _totalNonFuelRevenueController = TextEditingController();
  final _totalExpenseController = TextEditingController();
  final _totalMiscellaneousController = TextEditingController();

  List<Map<String, dynamic>> fuelRevenueInputs = [];

  void submitData() {
    final formNotifier = ref.read(createProfitLossFormProvider.notifier);

    final originalExpenses =
        widget.profitAndLossData?.data?.expenseResponseForProfitLosses ?? [];

    List<Map<String, dynamic>> profitLossExpenseInputs =
        _expenseControllers.entries.map((entry) {
      final matchedOriginal = originalExpenses.firstWhere(
        (e) => e.expenseType?.toLowerCase() == entry.key.toLowerCase(),
        orElse: () => view.ExpenseResponseForProfitLosses(id: null),
      );

      return {
        if (widget.isEdit &&
            entry.key.toLowerCase() == 'licenses fee'.toLowerCase())
          "id": matchedOriginal.id,
        "expenseAmount": double.tryParse(entry.value.text) ?? 0.0,
        "expenseType": entry.key,
      };
    }).toList();

    final isFormValid = formNotifier.validateForm(
      customerNameNumber: dealerMarginController.text,
      companyName: "available",
      phoneNumber: "available",
    );

    if (!isFormValid) {
      Utils.showToasts(
          "Please fill all fields properly", context, ToastGravity.CENTER);
      return;
    }
    // Collect non-fuel revenue inputs from controllers
    List<Map<String, dynamic>> nonFuelRevenueInputs =
        _controllers.entries.map((entry) {
      return {
        "productType": entry.key,
        "amount": double.tryParse(entry.value.text) ?? 0.0,
      };
    }).toList();

    Map<String, dynamic> requestData = {
      "id": widget.isEdit ? widget.profitAndLossData?.data?.id : null,
      "petrolPumpId": petrolPumpId,
      "monthYear": "$selectedMonth-$currentYear",
      "dealerMargin": double.tryParse(dealerMarginController.text) ?? 0.0,
      "miscellaneous":
          double.tryParse(_totalMiscellaneousController.text) ?? 0.0,
      "totalProfitAndLoss": calculateTotalProfitAndLoss(),
      "totalFuelRevenue":
          double.tryParse(_totalFuelRevenueController.text) ?? 0.0,
      "nonFuelRevenue":
          double.tryParse(_totalNonFuelRevenueController.text) ?? 0.0,
      "totalExpense": double.tryParse(_totalExpenseController.text) ?? 0.0,
      "fuelRevenueInputs": fuelRevenueInputs,
      "nonFuelRevenueInputs": nonFuelRevenueInputs,
      "profitLossExpenseInputs": profitLossExpenseInputs,
    };
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewProfitAndLossScreen(
            data: requestData, isEdit: widget.isEdit),
      ),
    );

    // Utils.printLog("Final Data $requestData");
  }

  String? selectedMonth;
  int totalProfitAndLoss = 0;

  @override
  initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit && widget.profitAndLossData?.data != null) {
      selectedMonth = widget.selectedMonth ?? "";
      prefillData(widget.profitAndLossData!.data!);
    }
  }

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      petrolPumpId = pumpId;
    });
  }

  bool _hasUnsavedRevenueData() {
    // ✅ Check simple text fields
    if (serialNumberController.text.trim().isNotEmpty ||
        toDateController.text.trim().isNotEmpty ||
        fromDateController.text.trim().isNotEmpty ||
        dealerMarginController.text.trim().isNotEmpty ||
        _totalFuelRevenueController.text.trim().isNotEmpty ||
        _totalNonFuelRevenueController.text.trim().isNotEmpty ||
        _totalExpenseController.text.trim().isNotEmpty ||
        _totalMiscellaneousController.text.trim().isNotEmpty ||
        (selectedMonth != null && selectedMonth!.trim().isNotEmpty)) {
      return true;
    }

    for (var controller in _controllers.values) {
      if (controller.text.trim().isNotEmpty) return true;
    }
    for (var controller in _expenseControllers.values) {
      if (controller.text.trim().isNotEmpty) return true;
    }

    for (var item in fuelRevenueInputs) {
      if (item.values.any((value) =>
          value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString() != '0')) {
        return true;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return _buildFuelTab(context, ref);
  }

  Widget _buildFuelTab(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(createProfitLossFormProvider);
    int currentYear = DateTime.now().year;

    var params = jsonEncode({
      'fromDate': widget.isEdit ? selectedMonth : "$selectedMonth-$currentYear",
      'partUrl': NetworkUrl.getProfitLossByMonthUrl,
      'petrolPumpId': petrolPumpId
    });
    final fuelTypes = (selectedMonth != null)
        ? ref.watch(getProfitAndLossByMonthProvider(params))
        : null;

    return WillPopScope(
      onWillPop: () async {
        if (_hasUnsavedRevenueData()) {
          Utils.showCustomDialogueBox(
            context: context,
            title: StringsUtil.UNDO_HEADER,
            message: StringsUtil.UNDO_MESSAGE,
            onConfirm: () => NavUtil.onBackPressed(context),
          );
        } else {
          NavUtil.onBackPressed(context);
        }
        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () {
              if (_hasUnsavedRevenueData()) {
                Utils.showCustomDialogueBox(
                  context: context,
                  title: StringsUtil.UNDO_HEADER,
                  message: StringsUtil.UNDO_MESSAGE,
                  onConfirm: () => NavUtil.onBackPressed(context),
                );
              } else {
                NavUtil.onBackPressed(context);
              }
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          title:
              widget.isEdit ? "Update Profit and Loss" : "Add Profit and Loss",
          backgroundColor: Constant.WHITE_SECONDARY,
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(0),
          color: Constant.WHITE_PRIMARY,
          height: Constant.CONTAINER_SIZE_110,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05,
            ),
            child: Column(
              children: [
                if (selectedMonth != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Builder(
                      builder: (context) {
                        final profitLoss = calculateTotalProfitAndLoss();

                        // If the result is null, show a placeholder or skip the widget
                        if (profitLoss == null) {
                          return const SizedBox
                              .shrink(); // Or show "Invalid data"
                        }

                        final isLoss = profitLoss < 0;
                        final color =
                            isLoss ? Colors.red : Constant.GREEN_PRIMARY;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Profit/Loss",
                              style: AppStyles.customTextStyle(context,
                                  Constant.BLACK_PRIMARY, FontWeight.w600, 18),
                            ),
                            Text(
                              "₹ ${profitLoss.toStringAsFixed(2)}",
                              style: AppStyles.customTextStyle(
                                  context, color, FontWeight.w600, 20),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedMonth != null ? submitData : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Constant.GREEN_PRIMARY,
                      foregroundColor: Constant.WHITE_PRIMARY,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Constant.SIZE_10),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.CONTAINER_SIZE_12,
                      ),
                    ),
                    child: Text(
                      StringsUtil.CONTINUE_LABEL,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              // This stays fixed and non-scrollable
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(10),
                decoration: AppStyles.cardContainerDecoration(context),
                child: _buildDropdownCard(
                  context,
                  title: "Month/Year",
                  items: ListUtil.monthList,
                  selectedValue: selectedMonth,
                  onItemSelected: (val) => setState(() => selectedMonth = val),
                ),
              ),

              if (selectedMonth != null && fuelTypes != null)
                Expanded(
                  // Make this scrollable
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        fuelTypes.when(
                          data: (data) {
                            final profitAndLossData = data.data;

                            // Handle if data is completely missing
                            if (profitAndLossData == null ||
                                (profitAndLossData.fuelResponseForProfitLoss
                                            ?.isEmpty ??
                                        true) &&
                                    (profitAndLossData
                                            .nonFuelResponseForProfitLoss
                                            ?.isEmpty ??
                                        true) &&
                                    (profitAndLossData
                                            .expenseResponseForProfitLoss
                                            ?.isEmpty ??
                                        true)) {
                              return SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.5,
                                child: Center(
                                  child: Text(
                                    "No data found for $selectedMonth",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_18,
                                    ),
                                  ),
                                ),
                              );
                            }

                            fuelRevenueInputs =
                                profitAndLossData.fuelResponseForProfitLoss
                                        ?.map((e) => {
                                              "fuelType": e.fuelType ?? '',
                                              "salesVolume":
                                                  e.saleVolume ?? 0.0,
                                              "salesMargin":
                                                  e.sellerMargin ?? 0.0,
                                            })
                                        .toList() ??
                                    [];

                            // Initialize controllers
                            for (var item in profitAndLossData
                                    .nonFuelResponseForProfitLoss ??
                                []) {
                              final key = item.productCategory ?? '';
                              final totalPrice =
                                  item.totalPrice?.toString() ?? '';
                              _controllers.putIfAbsent(
                                key,
                                () => TextEditingController(text: totalPrice),
                              );
                            }
                            for (var item in profitAndLossData
                                    .expenseResponseForProfitLoss ??
                                []) {
                              final key = item.expenseType ?? '';
                              final totalAmount =
                                  item.totalAmount?.toString() ?? '';
                              _expenseControllers.putIfAbsent(
                                key,
                                () => TextEditingController(text: totalAmount),
                              );
                            }

                            calculateTotalFuelRevenue();
                            calculateTotalNonFuelRevenue(profitAndLossData);
                            calculateTotalExpense(profitAndLossData);

                            return Column(
                              children: [
                                // Fuel Revenue Section
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: AppStyles.cardContainerDecoration(
                                      context),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Fuel Revenue",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20),
                                      ),
                                      const SizedBox(height: 16),
                                      CommonTextFieldWidget(
                                        header: "Dealer Margin*",
                                        placeholder: "Enter Number",
                                        errorText:
                                            formState.customerNameNumberError,
                                        controller: dealerMarginController,
                                        onChanged: (value) {
                                          ref
                                              .read(createProfitLossFormProvider
                                                  .notifier)
                                              .updateCustomerName(value);
                                          calculateTotalFuelRevenue();
                                        },
                                        isNumberEnable: true,
                                      ),
                                      const SizedBox(height: 20),
                                      ListView.builder(
                                          itemCount: profitAndLossData
                                                  .fuelResponseForProfitLoss
                                                  ?.length ??
                                              0,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemBuilder: (context, index) {
                                            final fuelItem =
                                                fuelRevenueInputs[index];
                                            return FuelFormCard(
                                              fuelType: fuelItem["fuelType"],
                                              salesVolume:
                                                  fuelItem["salesVolume"]
                                                      .toString(),
                                              salesMargin:
                                                  fuelItem["salesMargin"]
                                                      .toString(),
                                              onUpdate:
                                                  (salesVolume, salesMargin) {
                                                setState(() {
                                                  fuelRevenueInputs[index]
                                                          ["salesVolume"] =
                                                      double.tryParse(
                                                              salesVolume) ??
                                                          0.0;
                                                  fuelRevenueInputs[index]
                                                          ["salesMargin"] =
                                                      double.tryParse(
                                                              salesMargin) ??
                                                          0.0;
                                                  calculateTotalFuelRevenue();
                                                });
                                              },
                                            );
                                          }),
                                    ],
                                  ),
                                ),

                                // Non-Fuel Revenue Section
                                (profitAndLossData
                                        .nonFuelResponseForProfitLoss!.isEmpty)
                                    ? Container()
                                    : Container(
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        padding: const EdgeInsets.all(10),
                                        width: double.infinity,
                                        decoration:
                                            AppStyles.cardContainerDecoration(
                                                context),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Non-fuel Revenue",
                                              style: AppStyles.customTextStyle(
                                                  context,
                                                  Constant.BLACK_PRIMARY,
                                                  FontWeight.w600,
                                                  Constant.CONTAINER_SIZE_20),
                                            ),
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 12,
                                              runSpacing: 12,
                                              children: profitAndLossData
                                                  .nonFuelResponseForProfitLoss!
                                                  .map((fuelType) {
                                                return SizedBox(
                                                  width: (MediaQuery.of(context)
                                                              .size
                                                              .width -
                                                          16 * 2 -
                                                          35) /
                                                      2,
                                                  child: Consumer(
                                                    builder: (context, ref, _) {
                                                      return CommonTextFieldWidget(
                                                        header: fuelType
                                                                .productCategory ??
                                                            "",
                                                        placeholder:
                                                            "Enter Number",
                                                        errorText: null,
                                                        controller: _controllers[
                                                                fuelType
                                                                    .productCategory] ??
                                                            TextEditingController(),
                                                        onChanged: (value) =>
                                                            {},
                                                        isNumberEnable: true,
                                                        isReadOnly: true,
                                                      );
                                                    },
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),

                                // Expense Section
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(10),
                                  width: double.infinity,
                                  decoration: AppStyles.cardContainerDecoration(
                                      context),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Expense",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 12,
                                        children: [
                                          // Dynamically rendered expenses
                                          ...profitAndLossData
                                              .expenseResponseForProfitLoss!
                                              .map((fuelType) {
                                            return SizedBox(
                                              width: (MediaQuery.of(context)
                                                          .size
                                                          .width -
                                                      16 * 2 -
                                                      35) /
                                                  2,
                                              child: Consumer(
                                                builder: (context, ref, _) {
                                                  return CommonTextFieldWidget(
                                                    header:
                                                        fuelType.expenseType ??
                                                            "",
                                                    placeholder: "Enter Number",
                                                    errorText: null,
                                                    controller: _expenseControllers[
                                                            fuelType
                                                                .expenseType] ??
                                                        TextEditingController(),
                                                    onChanged: (value) => {},
                                                    isNumberEnable: true,
                                                    isReadOnly: true,
                                                  );
                                                },
                                              ),
                                            );
                                          }).toList(),

                                          SizedBox(
                                            width: (MediaQuery.of(context)
                                                        .size
                                                        .width -
                                                    16 * 2 -
                                                    20) /
                                                2,
                                            child: CommonTextFieldWidget(
                                              header:
                                                  "Licenses fee & OMC Charges",
                                              placeholder: "Enter Amount",
                                              errorText:
                                                  formState.companyNameError,
                                              controller: _expenseControllers[
                                                      "Licenses Fee"] ??=
                                                  TextEditingController(),
                                              onChanged: (value) {
                                                ref
                                                    .read(
                                                        createProfitLossFormProvider
                                                            .notifier)
                                                    .updateCompanyName(value);
                                                calculateTotalExpense(
                                                    profitAndLossData);
                                              },
                                              isNumberEnable: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: AppStyles.cardContainerDecoration(
                                      context),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Miscellaneous",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20),
                                      ),
                                      const SizedBox(height: 12),
                                      CommonTextFieldWidget(
                                        placeholder: "Enter Number",
                                        errorText: formState.phoneNumberError,
                                        controller:
                                            _totalMiscellaneousController,
                                        onChanged: (value) => {
                                          ref
                                              .read(createProfitLossFormProvider
                                                  .notifier)
                                              .updatePhoneNumber(value),
                                        },
                                        isNumberEnable: true,
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: AppStyles.cardContainerDecoration(
                                      context),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Total",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: CommonTextFieldWidget(
                                              header: "Total Fuel Revenue",
                                              placeholder: "Enter Number",
                                              errorText: null,
                                              controller:
                                                  _totalFuelRevenueController,
                                              onChanged: (value) => {},
                                              isNumberEnable: true,
                                              isReadOnly: true,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: CommonTextFieldWidget(
                                              header: "Total Non-fuel Revenue",
                                              placeholder: "Enter Number",
                                              errorText: null,
                                              controller:
                                                  _totalNonFuelRevenueController,
                                              onChanged: (value) => {},
                                              isNumberEnable: true,
                                              isReadOnly: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: CommonTextFieldWidget(
                                              header: "Total Expense",
                                              placeholder: "Enter Number",
                                              errorText: null,
                                              controller:
                                                  _totalExpenseController,
                                              onChanged: (value) => {},
                                              isNumberEnable: true,
                                              isReadOnly: true,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: CommonTextFieldWidget(
                                              header: "Miscellaneous",
                                              placeholder: "Enter Number",
                                              errorText: null,
                                              controller:
                                                  _totalMiscellaneousController,
                                              onChanged: (value) => {},
                                              isNumberEnable: true,
                                              isReadOnly: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                          loading: () => SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
                              child: ColorLoader3(),
                            ),
                          ),
                          error: (error, _) => SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Center(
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
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void prefillData(view.Data data) {
    // Dealer Margin
    if (data.dealerMargin != null) {
      dealerMarginController.text = data.dealerMargin.toString();
    }

    // Miscellaneous
    if (data.miscellaneous != null) {
      _totalMiscellaneousController.text = data.miscellaneous.toString();
    }

    final licenseFeeExpense = data.expenseResponseForProfitLosses
        ?.where(
          (item) =>
              (item.expenseType?.toLowerCase() ?? '').contains("license") ||
              (item.expenseType?.toLowerCase() ?? '').contains("omc"),
        )
        .firstOrNull;

    if (licenseFeeExpense != null && licenseFeeExpense.totalAmount != null) {
      _expenseControllers["Licenses Fee"] = TextEditingController(
        text: licenseFeeExpense.totalAmount.toString(),
      );
    }
  }

  void calculateTotalFuelRevenue() {
    double totalSalesMargin = fuelRevenueInputs
        .map((item) => double.tryParse(item["salesMargin"].toString()) ?? 0.0)
        .fold(0.0, (sum, value) => sum + value);

    double dealerMargin =
        double.tryParse(dealerMarginController.text.trim()) ?? 0.0;

    double total = totalSalesMargin + dealerMargin;
    _totalFuelRevenueController.text = total.toStringAsFixed(2);
  }

  void calculateTotalNonFuelRevenue(monthly.Data profitAndLossData) {
    double total = 0.0;

    profitAndLossData.nonFuelResponseForProfitLoss?.forEach((item) {
      final controller = _controllers[item.productCategory];
      if (controller != null) {
        final value = double.tryParse(controller.text.trim()) ?? 0.0;
        total += value;
      }
    });

    _totalNonFuelRevenueController.text = total.toStringAsFixed(2);
  }

  void calculateTotalExpense(monthly.Data profitAndLossData) {
    double total = 0.0;

    // Sum all expenses from the dynamic expense fields
    profitAndLossData.expenseResponseForProfitLoss?.forEach((item) {
      final controller = _expenseControllers[item.expenseType];
      if (controller != null) {
        final value = double.tryParse(controller.text.trim()) ?? 0.0;
        total += value;
      }
    });

    // Add Licenses Fee field
    final licensesFeeController = _expenseControllers["Licenses Fee"];
    if (licensesFeeController != null) {
      final licensesFee =
          double.tryParse(licensesFeeController.text.trim()) ?? 0.0;
      total += licensesFee;
    }

    _totalExpenseController.text = total.toStringAsFixed(2);
  }

  Widget _buildDropdownCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        _buildSelectionField(
          context: context,
          title: title,
          items: items,
          selectedValue: selectedValue,
          selectedFilter: selectedValue != null,
          onItemSelected: onItemSelected,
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
      onTap: () => showSelectionBottomSheet(
        context: context,
        title: title,
        items: items,
        selectedFilter: selectedFilter,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
      ),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? "Select Month",
                overflow: TextOverflow.ellipsis,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            SizedBox(
              height: Constant.SIZE_10,
              width: Constant.SIZE_10,
              child: SvgPicture.asset(
                ImageAndSvgUtils.ARROW_DOWN_SVG,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double calculateTotalProfitAndLoss() {
    if (dealerMarginController.text.isEmpty) {
      return 0.0;
    }
    final fuelText = _totalFuelRevenueController.text;
    final nonFuelText = _totalNonFuelRevenueController.text;
    final expenseText = _totalExpenseController.text;
    final miscText = _totalMiscellaneousController.text;

    // Always fallback to 0.0 if null
    final totalFuelRevenue = double.tryParse(fuelText) ?? 0.0;
    final totalNonFuelRevenue = double.tryParse(nonFuelText) ?? 0.0;
    final totalExpense = double.tryParse(expenseText) ?? 0.0;
    final totalMiscellaneous = double.tryParse(miscText) ?? 0.0;

    // Debug: print parsed values
    // debugPrint("Fuel Revenue: $totalFuelRevenue");
    // debugPrint("Non-Fuel Revenue: $totalNonFuelRevenue");
    // debugPrint("Expense: $totalExpense");
    // debugPrint("Miscellaneous: $totalMiscellaneous");

    final total1 = totalFuelRevenue + totalNonFuelRevenue;
    final total2 = totalExpense + totalMiscellaneous;
    final result = total1 - total2;

    // debugPrint("Total Revenue (Fuel + Non-Fuel): $total1");
    // debugPrint("Total Expense (Expense + Misc): $total2");
    // debugPrint("Profit/Loss: $result");

    return result;
  }
}

class FuelFormCard extends StatefulWidget {
  final String fuelType;
  final String salesVolume;
  final String salesMargin;
  final void Function(String salesVolume, String salesMargin) onUpdate;

  const FuelFormCard({
    super.key,
    required this.fuelType,
    required this.salesVolume,
    required this.salesMargin,
    required this.onUpdate,
  });

  @override
  State<FuelFormCard> createState() => _FuelFormCardState();
}

class _FuelFormCardState extends State<FuelFormCard> {
  late TextEditingController salesVolumeController;
  late TextEditingController salesMarginController;

  @override
  void initState() {
    super.initState();
    salesVolumeController = TextEditingController(text: widget.salesVolume);
    salesMarginController = TextEditingController(text: widget.salesMargin);

    salesVolumeController.addListener(_onChanged);
    salesMarginController.addListener(_onChanged);
  }

  void _onChanged() {
    widget.onUpdate(salesVolumeController.text, salesMarginController.text);
  }

  @override
  void dispose() {
    salesVolumeController.dispose();
    salesMarginController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(
          widget.fuelType,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Sales Volume",
                controller: salesVolumeController,
                placeholder: "Enter number",
                isNumberEnable: true,
                onChanged: (value) {},
                isReadOnly: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Sales Margin",
                controller: salesMarginController,
                placeholder: "Enter number",
                isNumberEnable: true,
                onChanged: (value) {},
                isReadOnly: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
