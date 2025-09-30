import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/common/app_imports.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final List<TankerData> apiJson;
  final List<String> fuelTabs;

  final Map<String, List<File>> fuelTypeImages;

  final bool isEdit;

  const DensityPreviewPage({
    Key? key,
    required this.apiJson,
    required this.fuelTabs,
    required this.fuelTypeImages,
    required this.isEdit,
  }) : super(key: key);

  @override
  DensityPreviewState createState() => DensityPreviewState();
}

class DensityPreviewState extends ConsumerState<DensityPreviewPage> {
  bool _isLoading = false;
  late String selectedTab;
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    selectedTab = widget.fuelTabs.isNotEmpty ? widget.fuelTabs[0] : '';
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredEntries = widget.apiJson
        .where((entry) =>
            entry.model.densityDetailsRequest?.fuelType == selectedTab)
        .toList();

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Preview",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: Constant.SIZE_08),
                child: _buildTabBar(context),
              ),
              Expanded(
                child: filteredEntries.isEmpty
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
                    : Container(
                        margin: const EdgeInsets.only(top: 8),
                        child: ListView.builder(
                          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                          itemCount: filteredEntries.length,
                          itemBuilder: (context, index) {
                            final model = filteredEntries[index].model;
                            final tanks = model.tankerDetailsRequests ?? [];
                            final receipt = model.reciptDetailsReq;
                            final pre = model.predecantationdensityReq;
                            final post = model.postDecantationDensityReq;
                            final remark = model.densityDetailsRequest?.remark;

                            return Column(
                              children: [
                                for (int i = 0; i < tanks.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildSectionCard(
                                      context,
                                      title: "Tank ${tanks[i].tankName}" ?? "",
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildRow(
                                              "Observed Density",
                                              tanks[i].observedDensity ??
                                                  "0.0"),
                                          const DividerWidget(),
                                          _buildRow("Observed Temp",
                                              tanks[i].observedTemp ?? "0.0"),
                                          const DividerWidget(),
                                          _buildRow(
                                              "Density at 15°C",
                                              tanks[i].densityAt15degCel ??
                                                  "0.0"),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (receipt != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildSectionCard(
                                      context,
                                      title: "Receipt",
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildRow(
                                              "Chamber 1", receipt.chamber1),
                                          const DividerWidget(),
                                          _buildRow(
                                              "Chamber 2", receipt.chamber2),
                                          const DividerWidget(),
                                          _buildRow(
                                              "Chamber 3", receipt.chamber3),
                                          const DividerWidget(),
                                          _buildRow(
                                              "Chamber 4", receipt.chamber4),
                                          const DividerWidget(),
                                          _buildRow(
                                              "Density 15°C (As \nPer Challan)",
                                              receipt.density15DegCelPerChalan),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (pre != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildSectionCard(
                                      context,
                                      title: "Pre-Decantation",
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildRow("Observed Density",
                                              pre.observedDensity),
                                          const DividerWidget(),
                                          _buildRow("Observed Temp",
                                              pre.observedTempreture),
                                          const DividerWidget(),
                                          _buildRow("Density at 15°C",
                                              pre.densityAt15DegCel),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (post != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildSectionCard(
                                      context,
                                      title: "Post-Decantation",
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildRow("Observed Density",
                                              post.observedDensity),
                                          const DividerWidget(),
                                          _buildRow("Observed Temp",
                                              post.observedTempreture),
                                          const DividerWidget(),
                                          _buildRow("Density at 15°C",
                                              post.densityAt15DegCel),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (remark != null && remark.trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildSectionCard(
                                      context,
                                      title: "Remarks",
                                      child: _buildRow("Remark", remark),
                                    ),
                                  ),
                                if ((widget.fuelTypeImages[selectedTab] ?? [])
                                    .isNotEmpty)
                                  Container(
                                    decoration:
                                        AppStyles.cardContainerDecoration(
                                            context),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Images",
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20,
                                          ),
                                        ),
                                        const SizedBox(height: 10),

                                        // List of images for this tab
                                        Column(
                                          children: List.generate(
                                            widget.fuelTypeImages[selectedTab]!
                                                .length,
                                            (index) {
                                              final file =
                                                  widget.fuelTypeImages[
                                                      selectedTab]![index];
                                              return GestureDetector(
                                                onTap: () {
                                                  NavUtil.navigateToPushScreen(
                                                    context,
                                                    ImagePreviewPage(
                                                      imageUrls:
                                                          widget.fuelTypeImages[
                                                              selectedTab]!,
                                                      initialIndex: index,
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  margin: const EdgeInsets.only(
                                                      bottom: 10),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 12,
                                                      vertical: 10),
                                                  decoration: BoxDecoration(
                                                    color: Constant
                                                        .WHITE_SECONDARY,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      ClipRRect(
                                                        child: SvgPicture.asset(
                                                          ImageAndSvgUtils
                                                              .IMAGE_PLACEHOLDER_SVG,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                          width: Constant
                                                              .CONTAINER_SIZE_10),
                                                      Expanded(
                                                        child: Text(
                                                          file.path
                                                              .split('/')
                                                              .last,
                                                          style: AppStyles
                                                              .customTextStyle(
                                                            context,
                                                            Constant
                                                                .BLACK_PRIMARY,
                                                            Constant
                                                                .FONT_WEIGHT_400,
                                                            Constant
                                                                .CONTAINER_SIZE_14,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
          if (_isLoading) Center(child: ColorLoader3())
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
            ),
          ),
          onPressed: () async {
            final filteredFiles =
                widget.fuelTypeImages.values.expand((list) => list).toList();

            Utils.showCustomDialogueBox(
              context: context,
              title: widget.isEdit ? "Save Changes?" : "Confirm Submission",
              message: widget.isEdit
                  ? "Are you sure you want to update the density register with the new values?"
                  : "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
              onConfirm: () async {
                setState(() {
                  _isLoading = true;
                });

                final params = {
                  'jsonKeyName': "data",
                  'jsonData':
                      widget.apiJson.map((e) => e.model.toJson()).toList(),
                  'filekeyname3': "multipartFile",
                  "image3": widget.isEdit
                      ? Utils.removeInvalidFiles(filteredFiles)
                      : filteredFiles,
                  'url': widget.isEdit
                      ? NetworkUrl.updateDensityRegister
                      : NetworkUrl.createdensityRegister,
                };

                Utils.printLog("Params to apis JSon ${params['image3']}");

                try {
                  final response = widget.isEdit
                      ? await ref.read(updateDensityRegister(params).future)
                      : await ref.read(createDensityRegister(params).future);

                  final message =
                      response.message ?? StringsUtil.SOMETHING_WENT_WRONG;
                  final statusCode = response.statusCode ?? 500;

                  if (!mounted) return;
                  setState(() => _isLoading = false);
                  Utils.showToasts(
                    message.isNotEmpty
                        ? message
                        : StringsUtil.SOMETHING_WENT_WRONG,
                    // ignore: use_build_context_synchronously
                    context,
                    ToastGravity.CENTER,
                  );

                  if (statusCode == 200) {
                    ref.invalidate(getCreditCustomerListProvider);

                    ref.invalidate(getDensityListProvider);
                    NavUtil.navigateToPushScreen(
                        // ignore: use_build_context_synchronously
                        context,
                        const RegisteredDensityList());
                  }
                } catch (_) {
                  setState(() => _isLoading = false);
                }
              },
            );
          },
          child: Text(
            widget.isEdit ? "Update" : "Submit",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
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
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
          border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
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
    // normalize value
    final displayValue = (value == null || value.toString().trim().isEmpty)
        ? "0.0"
        : value.toString();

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
                displayValue,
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

  // Widget _buildRow(String label, dynamic value) {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: Text(
  //             label,
  //             style: AppStyles.customTextStyle(
  //               context,
  //               Constant.BLACK_SECONDARY,
  //               Constant.FONT_WEIGHT_400,
  //               Constant.CONTAINER_SIZE_14,
  //             ),
  //           ),
  //         ),
  //         const Text(" : "),
  //         Expanded(
  //           child: Align(
  //             alignment: Alignment.topRight,
  //             child: Text(
  //               value?.toString() ?? "-",
  //               textAlign: TextAlign.right,
  //               style: AppStyles.customTextStyle(
  //                 context,
  //                 Constant.BLACK_PRIMARY,
  //                 Constant.FONT_WEIGHT_500,
  //                 Constant.CONTAINER_SIZE_16,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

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
