import 'dart:io';
import 'dart:isolate';
import 'package:path_provider/path_provider.dart';

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  /// 取得儲存根目錄
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// 依 id 和 title 組合成本地檔名
  String _generateFileName(int id, String title, {String extension = 'mp3'}) {
    final sanitized = title.replaceAll(RegExp(r'[^\w\u4e00-\u9fff\-.]'), '_');
    return '${id}_$sanitized.$extension';
  }

  /// 依 id 取得本地完整路徑
  Future<String> getLocalPath(int id, String title) async {
    final path = await _localPath;
    return '$path/${_generateFileName(id, title)}';
  }

  /// 判斷該 id 對應的檔案是否已存在本地
  Future<bool> fileExists(int id) async {
    final dir = Directory(await _localPath);
    if (!await dir.exists()) return false;

    return dir
        .listSync()
        .whereType<File>()
        .any((file) => file.uri.pathSegments.last.startsWith('${id}_'));
  }

  /// 取得該 id 對應的本地檔案路徑（用於播放）
  Future<String?> findLocalFileById(int id) async {
    final dir = Directory(await _localPath);
    if (!await dir.exists()) return null;

    final match = dir
        .listSync()
        .whereType<File>()
        .where((file) => file.uri.pathSegments.last.startsWith('${id}_'))
        .firstOrNull;

    return match?.path;
  }

  /// 寫入檔案
  Future<File> saveFile(int id, String title, List<int> bytes) async {
    final path = await getLocalPath(id, title);
    await Isolate.run(() {
      File(path).writeAsBytesSync(bytes);
    });
    return File(path);
  }

  /// 刪除檔案
  Future<void> deleteFile(int id) async {
    final path = await findLocalFileById(id);
    if (path == null) return;
    await File(path).delete();
  }
}
