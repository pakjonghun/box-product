import 'package:flutter/foundation.dart';
import '../models/box.dart';
import '../services/image_service.dart';
import '../services/image_download_service.dart';
import '../services/api_service.dart';

class BoxProvider with ChangeNotifier {
  final ImageService _imageService = ImageService();
  final ImageDownloadService _downloadService = ImageDownloadService();
  final ApiService _apiService = ApiService();

  List<Box> _boxes = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Box> get boxes => _boxes;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // 박스 리스트 로드 (Mock 데이터)
  Future<void> loadBoxes() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Mock 데이터 생성
      await Future.delayed(const Duration(milliseconds: 500));

      _boxes = List.generate(
        10,
        (index) => Box(
          id: 'box_${index + 1}',
          number: index + 1,
        ),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // 박스 추가
  Future<bool> addBox() async {
    try {
      // 다음 번호 계산 (가장 큰 번호 + 1)
      int nextNumber = 1;
      if (_boxes.isNotEmpty) {
        nextNumber = _boxes.map((b) => b.number).reduce((a, b) => a > b ? a : b) + 1;
      }

      // 새 박스 생성
      final newBox = Box(
        id: 'box_$nextNumber',
        number: nextNumber,
      );

      _boxes.add(newBox);

      // 번호순으로 정렬
      _boxes.sort((a, b) => a.number.compareTo(b.number));

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // 박스 삭제
  Future<bool> deleteBox(String boxId) async {
    try {
      final index = _boxes.indexWhere((b) => b.id == boxId);
      if (index != -1) {
        // 이미지가 있으면 삭제
        final imagePath = _boxes[index].imagePath;
        if (imagePath != null) {
          await _imageService.deleteImage(imagePath);
        }

        _boxes.removeAt(index);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // 박스 이미지 업데이트
  Future<bool> updateBoxImage(String boxId, String imagePath) async {
    try {
      final index = _boxes.indexWhere((b) => b.id == boxId);
      if (index != -1) {
        _boxes[index].imagePath = imagePath;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // 박스 이미지 선택 (카메라 또는 갤러리)
  Future<String?> pickBoxImage({required bool fromCamera}) async {
    try {
      return await _imageService.pickImage(fromCamera: fromCamera);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // 박스 이미지 삭제
  Future<bool> deleteBoxImage(String boxId) async {
    try {
      final index = _boxes.indexWhere((b) => b.id == boxId);
      if (index != -1) {
        final imagePath = _boxes[index].imagePath;
        if (imagePath != null) {
          await _imageService.deleteImage(imagePath);
          _boxes[index].imagePath = null;
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // 에러 메시지 클리어
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // 박스 이미지 다운로드 및 갤러리 저장
  Future<Map<String, dynamic>> downloadBoxImages() async {
    try {
      // API에서 이미지 URL 리스트 가져오기
      final imageUrls = await _apiService.getBoxImageUrls();

      if (imageUrls.isEmpty) {
        return {
          'success': false,
          'message': '다운로드할 이미지가 없습니다',
          'savedCount': 0,
          'totalCount': 0,
        };
      }

      // 이미지 다운로드 및 저장
      final result = await _downloadService.downloadAndSaveImages(imageUrls);
      return result;
    } catch (e) {
      return {
        'success': false,
        'message': '이미지 다운로드 중 오류가 발생했습니다: $e',
        'savedCount': 0,
        'totalCount': 0,
      };
    }
  }

  // 박스 데이터 초기화
  Future<bool> resetAllBoxData() async {
    try {
      // 모든 박스 이미지 삭제
      for (var box in _boxes) {
        if (box.imagePath != null) {
          await _imageService.deleteImage(box.imagePath!);
        }
      }

      // 박스 리스트 초기화
      _boxes.clear();
      notifyListeners();

      // 다시 로드
      await loadBoxes();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
