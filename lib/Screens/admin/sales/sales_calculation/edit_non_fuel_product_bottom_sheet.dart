import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class EditNonFuelProductBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final List<ProductWithType>? data;

  const EditNonFuelProductBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<EditNonFuelProductBottomSheet> createState() =>
      _EditNonFuelProductBottomSheetState();
}

class _EditNonFuelProductBottomSheetState
    extends ConsumerState<EditNonFuelProductBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  // int certificateId = 0;
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  // @override
  // void initState() {
  //   super.initState();
  // }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final qtyControllers = widget.data!
        .map((e) =>
            TextEditingController(text: e.product.uomQty?.toString() ?? "0"))
        .toList();
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 10,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Edit ${widget.header}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(widget.data!.length, (index) {
                  final item = widget.data![index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: "${item.productType}\n",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_14,
                              ),
                              children: [
                                TextSpan(
                                  text: item.product.productName ?? "",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 70,
                          height: 35,
                          child: TextFormField(
                            controller: qtyControllers[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.all(8),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  width: 0.5,
                                  color: Constant.BLACK_SECONDARY,
                                ),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(5.0),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    final formattedDate = getFormattedDate(now);
                    Utils.printLog(formattedDate);
                    setState(() {
                      _isLoading = true;
                    });
                    final List<Map<String, dynamic>> updatedData = [];

                    for (int i = 0; i < widget.data!.length; i++) {
                      final qty =
                          double.tryParse(qtyControllers[i].text.trim()) ?? 0.0;
                      final product = widget.data![i];

                      updatedData.add({
                        "productName": product.product.productName,
                        "productType": product.productType,
                        "quantity": qty,
                        "petrolPumpId": petrolPumpId,
                        "soldDate": formattedDate,
                      });
                    }
                    final params = {
                      "jsonData": updatedData,
                      'url': "efuel/nonfuelsale/editnonfuelsalequantity"
                    };
                    try {
                      final SuccessErrorMessageModel responseData;
                      responseData =
                          await ref.read(editnonfuelsalecreate(params).future);
                      if (responseData.error != "success") {
                        setState(() {
                          _isLoading = false;
                        });
                        ref.invalidate(getcreateNonFueldetails);
                        // ignore: use_build_context_synchronously
                        NavUtil.onBackPressed(context);
                      }
                    } catch (e) {
                      setState(() {
                        _isLoading = false;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Save Changes",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          )
      ],
    );
  }
}
