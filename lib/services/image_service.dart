import 'dart:io';

import 'package:image_picker/image_picker.dart';

class ImageService {
  ImageService._();

  static final ImageService instance = ImageService._();
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImageFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile == null) {
      return null;
    }
    return File(pickedFile.path);
  }

  Future<File?> pickImageFromCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (pickedFile == null) {
      return null;
    }
    return File(pickedFile.path);
  }
}
