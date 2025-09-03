// A polished, maintainable, and performance-refactored version of PurchaseListScreen in one file

import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_fuel_purchase_data.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_non_fuel_purchase_data.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';

class PurchaseListScreen extends ConsumerStatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  ConsumerState<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends ConsumerState<PurchaseListScreen> {
  final TextEditingController searchController = TextEditingController();

  String? selectedMonth;
  String? selectedStatus;

  int loginUserId = 0;
  int petrolPumpId = 0;

  final List<String> statusList = ["Fuel", "Non-fuel"];

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    petrolPumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final isLoading = ref.watch(loadingProvider);

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/purchase/purchaselist",
    });

    final purchaseListAsync = ref.watch(getPurchaseListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(context),
        backgroundColor: Constant.WHITE_SECONDARY,
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchBarWidget(
                    placeholder: "Search by Vendor Name and Invoice No",
                    controller: searchController,
                    onChanged: (p0) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Month",
                            items: ListUtil.monthList,
                            selectedValue: selectedMonth,
                            selectedFilter:
                                selectedMonth != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Month $value");
                              ref.read(selectedFilterProvider.notifier).state =
                                  value;
                              setState(() {
                                selectedMonth = value;
                              });
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.SIZE_10),
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Stock Type",
                            items: statusList,
                            selectedValue: selectedStatus,
                            selectedFilter:
                                selectedStatus != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Status $value");
                              ref.read(selectedStatusProvider.notifier).state =
                                  value;
                              setState(
                                () {
                                  selectedStatus = value;
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: purchaseListAsync.when(
                      data: (purchaseList) => _buildPurchaseList(
                          context, purchaseList, searchQuery),
                      loading: () => Center(child: ColorLoader3()),
                      error: (err, _) => Center(
                        child: Text("$err",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading) Center(child: ColorLoader3()),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
          ),
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            ref.invalidate(selectedImageProvider);
            ref.invalidate(fuelListProvider);
            ref.invalidate(invoiceProvider);
            ref.invalidate(invoiceFormProvider);

            NavUtil.navigateToPushScreen(
              context,
              const PurchaseTabScreen(
                isEdit: false,
                isSelected: PurchaseStockTab.fuel,
              ),
            );
          },
          child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
        ),
        bottomNavigationBar: Utils.buildBottomNavigationBar(4, ref, context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) => AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        centerTitle: true,
        leading: const Opacity(opacity: 0, child: SizedBox()),
        title: Text(
          "Purchase",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () => showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              isScrollControlled: true,
              builder: (context) =>
                  const DateRangeBottomSheet(screenFrom: "purchase"),
            ),
          )
        ],
      );

  Widget _buildPurchaseList(
    BuildContext context,
    List<PurchaseListModel> list,
    String searchQuery,
  ) {
    final filteredList = list
        .map((monthData) {
          final filteredPurchases = monthData.purchaseList?.where((purchase) {
            final matchesMonth = selectedMonth == null ||
                (monthData.month?.split("-").first.toLowerCase() ==
                    selectedMonth?.toLowerCase());
            final matchesStatus = selectedStatus == null ||
                purchase.purchaseReqType?.toLowerCase() ==
                    (selectedStatus == "Fuel" ? "fuel" : "non-fuel");
            final matchesSearch = searchQuery.isEmpty ||
                purchase.vendorName?.toLowerCase().contains(searchQuery) ==
                    true ||
                purchase.invoiceNo?.toLowerCase().contains(searchQuery) == true;
            return matchesMonth && matchesStatus && matchesSearch;
          }).toList()
            ?..sort((a, b) => DateFormat("dd-MM-yyyy")
                .parse(b.createdDate ?? "01-01-1970")
                .compareTo(DateFormat("dd-MM-yyyy")
                    .parse(a.createdDate ?? "01-01-1970")));

          return monthData.copyWith(purchaseList: filteredPurchases);
        })
        .where((e) => e.purchaseList?.isNotEmpty == true)
        .toList();

    // ✅ Sort the filteredList based on descending month order
    filteredList.sort((a, b) {
      final aDate = _parseMonthYear(a.month ?? '');
      final bDate = _parseMonthYear(b.month ?? '');
      return bDate.compareTo(aDate); // Descending order
    });

    if (filteredList.isEmpty) {
      return Center(
        child: Text(
          "No purchase available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final monthData = filteredList[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ),
            ...(monthData.purchaseList ?? []).map((request) => RequestCard(
                  creditId: request.purchaseId ?? 0,
                  name: request.vendorName ?? "Unknown Customer",
                  date: Utils.toSlashDateFormat(request.invoiceDate ?? "") ??
                      "Unknown Date",
                  category: request.purchaseReqType == "Non-fuel"
                      ? "Non-fuel"
                      : "Fuel",
                  phone: request.invoiceNo ?? "",
                ))
          ],
        );
      },
    );
  }

  DateTime _parseMonthYear(String monthYear) {
    try {
      final parts = monthYear.split('-');
      final monthName = parts[0];
      final year = parts.length > 1 ? int.tryParse(parts[1]) ?? 1970 : 1970;

      final month = DateFormat.MMMM().parse(monthName).month;
      return DateTime(year, month);
    } catch (e) {
      return DateTime(1970, 1); // fallback
    }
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
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? Constant.GREEN_SECONDARY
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
                      if (title == "Stock Type") {
                        setState(() {
                          ref.read(selectedStatusProvider.notifier).state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(
                          () {
                            selectedMonth = null;
                            ref.read(selectedFilterProvider.notifier).state =
                                '';
                          },
                        );
                      }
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
}

class RequestCard extends ConsumerWidget {
  final int creditId;
  final String name;
  final String date;
  final String category;
  final String phone;

  const RequestCard({
    required this.creditId,
    required this.name,
    required this.date,
    required this.category,
    required this.phone,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
      child: Container(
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
                phone,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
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
            Utils.printLog("selectedd r$category");
            ref.invalidate(selectedImageProvider);

            if (category == "Fuel") {
              ref.invalidate(getFuelPurchaseListProvider);
              ref.invalidate(invoiceProvider);
              ref.invalidate(invoiceFormProvider);
              NavUtil.navigateToPushScreen(
                  context,
                  FuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            } else {
              ref.invalidate(viewNonFuelPurchaseProvider);
              NavUtil.navigateToPushScreen(
                  context,
                  NonFuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            }
          },
        ),
      ),
    );
  }
}
