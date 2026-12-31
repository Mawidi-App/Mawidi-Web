import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

// Unsigned image upload to Cloudinary (no API secret needed client-side)
class CloudinaryService {
  String get _cloudName => dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  String get _uploadPreset => dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';

  String get defaultAvatarUrl =>
      dotenv.env['CLOUDINARY_DEFAULT_AVATAR_URL'] ?? '';

  // Opens the system image picker and uploads the chosen image
  Future<String?> pickAndUploadImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    return uploadImageBytes(bytes, picked.name);
  }

  Future<String> uploadImageBytes(List<int> bytes, String filename) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

    final response = await request.send();
    final body = await response.stream.bytesToString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      final message = (data['error'] as Map<String, dynamic>?)?['message'];
      throw StateError(message ?? 'تعذر رفع الصورة');
    }

    return data['secure_url'] as String;
  }
}
