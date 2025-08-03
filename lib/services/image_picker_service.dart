import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndCropImage(BuildContext context) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return null;

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          if (!kIsWeb)
            AndroidUiSettings(
              toolbarTitle: 'Crop Image',
              toolbarColor: Colors.black,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
            ),
          if (!kIsWeb)
            IOSUiSettings(
              aspectRatioLockEnabled: true,
              title: 'Crop Image',
            ),
          if (kIsWeb)
            WebUiSettings(
              context: context,
            ),
        ],
      );

      if (croppedFile == null) return null;

      return croppedFile.path;
    } catch (e) {
      debugPrint("Error picking/cropping image: $e");
      return null;
    }
  }
}
