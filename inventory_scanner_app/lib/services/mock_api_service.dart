import '../models/product.dart';

/// 백엔드 없이 테스트할 수 있는 가상 API 서비스
class MockApiService {
  // 가상 제품 데이터
  static final List<Product> _mockProducts = [
    Product(
      id: '1',
      name: '나이키 에어맥스',
      size: '270',
      color: '블랙',
      barcode: '8801234567890',
      quantity: 5,
      realStock: 0, // 회색 (0)
    ),
    Product(
      id: '2',
      name: '아디다스 슈퍼스타',
      size: '265',
      color: '화이트',
      barcode: '8801234567891',
      quantity: 3,
      realStock: 3, // 녹색 (일치)
    ),
    Product(
      id: '3',
      name: '뉴발란스 992',
      size: '275',
      color: '그레이',
      barcode: '8801234567892',
      quantity: 6,
      realStock: 2, // 빨간색 (부족)
    ),
    Product(
      id: '4',
      name: '컨버스 척테일러',
      size: '260',
      color: '블랙',
      barcode: '8801234567893',
      quantity: 8,
      realStock: 8, // 녹색 (일치)
    ),
    Product(
      id: '5',
      name: '반스 올드스쿨',
      size: '270',
      color: '블랙/화이트',
      barcode: '8801234567894',
      quantity: 4,
      realStock: 7, // 노란색 (초과)
    ),
    Product(
      id: '6',
      name: '푸마 스웨이드',
      size: '265',
      color: '네이비',
      barcode: '8801234567895',
      quantity: 5,
      realStock: 3, // 빨간색 (부족)
    ),
    Product(
      id: '7',
      name: '리복 클래식',
      size: '280',
      color: '화이트',
      barcode: '8801234567896',
      quantity: 2,
      realStock: 2, // 녹색 (일치)
    ),
    Product(
      id: '8',
      name: '언더아머 호버',
      size: '275',
      color: '레드',
      barcode: '8801234567897',
      quantity: 6,
      realStock: 10, // 노란색 (초과)
    ),
    Product(
      id: '9',
      name: '아식스 젤카야노',
      size: '270',
      color: '블루',
      barcode: '8801234567898',
      quantity: 4,
      realStock: 1, // 빨간색 (부족)
    ),
    Product(
      id: '10',
      name: '살로몬 스피드크로스',
      size: '285',
      color: '그린',
      barcode: '8801234567899',
      quantity: 3,
      realStock: 0, // 회색 (0)
    ),
  ];

  // 제품 리스트 가져오기
  Future<List<Product>> getProducts() async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 500));

    // 깊은 복사를 반환하여 원본 데이터 보호
    return _mockProducts.map((p) => Product(
      id: p.id,
      name: p.name,
      size: p.size,
      color: p.color,
      barcode: p.barcode,
      quantity: p.quantity,
      realStock: p.realStock, // realStock도 포함
    )).toList();
  }

  // 바코드로 제품 검색
  Future<Product?> getProductByBarcode(String barcode) async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      final product = _mockProducts.firstWhere(
        (p) => p.barcode == barcode,
      );

      // 깊은 복사 반환
      return Product(
        id: product.id,
        name: product.name,
        size: product.size,
        color: product.color,
        barcode: product.barcode,
        quantity: product.quantity,
        realStock: product.realStock, // realStock도 포함
      );
    } catch (e) {
      // 제품을 찾을 수 없음
      return null;
    }
  }

  // 모든 제품의 실제 재고 초기화 (더 이상 사용되지 않음 - 로컬에서 처리)
  Future<bool> resetAllQuantities() async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      for (var product in _mockProducts) {
        product.realStock = 0;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // 모든 데이터 초기화 (realStock을 0으로)
  Future<bool> resetAllData() async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // realStock을 0으로 초기화
      for (var product in _mockProducts) {
        product.realStock = 0;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // 제품 이미지 URL 리스트 가져오기 (Mock)
  Future<List<String>> getProductImageUrls() async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock 이미지 URL 리스트 (샘플 이미지)
    return [
      'https://picsum.photos/400/400?random=1',
      'https://picsum.photos/400/400?random=2',
      'https://picsum.photos/400/400?random=3',
      'https://picsum.photos/400/400?random=4',
      'https://picsum.photos/400/400?random=5',
    ];
  }

  // 박스 이미지 URL 리스트 가져오기 (Mock)
  Future<List<String>> getBoxImageUrls() async {
    // 네트워크 지연 시뮬레이션
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock 이미지 URL 리스트 (샘플 이미지)
    return [
      'https://picsum.photos/400/400?random=10',
      'https://picsum.photos/400/400?random=11',
      'https://picsum.photos/400/400?random=12',
    ];
  }
}
