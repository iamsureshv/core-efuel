import 'package:efuelsoft/common/app_imports.dart';

class ProductWithType {
  final String productType;
  final Product product;

  ProductWithType(this.productType, this.product);
}

final totalNonFuelSaleAmountProvider = StateProvider<double>((ref) => 0.0);

class CreateNonFuelDetails extends ConsumerStatefulWidget {
  const CreateNonFuelDetails(
      {super.key, required this.saleDate, required this.screenName});
  final String? saleDate;
  final String? screenName;
  @override
  NonFuelSalescalculationDetailsState createState() =>
      NonFuelSalescalculationDetailsState();
}

class NonFuelSalescalculationDetailsState
    extends ConsumerState<CreateNonFuelDetails> {
  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    String? apiDate;
    if (widget.saleDate != null && widget.saleDate!.isNotEmpty) {
      final parsedDate = DateFormat("dd/MM/yyyy").parse(widget.saleDate!);
      apiDate = DateFormat("dd-MM-yyyy").format(parsedDate);
    }

    var params = jsonEncode({
      'partUrl':
          "efuel/nonfuelsale/soldallnonfuelproduct?petrolPumpId=$petrolPumpId&soldDate=$apiDate",
    });

    final nonFuelSaleDetails = ref.watch(getcreateNonFueldetails(params));
    // ref.invalidate(nonFuelSaleDataProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // ✅ Instead do this only once when data changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // only update provider after build is complete
        ref.invalidate(nonFuelSaleDataProvider);
        ref.read(nonFuelSaleDataProvider.notifier).state =
            nonFuelSaleDetails.value;
      });
      //   ref.read(nonFuelSaleDataProvider.notifier).state =
      //       nonFuelSaleDetails.value;
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: nonFuelSaleDetails.when(
        loading: () => Center(child: ColorLoader3()),
        error: (error, _) => Center(child: Text("Error: $error")),
        data: (response) {
          final dataList = response.nonFuelSales ?? [];
          if (dataList.isEmpty) {
            return Center(
              child: Text(
                "No non-fuel sales data available.",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: dataList.length,
                  itemBuilder: (context, index) {
                    final category = dataList[index];
                    final List<ProductWithType> items = category.productType
                            ?.expand((pt) =>
                                pt.product
                                    ?.map((p) => ProductWithType(
                                        pt.productType ?? "", p))
                                    .toList() ??
                                [])
                            .toList()
                            .cast<ProductWithType>() ??
                        [];

                    // inside itemBuilder
                    final totalValue = items.fold<double>(
                      0,
                      (sum, item) => sum + (item.product.total ?? 0),
                    );

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      ref.read(totalNonFuelSaleAmountProvider.notifier).state =
                          totalValue;
                    });

                    return _buildSalesCard(
                      context,
                      title: category.category ?? "Unknown",
                      items: items,
                      total: totalValue,
                      ref: ref,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSalesCard(BuildContext context,
      {required String title,
      required List<ProductWithType> items,
      required double total,
      required WidgetRef ref}) {
    final iSeditnonfuelsaleCal = ref.watch(editnonfuelsaleCal);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20)),
                if (iSeditnonfuelsaleCal && widget.screenName != "Preview")
                  GestureDetector(
                    onTap: () {
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: title,
                        child: EditNonFuelProductBottomSheet(
                          header: title,
                          data: items,
                          isEdit: true,                          saleDate: widget.saleDate,                        ),
                      );
                    },
                    child: SvgPicture.asset(
                      ImageAndSvgUtils.EDIT_SVG,
                      height: 18,
                    ),
                  )
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                return Column(
                  children: [
                    _buildItemRow(
                      item.productType,
                      item.product.productName ?? "",
                      (item.product.uomQty ?? 0).toString(),
                      context,
                    ),
                    const DividerWidget(),
                  ],
                );
              }),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                Text(
                  "₹ ${total.toStringAsFixed(2)}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(
      String brand, String product, String qty, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                text: "$brand\n",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
                children: [
                  WidgetSpan(
                      child: SizedBox(height: Constant.CONTAINER_SIZE_18)),
                  TextSpan(
                    text: product,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            ":",
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                qty,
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
    );
  }
}
