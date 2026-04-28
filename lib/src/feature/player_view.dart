import 'package:flutter/material.dart';
import 'dart:developer';
import 'player.dart';

class MediaPlayerArgs {
  final String url;
  final String title;
  MediaPlayerArgs({required this.url, required this.title});
}

class PlayerView extends StatelessWidget {
  final MediaPlayerArgs args;
  const PlayerView({super.key, required this.args});

  static const routeName = '/info';

  @override
  Widget build(BuildContext context) {
    log(args.title);
    return Scaffold(
      appBar: AppBar(
        title: Text(args.title),
      ),
      body: Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(args.url.split('/').last, style: const TextStyle(fontSize: 24)),
          Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: SizedBox(
                width: 80,
                height: 80,
                child: MediaPlayer(url: args.url),
              ))
          // title
        ],
      )),
    );
  }
}
