import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  // realStock 색상 결정 (채도 낮은 색상)
  Color _getRealStockColor() {
    if (product.realStock == 0) {
      return const Color(0xFFBDBDBD); // 연한 회색
    } else if (product.realStock == product.quantity) {
      return const Color(0xFF81C784); // 채도 낮은 녹색
    } else if (product.realStock < product.quantity) {
      return const Color(0xFFE57373); // 채도 낮은 빨간색
    } else {
      return const Color(0xFFFFB74D); // 채도 낮은 노란색
    }
  }

  // realStock 배경색 결정
  Color _getRealStockBackgroundColor() {
    if (product.realStock == 0) {
      return const Color(0xFFF5F5F5); // 연한 회색 배경
    } else if (product.realStock == product.quantity) {
      return const Color(0xFFC8E6C9); // 매우 연한 녹색 배경
    } else if (product.realStock < product.quantity) {
      return const Color(0xFFFFCDD2); // 매우 연한 빨간색 배경
    } else {
      return const Color(0xFFFFE0B2); // 매우 연한 노란색 배경
    }
  }

  void _showImageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('카메라로 촬영'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImage(context, fromCamera: true);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('갤러리에서 선택'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImage(context, fromCamera: false);
                  },
                ),
                if (product.imagePath != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Color(0xFF757575)),
                    title: const Text('이미지 삭제'),
                    onTap: () async {
                      Navigator.pop(context);
                      await _deleteImage(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context, {required bool fromCamera}) async {
    final provider = Provider.of<ProductProvider>(context, listen: false);

    final imagePath = await provider.pickProductImage(fromCamera: fromCamera);

    if (imagePath != null && context.mounted) {
      await provider.updateProductImage(product.id, imagePath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('이미지가 등록되었습니다'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _deleteImage(BuildContext context) async {
    final provider = Provider.of<ProductProvider>(context, listen: false);

    final success = await provider.deleteProductImage(product.id);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('이미지가 삭제되었습니다'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showResetConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_outlined, color: Color(0xFF757575)),
              SizedBox(width: 8),
              Text('실제 재고 초기화'),
            ],
          ),
          content: Text('${product.name}의 실제 재고를 0으로 초기화하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                final provider = Provider.of<ProductProvider>(context, listen: false);
                provider.updateRealStock(product.id, 0);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} 실제 재고가 초기화되었습니다'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF212121),
              ),
              child: const Text('초기화', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showImageOptions(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 이미지 영역
                GestureDetector(
                  onTap: () => _showImageOptions(context),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFE0E0E0),
                        width: 1,
                      ),
                    ),
                    child: product.imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Image.file(
                              File(product.imagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.add_a_photo_outlined,
                                  color: Color(0xFF9E9E9E),
                                  size: 32,
                                );
                              },
                            ),
                          )
                        : const Icon(
                            Icons.add_a_photo_outlined,
                            color: Color(0xFF9E9E9E),
                            size: 32,
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                // 제품 정보
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF212121),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            product.size,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF757575),
                            ),
                          ),
                          const Text(
                            ' · ',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFBDBDBD),
                            ),
                          ),
                          Text(
                            product.color,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.barcode,
                        style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // 수량 및 버튼
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 실제 재고와 원본 재고 표시
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 실제 재고 (realStock)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getRealStockBackgroundColor(),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${product.realStock}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _getRealStockColor(),
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 구분자
                        const Text(
                          '/',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFFBDBDBD),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 원본 재고 (quantity)
                        Text(
                          '${product.quantity}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF757575),
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // 초기화 버튼
                    if (product.realStock > 0)
                      InkWell(
                        onTap: () {
                          if (product.realStock > 0) {
                            _showResetConfirmDialog(context);
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFE0E0E0),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                size: 14,
                                color: Color(0xFF757575),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '초기화',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF757575),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
