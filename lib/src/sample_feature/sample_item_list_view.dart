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

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => isLoading = true);
    try {
      final response = await dio.get('/Media/Audio');
      log('Response: ${response.data}');

      if (response.data != null && response.data['data'] is List) {
        final List<dynamic> data = response.data['data'];
        items = data.map((json) {
          return MediaItem(
            json['id'] as int? ?? 0,
            json['title'] as String? ?? 'Unknown Title',
            json['url'] as String? ??
                '', // Adjust field name based on actual API response
            DateTime.tryParse(json['modified'] as String? ?? '') ??
                DateTime.now(),
          );
        }).toList();
      }
    } catch (e) {
      log('Error fetching data: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample Items'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navigate to the settings page. If the user leaves and returns
              // to the app after it has been killed while running in the
              // background, the navigation stack is restored.
              Navigator.restorablePushNamed(context, SettingsView.routeName);
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              // Providing a restorationId allows the ListView to restore the
              // scroll position when a user leaves and returns to the app after it
              // has been killed while running in the background.
              restorationId: 'sampleItemListView',
              itemCount: items.length,
              itemBuilder: (BuildContext context, int index) {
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
                // return ListTile(
                //     title: Text(item.title),
                //    subtitle: ,
                //     trailing: Column(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         OutlinedButton(
                //           onPressed: () {
                //             // Handle download action
                //           },
                //           child: const Text('Download'),
                //         ),
                //         Text(item.modified.toLocal().toString()),
                //       ],
                //     ),
                //     onTap: () {
                //       // Navigate to the details page. If the user leaves and returns to
                //       // the app after it has been killed while running in the
                //       // background, the navigation stack is restored.
                //       Navigator.restorablePushNamed(
                //         context,
                //         SampleItemDetailsView.routeName,
                //       );
                //     });
              },
            ),
    );
  }
}
