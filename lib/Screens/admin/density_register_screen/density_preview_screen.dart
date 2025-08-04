import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register_provider.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/common/app_imports.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> data;
  final List<String> fuelTabs;
  final Map<String, File?> fuelTypeImages;
  final List<TankerData> apiJson;
  final bool isEdit;

  const DensityPreviewPage({
    Key? key,
    required this.data,
    required this.fuelTabs,
    required this.fuelTypeImages,
    required this.apiJson,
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
    final filteredData = widget.data
        .where((item) => item['selectedTab'] == selectedTab)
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
                              const SizedBox(
                                height: 8,
                              ),
                              if (morningDensity.isNotEmpty)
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
                              const SizedBox(
                                height: 8,
                              ),
                              _buildSectionCard(
                                context,
                                title: "Receipt",
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildRow("Chamber 1", receipt['chamber1']),
                                    _buildRow("Chamber 2", receipt['chamber2']),
                                    _buildRow("Chamber 3", receipt['chamber3']),
                                    _buildRow("Chamber 4", receipt['chamber4']),
                                    _buildRow("Density 15°C (Challan)",
                                        receipt['density15DegCelPerChalan']),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 8,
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
                              const SizedBox(
                                height: 8,
                              ),
                              _buildSectionCard(
                                context,
                                title: "Post-Decantation",
                                child: Column(
                                  children: [
                                    _buildRow("Observed Density",
                                        post['observedDensity']),
                                    _buildRow(
                                        "Observed Temp", post['observedTemp']),
                                    _buildRow("Density at 15°C",
                                        post['densityAt15degCel']),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              if (remark != null && remark.trim().isNotEmpty)
                                _buildSectionCard(
                                  context,
                                  title: "Remarks",
                                  child: _buildRow("Remark", remark),
                                ),
                              const SizedBox(
                                height: 8,
                              ),
                              if (widget.fuelTypeImages[selectedTab] != null)
                                GestureDetector(
                                  onTap: () {
                                    NavUtil.navigateToPushScreen(
                                        context,
                                        ImagePreviewPage(
                                          imageUrls: [
                                            widget.fuelTypeImages[selectedTab]!,
                                          ],
                                        ));
                                  },
                                  child: Container(
                                    decoration:
                                        AppStyles.cardContainerDecoration(
                                            context),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Image",
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                          decoration: BoxDecoration(
                                            color: Constant.WHITE_SECONDARY,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.image,
                                                  color: Colors.black54),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  widget
                                                      .fuelTypeImages[
                                                          selectedTab]!
                                                      .path
                                                      .split('/')
                                                      .last,
                                                  style:
                                                      AppStyles.customTextStyle(
                                                    context,
                                                    Constant.BLACK_PRIMARY,
                                                    Constant.FONT_WEIGHT_400,
                                                    Constant.CONTAINER_SIZE_14,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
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

                final filteredFiles =
                    widget.fuelTypeImages.values.whereType<File>().toList();

                final params = {
                  'jsonKeyName': "data",
                  'jsonData':
                      widget.apiJson.map((e) => e.model.toJson()).toList(),
                  'filekeyname3': "multipartFile",
                  "image3": filteredFiles,
                  'url': widget.isEdit
                      ? NetworkUrl.updateDensityRegister
                      : NetworkUrl.createdensityRegister,
                };
                Utils.printLog("Json Params $params");
                try {
                  final SuccessErrorMessageModel responseData;
                  if (widget.isEdit) {
                    responseData =
                        await ref.read(updateDensityRegister(params).future);
                  } else {
                    responseData =
                        await ref.read(createDensityRegister(params).future);
                  }

                  if (responseData != null) {
                    String? message = responseData.message!.isNotEmpty == true
                        ? responseData.message
                        : null;

                    Utils.printLog("Final Message: $message");
                    setState(() {
                      _isLoading = false;
                    });

                    if (message != null && message.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Utils.showToasts(message, context, ToastGravity.CENTER);

                        ref.invalidate(getDensityListProvider);
                        NavUtil.navigateToPushScreen(
                            context, const RegisteredDensityList());
                      });
                    }
                  }
                } catch (error) {
                  setState(() {
                    _isLoading = false;
                  });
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
