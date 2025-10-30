import 'package:efuelsoft/Screens/admin/daily_compalince/add_complains_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewComplianceScreen extends ConsumerStatefulWidget {
  const ViewComplianceScreen({super.key, required this.date});
  final String date;

  @override
  ConsumerState<ViewComplianceScreen> createState() =>
      _ViewComplianceScreenState();
}

class _ViewComplianceScreenState extends ConsumerState<ViewComplianceScreen> {
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'date': widget.date,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.viewComplainesUrl,
    });

    final complainesData = ref.watch(viewComplainesProvider(params));

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Compliance Photos",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          // icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(
              ImageAndSvgUtils.EDIT_SVG,
              height: Constant.CONTAINER_SIZE_20,
              width: Constant.CONTAINER_SIZE_20,
            ),
            onPressed: () {
              complainesData.whenOrNull(data: (data) {
                if (data.complianceList != null) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    barrierColor: Colors.black54,
                    builder: (context) => FuelInputDialog(
                      fuelType: '',
                      child: AddComplainsBottomSheet(
                        header: "Edit Toilet Maintenance Record",
                        data: data.complianceList,
                        isEdit: true,
                      ),
                    ),
                  );
                }
              });
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: complainesData.when(
          data: (data) {
            final compliance = data.complianceList;

            if (compliance == null) {
              return const Center(child: Text("No compliance data available"));
            }

            return Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: Constant.CONTAINER_SIZE_16,
                  vertical: Constant.SIZE_10),
              child: ListView(
                children: [
                  Text(
                    compliance.date ?? "",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_24,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),

                  /// Daily Sales Report
                  if ((compliance.dailySalesReport?.isNotEmpty ?? false))
                    buildMultiSection(
                      'Daily Sales Report',
                      splitDensityFiles(compliance.dailySalesReport!),

                      // compliance.dailySalesReport!,
                    ),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),

                  /// Density Register (split files if needed)
                  if ((compliance.densityRegister?.isNotEmpty ?? false))
                    buildMultiSection(
                      'Density Register',
                      splitDensityFiles(compliance.densityRegister!),
                    ),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),

                  /// Toilet Maintenance
                  if (compliance.toiletMaintannce != null)
                    buildSection(
                      'Toilet Maintenance Record',
                      compliance.toiletMaintannce!.fileName ?? 'No file',
                      compliance.toiletMaintannce!.image ?? "",
                    ),
                ],
              ),
            );
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (error, stackTrace) => Center(
            child: Text(
              "Error loading data",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Reusable method to split fileName into multiple objects for densityRegister
  List<dynamic> splitDensityFiles(List<dynamic> densityList) {
    final List<dynamic> result = [];

    for (var file in densityList) {
      final fileName = file?.fileName;
      if (fileName != null && fileName.contains(",")) {
        final parts = fileName.split(",").map((e) => e.trim()).toList();
        for (var part in parts) {
          result.add({
            "fileName": part,
            "image": file?.image ?? "",
          });
        }
      } else {
        result.add({
          "fileName": file?.fileName ?? "",
          "image": file?.image ?? "",
        });
      }
    }
    return result;
  }

  Widget buildMultiSection(String title, List<dynamic> files) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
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
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          Column(
            children: files.map((file) {
              // final fileName = file?['fileName'] ?? "No file";
              final fileName =
                  file is Map ? file['fileName'] : file?.fileName ?? "No file";

              return GestureDetector(
                onTap: () {
                  NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(
                      imageUrls: [fileName],
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: Constant.SIZE_08),
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                      SizedBox(width: Constant.SIZE_08),
                      Expanded(
                        child: Text(
                          fileName,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget buildSection(String title, String imageName, String filePath) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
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
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                context,
                ImagePreviewPage(
                  imageUrls: [imageName],
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                  SizedBox(width: Constant.SIZE_08),
                  Expanded(
                    child: Text(
                      imageName,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
