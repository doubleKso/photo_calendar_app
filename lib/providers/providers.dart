import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// Provider for the selected date
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Provider for the background image
final backgroundImageProvider =
    StateNotifierProvider<BackgroundImageNotifier, File?>((ref) {
  return BackgroundImageNotifier();
});

class BackgroundImageNotifier extends StateNotifier<File?> {
  BackgroundImageNotifier() : super(null) {
    _loadImage();
  }

  Future<void> _loadImage() async {
    final directory = await getApplicationDocumentsDirectory();
    final imageFile = File('${directory.path}/background_image.jpg');
    if (imageFile.existsSync()) {
      state = imageFile;
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imageFile = File('${directory.path}/background_image.jpg');
      await imageFile.writeAsBytes(await pickedFile.readAsBytes());
      state = imageFile;
    }
  }
}
