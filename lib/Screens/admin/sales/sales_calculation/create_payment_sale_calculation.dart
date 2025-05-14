// import 'dart:io';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:dotted_border/dotted_border.dart';


// class SalesPaymentForm extends StatefulWidget {
//   const SalesPaymentForm({super.key});

//   @override
//   State<SalesPaymentForm> createState() => _SalesPaymentFormState();
// }

// class _SalesPaymentFormState extends State<SalesPaymentForm> {
//   final Map<String, File?> _images = {
//     'CCMS': null,
//     'ITPS': null,
//     'UPI': null,
//     'Online Payment': null,
//     'Bank Deposit/CCMS': null,
//   };

//   void _setImage(String key, File image) {
//     setState(() {
//       _images[key] = image;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: Column(
//         children: [
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 PaymentCard(
//                     title: 'CCMS',
//                     imageFile: _images['CCMS'],
//                     onImageSelected: (file) => _setImage('CCMS', file)),
//                 PaymentCard(
//                     title: 'ITPS',
//                     imageFile: _images['ITPS'],
//                     onImageSelected: (file) => _setImage('ITPS', file)),
//                 UPIPaymentSection(
//                     imageFile: _images['UPI'],
//                     onImageSelected: (file) => _setImage('UPI', file)),
//                 PaymentCard(
//                     title: 'Online Payment',
//                     showTwoFields: true,
//                     imageFile: _images['Online Payment'],
//                     onImageSelected: (file) =>
//                         _setImage('Online Payment', file)),
//                 PaymentCard(
//                     title: 'Bank Deposit/CCMS',
//                     imageFile: _images['Bank Deposit/CCMS'],
//                     onImageSelected: (file) =>
//                         _setImage('Bank Deposit/CCMS', file)),
//               ],
//             ),
//           ),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(16),
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//               onPressed: () {},
//               child: const Text("Continue"),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

// class PaymentCard extends StatelessWidget {
//   final String title;
//   final bool showTwoFields;
//   final File? imageFile;
//   final Function(File) onImageSelected;

//   const PaymentCard({
//     super.key,
//     required this.title,
//     this.showTwoFields = false,
//     required this.imageFile,
//     required this.onImageSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       color: Constant.WHITE_PRIMARY,
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12) , ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 12),
//             if (showTwoFields)
//               Row(
//                 children: const [
//                   Expanded(child: PaymentInput(hint: "UTR No")),
//                   SizedBox(width: 8),
//                   Expanded(child: PaymentInput(hint: "Amount")),
//                 ],
//               )
//             else
//               const PaymentInput(hint: "Amount"),
//             const SizedBox(height: 8),
//             DottedBoxCaptureButton(
//               initialFile: imageFile,
//               onImageSelected: onImageSelected,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class UPIPaymentSection extends StatelessWidget {
//   final File? imageFile;
//   final Function(File) onImageSelected;

//   const UPIPaymentSection({
//     super.key,
//     required this.imageFile,
//     required this.onImageSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text("UPI Payments",
//                     style: TextStyle(fontWeight: FontWeight.bold)),
//                 IconButton(
//                     onPressed: () {},
//                     icon: const Icon(Icons.add_circle_outline)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: const [
//                 Expanded(child: PaymentInput(hint: "Phone Number")),
//                 SizedBox(width: 8),
//                 Expanded(child: PaymentInput(hint: "Amount")),
//               ],
//             ),
//             const SizedBox(height: 8),
//             const PaymentInput(hint: "Carry Forward"),
//             const SizedBox(height: 8),
//             DottedBoxCaptureButton(
//               initialFile: imageFile,
//               onImageSelected: onImageSelected,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class PaymentInput extends StatelessWidget {
//   final String hint;

//   const PaymentInput({super.key, required this.hint});

//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       decoration: InputDecoration(
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       ),
//     );
//   }
// }

// class DottedBoxCaptureButton extends StatefulWidget {
//   final File? initialFile;
//   final Function(File) onImageSelected;

//   const DottedBoxCaptureButton({
//     super.key,
//     this.initialFile,
//     required this.onImageSelected,
//   });

//   @override
//   State<DottedBoxCaptureButton> createState() => _DottedBoxCaptureButtonState();
// }

// class _DottedBoxCaptureButtonState extends State<DottedBoxCaptureButton> {
//   File? _imageFile;

//   @override
//   void initState() {
//     super.initState();
//     _imageFile = widget.initialFile;
//   }

//   Future<void> takePicture() async {
//     final imagePicker = ImagePicker();
//     final pickedFile =
//         await imagePicker.pickImage(source: ImageSource.camera);

//     if (pickedFile != null) {
//       final image = File(pickedFile.path);
//       setState(() {
//         _imageFile = image;
//       });
//       widget.onImageSelected(image);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DottedBorder(
//       color: Colors.grey,
//       strokeWidth: 1,
//       dashPattern: [6, 3],
//       borderType: BorderType.RRect,
//       radius: const Radius.circular(12),
//       child: Container(
//         padding: const EdgeInsets.all(10),
//         width: double.infinity,
//         child: Column(
//           children: [
//             Text(
//               _imageFile == null
//                   ? "File upload field for screen shot. Upload files under 1MB."
//                   : "Image selected",
//               style: const TextStyle(fontWeight: FontWeight.w500),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 12),
//             // OutlinedButton.icon(
//             //   onPressed: takePicture,
//             //   icon: const Icon(Icons.camera_alt),
//             //   label: const Text("Capture"),
//             // ),
//              SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: () {
//                   takePicture(
                    
//                   );
//                 },
//                 icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
//                 label: Text(
//                   "Capture",
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.GREEN_PRIMARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_14),
//                 ),
//                 style: AppStyles.outlineButtonStyle(),
//               ),
//             ),
//             if (_imageFile != null)
//               Padding(
//                 padding: const EdgeInsets.only(top: 10),
//                 // child: Image.file(_imageFile!, height: 100),
//   child: Card(
//   child: Padding(
//     padding: const EdgeInsets.all(8.0),
//     child: Text("${_imageFile?.path.split('/').last ?? 'No image selected'}"),
//   ),
// ),


//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';

class SalesPaymentForm extends StatefulWidget {
  const SalesPaymentForm({super.key});

  @override
  State<SalesPaymentForm> createState() => _SalesPaymentFormState();
}

class _SalesPaymentFormState extends State<SalesPaymentForm> {
  final Map<String, File?> _images = {
    'CCMS': null,
    'ITPS': null,
    'UPI': null,
    'Online Payment': null,
    'Bank Deposit/CCMS': null,
  };

  void _setImage(String key, File? image) {
    setState(() {
      _images[key] = image;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PaymentCard(
                    title: 'CCMS',
                    imageFile: _images['CCMS'],
                    onImageSelected: (file) => _setImage('CCMS', file)),
                PaymentCard(
                    title: 'ITPS',
                    imageFile: _images['ITPS'],
                    onImageSelected: (file) => _setImage('ITPS', file)),
                UPIPaymentSection(
                    imageFile: _images['UPI'],
                    onImageSelected: (file) => _setImage('UPI', file)),
                PaymentCard(
                    title: 'Online Payment',
                    showTwoFields: true,
                    imageFile: _images['Online Payment'],
                    onImageSelected: (file) =>
                        _setImage('Online Payment', file)),
                PaymentCard(
                    title: 'Bank Deposit/CCMS',
                    imageFile: _images['Bank Deposit/CCMS'],
                    onImageSelected: (file) =>
                        _setImage('Bank Deposit/CCMS', file)),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {},
              child: const Text("Continue"),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentCard extends StatelessWidget {
  final String title;
  final bool showTwoFields;
  final File? imageFile;
  final Function(File?) onImageSelected;

  const PaymentCard({
    super.key,
    required this.title,
    this.showTwoFields = false,
    required this.imageFile,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Constant.WHITE_PRIMARY,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (showTwoFields)
              Row(
                children: const [
                  Expanded(child: PaymentInput(hint: "UTR No")),
                  SizedBox(width: 8),
                  Expanded(child: PaymentInput(hint: "Amount")),
                ],
              )
            else
              const PaymentInput(hint: "Amount"),
            const SizedBox(height: 8),
            DottedBoxCaptureButton(
              initialFile: imageFile,
              onImageSelected: onImageSelected,
            ),
          ],
        ),
      ),
    );
  }
}

class UPIPaymentSection extends StatelessWidget {
  final File? imageFile;
  final Function(File?) onImageSelected;

  const UPIPaymentSection({
    super.key,
    required this.imageFile,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Constant.WHITE_PRIMARY,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("UPI Payments",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.add_circle_outline)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                Expanded(child: PaymentInput(hint: "Phone Number")),
                SizedBox(width: 8),
                Expanded(child: PaymentInput(hint: "Amount")),
              ],
            ),
            const SizedBox(height: 8),
            const PaymentInput(hint: "Carry Forward"),
            const SizedBox(height: 8),
            DottedBoxCaptureButton(
              initialFile: imageFile,
              onImageSelected: onImageSelected,
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentInput extends StatelessWidget {
  final String hint;

  const PaymentInput({super.key, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class DottedBoxCaptureButton extends StatefulWidget {
  final File? initialFile;
  final Function(File?) onImageSelected;

  const DottedBoxCaptureButton({
    super.key,
    this.initialFile,
    required this.onImageSelected,
  });

  @override
  State<DottedBoxCaptureButton> createState() => _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState extends State<DottedBoxCaptureButton> {
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _imageFile = widget.initialFile;
  }

  Future<void> takePicture() async {
    final imagePicker = ImagePicker();
    final pickedFile =
        await imagePicker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final image = File(pickedFile.path);
      setState(() {
        _imageFile = image;
      });
      widget.onImageSelected(image);
    }
  }

  void deleteImage() {
    setState(() {
      _imageFile = null;
    });
    widget.onImageSelected(null); // Notify parent about image deletion
  }

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        child: Column(
          children: [
            Text(
              _imageFile == null
                  ? "File upload field for screen shot. Upload files under 1MB."
                  : "Image selected",
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  takePicture();
                },
                icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                label: Text(
                  "Capture",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
            ),
            if (_imageFile != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Text(
                          "${_imageFile?.path.split('/').last ?? 'No image selected'}",
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        IconButton(
                          onPressed: deleteImage, // Handle the delete action
                          icon: const Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
