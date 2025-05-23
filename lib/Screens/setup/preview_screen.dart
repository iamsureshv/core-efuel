import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/approval_transaction_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/dealerMargin_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_storage_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/nonFuel_StockDetails_Provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuelPrice_model.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/shift_time_provider.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
class InitialSetupPreviewScreen extends ConsumerStatefulWidget{
  InitialSetupPreviewState createState() => InitialSetupPreviewState();
}
class InitialSetupPreviewState extends ConsumerState<InitialSetupPreviewScreen> {
  // const InitialSetupPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pumpDetails = ref.read(pumpDetailsProvider);
    final fuelState = ref.read(fuelSelectionProvider);
    final fuelStorageState = ref.read(fuelTankProvider);
    final nonFuelStockItems = ref.read(nonFuelStockProvider);
    final shiftTimes = ref.watch(shiftTimeProvider);
    final fuelPriceList = ref.read(fuelPriceProvider);
    final dealerMargins = ref.read(dealerMarginProvider);
    final approvalState = ref.read(approvalProvider);
   final  latitude = ref.watch(latitudeProvider);
   final  longitude = ref.watch(longitudeProvider);
    return Scaffold(
      appBar:CustomAppBar(title: "Preview",leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            // NavUtil.navigateToPushScreen(
            //     context, AdminD());
            NavUtil.onBackPressed(context);
          },
        ),),

      backgroundColor: Constant.WHITE_SECONDARY,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            buildSectionCard("1. Pump Details", [
              infoTileDetail(context,  "What is the name of your petrol pump?", pumpDetails.pumpName),
              infoTileDetail(context,  "Who is your petrol Supplier?", pumpDetails.omc),
              Text("Where is your petrol pump located?" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
              // infoTile("Email", pumpDetails.email),
              infoTile(context, "State", pumpDetails.state),
              Divider(),
              infoTile(context, "City", pumpDetails.city),
                 Divider(),
              infoTile(context, "Street", pumpDetails.address),
                 Divider(),
              infoTile(context, "Zip Code", pumpDetails.zipCode),
            ]),
            buildSectionCard("2. Fuel Types Available", [
                             Text("What types of fuel do you  sell at this station?" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),

              ...fuelState.selectedFuelItems.map((item) => SizedBox(  width:double.infinity  ,    child: Text( item, style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),))),
              if (fuelState.customFuelOthers.isNotEmpty)
                infoTile(context,  "Others", fuelState.customFuelOthers.join( ', ')),
            ]),
            buildSectionCard("3. Non-fuel Products", [
                                           Text("Which additional products or services do you offer?" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),

              ...fuelState.selectedNonFuelItems.map((item) => SizedBox( width:double.infinity   ,child:  Text( item, style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),))),
              if (fuelState.customNonFuelOthers.isNotEmpty)
                infoTile(context,  "Others", fuelState.customNonFuelOthers.join(', ')),
            ]),
            buildSectionCard("4. Fuel Storage and Capacity", [
                            Text("What is the capacity of each fuel tank at your station?" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
SizedBox(height: Constant.SIZE_05,),
              ...fuelStorageState.map((tank) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    infoTile(context, "Fuel Type", tank.fuelType),
                 Divider(),
                  infoTile(context, "Tank No", tank.tankNo.toString()),
                   Divider(),
                  infoTile(context, "Tank Capacity", tank.tankCapacity),
                     Divider(),
                  infoTile(context, "Available Fuel in tank", tank.availableFuel),
                               const Divider(height: 2,color: Constant.BLACK_PRIMARY,),
                ],
              )),
            ]),
            buildSectionCard("5. Non-Fuel Stock Details", [
               Text("What types of non fuel stock do you need to store?" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),

               SizedBox(height: Constant.SIZE_05,),
              ...nonFuelStockItems.map((item) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              
                  infoTile(context, "Product Category", item.selectedCategory ?? 'N/A'),
                 const Divider(),
                  infoTile(context, "Product Name", item.selectedBrand ?? 'N/A'),
                     const Divider(),
                          infoTile(context, "Product Type", item.productType??""),
                             const Divider(),
                  infoTile(context, "Current Stock Level", item.stockQuantity ??""),
                     const Divider(),
                  // infoTile(context, "Price", item.price ??""),
                  infoTile(context, "Expiration Date", item.expirationDate?.toLocal().toString().split(' ')[0] ?? 'N/A'),
                  const Divider(height: 2,color: Constant.BLACK_PRIMARY,),
                ],
              )),
            ]),
            // buildSectionCard("6. Operation Hours", [
            //   ...shiftTimes.asMap().entries.map((entry) {
            //     final i = entry.key;
            //     final shift = entry.value;
            //     return infoTile(context, "Shift ${i + 1}",
            //       "${shift.startTime?.format(context)} - ${shift.endTime?.format(context)}");
            //   }),
            // ]),
            buildSectionCard("6. Operational Hours", [
  ...shiftTimes.asMap().entries.map((entry) {
    final index = entry.key;
    final shift = entry.value;
    final start = shift.startTime?.format(context) ?? "N/A";
    final end = shift.endTime?.format(context) ?? "N/A";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "What are the operating hours for the Shift ${index + 1}?",
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                start,
               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
              ),
            ),
            // const SizedBox(width: 10),
             Expanded(
              child: Text(
                "|",
               style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
              ),
            ),
            Expanded(
              child: Text(
                end,
                              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),

              ),
            ),
          ],
        ),
        Divider(),
        const SizedBox(height: 12),
      ],
    );
  }),
]),

            buildSectionCard("7. Fuel Prices", [
              ...fuelPriceList.map((price) =>
                Column(
                  children: [
                      infoTile(context,"Fuel Type", price.fuelType ?? "" ),
                  infoTile(context,"Price", "₹ ${price.price ?? 0}" )
                  ],
                )),
                Divider()
            ]),
         buildSectionCard("8. Sales Margins", [
  if ((dealerMargins.margins['MS'] ?? '').isNotEmpty)
    infoTile(context, "MS", dealerMargins.margins['MS']!),
    if ((dealerMargins.margins['MS'] ?? '').isNotEmpty)
  Divider(),
  if ((dealerMargins.margins['XP95'] ?? '').isNotEmpty)
    infoTile(context, "XP95", dealerMargins.margins['XP95']!),
     if ((dealerMargins.margins['XP95'] ?? '').isNotEmpty)
  Divider(),
  
  if ((dealerMargins.margins['HSD'] ?? '').isNotEmpty)
    infoTile(context, "HSD", dealerMargins.margins['HSD']!),
     if ((dealerMargins.margins['HSD'] ?? '').isNotEmpty)
  Divider(),
  if ((dealerMargins.margins['XG'] ?? '').isNotEmpty)
    infoTile(context, "XG", dealerMargins.margins['XG']!),
     if ((dealerMargins.margins['XG'] ?? '').isNotEmpty)
  Divider(),
  if ((dealerMargins.margins['CNG'] ?? '').isNotEmpty)
    infoTile(context, "CNG", dealerMargins.margins['CNG']!),
      if ((dealerMargins.margins['CNG'] ?? '').isNotEmpty)
  Divider(),
  if ((dealerMargins.margins['LPG'] ?? '').isNotEmpty)
    infoTile(context, "LPG", dealerMargins.margins['LPG']!),
]),

           // Admin Approvals
buildSectionCard("9. Admin Approvals", [
  Text(
    "Select whether approval is mandatory for these tasks",
    style: AppStyles.customTextStyle(
      context,
      Constant.BLACK_SECONDARY,
      Constant.FONT_WEIGHT_400,
      Constant.CONTAINER_SIZE_14,
    ),
  ),
  const SizedBox(height: 10),
  ...[
    ...approvalState.selectedApproval,
    ...approvalState.selectedCustomApproval
  ].map(
    (task) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Text(
        task,
        style: const TextStyle(fontSize: 15),
      ),
    ),
  ),
]),

// Payment Methods
buildSectionCard("10. Admin Approvals", [
  Text(
    "Which payment methods do you want to enable for transactions?",
    style: AppStyles.customTextStyle(
      context,
      Constant.BLACK_SECONDARY,
      Constant.FONT_WEIGHT_400,
      Constant.CONTAINER_SIZE_14,
    ),
  ),
  const SizedBox(height: 10),
  ...[
    ...approvalState.selectedTransaction,
    ...approvalState.selectedCustomTransaction
  ].map(
    (method) => Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Text(
        method,
        style: const TextStyle(fontSize: 15),
      ),
    ),
  ),
]),

            const SizedBox(height: 30),
            // Center(
            //   child: ElevatedButton.icon(
            //     onPressed: () {
            //       Navigator.pop(context);
            //     },
            //     icon: const Icon(Icons.done),
            //     label: const Text("Confirm"),
            //   ),
            // )
          ],
        ),
      ),
      bottomNavigationBar:  Padding(
        padding:  EdgeInsets.symmetric( horizontal:   8.0 , vertical: 6),
        child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                       onPressed: () async {
                        
              // if (!validateAllSteps(context)) return;
int? userID;
 await SharedPreferenceUtils.getIntValuesSF("USERID").then((userId) {
              Utils.printLog(" userId   ::: $userId");
              setState(() {
                userID = userId;
                Utils.printLog(" userID   ::: $userID");
              });
            });

  final fuelState = ref.read(fuelSelectionProvider);
  final fuelStorageState = ref.read(fuelTankProvider);
  final nonFuelStockItems = ref.read(nonFuelStockProvider);
  final shiftTimes = ref.watch(shiftTimeProvider);
  final fuelPriceList = ref.read(fuelPriceProvider);
  final dealerMargins = ref.read(dealerMarginProvider);
  final approvalState = ref.read(approvalProvider);

  try {
    final body = {
      "request": {
        "petrolPumpName": pumpDetails.pumpName??"",
        "OMC": pumpDetails.omc??"",
        "longitude": longitude??"",
      "latitude":latitude??"",
        "address": pumpDetails.address??"",
        "state": pumpDetails.state??"",
        "city": pumpDetails.city??"",
        "zipCode": pumpDetails.zipCode??"",
     
        "companyEmail": pumpDetails.email??"",
        "userId": userID,
      },
      "fuelTypes": fuelState.selectedFuelItems.join(',')??"",
      "nonFuelProducts": fuelState.selectedNonFuelItems.join(',')??"",

      "fuelStorage": fuelStorageState.where((tank) =>
        int.tryParse(tank.tankNo) != null &&
        int.tryParse(tank.tankCapacity) != null &&
        int.tryParse(tank.availableFuel) != null
      ).map((tank) => {
        "fuelType": tank.fuelType,
        "tankNumber": int.tryParse(tank.tankNo) ?? 0,
        "tankCapacity": int.tryParse(tank.tankCapacity) ?? 0,
        "currentStock": int.tryParse(tank.availableFuel) ?? 0,
      }).toList()??[],

      "nonFuelStock": nonFuelStockItems.where((item) =>
        int.tryParse(item.stockQuantity) != null &&
        int.tryParse(item.price) != null
      ).map((item) => {
        "category": item.selectedCategory,
        "productType": item.productType,
        "productName": item.selectedBrand,
        "quantity": int.tryParse(item.stockQuantity) ?? 0,
        "expirationDate": item.expirationDate?.toIso8601String(),
        "price": int.tryParse(item.price) ?? 0,
      }).toList()??[],

      "operationHours": [
        {
          "shift1Start": shiftTimes[0].startTime?.format(context) ?? "",
          "shift1End": shiftTimes[0].endTime?.format(context) ?? "",
          "shift2Start": shiftTimes[1].startTime?.format(context) ?? "",
          "shift2End": shiftTimes[1].endTime?.format(context) ?? "",
          "shift3Start": shiftTimes[2].startTime?.format(context) ?? "",
          "shift3End": shiftTimes[2].endTime?.format(context) ?? "",
        }
      ]??[],

      "fuelPrice": fuelPriceList.map((p) => {
        "fuelType": p.fuelType,
        "price": p.price,
      }).toList()??[],

      // "dealerMargin": [
      //   if (dealerMargins.ms.isNotEmpty && double.tryParse(dealerMargins.ms) != null)
      //     {"fuelType": "MS", "number": double.tryParse(dealerMargins.ms)},
      //   if (dealerMargins.xp95.isNotEmpty && double.tryParse(dealerMargins.xp95) != null)
      //     {"fuelType": "XP95", "number": double.tryParse(dealerMargins.xp95)},
      //   if (dealerMargins.hsd.isNotEmpty && double.tryParse(dealerMargins.hsd) != null)
      //     {"fuelType": "HSD", "number": double.tryParse(dealerMargins.hsd)},
      //   if (dealerMargins.xg.isNotEmpty && double.tryParse(dealerMargins.xg) != null)
      //     {"fuelType": "XG", "number": double.tryParse(dealerMargins.xg)},
      //   if (dealerMargins.cng.isNotEmpty && double.tryParse(dealerMargins.cng) != null)
      //     {"fuelType": "CNG", "number": double.tryParse(dealerMargins.cng)},
      //   if (dealerMargins.lpg.isNotEmpty && double.tryParse(dealerMargins.lpg) != null)
      //     {"fuelType": "LPG", "number": double.tryParse(dealerMargins.lpg)},
      // ]??[],
         "dealerMargin": [
                    for (final entry in dealerMargins.margins.entries)
                      if (entry.value.isNotEmpty && double.tryParse(entry.value) != null)
                        {
                          "fuelType": entry.key,
                          "number": double.tryParse(entry.value),
                        },
                  ]??[],

      "adminApprovals": [
        ...approvalState.selectedApproval,
        ...approvalState.selectedCustomApproval,
      ].join(',')??[],

      "paymentMethod": [
        ...approvalState.selectedTransaction,
        ...approvalState.selectedCustomTransaction,
      ].join(',')??[],
    };

    Utils.printLog("Submitting JSON data: $body");

    /// You can uncomment and use your real API logic here
    
    final params = {
      "jsonData": body,
      'url': NetworkUrl.createInitialSetup,
    };
Utils.printLog("params   ::: $params");
    final SuccessErrorMessageModel response =
        await ref.read(initialSetupRequestProvider(params).future);
Utils.printLog("response :: $response");
    if (response.message?.isNotEmpty == true || response.error?.isNotEmpty == true) {
      Utils.showToasts(response.message ?? response.error ?? "Submission complete", context, ToastGravity.CENTER);
    }
    

//     // Navigate to preview if needed
    // NavUtil.navigateToPushScreen(context, InitialSetupPreviewScreen());
  } catch (e) {
    debugPrint("Error during submission: $e");
    Utils.showToast("Something went wrong. Please check your entries.");
  }

  
},

                        child: Text(
                          "Submit",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.WHITE_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
      ),
    );
  }

  Widget buildSectionCard(String sectionTitle, List<Widget> content) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sectionTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...content,
        ],
      ),
    );
  }

  Widget infoTile(BuildContext context,  String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text("$title:",  style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
          Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(":"))),
          Expanded(flex: 5, child: Align( alignment: Alignment.centerRight, child: Text(value?.isNotEmpty == true ? value! : "N/A"))),
        ],
      ),
    );
  }
  Widget infoTileDetail(BuildContext context,  String title, String? value) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$title:", style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
          Text(value?.isNotEmpty == true ? value! : "N/A" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
          Divider()
        ],
      ),
    );
  }
}
