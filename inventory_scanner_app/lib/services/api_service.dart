import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'mock_api_service.dart';

class ApiService {
  // Mock 모드 설정 (true로 설정하면 가상 데이터 사용)
  static const bool useMockData = true;

  // MockApiService 인스턴스
  final MockApiService _mockService = MockApiService();

  // 실제 백엔드 API URL (useMockData가 false일 때 사용)
  static const String baseUrl = 'https://your-api-url.com/api';

  // 제품 리스트 가져오기
  Future<List<Product>> getProducts() async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.getProducts();
    }

    // 실제 API 호출
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('제품 목록을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('제품 목록을 불러오는데 실패했습니다: $e');
    }
  }

  // 바코드로 제품 검색
  Future<Product?> getProductByBarcode(String barcode) async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.getProductByBarcode(barcode);
    }

    // 실제 API 호출
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/barcode/$barcode'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Product.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return null; // 제품을 찾을 수 없음
      } else {
        throw Exception('제품 검색에 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('제품 검색에 실패했습니다: $e');
    }
  }

  // 모든 제품의 실제 재고 초기화
  Future<bool> resetAllQuantities() async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.resetAllQuantities();
    }

    // 실제 API 호출
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products/reset-quantities'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('수량 초기화에 실패했습니다: $e');
    }
  }

  // 모든 데이터 초기화
  Future<bool> resetAllData() async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.resetAllData();
    }

    // 실제 API 호출
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products/reset-all'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('데이터 초기화에 실패했습니다: $e');
    }
  }

  // 제품 이미지 URL 리스트 가져오기
  Future<List<String>> getProductImageUrls() async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.getProductImageUrls();
    }

    // 실제 API 호출
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/images'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((url) => url.toString()).toList();
      } else {
        throw Exception('이미지 URL 목록을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('이미지 URL 목록을 불러오는데 실패했습니다: $e');
    }
  }

  // 박스 이미지 URL 리스트 가져오기
  Future<List<String>> getBoxImageUrls() async {
    // Mock 모드일 때
    if (useMockData) {
      return await _mockService.getBoxImageUrls();
    }

    // 실제 API 호출
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/boxes/images'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((url) => url.toString()).toList();
      } else {
        throw Exception('박스 이미지 URL 목록을 불러오는데 실패했습니다: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('박스 이미지 URL 목록을 불러오는데 실패했습니다: $e');
    }
  }
}
