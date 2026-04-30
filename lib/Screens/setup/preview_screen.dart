import 'package:efuelsoft/Screens/setup/closing_balance_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/closing_volume_provider.dart';

class InitialSetupPreviewScreen extends ConsumerStatefulWidget {
  const InitialSetupPreviewScreen({super.key});

  @override
  InitialSetupPreviewState createState() => InitialSetupPreviewState();
}

class InitialSetupPreviewState
    extends ConsumerState<InitialSetupPreviewScreen> {

  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pumpDetails = ref.read(pumpDetailsProvider);
    final fuelState = ref.read(fuelSelectionProvider);
    final fuelStorageState = ref.read(fuelTankProvider);
    final nonFuelStockItems = ref.read(nonFuelStockProvider);
    final shiftTimes = ref.watch(shiftTimeProvider);
    final fuelPriceList = ref.read(fuelPriceProvider);
    final dealerMargins = ref.read(dealerMarginProvider);
    final approvalState = ref.read(approvalProvider);
    final closingBalance = ref.watch(closingBalanceProvider);
    Utils.printLog("Closing volume $closingBalance ");

    return Scaffold(
      appBar: CustomAppBar(
        title: "Preview",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                buildSectionCard("1. Pump Details", [
                  infoTileDetail(
                      context,
                      "What is the name of your petrol pump?",
                      pumpDetails.pumpName),
                  infoTileDetail(
                      context, "Who is your petrol Supplier?", pumpDetails.omc),
                  Text(
                    "Where is your petrol pump located?",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  infoTile(context, "State", pumpDetails.state),
                  const DividerWidget(),
                  infoTile(context, "City", pumpDetails.city),
                  const DividerWidget(),
                  infoTile(context, "Street", pumpDetails.address),
                  const DividerWidget(),
                  infoTile(context, "Zip Code", pumpDetails.zipCode),
                ]),
                buildSectionCard("2. Fuel Types", [
                  Text(
                    "What types of fuel do you  sell at this station?",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  const SizedBox(height: 5),
                  ...fuelState.selectedFuelItems.map((item) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        item,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16),
                      ))),
                  if (fuelState.customFuelOthers.isNotEmpty)
                    infoTile(context, "Others",
                        fuelState.customFuelOthers.join(', ')),
                ]),
                buildSectionCard("3. Non-fuel Products", [
                  Text(
                    "Which additional products or services do you offer?",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  const SizedBox(height: 5),
                  ...fuelState.selectedNonFuelItems.map((item) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        item,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16),
                      ))),
                  if (fuelState.customNonFuelOthers.isNotEmpty)
                    infoTile(context, "Others",
                        fuelState.customNonFuelOthers.join(', ')),
                ]),
                buildSectionCard("4. Fuel Storage and Capacity", [
                  Text(
                    "What is the capacity of each fuel tank at your station?",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  SizedBox(
                    height: Constant.SIZE_05,
                  ),
                  // ...fuelStorageState.map((tank) => Column(
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         infoTile(context, "Fuel Type", tank.fuelType),
                  //         const DividerWidget(),
                  //         infoTile(context, "Tank No", tank.tankNo.toString()),
                  //         const DividerWidget(),
                  //         infoTile(context, "Tank Capacity", tank.tankCapacity),
                  //         const DividerWidget(),
                  //         infoTile(context, "Available Fuel in tank",
                  //             tank.availableFuel),
                  //         // const DividerWidget(),
                  //       ],
                  //     )

                  //     ),

                  ...fuelStorageState.asMap().entries.map((entry) {
                    final index = entry.key;
                    final tank = entry.value;
                    final isLast = index == fuelStorageState.length - 1;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        infoTile(context, "Fuel Type", tank.fuelType),
                        const DividerWidget(),
                        infoTile(context, "Tank No", tank.tankNo.toString()),
                        const DividerWidget(),
                        infoTile(context, "Tank Capacity", tank.tankCapacity),
                        const DividerWidget(),
                        infoTile(context, "Available Fuel in tank",
                            tank.availableFuel),

                        // ⬇️ Add spacing and divider between tanks (not after the last one)
                        if (!isLast) ...[
                          const SizedBox(height: 10),
                          // const DividerWidget(),
                          Divider(
                            color: Constant.BLACK_PRIMARY,
                          ),
                          const SizedBox(height: 10),
                        ]
                      ],
                    );
                  }),
                ]),
                buildSectionCard("5. Non-Fuel Stock Details", [
                  Text(
                    "What types of non fuel stock do you need to store?",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  SizedBox(
                    height: Constant.SIZE_05,
                  ),
                  ...nonFuelStockItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final isLast = index == nonFuelStockItems.length - 1;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        infoTile(context, "Product Category",
                            item.selectedCategory ?? 'N/A'),
                        const DividerWidget(),
                        infoTile(context, "Product Name",
                            item.selectedBrand ?? 'N/A'),
                        const DividerWidget(),
                        infoTile(context, "Product Type", item.productType),
                        const DividerWidget(),
                        infoTile(
                            context, "Current Stock Level", item.stockQuantity),
                        const DividerWidget(),
                        infoTile(
                          context,
                          "Expiration Date",
                          item.expirationDate != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(item.expirationDate!)
                              : 'N/A',
                          // item.expirationDate
                          //         ?.toLocal()
                          //         .toString()
                          //         .split(' ')[0] ??
                          //     'N/A',
                        ),
                        if (!isLast) ...[
                          const SizedBox(height: 10),
                          Divider(
                            color: Constant.BLACK_PRIMARY,
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  }),
                ]),
                buildSectionCard("6. Operational Hours", [
                  ...shiftTimes.asMap().entries.map((entry) {
                    final index = entry.key;
                    final shift = entry.value;
                    final start = shift.startTime?.format(context) ?? "N/A";
                    final end = shift.endTime?.format(context) ?? "N/A";
                    int lengthvalue = shiftTimes.length;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "What are the operating hours for the Shift ${index + 1}?",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                start,
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16),
                              ),
                            ),
                            Text(
                              "|",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16),
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.topRight,
                                child: Text(
                                  end,
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (index < 2) const DividerWidget(),
                        const SizedBox(height: 12),
                      ],
                    );
                  }),
                ]),
                SizedBox(
                  width: double.infinity,
                  child: buildSectionCard(
                    "7. Fuel Prices",
                    [
                      ...fuelPriceList.asMap().entries.map((entry) {
                        final index = entry.key;
                        final price = entry.value;

                        return Column(
                          children: [
                            infoTile(
                                context, "Fuel Type", price.fuelType ?? ""),
                            infoTile(context, "Price", "₹ ${price.price.text}"),
                            if (index != fuelPriceList.length - 1)
                              const DividerWidget(),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: buildSectionCard(
                    "8. Sales Margins",
                    _buildSalesMargins(context, dealerMargins.margins),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: buildSectionCard("9. Admin Approvals", [
                    Text(
                      "Select whether approval is mandatory for these tasks",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._buildAdminApprovalList(context, [
                      ...approvalState.selectedApproval,
                      ...approvalState.selectedCustomApproval,
                    ]),
                  ]),
                ),
                SizedBox(
                  width: double.infinity,
                  child: buildSectionCard("10. Transactions", [
                    Text(
                      "Which payment methods do you want to enable for transactions?",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._buildTransactionList(context, [
                      ...approvalState.selectedTransaction,
                      ...approvalState.selectedCustomTransaction,
                    ]),
                  ]),
                ),
                  SizedBox(
                  width: double.infinity,
                  child: buildSectionCard("11. Closing Balance", [
                    Text(
                      "Please enter the total closing balance from the previous day. This will be carried forward as the opening balance.",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                    const SizedBox(height: 10),
                   Text("$closingBalance" ,   style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),)
                  ]),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
          if (_isLoading) const Center(child: ColorLoader3())
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Utils.showCustomDialogueBox(
                context: context,
                title: "Confirm Submission",
                message:
                    "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                onConfirm: () => _handleSubmit(pumpDetails),
              );
            },
            child: Text(
              "Submit",
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  _handleSubmit(PumpDetails pumpDetails) async {
    final latitude = ref.watch(latitudeProvider);
    final longitude = ref.watch(longitudeProvider);
    final closingbalance = ref.watch(closingBalanceProvider);
    setState(() {
      _isLoading = true;
    });
    try {
      final fuelState = ref.read(fuelSelectionProvider);
      final fuelStorageState = ref.read(fuelTankProvider);
      final nonFuelStockItems = ref.read(nonFuelStockProvider);
      final shiftTimes = ref.watch(shiftTimeProvider);
      final fuelPriceList = ref.read(fuelPriceProvider);
      final dealerMargins = ref.read(dealerMarginProvider);
      final approvalState = ref.read(approvalProvider);

      final operationHours = _buildOperationHours(shiftTimes, context);
      final fuelStorage = _buildFuelStorage(fuelStorageState);
      final nonFuelStock = _buildNonFuelStock(nonFuelStockItems);
      final fuelPrices = _buildFuelPrices(fuelPriceList);
      final dealerMarginList = _buildDealerMargins(dealerMargins.margins);

      // Merge both standard + custom
      final allFuelItems = [
        ...fuelState.selectedFuelItems,
        ...fuelState.customFuelOthers,
      ];

      final allNonFuelItems = [
        ...fuelState.selectedNonFuelItems,
        ...fuelState.customNonFuelOthers,
      ];

      final body = {
        "request": {
          "petrolPumpName": pumpDetails.pumpName,
          "petrolPumpId": petrolPumpId,
          "OMC": pumpDetails.omc ?? "",
          "longitude": longitude ?? "",
          "latitude": latitude ?? "",
          "address": pumpDetails.address,
          "state": pumpDetails.state,
          "city": pumpDetails.city,
          "zipCode": pumpDetails.zipCode,
          "companyEmail": pumpDetails.email,
          "userId": loginUserId,

        },
        "fuelTypes": allFuelItems.join(','),
        "nonFuelProducts": allNonFuelItems.join(','),
        // "fuelTypes": allFuelItems,
        // "nonFuelProducts": allNonFuelItems,
        "fuelStorage": fuelStorage,
        "nonFuelStock": nonFuelStock,
        "operationHours": [operationHours],
        "fuelPrice": fuelPrices,
        "dealerMargin": dealerMarginList,
        "adminApprovals": [
          ...approvalState.selectedApproval,
          ...approvalState.selectedCustomApproval,
        ].join(','),
        "paymentMethod": [
          ...approvalState.selectedTransaction,
          ...approvalState.selectedCustomTransaction,
        ].join(','),
        "yesterdayClosingBalance" :closingbalance??0
      };

      Utils.printLog("Submitting JSON data: $body");

      final params = {
        "jsonData": body,
        "url": NetworkUrl.createInitialSetup,
      };

      final response =
          await ref.read(initialSetupRequestProvider(params).future);

      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(
          message ?? StringsUtil.SOMETHING_WENT_WRONG,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);

      setState(() => _isLoading = false);

      if (statusCode == 200) {
        await SharedPreferenceUtils.saveDataInSF(
            StringsUtil.ISINITIALSETUP, true);
        NavUtil.clearAndNavigateTo(
          // ignore: use_build_context_synchronously
          context,
          const DispensingUnitListScreen(isFirstTime: true),
        );
      }
    } catch (e, stackTrace) {
      debugPrint("Error during submission: $e");
      debugPrintStack(stackTrace: stackTrace);
      setState(() {
        _isLoading = false;
      });

      Utils.showToast("Something went wrong. Please check your entries.");
    }
  }

  List<Widget> _buildTransactionList(
      BuildContext context, List<String> transactions) {
    List<Widget> widgets = [];

    for (int i = 0; i < transactions.length; i++) {
      final isLast = i == transactions.length - 1;
      widgets.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : const Border(
                    bottom: BorderSide(
                      width: 0.5,
                      color: Color(0xFFC6C6C6),
                    ),
                  ),
          ),
          child: Text(
            transactions[i],
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  List<Widget> _buildSalesMargins(
      BuildContext context, Map<String, String> margins) {
    final validMargins =
        margins.entries.where((entry) => entry.value.isNotEmpty).toList();

    List<Widget> widgets = [];
    for (int i = 0; i < validMargins.length; i++) {
      final entry = validMargins[i];
      widgets.add(infoTile(context, entry.key, entry.value));
      if (i != validMargins.length - 1) {
        widgets.add(const DividerWidget());
      }
    }
    return widgets;
  }

  List<Widget> _buildAdminApprovalList(
      BuildContext context, List<String> approvals) {
    List<Widget> widgets = [];

    for (int i = 0; i < approvals.length; i++) {
      final isLast = i == approvals.length - 1;
      widgets.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : const Border(
                    bottom: BorderSide(
                      width: 0.5,
                      color: Color(0xFFC6C6C6),
                    ),
                  ),
          ),
          child: Text(
            approvals[i],
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  Map<String, dynamic> _buildOperationHours(
      List<ShiftTime> shiftTimes, BuildContext context) {
    return {
      "shift1Start": shiftTimes[0].startTime?.format(context) ?? "",
      "shift1End": shiftTimes[0].endTime?.format(context) ?? "",
      "shift2Start": shiftTimes[1].startTime?.format(context) ?? "",
      "shift2End": shiftTimes[1].endTime?.format(context) ?? "",
      "shift3Start": shiftTimes[2].startTime?.format(context) ?? "",
      "shift3End": shiftTimes[2].endTime?.format(context) ?? "",
    };
  }

  List<Map<String, dynamic>> _buildFuelStorage(List<FuelTank> tanks) {
    return tanks
        .where((tank) =>
            int.tryParse(tank.tankNo) != null &&
            int.tryParse(tank.tankCapacity) != null &&
            int.tryParse(tank.availableFuel) != null)
        .map((tank) => {
              "fuelType": tank.fuelType,
              "tankNumber": int.tryParse(tank.tankNo) ?? 0,
              "tankCapacity": int.tryParse(tank.tankCapacity) ?? 0,
              "currentStock": int.tryParse(tank.availableFuel) ?? 0,
            })
        .toList();
  }

  List<Map<String, dynamic>> _buildNonFuelStock(
      List<NonFuelStockItemModel> items) {
    return items
        .where((item) =>
            int.tryParse(item.stockQuantity) != null &&
            int.tryParse(item.price) != null)
        .map((item) => {
              "category": item.selectedCategory,
              "productType": item.productType,
              "productName": item.selectedBrand,
              "quantity": int.tryParse(item.stockQuantity) ?? 0,
              // "expirationDate": item.expirationDate,
              "expirationDate": item.expirationDate != null
                  ? DateFormat('dd/MM/yyyy').format(item.expirationDate!)
                  : null,
              "price": int.tryParse(item.price) ?? 0,
            })
        .toList();
  }

  List<Map<String, dynamic>> _buildFuelPrices(List<FuelPriceModel> prices) {
    return prices
        .where((p) => p.price.text.isNotEmpty)
        .map((p) => {
              "fuelType": p.fuelType,
              "price": p.price.text,
            })
        .toList();
  }

  List<Map<String, dynamic>> _buildDealerMargins(Map<String, String> margins) {
    return margins.entries
        .where((entry) =>
            entry.value.isNotEmpty && double.tryParse(entry.value) != null)
        .map((entry) => {
              "fuelType": entry.key,
              "number": double.tryParse(entry.value),
            })
        .toList();
  }

  Widget buildSectionCard(String sectionTitle, List<Widget> content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sectionTitle,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          const SizedBox(height: 12),
          ...content,
        ],
      ),
    );
  }

  Widget infoTile(BuildContext context, String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(
            title,
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
          )),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value?.isNotEmpty == true ? value! : "N/A",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoTileDetail(BuildContext context, String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14)),
          Text(
            value?.isNotEmpty == true ? value! : "N/A",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
          const DividerWidget()
        ],
      ),
    );
  }
}
