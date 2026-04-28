import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:travel_list/src/core/network/dio_client.dart';
import 'package:travel_list/src/core/storage/local_storage_service.dart';

import 'item.dart';
import 'player_view.dart';

class MediaItemListView extends StatefulWidget {
  const MediaItemListView({super.key});

  static const routeName = '/';

  @override
  State<MediaItemListView> createState() => _MediaItemListViewState();
}

class _MediaItemListViewState extends State<MediaItemListView> {
  final dio = DioClient.instance.dio;
  List<MediaItem> items = [];
  bool isLoading = false;
  bool _isFetchingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final ScrollController _scrollController = ScrollController();
  final Map<String, DownloadState> _downloadStates = {};
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      // 當滾動距離距離底部剩下 100 像素以內時，觸發加載下一頁
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !isLoading &&
          !_isFetchingMore &&
          _hasMore) {
        _fetchData(isLoadMore: true);
      }
    });
  }

  Future<void> _fetchData({bool isLoadMore = false}) async {
    if (isLoadMore) {
      setState(() => _isFetchingMore = true);
    } else {
      setState(() => isLoading = true);
      _currentPage = 1;
      _hasMore = true;
      items.clear();
    }

    try {
      final response = await dio.get(
        '/Media/Audio',
        queryParameters: {'page': _currentPage},
      );
      debugPrint('Response: ${response.data}');

      if (response.data != null && response.data['data'] is List) {
        final List<dynamic> data = response.data['data'];
        final int total = response.data['total'];
        if (data.isEmpty) {
          _hasMore = false;
        } else {
          final newItems = data.map((json) {
            return MediaItem(
              json['id'] as int? ?? 0,
              json['title'] as String? ?? 'Unknown Title',
              json['url'] as String? ??
                  '', // Adjust field name based on actual API response
              DateTime.tryParse(json['modified'] as String? ?? '') ??
                  DateTime.now(),
            );
          }).toList();

          // 檢查本地檔案是否已下載
          for (var item in newItems) {
            if (item.url.isNotEmpty) {
              final localPath =
                  await LocalStorageService.instance.findLocalFileById(item.id);
              if (localPath != null) {
                _downloadStates[item.url] = DownloadState(
                  status: DownloadStatus.downloaded,
                  localPath: localPath,
                );
              }
            }
          }

          items.addAll(newItems);
          _currentPage++;
        }
      } else {
        _hasMore = false;
      }
    } catch (e) {
      debugPrint('Error fetching data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          _isFetchingMore = false;
        });
      }
    }
  }

  Future<void> _downloadFile(MediaItem item) async {
    final url = item.url;
    if (url.isEmpty) return;

    setState(() {
      _downloadStates[url] = const DownloadState(
        status: DownloadStatus.downloading,
        progress: 0.0,
      );
    });

    try {
      // 取得根據 id 和 title 組成的本地儲存路徑
      final savePath =
          await LocalStorageService.instance.getLocalPath(item.id, item.title);
      debugPrint('Downloading $url to $savePath');

      await dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1 && mounted) {
            setState(() {
              _downloadStates[url] = DownloadState(
                status: DownloadStatus.downloading,
                progress: received / total,
              );
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _downloadStates[url] = DownloadState(
            status: DownloadStatus.downloaded,
            localPath: savePath,
          );
        });
      }
    } catch (e) {
      debugPrint('Error downloading file: $e');
      if (mounted) {
        setState(() => _downloadStates.remove(url));

        String errorMessage = '下載失敗，請稍後再試。';
        if (e is DioException) {
          errorMessage = '網路連線異常，請檢查網路狀態後再試。';
        } else if (e is FileSystemException) {
          errorMessage = '儲存空間不足或檔案存取發生錯誤。';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('語音導覽'),
      ),
      body: isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              // Providing a restorationId allows the ListView to restore the
              // scroll position when a user leaves and returns to the app after it
              // has been killed while running in the background.
              restorationId: 'mediaItemListView',
              itemCount: items.length + (_isFetchingMore ? 1 : 0),
              itemBuilder: (BuildContext context, int index) {
                // 若為最後一項且正在載入中，則顯示載入動畫
                if (index == items.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final item = items[index];
                final state =
                    _downloadStates[item.url] ?? const DownloadState();

                return MediaItemWidget(
                  item: item,
                  downloadState: state,
                  onDownload: () => _downloadFile(item),
                  onPlay: () {
                    Navigator.pushNamed(
                      context,
                      PlayerView.routeName,
                      arguments: MediaPlayerArgs(
                        url: state.localPath ?? '',
                        title: item.title,
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
