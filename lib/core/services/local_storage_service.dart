import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class LocalStorageService {
  static const _boxName = 'saved_apks';
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
    _initialized = true;
  }

  /// Downloads the file at [url] and saves it to the app documents directory
  /// using [fileName]. Returns the saved file path.
  static Future<String> saveFileFromUrl(String url, String fileName) async {
    await init();
    final dir = await getApplicationDocumentsDirectory();
    final savePath = p.join(dir.path, fileName);

    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw Exception('Failed to download file: ${res.statusCode}');
    }

    final file = File(savePath);
    await file.create(recursive: true);
    await file.writeAsBytes(res.bodyBytes);
    return file.path;
  }

  /// Save metadata for an APK under [projectId]. Metadata is a simple map.
  static Future<void> saveApkMetadata(
    String projectId,
    String filePath,
    String originalUrl,
  ) async {
    await init();
    final box = Hive.box(_boxName);
    box.put(projectId, {
      'path': filePath,
      'url': originalUrl,
      'savedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Returns saved metadata for [projectId] or null.
  static Future<Map?> getApk(String projectId) async {
    await init();
    final box = Hive.box(_boxName);
    final value = box.get(projectId);
    if (value == null) return null;
    return Map<String, dynamic>.from(value as Map);
  }

  /// Returns all saved APK metadata entries.
  static Future<List<Map<String, dynamic>>> getAllApks() async {
    await init();
    final box = Hive.box(_boxName);
    return box.keys.map((k) {
      final v = box.get(k);
      return {'id': k, ...Map<String, dynamic>.from(v as Map)};
    }).toList();
  }
}
