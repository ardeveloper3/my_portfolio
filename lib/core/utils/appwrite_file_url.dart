import '../constance/app_constance.dart';

String normalizeAppwriteFileUrl(String value, {bool download = false}) {
  final normalizedValue = value.trim();
  final uri = Uri.tryParse(normalizedValue);
  if (uri == null) return normalizedValue;

  final segments = uri.pathSegments;
  for (var index = 0; index + 1 < segments.length; index++) {
    if (segments[index] == 'storage' && segments[index + 1].isNotEmpty) {
      final bucketId = segments[index + 1];
      final fileId =
          index + 3 < segments.length && segments[index + 2] == 'files'
          ? segments[index + 3]
          : uri.queryParameters['file'];
      if (fileId == null || fileId.isEmpty) continue;

      final endpoint = Uri.parse(AppwriteConfig.endpoint);
      return endpoint
          .replace(
            pathSegments: [
              ...endpoint.pathSegments,
              'storage',
              'buckets',
              bucketId,
              'files',
              fileId,
              download ? 'download' : 'view',
            ],
            queryParameters: {'project': AppwriteConfig.projectId},
          )
          .toString();
    }
  }

  return normalizedValue;
}

List<String> extractImageUrls(Map<String, dynamic> data) {
  final imageValues = data['Imageurls'];
  final values = switch (imageValues) {
    List<dynamic> list => list,
    String value => [value],
    _ => const <dynamic>[],
  };

  return values
      .whereType<String>()
      .map(normalizeAppwriteFileUrl)
      .where((url) => url.isNotEmpty)
      .toList(growable: false);
}
