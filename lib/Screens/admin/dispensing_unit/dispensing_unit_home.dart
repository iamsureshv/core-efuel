import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class DispensingUnitScreen extends StatelessWidget {
  const DispensingUnitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Dispensing Unit",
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
                child: SvgPicture.asset(ImageAndSvgUtils.PETROL_PUMP),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_30),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_20),
                child: Text(
                  "Please enter the Serial Number of the dispensing unit to proceed.",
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
                      NavUtil.navigateToPushScreen(context,
                          DispensingUnitFormScreen(isEdit: false));
                    },
                    style: AppStyles.alertBoxButtonStyle(),
                    icon: const Icon(
                      Icons.add,
                      color: Constant.WHITE_PRIMARY,
                    ),
                    label: Text(
                      "Add Dispensing Unit SNo",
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
}
