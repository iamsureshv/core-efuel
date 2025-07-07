
import 'package:efuelsoft/common/app_imports.dart';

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
    return Scaffold(
      body: SingleChildScrollView(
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
