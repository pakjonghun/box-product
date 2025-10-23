import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageService {
  final ImagePicker _picker = ImagePicker();

  // 이미지 선택 (카메라 또는 갤러리)
  Future<String?> pickImage({required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return null;

      // 앱 문서 디렉토리에 이미지 저장
      final String savedPath = await _saveImage(image);
      return savedPath;
    } catch (e) {
      throw Exception('이미지 선택 실패: $e');
    }
  }

  // 이미지를 앱 디렉토리에 저장
  Future<String> _saveImage(XFile image) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String productsDir = '${appDir.path}/product_images';

      // 디렉토리가 없으면 생성
      final Directory imageDir = Directory(productsDir);
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      // 고유한 파일명 생성
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String extension = path.extension(image.path);
      final String fileName = 'product_$timestamp$extension';
      final String savedPath = '$productsDir/$fileName';

      // 이미지 복사
      final File imageFile = File(image.path);
      await imageFile.copy(savedPath);

      return savedPath;
    } catch (e) {
      throw Exception('이미지 저장 실패: $e');
    }
  }

  // 이미지 삭제
  Future<bool> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;

    try {
      final File imageFile = File(imagePath);
      if (await imageFile.exists()) {
        await imageFile.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 이미지 파일 존재 여부 확인
  Future<bool> imageExists(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;

    try {
      final File imageFile = File(imagePath);
      return await imageFile.exists();
    } catch (e) {
      return false;
    }
  }
}
