import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register/create_density_register.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_details_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class RegisteredDensityList extends ConsumerStatefulWidget {
  const RegisteredDensityList({super.key});

  @override
  ConsumerState<RegisteredDensityList> createState() =>
      _RegisteredDensityListState();
}

class _RegisteredDensityListState extends ConsumerState<RegisteredDensityList> {
  String selectedMonth = "All";
  int? petrolPumpId;
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _fetchPetrolPumpId();
  }

  Future<void> _fetchPetrolPumpId() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    _isInitialized = true;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'partUrl': "${NetworkUrl.densitylistUrl}$petrolPumpId",
    });

    final densityAsync = ref.watch(getDensityListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getDensityListProvider);
        },
        child: Scaffold(
          appBar: CustomAppBar(
            leading: IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
              onPressed: () => NavUtil.navigateToPushScreen(
                  context, const DashboardScreen()),
            ),
            title: "Density Register",
            backgroundColor: Constant.WHITE_SECONDARY,
            actions: [
              IconButton(
                icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
                onPressed: () => _showDownloadDialog(context),
              )
            ],
          ),
          backgroundColor: Constant.WHITE_SECONDARY,
          body: Column(
            children: [
              _buildMonthSelector(),
              Expanded(
                child: densityAsync.when(
                  loading: () => Center(child: ColorLoader3()),
                  error: (_, __) => _buildErrorState(context),
                  data: (data) => _buildDensityList(context, data),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: ListUtil.monthList.length + 1,
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final monthName = isAll ? "All" : ListUtil.monthList[index - 1];
          final isSelected = selectedMonth == monthName;

          return GestureDetector(
            onTap: () => setState(() => selectedMonth = monthName),
            child: Container(
              alignment: Alignment.center,
              margin: EdgeInsets.symmetric(
                  horizontal: Constant.SIZE_10, vertical: Constant.SIZE_08),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? Constant.GREEN_PRIMARY
                        : Constant.transparent,
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                monthName,
                style: AppStyles.customTextStyle(
                  context,
                  isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) => Center(
        child: Text(
          "Error loading data",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      );

  Widget _buildDensityList(BuildContext context, DensityList data) {
    final fullList = <String, List<Map<String, String>>>{};
    for (var entry in data.dataByMonth.entries) {
      fullList[entry.key] = entry.value
          .map((e) => {
                'date': e.date ?? '',
                'status': e.status ?? '',
                'user': e.user ?? '',
              })
          .toList();
    }
    final filteredData = selectedMonth == "All"
        ? fullList
        : {
            for (var k in fullList.keys)
              if (k.toLowerCase().contains(selectedMonth.toLowerCase()))
                k: fullList[k]!
          };

    // final filteredData = selectedMonth == "All"
    //     ? fullList
    //     : {
    //         "$selectedMonth-2025".toUpperCase():
    //             fullList["$selectedMonth-2025".toUpperCase()] ?? []
    //       };

    if (filteredData.isEmpty || filteredData.values.every((e) => e.isEmpty)) {
      return Center(
        child: Text(
          "No Data Found",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 8, left: 5, right: 5),
      children: filteredData.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              decoration: AppStyles.listCardHeaderContainerDecoration(context),
              child: Text(
                entry.key,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
            ...entry.value.map((sale) => _buildDensityItem(context, sale)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildDensityItem(BuildContext context, Map<String, String> sale) {
    final isPending = sale['status'] == "Not Submitted";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8),
      child: GestureDetector(
        onTap: () {
          ref.invalidate(densityRegisterProvider);
          if (isPending) {
            NavUtil.navigateToPushScreen(
                context,
                CreateDensityRegisterPage(
                  isEdit: false,
                  selectedDate: sale['date']!,
                ));
          } else {
            NavUtil.navigateToPushScreen(
              context,
              DensityDetailsScreen(
                  date: sale['date']!, createdby: sale['user']),
            );
          }
        },
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context).copyWith(
            color: isPending ? const Color(0xFFF3F3F3) : null,
          ),
          child: ListTile(
            title: Text(
              sale['date']!,
              style: AppStyles.customTextStyle(
                context,
                isPending ? Constant.RED_PRIMARY : Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            subtitle: isPending
                ? null
                : Text(
                    sale['user'] ?? '',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
            trailing: isPending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        sale['status']!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.RED_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
                    ],
                  )
                : SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ),
        ),
      ),
    );
  }

  void _showDownloadDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) => const DateRangeBottomSheet(screenFrom: "density"),
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }
}
