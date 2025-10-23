class Box {
  final String id;
  final int number; // 박스 번호 (1부터 시작)
  String? imagePath;

  Box({
    required this.id,
    required this.number,
    this.imagePath,
  });

  factory Box.fromJson(Map<String, dynamic> json) {
    return Box(
      id: json['id'] as String,
      number: json['number'] as int,
      imagePath: json['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'imagePath': imagePath,
    };
  }
}
