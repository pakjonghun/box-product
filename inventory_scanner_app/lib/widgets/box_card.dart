import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/box.dart';
import '../providers/box_provider.dart';

class BoxCard extends StatelessWidget {
  final Box box;

  const BoxCard({
    super.key,
    required this.box,
  });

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
                if (box.imagePath != null)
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
    final provider = Provider.of<BoxProvider>(context, listen: false);

    final imagePath = await provider.pickBoxImage(fromCamera: fromCamera);

    if (imagePath != null && context.mounted) {
      await provider.updateBoxImage(box.id, imagePath);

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
    final provider = Provider.of<BoxProvider>(context, listen: false);

    final success = await provider.deleteBoxImage(box.id);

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

  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('박스 삭제'),
          content: Text('${box.number}번 박스를 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final provider = Provider.of<BoxProvider>(context, listen: false);
                final success = await provider.deleteBox(box.id);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? '박스가 삭제되었습니다' : '박스 삭제에 실패했습니다'),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('삭제', style: TextStyle(color: Colors.red)),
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
                    child: box.imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Image.file(
                              File(box.imagePath!),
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
                // 박스 정보
                Expanded(
                  child: Text(
                    '${box.number}번 박스',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                // 삭제 버튼
                IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Color(0xFFE57373),
                    size: 28,
                  ),
                  onPressed: () => _showDeleteConfirmDialog(context),
                  tooltip: '박스 삭제',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
