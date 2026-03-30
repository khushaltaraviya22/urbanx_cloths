import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/constants/api_constants.dart';

class CloudinaryService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) =>
      _picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1600, imageQuality: 85);

  Future<List<XFile>> pickMultipleImages() =>
      _picker.pickMultiImage(maxWidth: 1200, maxHeight: 1600, imageQuality: 85);

  Future<String> uploadImage(XFile file, {String? folder}) async {
    final uri = Uri.parse(ApiConstants.cloudinaryUploadUrl);
    final request = http.MultipartRequest('POST', uri);
    final bytes = await file.readAsBytes();
    final ext = file.name.split('.').last.toLowerCase();

    request.files.add(http.MultipartFile.fromBytes(
      'file', bytes, filename: file.name,
      contentType: MediaType('image', ext == 'png' ? 'png' : 'jpeg'),
    ));
    request.fields['upload_preset'] = ApiConstants.cloudinaryUploadPreset;
    if (folder != null) request.fields['folder'] = 'urbanx/$folder';

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode == 200) {
      return json.decode(response.body)['secure_url'] as String;
    }
    throw Exception('Upload failed: ${response.statusCode}');
  }

  Future<List<String>> uploadMultipleImages(List<XFile> images, {String? folder}) async {
    final urls = <String>[];
    for (final img in images) {
      urls.add(await uploadImage(img, folder: folder));
    }
    return urls;
  }

  static String getThumbnail(String url) =>
      url.replaceFirst('/upload/', '/upload/w_300,h_400,c_fill,q_auto,f_auto/');
}
