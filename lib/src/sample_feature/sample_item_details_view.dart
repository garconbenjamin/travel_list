import 'package:flutter/material.dart';
import 'dart:developer';
import 'player.dart';

class MediaPlayerArgs {
  final String url;
  final String title;
  MediaPlayerArgs({required this.url, required this.title});
}

/// Displays detailed information about a SampleItem.
class SampleItemDetailsView extends StatelessWidget {
  final MediaPlayerArgs args;
  const SampleItemDetailsView({super.key, required this.args});

  static const routeName = '/info';

  @override
  Widget build(BuildContext context) {
    log(args.title);
    return Scaffold(
      appBar: AppBar(
        title: Text(args.title),
      ),
      // horizontal and vertical center
      body: Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(args.url.split('/').last, style: const TextStyle(fontSize: 16)),
          MediaPlayer(url: args.url),
          // title
        ],
      )),
    );
  }
}
