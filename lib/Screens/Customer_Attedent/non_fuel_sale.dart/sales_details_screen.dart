import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/collapse_and_expand_list.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_non_fuel_sale_model.dart';

class SalesDetailsScreen extends ConsumerStatefulWidget {
  final String date;
  const SalesDetailsScreen({super.key, required this.date});

  @override
  ConsumerState<SalesDetailsScreen> createState() => _SalesDetailsScreenState();
}

class _SalesDetailsScreenState extends ConsumerState<SalesDetailsScreen> {
  final Map<String, bool> _expandedProductType = {};
  String? selectedCategory;
  int loginUserId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeUser();
  }

  Future<void> _initializeUser() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() => _isInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) return Center(child: ColorLoader3());

    final params = jsonEncode({
      'soldDate': widget.date,
      'userId': loginUserId,
      'partUrl': "efuel/nonfuelsale/soldnonfuelproduct",
    });

    final nonFuelSaleDetails = ref.watch(getNonFuelSaleProvider(params));

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: nonFuelSaleDetails.when(
          data: (data) => _buildBody(context, data ?? []),
          loading: () => Center(child: ColorLoader3()),
          error: (err, _) =>
              Center(child: Text("$err", style: _errorTextStyle(context))),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () => NavUtil.onBackPressed(context),
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: "Sales Details",
      backgroundColor: Constant.WHITE_SECONDARY,
    );
  }

  Widget _buildBody(
      BuildContext context, List<ViewNonFuleSaleModel> categories) {
    if (categories.isEmpty) {
      return const Center(child: Text("No data available."));
    }

    selectedCategory ??= categories.first.category;

    final selectedCategoryData = categories.firstWhere(
      (c) => c.category == selectedCategory,
      orElse: () => categories.first,
    );

    final totalAmount = _calculateTotalAmount(categories);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildDateHeader(context),
          const SizedBox(height: 10),
          _buildTotalAmountCard(context, totalAmount),
          const SizedBox(height: 10),
          _buildCategoryChips(categories),
          const SizedBox(height: 10),
          _buildProductList(selectedCategoryData),
        ],
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        widget.date,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_24,
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard(BuildContext context, double total) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildText(context, "Total Amount", FontWeight.w500, 16),
          _buildText(context, ":", FontWeight.w500, 16),
          _buildText(
              context, "₹ ${total.toStringAsFixed(2)}", FontWeight.w600, 24),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(List<ViewNonFuleSaleModel> categories) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: categories.map((e) {
          final isSelected = e.category == selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => selectedCategory = e.category),
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_10, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isSelected ? Constant.BLACK_PRIMARY : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                  border:
                      Border.all(color: const Color(0xFFC6C6C6), width: 0.5),
                ),
                child: Center(
                  child: Text(
                    e.category ?? '',
                    style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.WHITE_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      // Constant.FON
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductList(ViewNonFuleSaleModel category) {
    final types = category.productType ?? [];

    return Expanded(
      child: ListView.builder(
        itemCount: types.length,
        itemBuilder: (context, index) {
          final pt = types[index];
          final ptKey = "${category.category}_${pt.productType}";
          final isExpanded = _expandedProductType[ptKey] ?? false;

          return Container(
            margin: const EdgeInsets.only(left: 3),
            decoration: const BoxDecoration(
              border: Border(
                  bottom:
                      BorderSide(color: Constant.BLACK_SECONDARY, width: 0.5)),
            ),
            child: Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Constant.transparent),
              child: ExpandableProductTile(
                title: "${pt.productType} (${pt.product?.length ?? 0})",
                isExpanded: isExpanded,
                onToggle: () {
                  setState(() {
                    _expandedProductType.clear();
                    _expandedProductType[ptKey] = !isExpanded;
                  });
                },
                children: List.generate(pt.product?.length ?? 0, (i) {
                  final product = pt.product![i];
                  final isLast = i == (pt.product!.length - 1);

                  return Column(
                    children: [
                      _buildProductDetailCard(product),
                      if (!isLast) const DividerWidget()
                    ],
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductDetailCard(NonFuelProduct product) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow("Product Name", product.productName ?? "N/A"),
          const DividerWidget(),
          _buildRow("Quantity Sold", product.uomQty?.toString() ?? "0"),
          const DividerWidget(),
          _buildRow("Payment Type", product.paymentType ?? "N/A"),
          const DividerWidget(),
          _buildRow(
              "Total Amount", "₹ ${product.total?.toStringAsFixed(0) ?? "0"}"),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
            child: _buildText(context, label, FontWeight.w400,
                Constant.CONTAINER_SIZE_14, Constant.BLACK_SECONDARY)),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: _buildText(
                context, value, FontWeight.w500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      ],
    );
  }

  Text _buildText(
      BuildContext context, String text, FontWeight weight, double size,
      [Color? color]) {
    return Text(
      text,
      style: AppStyles.customTextStyle(
        context,
        color ?? Constant.BLACK_PRIMARY,
        weight,
        size,
      ),
    );
  }

  double _calculateTotalAmount(List<ViewNonFuleSaleModel> categories) {
    return categories.fold(0.0, (sum, category) {
      return sum +
          (category.productType ?? []).fold(0.0, (subSum, pt) {
            return subSum +
                (pt.product ?? []).fold(0.0, (innerSum, p) {
                  return innerSum + (p.total?.toDouble() ?? 0.0);
                });
          });
    });
  }

  TextStyle _errorTextStyle(BuildContext context) {
    return AppStyles.customTextStyle(
      context,
      Constant.BLACK_PRIMARY,
      FontWeight.w500,
      Constant.CONTAINER_SIZE_16,
    );
  }
}
