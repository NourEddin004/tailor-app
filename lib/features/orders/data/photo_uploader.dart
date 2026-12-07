import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/config.dart';

abstract interface class PhotoUploader {
  /// Uploads a photo and returns its URL.
  Future<String> upload(Uint8List bytes);
}

/// Unsigned upload to Cloudinary (the same image host the Muhayya app uses).
class CloudinaryPhotoUploader implements PhotoUploader {
  CloudinaryPhotoUploader(this._client);

  final http.Client _client;

  @override
  Future<String> upload(Uint8List bytes) async {
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloud}/image/upload',
            ),
          )
          ..fields['upload_preset'] = AppConfig.cloudinaryPreset
          ..fields['folder'] = 'orders'
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: 'piece.jpg'),
          );
    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    if (response.statusCode != 200) {
      throw Exception('Photo upload failed: ${response.statusCode}');
    }
    return (jsonDecode(response.body) as Map<String, dynamic>)['secure_url']
        as String;
  }
}

/// Sample-data mode: keeps the photo inside the app as a data URL.
class FakePhotoUploader implements PhotoUploader {
  @override
  Future<String> upload(Uint8List bytes) async =>
      'data:image/jpeg;base64,${base64Encode(bytes)}';
}
