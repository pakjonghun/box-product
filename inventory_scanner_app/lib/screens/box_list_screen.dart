import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/box_provider.dart';
import '../widgets/box_card.dart';

class BoxListScreen extends StatefulWidget {
  const BoxListScreen({super.key});

  @override
  State<BoxListScreen> createState() => _BoxListScreenState();
}

class _BoxListScreenState extends State<BoxListScreen> {
  @override
  void initState() {
    super.initState();
    // 화면 로드 시 박스 목록 가져오기
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<BoxProvider>(context, listen: false).loadBoxes();
      }
    });
  }

  Future<void> _refreshBoxes() async {
    await Provider.of<BoxProvider>(context, listen: false).loadBoxes();
  }

  void _showResetDialog(BuildContext context, String title, String message,
      Future<bool> Function() resetFunction) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await resetFunction();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? '초기화 완료' : '초기화 실패'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _downloadImages() async {
    final provider = Provider.of<BoxProvider>(context, listen: false);

    // 로딩 다이얼로그 표시
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF212121)),
                  SizedBox(height: 16),
                  Text('이미지 다운로드 중...'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 이미지 다운로드
    final result = await provider.downloadBoxImages();

    // 로딩 다이얼로그 닫기
    if (mounted) {
      Navigator.of(context).pop();

      // 결과 표시
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] as String),
          backgroundColor: result['success'] == true ? Colors.green : Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _addBox() async {
    final provider = Provider.of<BoxProvider>(context, listen: false);
    final success = await provider.addBox();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '박스가 추가되었습니다' : '박스 추가에 실패했습니다'),
          backgroundColor: success ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('박스 관리'),
        actions: [
          // 새로고침 버튼
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshBoxes,
            tooltip: '새로고침',
          ),
          const SizedBox(width: 4),
          // 메뉴
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 50),
            onSelected: (value) {
              final provider = Provider.of<BoxProvider>(context, listen: false);
              if (value == 'download_images') {
                _downloadImages();
              } else if (value == 'reset_all') {
                _showResetDialog(
                  context,
                  '박스 데이터 초기화',
                  '모든 박스 데이터를 초기화하시겠습니까?\n이 작업은 되돌릴 수 없습니다.',
                  provider.resetAllBoxData,
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                const PopupMenuItem<String>(
                  value: 'download_images',
                  child: Row(
                    children: [
                      Icon(Icons.download_rounded, color: Color(0xFF757575), size: 20),
                      SizedBox(width: 12),
                      Text(
                        '박스 이미지 다운로드',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'reset_all',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Color(0xFF757575), size: 20),
                      SizedBox(width: 12),
                      Text(
                        '박스 데이터 초기화',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<BoxProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.boxes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '박스 목록을 불러오는 중...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            );
          }

          if (provider.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Color(0xFF757575),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '오류 발생',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      provider.errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF757575),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _refreshBoxes,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('다시 시도'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (provider.boxes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: Color(0xFFBDBDBD),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '등록된 박스가 없습니다',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '새로고침을 눌러주세요',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _refreshBoxes,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('새로고침'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshBoxes,
            color: const Color(0xFF212121),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.boxes.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  // 상단 헤더
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '전체 ${provider.boxes.length}개',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final box = provider.boxes[index - 1];
                return BoxCard(box: box);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBox,
        tooltip: '박스 추가',
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
