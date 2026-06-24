// import 'dart:convert';

// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/utility/network_url.dart';

// class AddNewProductBottomSheet extends ConsumerStatefulWidget {
//   const AddNewProductBottomSheet({
//     super.key,
//     required this.fuelOrNonFuel,
//     required this.petrolPumpId,
//     required this.initialProductName,
//   });

//   final String fuelOrNonFuel;
//   final int petrolPumpId;
//   final String initialProductName;

//   @override
//   ConsumerState<AddNewProductBottomSheet> createState() =>
//       _AddNewProductBottomSheetState();
// }

// class _AddNewProductBottomSheetState
//     extends ConsumerState<AddNewProductBottomSheet> {
//   final _productNameController = TextEditingController();
//   final _categoryController = TextEditingController();
//   final _productTypeController = TextEditingController();
//   final _priceController = TextEditingController();
//   final _quantityController = TextEditingController();
//   final _pricePerUnitController = TextEditingController();

//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _productNameController.text = widget.initialProductName;
//   }

//   @override
//   void dispose() {
//     _productNameController.dispose();
//     _categoryController.dispose();
//     _productTypeController.dispose();
//     _priceController.dispose();
//     _quantityController.dispose();
//     _pricePerUnitController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Padding(
//           padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const DragIndicatorWidget(),
//                 const SizedBox(height: 16),
//                 Text(
//                   'Add New Product',
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w700,
//                     Constant.CONTAINER_SIZE_22,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 _buildTextField(
//                   context,
//                   label: 'Product Name*',
//                   controller: _productNameController,
//                   isLastField: false,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   context,
//                   label: 'Category*',
//                   controller: _categoryController,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   context,
//                   label: 'Product Type*',
//                   controller: _productTypeController,
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   context,
//                   label: 'Price*',
//                   controller: _priceController,
//                   isDecimal: true,
//                   onChanged: (_) => _updatePricePerUnit(),
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   context,
//                   label: 'Quantity*',
//                   controller: _quantityController,
//                   isDecimal: true,
//                   onChanged: (_) => _updatePricePerUnit(),
//                 ),
//                 const SizedBox(height: 12),
//                 _buildTextField(
//                   context,
//                   label: 'Price Per Unit*',
//                   controller: _pricePerUnitController,
//                   isReadOnly: true,
//                   isLastField: true,
//                 ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity,
//                   height: Constant.CONTAINER_SIZE_48,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Constant.GREEN_PRIMARY,
//                       foregroundColor: Constant.WHITE_PRIMARY,
//                       shape: RoundedRectangleBorder(
//                         borderRadius:
//                             BorderRadius.circular(Constant.SIZE_10),
//                       ),
//                     ),
//                     onPressed: _isLoading ? null : _onSubmit,
//                     child: Text(
//                       StringsUtil.SUBMIT_TEXT,
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.WHITE_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           Positioned.fill(
//             child: Container(
//               color: Constant.transparent,
//               child: const Center(child: ColorLoader3()),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildTextField(
//     BuildContext context, {
//     required String label,
//     required TextEditingController controller,
//     bool isReadOnly = false,
//     bool isDecimal = false,
//     bool isLastField = false,
//     ValueChanged<String>? onChanged,
//   }) {
//     return CommonTextFieldWidget(
//       header: label,
//       placeholder: 'Enter $label',
//       controller: controller,
//       isReadOnly: isReadOnly,
//       isDecimal: isDecimal,
//       onChanged: onChanged,
//       isLastField: isLastField,
//     );
//   }

//   void _updatePricePerUnit() {
//     final price = double.tryParse(_priceController.text) ?? 0.0;
//     final quantity = double.tryParse(_quantityController.text) ?? 0.0;
//     _pricePerUnitController.text = (price * quantity).toStringAsFixed(2);
//   }

//   Future<void> _onSubmit() async {
//     FocusScope.of(context).requestFocus(FocusNode());

//     final productName = _productNameController.text.trim();
//     final category = _categoryController.text.trim();
//     final productType = _productTypeController.text.trim();
//     final price = _priceController.text.trim();
//     final quantity = _quantityController.text.trim();
//     final pricePerUnit = _pricePerUnitController.text.trim();

//     if (productName.isEmpty || category.isEmpty || productType.isEmpty) {
//       Utils.showToasts(
//         'Please fill in Product Name, Category, and Product Type.',
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     if (price.isEmpty || quantity.isEmpty || pricePerUnit.isEmpty) {
//       Utils.showToasts(
//         'Please fill in Price, Quantity, and Price Per Unit.',
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     final confirmed = await Utils.showCustomDialogueBox(
//       context: context,
//       title: 'Confirm Addition',
//       message: 'Do you want to add this new product?',
//       onConfirm: () async {
//         if (!mounted) return;
//         if (mounted) setState(() => _isLoading = true);

//         try {
//           final url =
//               '${NetworkUrl.BASE_URL}${NetworkUrl.addProductsUrl}?fuelOrNonFuel=${Uri.encodeComponent(widget.fuelOrNonFuel)}&category=${Uri.encodeComponent(category)}&petrolPumpId=${widget.petrolPumpId}&productName=${Uri.encodeComponent(productName)}&productType=${Uri.encodeComponent(productType)}&price=${Uri.encodeComponent(price)}&quantity=${Uri.encodeComponent(quantity)}&pricePerUnit=${Uri.encodeComponent(pricePerUnit)}';

//           final loginService = ref.read(loginApiProvider);
//           final response = await loginService.postUrlAPIData(url);
//           final responseJson = json.decode(response);
//           final message = responseJson['message'] ?? responseJson['error'] ??
//               'Product added successfully';

//           ref.read(dropdownProvider.notifier).addItem(
//             'product_name',
//             '$productName#true',
//           );

//           Utils.showToasts(message, context, ToastGravity.CENTER);
//           NavUtil.onBackPressed(context);
//         } catch (e) {
//           Utils.printLog('Add product error: $e');
//           Utils.showToasts(
//             StringsUtil.SOMETHING_WENT_WRONG,
//             context,
//             ToastGravity.CENTER,
//           );
//         } finally {
//           if (mounted) setState(() => _isLoading = false);
//         }
//       },
//     );

//     if (!confirmed) return;
//   }
// }
