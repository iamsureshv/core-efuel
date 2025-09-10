import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:location/location.dart';

class PetrolpumpDetails extends ConsumerStatefulWidget {
  final GlobalKey<FormState> formKey;
  const PetrolpumpDetails({super.key, required this.formKey});

  @override
  PumpDetailsState createState() => PumpDetailsState();
}

class PumpDetailsState extends ConsumerState<PetrolpumpDetails> {
  final TextEditingController _petrolpumpName = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  static final Location _location = Location();
  static LocationData? _locationData;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    final pumpDetails = ref.read(pumpDetailsProvider);

    _petrolpumpName.text = pumpDetails.pumpName;
    _stateController.text = pumpDetails.state;
    _cityController.text = pumpDetails.city;
    _addressController.text = pumpDetails.address;
    _pincodeController.text = pumpDetails.zipCode;
    _emailController.text = pumpDetails.email;
  }

  Future<void> getLocationData() async {
    setState(() => loading = true);
    try {
      _locationData = await _location.getLocation();
      final latitude = _locationData!.latitude!;
      final longitude = _locationData!.longitude!;
      await getLocationDetails(latitude, longitude);

      ref.read(latitudeProvider.notifier).state = latitude;
      ref.read(longitudeProvider.notifier).state = longitude;
    } catch (e) {
      Utils.printLog("Error fetching location data: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> getLocationDetails(double latitude, double longitude) async {
    try {
      final placemarks =
          await geocoding.placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        ref.read(locationDataProvider.notifier).state = placemarks;

        final notifier = ref.read(pumpDetailsProvider.notifier);
        setState(() {
          _stateController.text = place.administrativeArea ?? '';
          _cityController.text = place.locality ?? '';
          _addressController.text =
              '${place.street ?? ''}, ${place.subLocality ?? ''}';
          _pincodeController.text = place.postalCode ?? '';

          notifier.updateState(_stateController.text);
          notifier.updateCity(_cityController.text);
          notifier.updateAddress(_addressController.text);
          notifier.updateZipCode(_pincodeController.text);
        });
      }
    } catch (e) {
      Utils.printLog('Error getting placemark: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pumpDetails = ref.watch(pumpDetailsProvider);
    final notifier = ref.read(pumpDetailsProvider.notifier);

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(context, StringsUtil.WHAT_IS_THE_NAME_OF_YOUR_PETROL_PUMP,
              Constant.CONTAINER_SIZE_18),
          SizedBox(height: Constant.SIZE_10),
          CommonTextFieldWidget(
            header: "${StringsUtil.RETAIL_OUTLET_NAME}*",
            placeholder: StringsUtil.ENTER_NAME,
            errorText: notifier.pumpNameError,
            controller: _petrolpumpName,
            onChanged: notifier.updatePumpName,
            isLastField: true,
            isTransparent: true,
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _label(
              context, StringsUtil.WHO_IS_YOUR_OMC, Constant.CONTAINER_SIZE_18),
          SizedBox(height: Constant.SIZE_05),
          _buildSelectionField(
            context: context,
            title: StringsUtil.PLEASE_SELECT,
            items: ListUtil.oilDistributers,
            selectedValue: pumpDetails.omc,
            selectedFilter: pumpDetails.omc != null,
            onItemSelected: (value) => notifier.updateOMC(value),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _label(context, StringsUtil.FILL_YOUR_PERTOL_PUMP_ADDRESS_TEXT,
              Constant.CONTAINER_SIZE_18),
          SizedBox(height: Constant.SIZE_08),
          _buildLocationButton(),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          Row(
            children: [
              Expanded(
                child: _inputBlock(
                  context,
                  label: "${StringsUtil.STATE_TITLE}*",
                  controller: _stateController,
                  errorText: notifier.stateError,
                  onChanged: notifier.updateState,
                ),
              ),
              SizedBox(width: Constant.SIZE_08),
              Expanded(
                child: _inputBlock(
                  context,
                  label: "${StringsUtil.CITY_TITLE}*",
                  controller: _cityController,
                  errorText: notifier.cityError,
                  onChanged: notifier.updateCity,
                ),
              ),
            ],
          ),
          SizedBox(height: Constant.SIZE_08),
          _inputBlock(
            context,
            label: "${StringsUtil.ADDRESS_TITLE}*",
            controller: _addressController,
            errorText: notifier.addressError,
            onChanged: notifier.updateAddress,
          ),
          SizedBox(height: Constant.SIZE_08),
          _inputBlock(context,
              label: "${StringsUtil.ZIP_CODE_TITLE}*",
              controller: _pincodeController,
              errorText: notifier.zipCodeError,
              onChanged: notifier.updateZipCode,
              isNumberEnabled: true),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _label(
              context,
              StringsUtil.COMPANY_EMAIL_FOR_FORGOT_PASSWORD_OTP_VERIFICATION,
              Constant.CONTAINER_SIZE_18),
          SizedBox(height: Constant.SIZE_10),
          CommonTextFieldWidget(
            header: "${StringsUtil.EMAIL_ID_TITLE}*",
            placeholder: StringsUtil.ENTER_EMAIL,
            errorText: notifier.emailError,
            controller: _emailController,
            onChanged: notifier.updateEmail,
            isTransparent: true,
          ),
         
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text, double size,
          {FontWeight weight = Constant.FONT_WEIGHT_500}) =>
      Text(text,
          style: AppStyles.customTextStyle(
              context, Constant.BLACK_PRIMARY, weight, size));

  Widget _inputBlock(BuildContext context,
          {required String label,
          required TextEditingController controller,
          required String? errorText,
          required Function(String) onChanged,
          isNumberEnabled = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonTextFieldWidget(
            header: label,
            placeholder: StringsUtil.ENTER_TEXT,
            errorText: errorText,
            controller: controller,
            onChanged: onChanged,
            maxLength: (label == "${StringsUtil.ZIP_CODE_TITLE}*") ? 6 : 50,
            isNumberEnable: isNumberEnabled,
            isTransparent: true,
          ),
        ],
      );

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) =>
      GestureDetector(
        onTap: () => showSelectionBottomSheet(
          context: context,
          title: title,
          items: items,
          selectedFilter: selectedFilter,
          selectedValue: selectedValue,
          onItemSelected: onItemSelected,
        ),
        child: Container(
          height: Constant.CONTAINER_SIZE_43,
          padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.SIZE_10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Constant.SIZE_08),
            border: Border.all(color: Constant.BLACK_SECONDARY, width: 0.3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? title,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SvgPicture.asset(
                ImageAndSvgUtils.ARROW_DOWN_SVG,
                height: Constant.SIZE_08,
                width: Constant.SIZE_08,
              ),
            ],
          ),
        ),
      );

  Widget _buildLocationButton() => SizedBox(
      width: double.infinity,
      child: loading
          ? ColorLoader3()
          : GestureDetector(
              onTap: getLocationData,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Constant.SIZE_08),
                  border: Border.all(
                    color: Constant.BLACK_SECONDARY_1,
                    width: 1,
                  ),
                  color: Constant.WHITE_SECONDARY_2,
                  boxShadow: [
                    BoxShadow(
                      color:
                          Constant.WHITE_PRIMARY.withOpacity(Constant.SIZE_005),
                      blurRadius: Constant.SIZE_02,
                    ),
                  ],
                ),
                height: Constant.CONTAINER_SIZE_48,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_searching_outlined,
                        color: Constant.BLACK_PRIMARY),
                    SizedBox(width: 04),
                    Text(
                      StringsUtil.CURRENT_LOCATION,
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
            )

      //  ElevatedButton.icon(
      //     onPressed: getLocationData,
      // icon:
      //     label:
      //     style: ElevatedButton.styleFrom(
      //       // backgroundColor: Constant.WHITE_SECONDARY_2,
      //       // foregroundColor: Constant.WHITE_SECONDARY_2,
      //       shape: RoundedRectangleBorder(
      //         borderRadius: BorderRadius.circular(Constant.SIZE_08),
      //       ),
      //     ),
      //   ),
      );
}
