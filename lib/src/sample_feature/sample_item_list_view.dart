import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:travel_list/src/core/network/dio_client.dart';

import '../settings/settings_view.dart';
import 'sample_item.dart';
import 'sample_item_details_view.dart';
import 'dart:developer';
import 'package:intl/intl.dart';

/// Displays a list of SampleItems.
class SampleItemListView extends StatefulWidget {
  const SampleItemListView({super.key});

  static const routeName = '/';

  @override
  State<SampleItemListView> createState() => _SampleItemListViewState();
}

class _SampleItemListViewState extends State<SampleItemListView> {
  final dio = DioClient.instance.dio;
  List<MediaItem> items = [];
  bool isLoading = false;
  bool _isFetchingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 當滾動距離距離底部剩下 100 像素以內時，觸發加載下一頁
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !isLoading &&
        !_isFetchingMore &&
        _hasMore) {
      _fetchData(isLoadMore: true);
    }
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
      log('Response: ${response.data}');

      if (response.data != null && response.data['data'] is List) {
        final List<dynamic> data = response.data['data'];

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

          items.addAll(newItems);
          _currentPage++;
        }
      } else {
        _hasMore = false;
      }
    } catch (e) {
      log('Error fetching data: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          _isFetchingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('影音刊物'),
      ),
      body: isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              // Providing a restorationId allows the ListView to restore the
              // scroll position when a user leaves and returns to the app after it
              // has been killed while running in the background.
              restorationId: 'sampleItemListView',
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

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.title, style: const TextStyle(fontSize: 16)),
                    Column(
                      //aligh to right
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.download),
                          onPressed: () {
                            Navigator.restorablePushNamed(
                              context,
                              SampleItemDetailsView.routeName,
                            );
                          },
                          label: const Text('下載'),
                        ),
                        Text(DateFormat('MM/dd HH:mm')
                            .format(item.modified.toLocal())),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }
}
