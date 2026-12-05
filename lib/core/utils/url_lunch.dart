import 'package:url_launcher/url_launcher.dart';

import '../constance/app_constance.dart';
import 'appwrite_file_url.dart';

Future<void> launchUrlString(String url) async {
  final uri = Uri.parse(url);
  if (!await launchUrl(uri)) {
    throw 'Could not launch $url';
  }
}

Future<void> launchCvDownload() {
  final downloadUrl = normalizeAppwriteFileUrl(
    AppConstants.cvFileUrl,
    download: true,
  );
  return launchUrlString(downloadUrl);
}
