import 'dart:convert';
import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/view_certificate.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CertificateList extends ConsumerStatefulWidget {
  const CertificateList({super.key});

  @override
  CertificateListState createState() => CertificateListState();
}

class CertificateListState extends ConsumerState<CertificateList> {
  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getAllCertificateUrl,
    });

    final certificateAsyncValue = ref.watch(getAllCertificateProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Certificate",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: certificateAsyncValue.maybeWhen(
        data: (data) {
          final certificates = data.certificateData;
          if (certificates == null || certificates.isEmpty) {
            return Container();
          }
          return Padding(
            padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
            child: FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                Utils.showAnimatedBottomDialog(
                  context: context,
                  header: "Add Certificates",
                  child: AddCertificateBottomSheet(
                    header: "Add Certificates",
                    isEdit: false,
                  ),
                );
              },
              shape: const CircleBorder(),
              child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
            ),
          );
        },
        orElse: () => null,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: certificateAsyncValue.when(
          loading: () => Center(child: ColorLoader3()),
          error: (error, stackTrace) => Center(
            child: Text(
              "Error loading data",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
          data: (data) {
            final certificates = data.certificateData;

            if (certificates == null || certificates.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.CRETIFICATE_SVG),
                      SizedBox(height: Constant.CONTAINER_SIZE_30),
                      Text(
                        "No Certificates Uploaded Yet",
                        textAlign: TextAlign.center,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_30),
                      ElevatedButton.icon(
                        onPressed: () {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "Add Certificates",
                            child: AddCertificateBottomSheet(
                              header: "Add Certificates",
                              isEdit: false,
                            ),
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
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              itemCount: certificates.length,
              padding:
                  EdgeInsets.only(top: Constant.SIZE_08, left: 5, right: 5),
              itemBuilder: (context, index) {
                final cert = certificates[index];

                return Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: 4.0, horizontal: Constant.SIZE_08),
                  child: GestureDetector(
                    onTap: () {
                      ref.invalidate(viewComplainesProvider);
                      NavUtil.navigateToPushScreen(
                        context,
                        CertificateDetailsScreen(
                          id: cert.id ?? 0,
                          certificateData: cert,
                        ),
                      );
                    },
                    child: Container(
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      child: ListTile(
                        title: Text(
                          cert.certificateName ?? "No Name",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                        subtitle: Text(
                          cert.expireDate ?? "No Expiry Date",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                        trailing: SvgPicture.asset(
                            ImageAndSvgUtils.ARROW_FORWARD_IOS),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
