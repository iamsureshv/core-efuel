import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

class SelectedImageNotifier extends StateNotifier<File?> {
  SelectedImageNotifier() : super(null);

  void setImage(File image) {
    state = image;
  }

  void removeImage() {
    state = null;
  }
}

// Riverpod provider for managing selected image state
final selectedImageProvider =
    StateNotifierProvider<SelectedImageNotifier, File?>((ref) {
  return SelectedImageNotifier();
});
