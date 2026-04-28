import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum DownloadStatus { none, downloading, downloaded }

class DownloadState {
  final DownloadStatus status;
  final double progress;
  final String? localPath;

  const DownloadState({
    this.status = DownloadStatus.none,
    this.progress = 0.0,
    this.localPath,
  });
}

/// A placeholder class that represents an entity or model.
class MediaItem {
  const MediaItem(this.id, this.title, this.url, this.modified);

  final int id;
  final String title;
  final String url;
  final DateTime modified;
}

class MediaItemWidget extends StatelessWidget {
  const MediaItemWidget({
    super.key,
    required this.item,
    required this.downloadState,
    required this.onDownload,
    required this.onPlay,
  });

  final MediaItem item;
  final DownloadState downloadState;
  final VoidCallback onDownload;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item.title, style: const TextStyle(fontSize: 16)),
          Column(
            //aligh to right
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.url.isNotEmpty)
                Builder(builder: (context) {
                  if (downloadState.status == DownloadStatus.downloading) {
                    return SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                              '${(downloadState.progress * 100).toStringAsFixed(0)}%'),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 100,
                            child: LinearProgressIndicator(
                              value: downloadState.progress > 0
                                  ? downloadState.progress
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else if (downloadState.status ==
                      DownloadStatus.downloaded) {
                    return OutlinedButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: onPlay,
                      label: const Text('播放'),
                    );
                  } else {
                    return OutlinedButton.icon(
                      icon: const Icon(Icons.download),
                      onPressed: onDownload,
                      label: const Text('下載'),
                    );
                  }
                }),
              Text(DateFormat('MM/dd HH:mm').format(item.modified.toLocal())),
            ],
          ),
        ],
      ),
    );
  }
}
