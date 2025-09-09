import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/creditSaleCalculation.dart';

class ViewGivenCreditBottomSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> entry;

  const ViewGivenCreditBottomSheet({
    super.key,
    required this.entry,
  });

  @override
  ConsumerState<ViewGivenCreditBottomSheet> createState() =>
      _ViewGivenCreditBottomSheetState();
}

class _ViewGivenCreditBottomSheetState
    extends ConsumerState<ViewGivenCreditBottomSheet> {
  late List<Fuel> fuels;
  late List<NonFuel> nonFuels;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    fuels = (widget.entry['fuel'] as List? ?? [])
        .map((e) => e is Fuel ? e : Fuel.fromJson(e))
        .toList();

    nonFuels = (widget.entry['non_fuel'] as List? ?? [])
        .map((e) => e is NonFuel ? e : NonFuel.fromJson(e))
        .toList();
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
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            Constant.CONTAINER_SIZE_16,
            Constant.SIZE_10,
            Constant.CONTAINER_SIZE_16,
            Constant.SIZE_00,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Text(
                  "Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                const SizedBox(height: 8),
                ...fuels.map((fuel) => _buildDetailRow(
                      "${fuel.fuelType} (${fuel.quantity})",
                      "",
                      "${fuel.creditAmount}",
                      context,
                    )),
                const SizedBox(height: 8),
                const DividerWidget(),
                const SizedBox(height: 8),
                Text(
                  "Non Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                const SizedBox(height: 8),
                ...nonFuels.map((nf) => _buildDetailRow(
                      nf.productName ?? "",
                      "Qty: ${nf.quantity}",
                      "${nf.creditAmount}",
                      context,
                    )),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
      String title, String subtitle, String amount, BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle.isNotEmpty) ...[
                Text(
                  subtitle,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ],
          ),
        ),
        const Text(":", style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                    color: Constant.BLACK_PRIMARY, height: 10, width: 10),
                SizedBox(width: Constant.SIZE_04),
                Text(
                  amount,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
