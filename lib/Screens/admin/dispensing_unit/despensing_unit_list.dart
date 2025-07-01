import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';

class DispensingUnitListScreen extends ConsumerStatefulWidget {
  const DispensingUnitListScreen({Key? key, required this.isFirstTime})
      : super(key: key);
  final bool isFirstTime;

  @override
  ConsumerState<DispensingUnitListScreen> createState() =>
      _DispensingUnitListScreenState();
}

class _DispensingUnitListScreenState
    extends ConsumerState<DispensingUnitListScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Uint8List? decodeBase64Image(String base64String) {
    try {
      return base64Decode(base64String);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/user/getalldispensingunit",
    });

    final units = ref.watch(getDespensingUnitListProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => widget.isFirstTime
              ? NavUtil.navigateToPushScreen(
                  context, const InitialSetupScreen())
              : NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Dispensing Unit",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: units.when(
            data: (data) {
              final dispensingUnit = data.dispensingUnit ?? [];

              return Column(
                children: [
                  Expanded(
                    child: dispensingUnit.isEmpty
                        ? _buildEmptyState(context)
                        : _buildUnitList(context, dispensingUnit),
                  ),
                  if (widget.isFirstTime && dispensingUnit.isNotEmpty)
                    _buildExploreButton(context),
                ],
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (err, _) => Center(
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
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: units.maybeWhen(
        data: (data) {
          final dispensingUnit = data.dispensingUnit;
          if (dispensingUnit == null || dispensingUnit.isEmpty) return null;
          return Padding(
            padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_80),
            child: FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                NavUtil.navigateToPushScreen(
                    context, DispensingUnitFormScreen(isEdit: false));
              },
              shape: const CircleBorder(),
              child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ImageAndSvgUtils.PETROL_PUMP),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Please enter the Serial Number of the dispensing unit to proceed.",
                textAlign: TextAlign.center,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    NavUtil.navigateToPushScreen(
                        context, DispensingUnitFormScreen(isEdit: false));
                  },
                  style: AppStyles.alertBoxButtonStyle(),
                  icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
                  label: Text(
                    "Add Dispensing Unit SNo",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitList(BuildContext context, List<DispensingUnit> units) {
    final Set<int> expandedIndices = {};

    return StatefulBuilder(
      builder: (context, setState) {
        return ListView.builder(
          itemCount: units.length,
          itemBuilder: (context, index) {
            final unit = units[index];
            // final imageBytes =
            //     decodeBase64Image(unit.dispensingUnitImage ?? "");
            final List<NozzleResponses> nozzles = unit.nozzleResponses ?? [];
            final isExpanded = expandedIndices.contains(index);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: ExpansionTile(
                key: Key(index.toString()),
                initiallyExpanded: isExpanded,
                onExpansionChanged: (bool expanded) {
                  setState(() {
                    if (expanded) {
                      expandedIndices.add(index);
                    } else {
                      expandedIndices.remove(index);
                    }
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                title: Text(
                  unit.unitSerialNo ?? "",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        ref.invalidate(selectedImageProvider);
                        NavUtil.navigateToPushScreen(
                          context,
                          DispensingUnitFormScreen(
                              isEdit: true, despensingUnit: unit),
                        );
                      },
                      icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
                    ),
                    const SizedBox(width: 8),
                    Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
                children: [
                  for (var nozzle in nozzles) ...[
                    _buildNozzleRow(
                        "Nozzle ${nozzle.nozzleNumber}", nozzle.fuelType ?? ""),
                    const Divider(),
                  ],
                  const SizedBox(height: 8),
                  if (unit.dispensingUnitImage != null)
                    GestureDetector(
                      onTap: () => NavUtil.navigateToPushScreen(
                          context,
                          ImagePreviewPage(
                            imageUrls: [unit.dispensingUnitImage],
                          )),
                      child: Text(
                        "View Photo",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExploreButton(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
            child: ElevatedButton(
              onPressed: () async {
                await Utils.showCustomDialogueBox(
                  context: context,
                  title: "Confirm Dispensing Unit Details",
                  message:
                      "Please confirm that the dispensing unit and fuel type details are accurate before exploring the home page. Do you wish to proceed",
                  onConfirm: () {
                    NavUtil.navigateToWithReplacement(
                        context, const DashboardScreen());
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff06883E),
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Constant.CONTAINER_SIZE_10,
                ),
              ),
              child: Text(
                'Explore',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNozzleRow(String nozzle, String fuelType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              nozzle,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Expanded(
            flex: 1,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              fuelType,
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showImagePopup(BuildContext context, Uint8List base64Image) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Constant.WHITE_PRIMARY,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    base64Image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Center(
                          child: Icon(Icons.broken_image, size: 50)),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 30),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
