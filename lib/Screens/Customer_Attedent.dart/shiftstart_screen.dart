import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class ShiftStartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
final TextEditingController _filePathController = TextEditingController();
    Future<void> _pickPDF(BuildContext context) async {
       
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [StringsUtil.pdf],
    );

    if (result != null) {
      File file = File(result.files.single.path!);

      _filePathController.text = file.path;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selected file: ${result.files.single.name}'),
        ),
      );
    } else {
      Utils.printLog("User canceled the picker");
    }
  }
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text("Shift Start"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: DottedBorder(
                borderType: BorderType.RRect,
                radius: Radius.circular(Constant.CONTAINER_SIZE_10),
                dashPattern: [
                  Constant.CONTAINER_SIZE_10,
                  Constant.CONTAINER_SIZE_15
                ],
                strokeCap: StrokeCap.round,
                color: Constant.black,
                child: Container(
                height: height / 2,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     Text(
                      "Start Shift with Selfie Verification",
                      style: TextStyle(fontSize: Constant.CONTAINER_SIZE_16, color: Constant.black, fontWeight: FontWeight.w500),
                    ),
                     SizedBox(height: Constant.CONTAINER_SIZE_16),
                    SizedBox(
                      width: width / 3,
                      child: OutlinedButton(
                        onPressed: () {
                          Utils.printLog("clicked");
                          _pickPDF(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Constant.black),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12)),
                        ),
                        child: const Text("Take Selfie"),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
             SizedBox(height: height*0.1),
            // const Spacer(),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(Constant.CONTAINER_SIZE_15),
                  topRight: Radius.circular(Constant.CONTAINER_SIZE_15),
                ),
                color: Constant.greycolor2,
              ),
              child: Padding(
                padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "Pump SNo",
                        style: AppStyles.heading(context),
                      ),
                    ),
                     SizedBox(height: Constant.SIZE_08),
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Enter Number",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Constant.SIZE_08),
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        filled: true,
                        // fillColor: Constant.greyshade100,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                     SizedBox(height: Constant.SIZE_08),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.greydark,
                          padding:  EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Constant.SIZE_08),
                          ),
                        ),
                        child: Text(
                          "Shift Start",
                          style: TextStyle(
                              color: Constant.white,
                              fontSize: Constant.CONTAINER_SIZE_16,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
