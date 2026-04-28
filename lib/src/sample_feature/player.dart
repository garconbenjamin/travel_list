// stateful widget for media player
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:developer';

class MediaPlayer extends StatefulWidget {
  final String url;
  const MediaPlayer({Key? key, required this.url}) : super(key: key);

  @override
  State<MediaPlayer> createState() => _MediaPlayerState();
}

class _MediaPlayerState extends State<MediaPlayer> {
  late final AudioPlayer _player;

  @override
  void initState() {
    super.initState();

    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final isLocalFile = !widget.url.startsWith('http');
      log('Playing from ${isLocalFile ? "Local File" : "Server"}: ${widget.url}');

      if (isLocalFile) {
        await _player.setFilePath(widget.url);
      } else {
        await _player.setUrl(widget.url);
      }
    } catch (e) {
      log("Error loading audio source: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('無法載入音檔: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;
        final playing = playerState?.playing ?? false;

        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return const CircularProgressIndicator();
        }

        return IconButton.filled(
          iconSize: 48,
          icon: playing
              ? const Icon(Icons.pause_circle_filled)
              : const Icon(Icons.play_circle_filled),
          onPressed: () {
            if (playing) {
              _player.pause();
            } else {
              if (processingState != ProcessingState.completed) {
                _player.play();
              } else {
                _player.seek(Duration.zero);
              }
            }
          },
        );
      },
    );
  }
}
