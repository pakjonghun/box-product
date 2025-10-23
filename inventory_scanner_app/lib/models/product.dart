class Product {
  final String id;
  final String name;
  final String size;
  final String color;
  final String barcode;
  final int quantity; // API에서 제공하는 원본 재고 (변경되지 않음)
  int realStock; // 바코드 스캔으로 측정한 실제 재고
  String? imagePath; // 제품 이미지 경로

  Product({
    required this.id,
    required this.name,
    required this.size,
    required this.color,
    required this.barcode,
    this.quantity = 0,
    this.realStock = 0,
    this.imagePath,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      size: json['size'] ?? '',
      color: json['color'] ?? '',
      barcode: json['barcode'] ?? '',
      quantity: json['quantity'] ?? 0,
      realStock: json['realStock'] ?? 0,
      imagePath: json['imagePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'size': size,
      'color': color,
      'barcode': barcode,
      'quantity': quantity,
      'realStock': realStock,
      'imagePath': imagePath,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? size,
    String? color,
    String? barcode,
    int? quantity,
    int? realStock,
    String? imagePath,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      size: size ?? this.size,
      color: color ?? this.color,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      realStock: realStock ?? this.realStock,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
