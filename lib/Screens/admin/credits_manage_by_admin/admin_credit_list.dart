import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class AdminCreditListScreen extends ConsumerStatefulWidget {
  const AdminCreditListScreen({super.key});

  @override
  ConsumerState<AdminCreditListScreen> createState() =>
      _AdminCreditListScreenState();
}

enum CreditTab { customerList, creditHistory }

class _AdminCreditListScreenState extends ConsumerState<AdminCreditListScreen> {
  CreditTab selectedTab = CreditTab.customerList;

  final List<Map<String, String>> stubCustomers = [
    {'name': 'Kiran Kumar', 'company': 'Company Name'},
    {'name': 'Suresh', 'company': ''},
    {'name': 'Shreedhar', 'company': 'Company Name'},
  ];

  final List<Map<String, String>> stubCreditHistory = [
    {'title': 'Kiran Kumar', 'amount': '₹1,200', 'date': '01 Apr 2024'},
    {'title': 'Suresh', 'amount': '₹800', 'date': '28 Mar 2024'},
    {'title': 'Shreedhar', 'amount': '₹3,000', 'date': '25 Mar 2024'},
  ];

  // String? _searchWord;
  final TextEditingController _searchWord = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   centerTitle: true,
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   title: const Text(
      //     'Credit',
      //     style: TextStyle(
      //         fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
      //   ),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.download_outlined, color: Colors.green),
      //       onPressed: () {},
      //     ),
      //   ],
      // ),

      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Credit",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            // NavUtil.navigateToPushScreen(
            //     context, AdminD());
            NavUtil.onBackPressed(context);
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {},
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
              child: AnimatedSwitcher(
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
                  key: ValueKey(selectedTab),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: selectedTab == CreditTab.customerList
                      ? ListView.builder(
                          key: const ValueKey('customerList'),
                          itemCount: stubCustomers.length,
                          itemBuilder: (context, index) {
                            final customer = stubCustomers[index];
                            return CustomerCard(
                              name: customer['name'] ?? '',
                              company: customer['company']?.isNotEmpty == true
                                  ? customer['company']
                                  : null,
                            );
                          },
                        )
                      : ListView.builder(
                          key: const ValueKey('creditHistory'),
                          itemCount: stubCreditHistory.length,
                          itemBuilder: (context, index) {
                            final history = stubCreditHistory[index];
                            return CreditHistoryCard(
                              title: history['title'] ?? '',
                              amount: history['amount'] ?? '',
                              date: history['date'] ?? '',
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
        ),
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {},
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(3, ref, context),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      // onSubmitted: (value) {
      //   Utils.printLog("selectedsearchData ::: $value ");
      //   ref.read(selectedsearchData.notifier).state = value;
      //   final String searchedWord = ref.watch(selectedsearchData);
      //   Utils.printLog("SEARCHWORD  ::::::::: $searchedWord");
      //   ref.invalidate(getCreditCustomerListProvider(searchedWord));
      // },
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

class CustomerCard extends StatelessWidget {
  final String name;
  final String? company;

  const CustomerCard({super.key, required this.name, this.company});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      // padding: const EdgeInsets.all(10),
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
        onTap: () {},
      ),
    );
  }
}
