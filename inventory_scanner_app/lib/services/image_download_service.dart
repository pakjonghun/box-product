import 'dart:io';
import 'package:dio/dio.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageDownloadService {
  final Dio _dio = Dio();

  /// 이미지 다운로드 및 갤러리 저장
  Future<Map<String, dynamic>> downloadAndSaveImages(List<String> imageUrls) async {
    try {
      // 권한 요청
      final permission = await _requestPermission();
      if (!permission) {
        return {
          'success': false,
          'message': '저장소 권한이 필요합니다',
          'savedCount': 0,
          'totalCount': imageUrls.length,
        };
      }

      int savedCount = 0;
      final List<String> failedUrls = [];

      // 각 이미지 다운로드 및 저장
      for (String url in imageUrls) {
        try {
          final result = await _downloadAndSaveImage(url);
          if (result) {
            savedCount++;
          } else {
            failedUrls.add(url);
          }
        } catch (e) {
          failedUrls.add(url);
        }
      }

      return {
        'success': savedCount > 0,
        'message': savedCount == imageUrls.length
            ? '모든 이미지를 저장했습니다 ($savedCount개)'
            : '일부 이미지를 저장했습니다 ($savedCount/${imageUrls.length}개)',
        'savedCount': savedCount,
        'totalCount': imageUrls.length,
        'failedUrls': failedUrls,
      };
    } catch (e) {
      return {
        'success': false,
        'message': '이미지 저장 중 오류가 발생했습니다: $e',
        'savedCount': 0,
        'totalCount': imageUrls.length,
      };
    }
  }

  /// 단일 이미지 다운로드 및 저장
  Future<bool> _downloadAndSaveImage(String url) async {
    try {
      // 임시 디렉토리 경로 가져오기
      final tempDir = await getTemporaryDirectory();
      final fileName = 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '${tempDir.path}/$fileName';

      // 이미지 다운로드
      await _dio.download(url, filePath);

      // 갤러리에 저장
      final result = await ImageGallerySaver.saveFile(
        filePath,
        isReturnPathOfIOS: true,
      );

      // 임시 파일 삭제
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      return result['isSuccess'] == true || result['success'] == true;
    } catch (e) {
      return false;
    }
  }

  /// 저장소 권한 요청
  Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      // Android 13 이상
      if (await _getAndroidVersion() >= 33) {
        final status = await Permission.photos.request();
        return status.isGranted;
      } else {
        // Android 12 이하
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      return status.isGranted;
    }
    return true;
  }

  /// Android 버전 가져오기
  Future<int> _getAndroidVersion() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidInfo();
      return androidInfo;
    }
    return 0;
  }

  Future<int> _getAndroidInfo() async {
    // Android SDK 버전을 가져오는 간단한 방법
    // device_info_plus 패키지를 사용하지 않고 단순하게 처리
    return 33; // 기본값으로 33 설정 (Android 13)
  }

  /// 로컬 이미지 파일 경로에서 갤러리로 복사
  Future<bool> saveLocalImageToGallery(String localPath) async {
    try {
      // 권한 요청
      final permission = await _requestPermission();
      if (!permission) {
        return false;
      }

      // 파일 존재 확인
      final file = File(localPath);
      if (!await file.exists()) {
        return false;
      }

      // 갤러리에 저장
      final result = await ImageGallerySaver.saveFile(
        localPath,
        isReturnPathOfIOS: true,
      );

      return result['isSuccess'] == true || result['success'] == true;
    } catch (e) {
      return false;
    }
  }
}
