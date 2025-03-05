import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final List<Map<String, dynamic>> featureItems = [
    {
      'icon': ImageAndSvgUtils.DENSITY_SVG,
      'label': 'Density',
      'color': Color(0xFFCBDBFF)
    },
    {
      'icon': ImageAndSvgUtils.SALES_SVG,
      'label': 'Sales',
      'color': Color(0xFFFFF1CB)
    },
    {
      'icon': ImageAndSvgUtils.STOCK_SVG,
      'label': 'Stock',
      'color': Color(0xFFCBEAFF)
    },
    {
      'icon': ImageAndSvgUtils.APPROVALS_SVG,
      'label': 'Approval',
      'color': Color(0xFFFFE1CB)
    },
  ];

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight,
        child: Column(
          children: [
            SizedBox(
              height: screenHeight * 0.40,
              child: Stack(
                children: [
                  Container(
                    height: screenHeight * 0.30,
                    padding: const EdgeInsets.only(bottom: 70),
                    decoration: const BoxDecoration(
                      color: Constant.GREEN_PRIMARY,
                    ),
                    child: Center(
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white),
                            onPressed: () {},
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                "Logo",
                                style: AppStyles.whiteHeadText(context),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 16,
                                backgroundImage: NetworkImage(
                                  "https://randomuser.me/api/portraits/men/45.jpg",
                                ),
                              ),
                              IconButton(
                                icon: SvgPicture.asset(
                                  ImageAndSvgUtils.NOTIFICATION_SVG,
                                  color: Constant.WHITE_PRIMARY,
                                ),
                                onPressed: () {},
                              ),
                              const SizedBox(width: 10),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: screenHeight * 0.18,
                    left: 16,
                    right: 16,
                    child: _buildRevenueCard(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const SizedBox(height: 46),
                      _buildFeatureButtons(context),
                      const SizedBox(height: 16),
                      _buildStockSection("Fuel Stock Levels", [
                        "MS / Tank 1\n19.12 KL",
                        "MS / Tank 2\n10 KL",
                        "XP 95\n5 KL"
                      ]),
                      const SizedBox(height: 16),
                      _buildStockSection(
                        "Non-fuel Stock",
                        [
                          "Motul\n7100 4T Synthetic\n57",
                          "Castrol\nMagnetic 5W-30\n20"
                        ],
                        addButton: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildRevenueCard(context) {
    return Container(
      width: double.infinity,
      // margin: EdgeInsets.only(top: 50),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: AppStyles.loginContainer(context),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Month",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.green)),
              Text("Week"),
              Text("Day"),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "₹ Total Revenue",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                  Text(
                    "756,564",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_24),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "⛽ Total Fuel Sales",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                  Text(
                    "74.34 KL",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_24),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Opening Balance",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
              Text(
                "₹ 34,500",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureButtons(context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: featureItems.map((feature) {
        return Column(
          children: [
            Container(
              height: 60,
              width: 67.75,
              decoration: BoxDecoration(
                color: feature['color']!,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                  onPressed: () {

                    NavUtil.navigateToPushScreen(
                        context, const AdminApprovalScreen());
                  },
                  icon: SvgPicture.asset(feature['icon']!)),
            ),
            const SizedBox(height: 8),
            Text(
              feature['label']!,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildStockSection(String title, List<String> items,
      {bool addButton = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text("View All", style: TextStyle(color: Colors.green)),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: items.map((item) {
              return Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4)
                  ],
                ),
                child: Text(item,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              );
            }).toList()
              ..add(
                addButton
                    ? Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 4)
                          ],
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.green, size: 30),
                      )
                    : Container(),
              ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), label: "Dashboard"),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: "Employees"),
        BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: "Credit"),
        BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart), label: "Purchase"),
      ],
    );
  }
}
