import 'dart:convert';

import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';

class NonFuelStockGroupedView extends ConsumerStatefulWidget {
  const NonFuelStockGroupedView({super.key});

  @override
  ConsumerState<NonFuelStockGroupedView> createState() =>
      _NonFuelStockGroupedViewState();
}

class _NonFuelStockGroupedViewState
    extends ConsumerState<NonFuelStockGroupedView> {
  int selectedCategoryIndex = 0;
  bool _isLoading = false;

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
      data: (response) => _buildGroupedView(response),
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(child: Text("Error: $err")),
    );
  }

  Widget _buildGroupedView(ViewNonFuleStockLevelModel response) {
    final groups = response.nonFuelStockList ?? [];
    if (groups.isEmpty) {
      return const Center(child: Text("No non-fuel stock found"));
    }

    final safeIndex =
        selectedCategoryIndex >= groups.length ? 0 : selectedCategoryIndex;
    final selectedCategory = groups[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryTabs(groups),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: group.productType?.map((type) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    children: type.product?.map((product) {
                          return NonFuelCard(
                            title: type.productType ?? '',
                            subtitle: product.productName ?? '',
                            quantity: product.quantity ?? 0,
                            price:
                                "₹ ${product.price?.toStringAsFixed(0) ?? '0'}",
                            onEdit: () => _openBottomSheet(product),
                            onRemove: () => _confirmDelete(product.id),
                          );
                        }).toList() ??
                        [],
                  ),
                  const SizedBox(height: 24),
                ],
              );
            }).toList() ??
            [],
      ),
    );
  }

  void _openBottomSheet(dynamic product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_20),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddStockLevelBottomSheet(
          selectedLeaveType: 'Non-fuel Stock',
          isEdit: true,
          nonFuelStock: product,
        ),
      ),
    );
  }

  void _confirmDelete(int? id) {
    if (id == null) return;

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: () async {
        try {
          setState(() => _isLoading = true);
          final params = {"id": id, "fuelType": "Non-fuel"};
          final response = await ref.read(deleteApiProvider(params).future);

          final msg = response.message?.isNotEmpty == true
              ? response.message
              : response.error;

          if (msg != null && msg.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Utils.showToasts(msg, context, ToastGravity.CENTER);
              ref.invalidate(getNonFuelStockLevelsProvider);
            });
          }
        } catch (e) {
          Utils.printLog("Error deleting non-fuel stock: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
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
                      quantity.toString(),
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
            right: 0,
            top: 0,
            child: Utils.buildPopupMenus(
              color: Constant.BLACK_PRIMARY,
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
