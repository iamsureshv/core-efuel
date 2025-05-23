



import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:location/location.dart';

class PetrolpumpDetails extends ConsumerStatefulWidget {
  final GlobalKey<FormState> formKey;
  const PetrolpumpDetails({super.key, required this.formKey});

  @override
  _PumpDetailsState createState() => _PumpDetailsState();
}

class _PumpDetailsState extends ConsumerState<PetrolpumpDetails> {
  final TextEditingController _petrolpumpName = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  static final Location _location = Location();
  static LocationData? _locationData;
  bool loading=false;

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
    setState(() {
      loading=true;
    });
    try {
      _locationData = await _location.getLocation();
      double latitude = _locationData!.latitude!;
      double longitude = _locationData!.longitude!;

      getLocationDetails(latitude, longitude);

      setState(() {
        ref.read(latitudeProvider.notifier).state = latitude;
        ref.read(longitudeProvider.notifier).state = longitude;
      });
      setState(() {
        loading=false;
      });
    } catch (e) {
         setState(() {
        loading=false;
      });
      print("Error fetching location data: $e");
    }
  }

  Future<void> getLocationDetails(double latitude, double longitude) async {
    try {
      List<geocoding.Placemark> placemarks =
          await geocoding.placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        geocoding.Placemark place = placemarks[0];
        ref.read(locationDataProvider.notifier).state = placemarks;

        setState(() {
          _stateController.text = place.administrativeArea ?? '';
          _cityController.text = place.locality ?? '';
          _addressController.text =
              '${place.street ?? ''}, ${place.subLocality ?? ''}';
          _pincodeController.text = place.postalCode ?? '';

          final notifier = ref.read(pumpDetailsProvider.notifier);
          notifier.updateState(_stateController.text);
          notifier.updateCity(_cityController.text);
          notifier.updateAddress(_addressController.text);
          notifier.updateZipCode(_pincodeController.text);
        });
      }
    } catch (e) {
      print('Error getting placemark: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pumpDetails = ref.watch(pumpDetailsProvider);
    final notifier = ref.read(pumpDetailsProvider.notifier);

    return Form(
      key: widget.formKey,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(context, "What is the name of your petrol pump?", 18),
            const SizedBox(height: 10),
            _label(context, "Retail Outlet Name*", 14,
                weight: Constant.FONT_WEIGHT_400),
            const SizedBox(height: 5),
            TextFormField(
              controller: _petrolpumpName,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\d')),
                FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
              ],
              
              onChanged: notifier.updatePumpName,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              decoration: _inputDecoration(context, "Enter Text..."),
            ),
            const SizedBox(height: 16),
            _label(context, "Who is your OMC?", 18),
            const SizedBox(height: 5),
            SizedBox(
              height: 50,
              child: DropdownButtonFormField<String>(
                value: pumpDetails.omc,
                validator: (value) => value == null ? 'Please select OMC' : null,
                hint: Text("Please Select",
                    style: AppStyles.customTextStyle(context,
                        Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, 14)),
                items: ['IOCL', 'BPCL', 'HPCL'].map((value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            14)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) notifier.updateOMC(value);
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Constant.WHITE_SECONDARY,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Constant.BLACK_SECONDARY)
                    
                  ),
               focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Constant.BLACK_SECONDARY, width: 1),
                  )
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label(context, "Fill your petrol pump address?", 18),
            const SizedBox(height: 8),
            _buildLocationButton(context),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _inputBlock(
                    context,
                    label: "State*",
                    controller: _stateController,
                    onChanged: notifier.updateState,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _inputBlock(
                    context,
                    label: "City*",
                    controller: _cityController,
                    onChanged: notifier.updateCity,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _inputBlock(context,
                label: "Address*",
                controller: _addressController,
                onChanged: notifier.updateAddress),
            const SizedBox(height: 8),
            _inputBlock(context,
                label: "Zip Code*",
                controller: _pincodeController,
                onChanged: notifier.updateZipCode),
            const SizedBox(height: 16),
            _label(context,
                "Company Email Id for forgot password OTP Verification?", 18),
            const SizedBox(height: 10),
            _label(context, "Email ID*", 14, weight: Constant.FONT_WEIGHT_400),
            const SizedBox(height: 5),
            TextFormField(
              controller: _emailController,
              onChanged: notifier.updateEmail,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Required';
                if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,4}$').hasMatch(value)) {
                  return 'Invalid email';
                }
                return null;
              },
              decoration: _inputDecoration(context, "Enter Text..."),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text, double size,
      {FontWeight weight = Constant.FONT_WEIGHT_500}) {
    return Text(text,
        style: AppStyles.customTextStyle(
            context, Constant.BLACK_PRIMARY, weight, size));
  }

  InputDecoration _inputDecoration(BuildContext context, String hint) {
    return InputDecoration(
      hintText: hint,
     contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            // hintText: "Enter Mobile Number",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            // Default Border
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.3, // Reduce border width here
                              ),
                            ),

                            // Focused Border (When clicked)
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(
                                    0xFF007A4D), // Green Border when focused
                                width: 1.5,
                              ),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.2, // Reduced width
                              ),
                            ),

                            // Error Border
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red, // Error color
                                width: 1.5,
                              ),
                            ),
    );
  }

  Widget _inputBlock(BuildContext context,
      {required String label,
      required TextEditingController controller,
      required Function(String) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, label, 14, weight: Constant.FONT_WEIGHT_400),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          inputFormatters: label == "Zip Code*"
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                  FilteringTextInputFormatter.deny(
                      StringsUtil.EMOJI_DENY_REGEX),
                ]
              : [
                  FilteringTextInputFormatter.deny(RegExp(r'\d')),
                  FilteringTextInputFormatter.deny(
                      StringsUtil.EMOJI_DENY_REGEX),
                ],
          onChanged: onChanged,
          validator: (value) =>
              value == null || value.isEmpty ? 'Required $label' : null,
          decoration: _inputDecoration(context, "Enter Text..."),
        ),
      ],
    );
  }

  Widget _buildLocationButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: loading ? ColorLoader3(): ElevatedButton.icon(
        onPressed: getLocationData,
        icon: Icon(Icons.location_searching_outlined,
            color: Constant.BLACK_SECONDARY),
        label: Text("Current Location",
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_500, 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.black,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
      ),
    );
  }
}
