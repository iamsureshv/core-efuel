import 'package:efuelsoft/common/app_imports.dart';

final deleteStockLoadingProvider = StateProvider<bool>((ref) => false);

class CurrentStockLevelsScreen extends ConsumerStatefulWidget {
  const CurrentStockLevelsScreen({super.key});

  @override
  ConsumerState<CurrentStockLevelsScreen> createState() =>
      _CurrentStockLevelsScreenState();
}

class _CurrentStockLevelsScreenState
    extends ConsumerState<CurrentStockLevelsScreen> {
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDeleting = ref.watch(deleteStockLoadingProvider);

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getFuelStockLevelsProvider);
        ref.invalidate(getNonFuelStockLevelsProvider);
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, "Fuel Stock"),
                  FuelStockGroupedView(petrolPumpId: petrolPumpId),
                  _sectionTitle(context, "Non-fuel Stock"),
                  const NonFuelStockGroupedView(),
                ],
              ),
            ),
            if (isDeleting) Center(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: EdgeInsets.only(
            left: Constant.CONTAINER_SIZE_16, top: Constant.CONTAINER_SIZE_16),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_24,
          ),
        ),
      );
}
