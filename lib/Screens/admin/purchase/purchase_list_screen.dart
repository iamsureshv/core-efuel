import 'package:efuelsoft/common/app_imports.dart';

class PurchaseListScreen extends ConsumerStatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  ConsumerState<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends ConsumerState<PurchaseListScreen> {
  final TextEditingController searchController = TextEditingController();

  String? selectedMonth;
  String? selectedStatus;
  bool _isInitialized = false;

  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _initUserDetails();
  }

  Future<void> _initUserDetails() async {
    loginUserId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    petrolPumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');
    _isInitialized = true;

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.purchaseListUrl,
    });

    final purchaseListAsync = ref.watch(getPurchaseListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getPurchaseListProvider);
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Constant.WHITE_SECONDARY,
          appBar: _buildAppBar(context),
          body: _buildBody(context, purchaseListAsync, searchQuery),
          floatingActionButton: _buildFAB(context),
          bottomNavigationBar: Utils.buildBottomNavigationBar(4, ref, context),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncValue<List<PurchaseListModel>> purchaseListAsync,
    String searchQuery,
  ) {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchField(),
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          _buildFilterRow(context),
          SizedBox(height: Constant.SIZE_08),
          Expanded(
            child: purchaseListAsync.when(
              data: (list) => _buildPurchaseList(context, list, searchQuery),
              loading: () => const Center(child: ColorLoader3()),
              error: (err, _) => Center(
                child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) => AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        centerTitle: true,
        leading: Opacity(opacity: Constant.SIZE_00, child: const SizedBox()),
        title: Text(
          StringsUtil.PURCHASE_TEXT,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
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
              builder: (_) =>
                  const DateRangeBottomSheet(screenFrom: "purchase"),
            ),
          ),
        ],
      );

  FloatingActionButton _buildFAB(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Constant.GREEN_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
      ),
      foregroundColor: Constant.WHITE_PRIMARY,
      onPressed: () {
        ref
          ..invalidate(selectedImageProvider)
          ..invalidate(fuelListProvider)
          ..invalidate(invoiceProvider)
          ..invalidate(invoiceFormProvider);

        NavUtil.navigateToPushScreen(
          context,
          const PurchaseTabScreen(
            isEdit: false,
            isSelected: PurchaseStockTab.fuel,
          ),
        );
      },
      child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_24),
    );
  }

  Widget _buildSearchField() {
    return SearchBarWidget(
      placeholder: StringsUtil.PURCHASE_SEARCH_TEXT,
      controller: searchController,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildSelectionField(
            context: context,
            title: "Select Month",
            items: ListUtil.monthList,
            selectedValue: selectedMonth,
            selectedFilter: selectedMonth != null,
            onItemSelected: (value) {
              ref.read(selectedFilterProvider.notifier).state = value;
              setState(() => selectedMonth = value);
            },
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: _buildSelectionField(
            context: context,
            title: "Stock Type",
            items: ListUtil.stockTypeList,
            selectedValue: selectedStatus,
            selectedFilter: selectedStatus != null,
            onItemSelected: (value) {
              ref.read(selectedStatusProvider.notifier).state = value;
              setState(() => selectedStatus = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPurchaseList(
    BuildContext context,
    List<PurchaseListModel> list,
    String searchQuery,
  ) {
    final filteredList = _getFilteredPurchases(list, searchQuery);

    if (filteredList.isEmpty) {
      return Center(
        child: Text(
          "No purchase available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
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
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
              color: Constant.GREEN_SECONDARY,
              child: Text(
                monthData.month ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ),
            ...(monthData.purchaseList ?? []).map(
              (request) => PurchaseListCard(
                creditId: request.purchaseId ?? 0,
                name: request.vendorName ?? "",
                date: Utils.toSlashDateFormat(request.invoiceDate ?? ""),
                category:
                    request.purchaseReqType == "Non-fuel" ? "Non-fuel" : "Fuel",
                phone: request.invoiceNo ?? "",
              ),
            ),
          ],
        );
      },
    );
  }

  List<PurchaseListModel> _getFilteredPurchases(
      List<PurchaseListModel> list, String query) {
    final lowerQuery = query.toLowerCase();

    final filteredList = list
        .map((monthData) {
          final filteredPurchases = monthData.purchaseList?.where((purchase) {
            final matchesMonth = selectedMonth == null ||
                (monthData.month?.split("-").first.toLowerCase() ==
                    selectedMonth?.toLowerCase());
            final matchesStatus = selectedStatus == null ||
                purchase.purchaseReqType?.toLowerCase() ==
                    (selectedStatus == "Fuel" ? "fuel" : "non-fuel");
            final matchesSearch = lowerQuery.isEmpty ||
                purchase.vendorName?.toLowerCase().contains(lowerQuery) ==
                    true ||
                purchase.invoiceNo?.toLowerCase().contains(lowerQuery) == true;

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

    filteredList.sort((a, b) {
      final aDate = _parseMonthYear(a.month ?? '');
      final bDate = _parseMonthYear(b.month ?? '');
      return bDate.compareTo(aDate);
    });

    return filteredList;
  }

  DateTime _parseMonthYear(String monthYear) {
    try {
      final parts = monthYear.split('-');
      final month = DateFormat.MMMM().parse(parts.first).month;
      final year = parts.length > 1 ? int.tryParse(parts[1]) ?? 1970 : 1970;
      return DateTime(year, month);
    } catch (_) {
      return DateTime(1970, 1);
    }
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool selectedFilter,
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
        height: Constant.CONTAINER_SIZE_40,
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_12,
          vertical: Constant.SIZE_10,
        ),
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
              child: Text(
                selectedValue ?? title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: selectedFilter
                  ? () {
                      if (title == "Stock Type") {
                        ref.read(selectedStatusProvider.notifier).state = '';
                        setState(() => selectedStatus = null);
                      } else {
                        ref.read(selectedFilterProvider.notifier).state = '';
                        setState(() => selectedMonth = null);
                      }
                    }
                  : null,
              child: SizedBox(
                height: Constant.SIZE_10,
                width: Constant.SIZE_10,
                child: SvgPicture.asset(selectedFilter
                    ? ImageAndSvgUtils.CLOSE_SVG
                    : ImageAndSvgUtils.ARROW_DOWN_SVG),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseListCard extends ConsumerWidget {
  final int creditId;
  final String name;
  final String date;
  final String category;
  final String phone;

  const PurchaseListCard({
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
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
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
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
              Text(
                date,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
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
                category,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_20),
              SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
            ],
          ),
          onTap: () => _handleCardTap(context, ref),
        ),
      ),
    );
  }

  void _handleCardTap(BuildContext context, WidgetRef ref) {
    ref.invalidate(selectedImageProvider);
    if (category == "Fuel") {
      ref
        ..invalidate(getFuelPurchaseListProvider)
        ..invalidate(invoiceProvider)
        ..invalidate(invoiceFormProvider);

      NavUtil.navigateToPushScreen(
        context,
        FuelPurchasePreviewScreen(purchaseId: creditId),
      );
    } else {
      ref.invalidate(viewNonFuelPurchaseProvider);
      NavUtil.navigateToPushScreen(
        context,
        NonFuelPurchasePreviewScreen(purchaseId: creditId),
      );
    }
  }
}
