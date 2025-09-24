import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register/create_density_register.dart';
import 'package:efuelsoft/common/app_imports.dart';

mixin DensityImageCaptureMixin on ConsumerState<CreateDensityRegisterPage> {
  Future<void> captureReceipt(
      String fuelType, Map<String, List<File>> fuelTypeImages) async {
    final imagePicker = ImagePicker();
    Utils.takePicture(
      context,
      imagePicker,
      showDocument: true,
      (croppedImage) {
        if (croppedImage != null) {
          setState(() {
            final fileName =
                "${fuelType}_${DateTime.now().millisecondsSinceEpoch}.jpg";
            final renamedFile = croppedImage
                .renameSync("${croppedImage.parent.path}/$fileName");
            fuelTypeImages.putIfAbsent(fuelType, () => []);
            fuelTypeImages[fuelType]!.add(renamedFile);
          });
        }
      },
      onDocumentPicked: (docFile) async {
        final fileName =
            "${fuelType}_${DateTime.now().millisecondsSinceEpoch}_${docFile.path.split('/').last}";
        final newPath = "${docFile.parent.path}/$fileName";
        final renamedFile = await File(docFile.path).copy(newPath);
        setState(() {
          fuelTypeImages.putIfAbsent(fuelType, () => []);
          fuelTypeImages[fuelType]!.add(renamedFile);
        });
      },
    );
  }
}
