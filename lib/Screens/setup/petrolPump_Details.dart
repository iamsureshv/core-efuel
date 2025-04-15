// import 'package:flutter/material.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class PumpDetailsScreen extends ConsumerStatefulWidget{
//   final GlobalKey<FormState> formKey;

//   const PumpDetailsScreen({super.key, required this.formKey});

//   @override
//   _PumpDetailsScreenState createState() => _PumpDetailsScreenState();
// }

// class _PumpDetailsScreenState extends ConsumerState<PumpDetailsScreen> {
//   final TextEditingController pumpNameController = TextEditingController();
//   final TextEditingController streetController = TextEditingController();
//   final TextEditingController cityController = TextEditingController();
//   final TextEditingController stateController = TextEditingController();
//   final TextEditingController zipCodeController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController addressController = TextEditingController();

//   String? selectedOMC;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: SingleChildScrollView(
//         child: Form(
//           key: widget.formKey,
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("What is the name of your petrol pump?",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//                 SizedBox(height: Constant.CONTAINER_SIZE_10),
//                 Text("Retail Outlet Name*",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
//                 SizedBox(height: Constant.SIZE_05),
//                 TextFormField(
//                   controller: pumpNameController,
//                   validator: (value) =>
//                       value == null || value.isEmpty ? 'Required' : null,
//                   decoration: _inputDecoration("Enter Text..."),
//                 ),
//                 const SizedBox(height: 8),
//                 Text("Who is your OMC?",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//                 const SizedBox(height: 5),
//                 DropdownButtonFormField<String>(
//                   value: selectedOMC,
//                   validator: (value) => value == null ? 'Please select OMC' : null,
//                   hint: Text("Please Select",
//                       style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
//                   items: ['IOCL', 'BPCL', 'HPCL'].map((String value) {
//                     return DropdownMenuItem<String>(
//                       value: value,
//                       child: Text(value,
//                           style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                               Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
//                     );
//                   }).toList(),
//                   onChanged: (value) {
//                     setState(() {
//                       selectedOMC = value;
//                     });
//                   },
//                   decoration: InputDecoration(
//                     filled: true,
//                     fillColor: Colors.grey[100],
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Text("Fill your petrol pump address?",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//                 const SizedBox(height: 8),
//                 _buildLocationButton(),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildInputField(controller: stateController, label: 'State*'),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: _buildInputField(controller: cityController, label: 'City*'),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 _buildInputField(controller: addressController, label: 'Address*'),
//                 const SizedBox(height: 8),
//                 _buildInputField(controller: zipCodeController, label: 'Zip Code*'),
//                 const SizedBox(height: 16),
//                 Text("Company Email Id for forgot password OTP Verification?",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//                 SizedBox(height: Constant.CONTAINER_SIZE_10),
//                 Text("Email ID*",
//                     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
//                 SizedBox(height: Constant.SIZE_05),
//                 TextFormField(
//                   controller: emailController,
//                   validator: (value) {
//                     if (value == null || value.isEmpty) return 'Required';
//                     if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,4}$')
//                         .hasMatch(value)) return 'Invalid email';
//                     return null;
//                   },
//                   decoration: _inputDecoration("Enter Text..."),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: AppStyles.customTextStyle(context, Constant.GREYISH_BLUE,
//           Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
//       filled: true,
//       fillColor: Colors.grey[100],
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12.0),
//         borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
//       ),
//     );
//   }

//   Widget _buildInputField({
//     required TextEditingController controller,
//     required String label,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           validator: (value) =>
//               value == null || value.isEmpty ? 'Required' : null,
//           decoration: _inputDecoration("Enter Text..."),
//         ),
//       ],
//     );
//   }

//   Widget _buildLocationButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton.icon(
//         onPressed: () {
//           // Choose location logic
//         },
//         icon: Icon(Icons.location_searching_outlined,
//             color: Constant.BLACK_SECONDARY),
//         label: Text("Choose Location",
//             style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_500,
//                 Constant.CONTAINER_SIZE_16)),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.grey[300],
//           foregroundColor: Colors.black,
//           shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.all(Radius.circular(8)),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:location/location.dart';
class PetrolpumpDetails extends ConsumerStatefulWidget{
    final GlobalKey<FormState> formKey;
    const PetrolpumpDetails({super.key, required this.formKey});
  _PumpDetailsState createState() => _PumpDetailsState();
}
class _PumpDetailsState extends ConsumerState <PetrolpumpDetails> {


  
    static final Location _location = Location();
  static LocationData? _locationData;
 Future<void> getLocationData() async {
    try {
      _locationData = await _location.getLocation();
      double latitude = _locationData!.latitude!;
      double longitude = _locationData!.longitude!;
      Utils.printLog("locationData  :::::::::: ${_locationData}");
      print(
          "Location data fetched: $_locationData      ${_locationData!.latitude!}  ${_locationData!.longitude!}");
      getLocationDetails(latitude, longitude);
      setState(() {
        //  final longitudedailyReport = ref.watch(longitude);
        ref.read(latitudeProvider.notifier).state = latitude;
        ref.read(longitudeProvider.notifier).state = longitude;
      });
    } catch (e) {
      print("Error fetching location data: $e");
    }
  }

/**
 * this method is used get exact location based on latitude and longitude .
 * */
  Future<void> getLocationDetails(double latitude, double longitude) async {
    try {
      List<geocoding.Placemark> placemarks =
          await geocoding.placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        geocoding.Placemark place = placemarks[0];
        setState(() {
          ref.read(locationDataProvider.notifier).state = placemarks;
        });
        // Print address details
        Utils.printLog("placemarks ::::::::::$placemarks");
        print('Location: ${place.name}, ${place.locality}, ${place.country}');
      } else {
        print('No location data found for the given coordinates.');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
  @override
  Widget build(BuildContext context,) {
    final pumpDetails = ref.watch(pumpDetailsProvider);
    final notifier = ref.read(pumpDetailsProvider.notifier);

    return Form(
      key:widget. formKey,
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
              initialValue: pumpDetails.pumpName,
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
            DropdownButtonFormField<String>(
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
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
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
                    initialValue: pumpDetails.state,
                    onChanged: notifier.updateState,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _inputBlock(
                    context,
                    label: "City*",
                    initialValue: pumpDetails.city,
                    onChanged: notifier.updateCity,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _inputBlock(context,
                label: "Address*",
                initialValue: pumpDetails.address,
                onChanged: notifier.updateAddress),
            const SizedBox(height: 8),
            _inputBlock(context,
                label: "Zip Code*",
                initialValue: pumpDetails.zipCode,
                onChanged: notifier.updateZipCode),
            const SizedBox(height: 16),
            _label(context,
                "Company Email Id for forgot password OTP Verification?", 18),
            const SizedBox(height: 10),
            _label(context, "Email ID*", 14, weight: Constant.FONT_WEIGHT_400),
            const SizedBox(height: 5),
            TextFormField(
              initialValue: pumpDetails.email,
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
      hintStyle: AppStyles.customTextStyle(
          context, Constant.GREYISH_BLUE, Constant.FONT_WEIGHT_400, 14),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
    );
  }

  Widget _inputBlock(BuildContext context,
      {required String label,
      required String initialValue,
      required Function(String) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, label, 14, weight: Constant.FONT_WEIGHT_400),
        const SizedBox(height: 8),
        TextFormField(
                
       inputFormatters: label == "Zip Code*"
      ? [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
          FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
        ]
      : [
      FilteringTextInputFormatter.deny(RegExp(r'\d')),
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
        ],
          initialValue: initialValue,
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
      child: ElevatedButton.icon(
        onPressed: () {
         
        },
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
