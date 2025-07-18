import 'package:efuelsoft/common/app_imports.dart';

class AdvanceSalaryListScreen extends ConsumerStatefulWidget {
  const AdvanceSalaryListScreen({super.key});

  @override
  AdvanceSalaryListScreenState createState() => AdvanceSalaryListScreenState();
}

class AdvanceSalaryListScreenState
    extends ConsumerState<AdvanceSalaryListScreen> {
  String searchQuery = '';
  String? selectedStatus;
  String? selectedDesignation;
  final TextEditingController _searchWord = TextEditingController();

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Advance Salary",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, const DashboardScreen());
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_24)),
                ),
                isScrollControlled: true,
                builder: (context) =>
                    const DateRangeBottomSheet(screenFrom: "salary"),
              );
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                children: [
                  _buildSearchBar(),
                ],
              ),
            ),
            Expanded(
              child: _buildEmployeeCard(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() => SearchBarWidget(
        placeholder: "Search by Customer Name",
        controller: _searchWord,
      );

  Widget _buildEmployeeCard() {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCreditCustomerListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            final filteredData = data.where((item) {
              return (item.createdBy
                          ?.toLowerCase()
                          .contains(_searchWord.text) ??
                      false) ||
                  (item.customerName
                          ?.toLowerCase()
                          .contains(_searchWord.text) ??
                      false);
            }).toList();

            if (filteredData.isEmpty) {
              return Center(
                child: Text(
                  "No Data Found",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              );
            }

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Padding(
                key: const ValueKey('customerList'),
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16),
                child: ListView.builder(
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    final customer = filteredData[index];
                    var name = customer.customerName ?? '';
                    var company = customer.companyName?.isNotEmpty == true
                        ? customer.companyName
                        : null;
                    return Container(
                      margin:
                          EdgeInsets.only(bottom: Constant.SIZE_10),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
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
                        subtitle: company != null
                            ? Text(
                                company,
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_SECONDARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_14),
                              )
                            : null,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          NavUtil.navigateToPushScreen(
                              context, const ViewSelecteUserSalaryScreen());
                        },
                      ),
                    );
                  },
                ),
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => Center(
            child: Text(
              "$err",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        );
  }
}
//347