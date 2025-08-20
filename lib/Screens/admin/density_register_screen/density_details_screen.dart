import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/density_register_detail_model.dart';

class DensityDetailsScreen extends ConsumerStatefulWidget {
  final String? date;
  final String? createdby;

  const DensityDetailsScreen({Key? key, this.date, this.createdby})
      : super(key: key);

  @override
  DensityDetailsState createState() => DensityDetailsState();
}

class DensityDetailsState extends ConsumerState<DensityDetailsScreen> {
  String? selectedFuelType;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Widget _buildSelectedTabBarPreview(List<String> tabOptions) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabOptions.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _buildTabButton(tabOptions[index], index),
          );
        }),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final bool isSelected = title == selectedFuelType;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          setState(() {
            selectedFuelType = title;
          });
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_13,
          vertical: Constant.SIZE_08,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
          border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  // Widget _buildSelectedTabBarPreview(List<String> tabOptions) {
  //   return SingleChildScrollView(
  //     scrollDirection: Axis.horizontal,
  //     child: Row(
  //       children: tabOptions.map((section) {
  //         final bool isSelected = section == selectedFuelType;

  //         return Padding(
  //           padding: const EdgeInsets.only(right: 8.0),
  //           child: GestureDetector(
  //             onTap: () {

  //             },
  //             child: Padding(
  //               padding: EdgeInsets.symmetric(
  //                 horizontal: Constant.CONTAINER_SIZE_13,
  //                 vertical: Constant.SIZE_08,
  //               ),
  //               child: Container(
  //                 decoration: BoxDecoration(
  //                   color: isSelected
  //                       ? Constant.BLACK_PRIMARY
  //                       : Constant.transparent,
  //                   borderRadius: BorderRadius.circular(Constant.SIZE_10),
  //                   border: Border.all(
  //                     color: Constant.GREYISH_BLUE,
  //                     width: 0.5,
  //                   ),
  //                 ),
  //                 // decoration: BoxDecoration(
  //                 //   color: isSelected
  //                 //       ? Constant.BLACK_PRIMARY
  //                 //       : Constant.transparent,
  //                 //   borderRadius: BorderRadius.circular(Constant.SIZE_10),
  //                 //   border:
  //                 //       Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
  //                 // ),
  //                 child: Text(
  //                   section,
  //                   style: AppStyles.customTextStyle(
  //                     context,
  //                     isSelected ? Colors.white : Constant.BLACK_SECONDARY,
  //                     Constant.FONT_WEIGHT_500,
  //                     Constant.CONTAINER_SIZE_16,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         );
  //       }).toList(),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/density-details?date=${widget.date}&petrolPumpId=$petrolPumpId",
    });

    final densityResponse = ref.watch(getDensityDetails(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Density Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          if (densityResponse.hasValue &&
              (densityResponse.value?.data ?? []).isNotEmpty)
            IconButton(
              onPressed: () {
                densityResponse.whenOrNull(
                  data: (data) {
                    NavUtil.navigateToPushScreen(
                      context,
                      CreateDensityRegisterPage(
                          isEdit: true,
                          densityDetails: data,
                          selectedDate: widget.date),
                    );
                  },
                );
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            ),
        ],
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: densityResponse.when(
        data: (response) {
          final List<Data> dataList = response.data ?? [];
          if (dataList.isEmpty) {
            return const Center(child: Text("No Data Found"));
          }

          final List<String> fuelTabs =
              dataList.map((e) => e.fuelTypeTab ?? "").toList();
          // Initialize selectedFuelType with the first tab if not set
          if (selectedFuelType == null && fuelTabs.isNotEmpty) {
            selectedFuelType = fuelTabs.first;
          }

          final Data selectedData = dataList.firstWhere(
            (element) => element.fuelTypeTab == selectedFuelType,
            orElse: () => Data(),
          );

          if (selectedData.fuelData == null) {
            return const Center(child: Text("No data for selected fuel type"));
          }

          final fuelData = selectedData.fuelData!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: _buildSelectedTabBarPreview(fuelTabs),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.date ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_24,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            widget.createdby ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_18,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    GestureDetector(
                      onTap: () {
                        NavUtil.navigateToPushScreen(
                          context,
                          ImagePreviewPage(imageUrls: [fuelData.base64Image]),
                        );
                      },
                      child: Text(
                        StringsUtil.VIEW_IMAGES,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),

                    // GestureDetector(
                    //   onTap: () {
                    //     if (base64Image != null && base64Image.isNotEmpty) {
                    //       NavUtil.navigateToPushScreen(
                    //         context,
                    //         ImagePreviewPage(
                    //           imageUrls:[] ,
                    //         ),
                    //       );
                    //     }
                    //   },
                    //   child: Text(StringsUtil.VIEW_IMAGES,
                    //       style: AppStyles.customTextStyle(
                    //           context,
                    //           Constant.GREEN_PRIMARY,
                    //           Constant.FONT_WEIGHT_500,
                    //           Constant.CONTAINER_SIZE_14)),
                    // ),

                    // GestureDetector(
                    //   onTap: () => NavUtil.navigateToPushScreen(
                    //       context,
                    //       const ImagePreviewPage(
                    //         imageUrls: [],
                    //       )),
                    //   child: Text(StringsUtil.VIEW_IMAGES,
                    //       style: AppStyles.customTextStyle(
                    //           context,
                    //           Constant.GREEN_PRIMARY,
                    //           Constant.FONT_WEIGHT_500,
                    //           Constant.CONTAINER_SIZE_14)),
                    // ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSectionCard(
                      context,
                      title: "Morning Density Check",
                      child: Column(
                        children: fuelData.tankerDetails?.map((tank) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tank.tankName ?? '-',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  _buildRow("Observed Density",
                                      tank.observedDensity, context),
                                  const DividerWidget(),
                                  _buildRow("Temperature", tank.observedTemp,
                                      context),
                                  const DividerWidget(),
                                  _buildRow("Density at 15°C",
                                      tank.densityAt15degCel, context),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }).toList() ??
                            [],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Receipt Details",
                      child: Column(
                        children: [
                          _buildRow(
                              "Receipt Quantity",
                              fuelData.receiptDetails?.receiptQuanitity,
                              context),
                          const DividerWidget(),
                          _buildRow("Chamber 1",
                              fuelData.receiptDetails?.chamber1, context),
                          const DividerWidget(),
                          _buildRow("Chamber 2",
                              fuelData.receiptDetails?.chamber2, context),
                          const DividerWidget(),
                          _buildRow("Chamber 3",
                              fuelData.receiptDetails?.chamber3, context),
                          const DividerWidget(),
                          _buildRow("Chamber 4",
                              fuelData.receiptDetails?.chamber4, context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C (Challan)",
                              fuelData.receiptDetails?.density15DegCelPerChalan,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Pre-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              fuelData.preDecantation?.observedDensity,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Temperature",
                              fuelData.preDecantation?.observedTempreture,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C",
                              fuelData.preDecantation?.densityAt15DegCel,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Post-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              fuelData.postDecantation?.observedDensity,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Temperature",
                              fuelData.postDecantation?.observedTempreture,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C",
                              fuelData.postDecantation?.densityAt15DegCel,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (fuelData.remark != null && fuelData.remark!.isNotEmpty)
                      _buildSectionCard(
                        context,
                        title: "Remarks",
                        child: Text(fuelData.remark ?? '-',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: ColorLoader3()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            flex: 3,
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
            flex: 3,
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
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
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
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
