import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CertificateListScreen extends ConsumerStatefulWidget {
  const CertificateListScreen({super.key});

  @override
  ConsumerState<CertificateListScreen> createState() =>
      _CertificateListScreenState();
}

class _CertificateListScreenState extends ConsumerState<CertificateListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Certificate",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: SvgPicture.asset(ImageAndSvgUtils.CRETIFICATE_SVG),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_30),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_20),
                child: Text(
                  "No Certificates Uploaded Yet",
                  textAlign: TextAlign.center,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_30),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showFuelInputBottomSheet(
                        context,
                        "Add Certificates",
                      );
                    },
                    style: AppStyles.alertBoxButtonStyle(),
                    icon: const Icon(
                      Icons.add,
                      color: Constant.WHITE_PRIMARY,
                    ),
                    label: Text(
                      "Add New Certificate",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String filename) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: 'Ravi',
        child: AddCertificateBottomSheet(header: filename, isEdit: false),
      ),
    );
  }
}
