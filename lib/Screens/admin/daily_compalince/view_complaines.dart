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
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'date': widget.date,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.viewComplainesUrl,
    });

    Utils.printLog("Params : $params");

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
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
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
                          isEdit: true),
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: ListView(
                children: [
                  Text(
                    compliance.date ?? "No Date",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if ((compliance.dailySalesReport?.isNotEmpty ?? false))
                    buildMultiSection(
                      'Daily Sales Report',
                      compliance.dailySalesReport!,
                    ),
                  const SizedBox(height: 16),
                  if ((compliance.densityRegister?.isNotEmpty ?? false))
                    buildMultiSection(
                      'Density Register',
                      compliance.densityRegister!,
                    ),
                  const SizedBox(height: 16),
                  if (compliance.toiletMaintannce != null)
                    buildSection(
                        'Toilet Maintenance Record',
                        compliance.toiletMaintannce!.fileName ?? 'No file',
                        compliance.toiletMaintannce!.image ?? ""),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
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

  Widget buildMultiSection(String title, List<dynamic> files) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 12),
          Column(
            children: files.map((file) {
              return GestureDetector(
                onTap: () {
                  NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(
                      imageUrls: [file.image ?? ""],
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          file.fileName ?? "No file",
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
      padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 12),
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                  const SizedBox(width: 8),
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
