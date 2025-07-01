import 'package:efuelsoft/common/app_imports.dart';

class AdminCreditListScreen extends ConsumerStatefulWidget {
  const AdminCreditListScreen({super.key});

  @override
  ConsumerState<AdminCreditListScreen> createState() =>
      _AdminCreditListScreenState();
}

enum CreditTab { customerList, creditHistory }

class _AdminCreditListScreenState extends ConsumerState<AdminCreditListScreen> {
  CreditTab selectedTab = CreditTab.customerList;

  // String? _searchWord;
  final TextEditingController _searchWord = TextEditingController();

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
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
        title: Center(
          child: Text(
            "Credit",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        leading: const IconButton(
          icon: SizedBox.shrink(),
          onPressed: null,
        ),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                isScrollControlled: true,
                builder: (context) =>
                    const DateRangeBottomSheet(screenFrom: "credit"),
              );
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() => selectedTab = CreditTab.customerList);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedTab == CreditTab.customerList
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        'Customers List',
                        style: AppStyles.customTextStyle(
                          context,
                          selectedTab == CreditTab.customerList
                              ? Constant.WHITE_PRIMARY
                              : Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_18,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() => selectedTab = CreditTab.creditHistory);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedTab == CreditTab.creditHistory
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        'Credit History',
                        style: AppStyles.customTextStyle(
                          context,
                          selectedTab == CreditTab.creditHistory
                              ? Constant.WHITE_PRIMARY
                              : Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSearchBar(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: selectedTab == CreditTab.customerList
                  ? buildCustomerList()
                  : buildCreditHistory(),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
        ),
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {
          NavUtil.navigateToPushScreen(
            context,
            const AddCreditCustomerScreen(isEdit: false),
          );
        },
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(3, ref, context),
    );
  }

  // Customer list widget
  Widget buildCustomerList() {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCreditCustomerListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return Center(
                  child: Text(
                "No Credit Customer Available",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ));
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
                  "No Credit Customer Available for ${_searchWord.text}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    final customer = filteredData[index];
                    return CustomerCard(
                      customerData: customer,
                      name: customer.customerName ?? '',
                      company: customer.companyName?.isNotEmpty == true
                          ? customer.companyName
                          : null,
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
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        );
  }

  // Credit history widget (replace stub data with provider if needed)
  Widget buildCreditHistory() {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCreditListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Credit History Available"));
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
                key: const ValueKey('creditHistory'),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final history = data[index];
                    return CreditHistoryCard(
                      title: history.customerName ?? '',
                      amount: history.createdDate ?? '',
                      date: history.status ?? '',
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
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        );
  }

  Widget _buildSearchBar() {
    return TextField(
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      keyboardType: TextInputType.visiblePassword,
      controller: _searchWord,
      onChanged: (value) {
        // ref.read(searchQueryProvider.notifier).state = value;
      },
      decoration: InputDecoration(
        prefixIcon: IconButton(
          icon: SvgPicture.asset(
            ImageAndSvgUtils.SEARCH_SVG,
            color: const Color(0xFF666666),
          ),
          onPressed: () {},
        ),
        // suffixIcon: IconButton(
        //   icon: SvgPicture.asset(
        //     ImageAndSvgUtils.FILTER_SVG,
        //     color: const Color(0xFF666666),
        //   ),
        //   onPressed: () {
        //     showModalBottomSheet(
        //       context: context,
        //       isScrollControlled: true,
        //       shape: const RoundedRectangleBorder(
        //         borderRadius: BorderRadius.vertical(
        //           top: Radius.circular(16),
        //         ),
        //       ),
        //       builder: (context) => FilterBottomSheet(),
        //     );
        //   },
        // ),

        suffixIcon: (_searchWord.text.isNotEmpty)
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CLOSE_SVG,
                  color: const Color(0xFF666666),
                ),
                onPressed: () {
                  _searchWord.clear();
                  // ref.invalidate(searchQueryProvider);
                },
              )
            : const SizedBox(),

        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        hintText: "Search by Customer Name",
        hintStyle: AppStyles.customTextStyle(
          context,
          const Color(0xFFC6C6C6),
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
        filled: true,
        fillColor: Constant.WHITE_PRIMARY,
        // Default Border
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF666666),
            width: 0.3,
          ),
        ),

        // Focused Border (When clicked)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF007A4D), // Green Border when focused
            width: 1.5,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF666666),
            width: 0.2, // Reduced width
          ),
        ),
      ),
    );
  }
}

class CreditHistoryCard extends StatelessWidget {
  final String title;
  final String amount;
  final String date;

  const CreditHistoryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      // padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardContainerDecoration(context),
      // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          'Date: $date',
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF666666),
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        trailing: Text(
          amount,
          style: AppStyles.customTextStyle(
            context,
            Constant.GREEN_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        onTap: () {},
      ),
    );
  }
}

class CustomerCard extends ConsumerWidget {
  final String name;
  final String? company;
  final CreditApprovalListModel customerData;

  const CustomerCard(
      {super.key,
      required this.name,
      this.company,
      required this.customerData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        title: Text(
          name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: company != null
            ? Text(
                company!,
                style: AppStyles.customTextStyle(
                  context,
                  const Color(0xFF666666),
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ref.invalidate(getCreditCustomerDetailsProvider);
          ref.invalidate(addCreditCustomerFormProvider);
          ref.invalidate(getAllTransactionProvider);

          NavUtil.navigateToPushScreen(
              context, TransactionDetailsScreen(customerData: customerData));
        },
      ),
    );
  }
}
