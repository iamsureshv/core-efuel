import 'package:efuelsoft/common/app_imports.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> data;
  final List<String> fuelTabs;

  const DensityPreviewPage({
    Key? key,
    required this.data,
    required this.fuelTabs,
  }) : super(key: key);

  @override
  DensityPreviewState createState() => DensityPreviewState();
}

class DensityPreviewState extends ConsumerState<DensityPreviewPage> {
  bool loading = false;
  late String selectedTab;
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    selectedTab = widget.fuelTabs.isNotEmpty ? widget.fuelTabs[0] : '';
  }

  @override
  Widget build(BuildContext context) {
    final filteredData = widget.data
        .where((item) => item['selectedTab'] == selectedTab)
        .toList();

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Create Density Register",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      body: loading
          ? Center(child: ColorLoader3())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: Constant.SIZE_08),
                  child: _buildTabBar(context),
                ),
                Expanded(
                  child: filteredData.isEmpty
                      ? Center(
                          child: Text(
                            "No data available for $selectedTab",
                            style: AppStyles.customTextStyle(
                              context,
                              Colors.grey,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                          itemCount: filteredData.length,
                          itemBuilder: (context, index) {
                            final item = filteredData[index];
                            final List<dynamic> morningDensity =
                                item['morningDensity'] ?? [];
                            final Map<String, dynamic> receipt =
                                item['receipt'] ?? {};
                            final Map<String, dynamic> pre =
                                item['preDecantation'] ?? {};
                            final Map<String, dynamic> post =
                                item['postDecantation'] ?? {};
                            final String? remark = item['remark'];

                            return Column(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    morningDensity.length,
                                    (i) {
                                      final tank = morningDensity[i];
                                      return Padding(
                                        padding: EdgeInsets.only(
                                            bottom: Constant.CONTAINER_SIZE_16),
                                        child: _buildSectionCard(
                                          context,
                                          title: "Tank ${i + 1}",
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _buildRow("Observed Density",
                                                  tank['observedDensity']),
                                              _buildRow("Observed Temp",
                                                  tank['observedTemp']),
                                              _buildRow("Density at 15°C",
                                                  tank['densityAt15degCel']),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (morningDensity.isNotEmpty)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: List.generate(
                                      morningDensity.length,
                                      (i) {
                                        final tank = morningDensity[i];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              bottom:
                                                  Constant.CONTAINER_SIZE_16),
                                          child: _buildSectionCard(
                                            context,
                                            title: "Tank ${i + 1}",
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                _buildRow("Observed Density",
                                                    tank['observedDensity']),
                                                _buildRow("Observed Temp",
                                                    tank['observedTemp']),
                                                _buildRow("Density at 15°C",
                                                    tank['densityAt15degCel']),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                _buildSectionCard(
                                  context,
                                  title: "Receipt",
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildRow(
                                          "Chamber 1", receipt['chamber1']),
                                      _buildRow(
                                          "Chamber 2", receipt['chamber2']),
                                      _buildRow(
                                          "Chamber 3", receipt['chamber3']),
                                      _buildRow(
                                          "Chamber 4", receipt['chamber4']),
                                      _buildRow("Density 15°C (Challan)",
                                          receipt['density15DegCelPerChalan']),
                                    ],
                                  ),
                                ),
                                _buildSectionCard(
                                  context,
                                  title: "Pre-Decantation",
                                  child: Column(
                                    children: [
                                      _buildRow("Observed Density",
                                          pre['observedDensity']),
                                      _buildRow(
                                          "Observed Temp", pre['observedTemp']),
                                      _buildRow("Density at 15°C",
                                          pre['densityAt15degCel']),
                                    ],
                                  ),
                                ),
                                _buildSectionCard(
                                  context,
                                  title: "Post-Decantation",
                                  child: Column(
                                    children: [
                                      _buildRow("Observed Density",
                                          post['observedDensity']),
                                      _buildRow("Observed Temp",
                                          post['observedTemp']),
                                      _buildRow("Density at 15°C",
                                          post['densityAt15degCel']),
                                    ],
                                  ),
                                ),
                                if (remark != null && remark.trim().isNotEmpty)
                                  _buildSectionCard(
                                    context,
                                    title: "Remarks",
                                    child: _buildRow("Remark", remark),
                                  ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(widget.fuelTabs.length, (index) {
          return Padding(
            padding: EdgeInsets.only(right: Constant.SIZE_08),
            child: _buildTabButton(widget.fuelTabs[index], index),
          );
        }),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
          selectedTab = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(color: const Color(0xFFC6C6C6), width: 0.5),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(" : "),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value?.toString() ?? "-",
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          SizedBox(height: Constant.SIZE_08),
          child,
        ],
      ),
    );
  }
}
