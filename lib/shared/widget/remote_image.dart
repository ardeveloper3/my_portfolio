import 'package:flutter/material.dart';

import '../../core/utils/appwrite_file_url.dart';

class RemoteImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? errorBuilder;

  const RemoteImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.loadingBuilder,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim();
    if (imageUrl == null || imageUrl.isEmpty) {
      return _errorWidget(context);
    }

    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: fit,
        errorBuilder: (context, _, _) => _errorWidget(context),
      );
    }

    return Image.network(
      normalizeAppwriteFileUrl(imageUrl),
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return loadingBuilder?.call(context) ??
            const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (context, _, _) => _errorWidget(context),
    );
  }

  Widget _errorWidget(BuildContext context) {
    return errorBuilder?.call(context) ??
        const Center(child: Icon(Icons.image_not_supported_outlined));
  }
}
