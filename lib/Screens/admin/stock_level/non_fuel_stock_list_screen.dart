import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_provider.dart';

class NonFuelStockGroupedView extends ConsumerStatefulWidget {
  const NonFuelStockGroupedView({super.key});

  @override
  ConsumerState<NonFuelStockGroupedView> createState() =>
      _NonFuelStockGroupedViewState();
}

class _NonFuelStockGroupedViewState
    extends ConsumerState<NonFuelStockGroupedView> {
  int selectedCategoryIndex = 0;
  final TextEditingController _searchWord = TextEditingController();

  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId ?? 0;
      petrolPumpId = pumpId ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allNonFuelStockUrl,
    });

    final asyncValue = ref.watch(getNonFuelStockLevelsProvider(params));

    return asyncValue.when(
      data: (response) => Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: SearchBarWidget(
              placeholder: "Search product name, type, or price",
              controller: _searchWord,
              onChanged: (_) => setState(() {}),
            ),
          ),
          _buildGroupedView(response),
        ],
      ),
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }

  Widget _buildGroupedView(ViewNonFuleStockLevelModel response) {
    final allGroups = response.nonFuelStockList ?? [];
    final searchTerm = _searchWord.text.trim().toLowerCase();

    List<NonFuelStockList> filteredGroups = allGroups
        .map((group) {
          final filteredTypes = group.productType
              ?.map((type) {
                final typeMatch =
                    type.productType?.toLowerCase().contains(searchTerm) ??
                        false;

                final filteredProducts = type.product?.where((product) {
                  final name = product.productName?.toLowerCase() ?? '';
                  final price = product.price?.toString() ?? '';
                  return name.contains(searchTerm) ||
                      price.contains(searchTerm);
                }).toList();

                if (typeMatch ||
                    (filteredProducts != null && filteredProducts.isNotEmpty)) {
                  return NonProductType(
                    productType: type.productType,
                    product: filteredProducts?.isNotEmpty == true
                        ? filteredProducts
                        : type.product,
                  );
                }
                return null;
              })
              .whereType<NonProductType>()
              .toList();

          if ((filteredTypes != null && filteredTypes.isNotEmpty)) {
            return NonFuelStockList(
              category: group.category,
              productType: filteredTypes,
            );
          }

          return null;
        })
        .whereType<NonFuelStockList>()
        .toList();

    if (filteredGroups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            "No products found",
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_PRIMARY, FontWeight.w500, 20),
          ),
        ),
      );
    }

    final safeIndex = selectedCategoryIndex >= filteredGroups.length
        ? 0
        : selectedCategoryIndex;
    final selectedCategory = filteredGroups[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryTabs(filteredGroups),
        const SizedBox(height: 16),
        _buildProductList(selectedCategory),
      ],
    );
  }

  Widget _buildCategoryTabs(List<NonFuelStockList> groups) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final isSelected = index == selectedCategoryIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategoryIndex = index;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                padding: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? Constant.BLACK_PRIMARY
                          : Constant.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  groups[index].category ?? '',
                  style: AppStyles.customTextStyle(
                    context,
                    isSelected
                        ? Constant.BLACK_PRIMARY
                        : Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ).copyWith(height: 1.0),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductList(NonFuelStockList group) {
    // Flatten all products under the selected category
    final allProducts =
        group.productType?.expand((type) => type.product ?? []).toList() ?? [];

    if (allProducts.isEmpty) {
      return const Center(child: Text("No products available"));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: AppStyles.cardContainerDecoration(context),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: allProducts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
        ),
        itemBuilder: (context, index) {
          final product = allProducts[index];
          return NonFuelCard(
            title: product.productType ?? '',
            subtitle: product.productName ?? '',
            quantity: product.quantity ?? 0,
            price: "₹ ${product.price?.toStringAsFixed(0) ?? '0'}",
            onEdit: () => _openBottomSheet(product),
            onRemove: () => _confirmDelete(
                product.id, product.productType, product.productName),
          );
        },
      ),
    );
  }

  void _openBottomSheet(dynamic product) {
    ref.invalidate(fuelAndNonFuelStockProvider);

    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: AddStockLevelBottomSheet(
        selectedLeaveType: 'Non-fuel Stock',
        isEdit: true,
        nonFuelStock: product,
      ),
    );
  }

  void _confirmDelete(int? id, String productType, String productName) {
    if (id == null) return;

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to remove $productType ($productName)? This action will impact related reports and analytics.",
      onConfirm: () async {
        try {
          ref.read(deleteStockLoadingProvider.notifier).state = true;

          final params = {"id": id, "fuelType": "Non-fuel"};
          final response = await ref.read(deleteApiProvider(params).future);

          final msg = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (msg != null && msg.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Utils.showToasts(msg, context, ToastGravity.CENTER);
              ref.invalidate(getNonFuelStockLevelsProvider);
              ref.read(deleteStockLoadingProvider.notifier).state = false;
            });
          }
        } catch (e) {
          ref.read(deleteStockLoadingProvider.notifier).state = false;

          Utils.printLog("Error deleting non-fuel stock: $e");
        } finally {
          ref.read(deleteStockLoadingProvider.notifier).state = false;
        }
      },
    );
  }
}

class NonFuelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double quantity;
  final String price;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const NonFuelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.quantity,
    required this.price,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      quantity.toInt().toString(),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    Text(
                      price,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: -5,
            top: -10,
            child: Utils.buildPopupMenus(
              color: Constant.GREEN_PRIMARY.withOpacity(0.8),
              context: context,
              isShowIconVeritcal: true,
              menuItems: [
                PopupMenuEntryData(
                  label: 'Edit',
                  iconAsset: ImageAndSvgUtils.EDIT_SVG,
                  value: 'edit',
                  onTap: () {
                    onEdit();
                  },
                ),
                PopupMenuEntryData(
                  label: 'Remove',
                  iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                  value: 'remove',
                  onTap: () {
                    onRemove();
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
