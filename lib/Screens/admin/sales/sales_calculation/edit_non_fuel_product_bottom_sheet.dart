import 'package:efuelsoft/common/app_imports.dart';

class EditNonFuelProductBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final List<ProductWithType>? data;
  final String? saleDate;

  const EditNonFuelProductBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
    this.saleDate,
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
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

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
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                              children: [
                                WidgetSpan(
                                    child: SizedBox(
                                        height: Constant.CONTAINER_SIZE_18)),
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
                        Container(
                          width: 70,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: CommonTextFieldWidget(
                            controller: qtyControllers[index],
                            isDecimal: true,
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

                    setState(() {
                      _isLoading = true;
                    });

                    final List<Map<String, dynamic>> updatedData = [];

                    for (int i = 0; i < widget.data!.length; i++) {
                      final existingQty = widget.data![i].product.uomQty ?? 0;
                      final newQty =
                          double.tryParse(qtyControllers[i].text.trim()) ?? 0.0;

                      // 👇 Check condition
                      if (newQty <= existingQty) {
                        Utils.showToasts(
                          "New quantity (${newQty.toStringAsFixed(2)}) "
                          "must be greater than existing (${existingQty.toStringAsFixed(2)})",
                          context,
                          ToastGravity.CENTER,
                        );
                        setState(() => _isLoading = false);
                        return; // stop saving
                      }

                      final product = widget.data![i];

                      updatedData.add({
                        "productName": product.product.productName,
                        "productType": product.productType,
                        "quantity": newQty,
                        "petrolPumpId": petrolPumpId,
                        "soldDate": formattedDate,
                      });
                    }

                    final params = {
                      "jsonData": updatedData,
                      'url': "efuel/nonfuelsale/editnonfuelsalequantity"
                    };

                    try {
                      final SuccessErrorMessageModel response =
                          await ref.read(editnonfuelsalecreate(params).future);

                      setState(() => _isLoading = false);

                      final message = (response.message?.isNotEmpty ?? false)
                          ? response.message
                          : response.error;

                      final statusCode = response.statusCode ?? 500;

                      if (!mounted) return;

                      Utils.showToasts(
                        message ?? StringsUtil.SOMETHING_WENT_WRONG,
                        context,
                        ToastGravity.CENTER,
                      );

                      if (statusCode == 200) {
                        // Construct params to invalidate the correct provider instance
                        String? apiDate;
                        if (widget.saleDate != null && widget.saleDate!.isNotEmpty) {
                          try {
                            final parsedDate = DateFormat("dd/MM/yyyy").parse(widget.saleDate!);
                            apiDate = DateFormat("dd-MM-yyyy").format(parsedDate);
                          } catch (e) {
                            Utils.printLog("Error parsing date: $e");
                          }
                        }
                        
                        if (apiDate != null) {
                          var params = jsonEncode({
                            'partUrl':
                                "efuel/nonfuelsale/soldallnonfuelproduct?petrolPumpId=$petrolPumpId&soldDate=$apiDate",
                          });
                          // Invalidate the specific provider instance with correct params
                          ref.invalidate(getcreateNonFueldetails(params));
                        }
                        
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
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: Center(
                child: ColorLoader3(),
              ),
            ),
          )
      ],
    );
  }
}
