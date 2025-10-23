import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/image_service.dart';
import '../services/image_download_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final ImageService _imageService = ImageService();
  final ImageDownloadService _downloadService = ImageDownloadService();

  List<Product> _products = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // 제품 리스트 로드
  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _products = await _apiService.getProducts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // 바코드로 제품 검색
  Future<Product?> searchByBarcode(String barcode) async {
    try {
      final product = await _apiService.getProductByBarcode(barcode);

      // 로컬 리스트에서 제품을 찾아 업데이트
      if (product != null) {
        final index = _products.indexWhere((p) => p.id == product.id);
        if (index != -1) {
          _products[index] = product;
          notifyListeners();
        }
      }

      return product;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // 실제 재고 업데이트 (바코드 스캔 시 증가)
  void updateRealStock(String productId, int realStock) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index].realStock = realStock;
      notifyListeners();
    }
  }

  // 바코드 스캔 시 실제 재고 증가
  void incrementRealStock(String productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index].realStock++;
      notifyListeners();
    }
  }

  // 모든 제품의 실제 재고 초기화
  Future<bool> resetAllQuantities() async {
    try {
      // 로컬 리스트의 모든 realStock을 0으로 설정
      for (var product in _products) {
        product.realStock = 0;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // 모든 데이터 초기화
  Future<bool> resetAllData() async {
    try {
      final success = await _apiService.resetAllData();

      if (success) {
        _products.clear();
        notifyListeners();
        // 초기화 후 데이터 다시 로드
        await loadProducts();
      }

      return success;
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

  // 제품 이미지 업데이트
  Future<bool> updateProductImage(String productId, String imagePath) async {
    try {
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index].imagePath = imagePath;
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

  // 제품 이미지 선택 (카메라 또는 갤러리)
  Future<String?> pickProductImage({required bool fromCamera}) async {
    try {
      return await _imageService.pickImage(fromCamera: fromCamera);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // 제품 이미지 삭제
  Future<bool> deleteProductImage(String productId) async {
    try {
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        final imagePath = _products[index].imagePath;
        if (imagePath != null) {
          await _imageService.deleteImage(imagePath);
          _products[index].imagePath = null;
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

  // 제품 이미지 다운로드 및 갤러리 저장
  Future<Map<String, dynamic>> downloadProductImages() async {
    try {
      // API에서 이미지 URL 리스트 가져오기
      final imageUrls = await _apiService.getProductImageUrls();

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
}
