import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../provider/project_provider.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../shared/widget/remote_image.dart';

class ProjectDetailPage extends StatelessWidget {
  final ProjectModel project;

  const ProjectDetailPage({super.key, required this.project});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(project.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.category.toLowerCase() == 'robotics'
                  ? 'Project Images'
                  : 'Screenshots',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: project.screenshotUrls.isNotEmpty
                    ? project.screenshotUrls.length
                    : 3,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final screenshot = project.screenshotUrls.isNotEmpty
                      ? project.screenshotUrls[index]
                      : null;

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 160,
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: screenshot != null
                          ? RemoteImage(
                              url: screenshot,
                              errorBuilder: (_) => _ScreenshotPlaceholder(),
                            )
                          : _ScreenshotPlaceholder(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Description',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              project.description,
              style: TextStyle(
                fontSize: 14,
                height: 1.8,
                color: AppColors.textSecondary,
              ),
            ),
            if (project.tags.isNotEmpty) ...[
              const SizedBox(height: 32),
              Text(
                'Technology Stack',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: project.tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    backgroundColor: AppColors.bgCard,
                    side: BorderSide(color: AppColors.borderSubtle),
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 32),
            Text(
              'Features',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (project.features.isEmpty)
              Text(
                'No feature list available yet.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              )
            else
              Column(
                children: project.features.map((feature) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AppColors.cyan,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feature,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            if (project.githubUrl != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _openUrl(context, project.githubUrl!),
                icon: const Icon(Icons.code),
                label: const Text('View on GitHub'),
              ),
            ],
            if (project.category.toLowerCase() != 'robotics') ...[
              const SizedBox(height: 32),
              Text(
                project.isWeb ? 'Web Project' : 'APK Download',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              project.isWeb
                  ? project.webUrl != null
                        ? OutlinedButton.icon(
                            onPressed: () => _openUrl(context, project.webUrl!),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Visit Website'),
                          )
                        : Text(
                            'Website link is not available for this project.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          )
                  : project.apkUrl != null
                  ? ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.cyan,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await LocalStorageService.init();
                        final apkMeta = await LocalStorageService.getApk(
                          project.id,
                        );
                        if (apkMeta != null) {
                          final savedPath = apkMeta['path'] as String;
                          final action = await showDialog<String>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('APK already saved'),
                              content: Text('APK saved at:\n\n$savedPath'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(ctx).pop('open'),
                                  child: const Text('Open'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(ctx).pop('redownload'),
                                  child: const Text('Redownload'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(null),
                                  child: const Text('Cancel'),
                                ),
                              ],
                            ),
                          );

                          if (action == 'open') {
                            final uri = Uri.file(savedPath);
                            if (!await launchUrl(uri)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Could not open file.'),
                                ),
                              );
                            }
                            return;
                          }

                          if (action != 'redownload') return;
                        }

                        try {
                          final filePath =
                              await LocalStorageService.saveFileFromUrl(
                                project.apkUrl!,
                                '${project.id}.apk',
                              );
                          await LocalStorageService.saveApkMetadata(
                            project.id,
                            filePath,
                            project.apkUrl!,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('APK saved locally.')),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Download failed: $e')),
                          );
                        }
                      },
                      child: const Text('Download APK'),
                    )
                  : Text(
                      'APK is not available for this project.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
              const SizedBox(height: 24),
              if (project.liveUrl != null)
                TextButton(
                  onPressed: () => _openUrl(context, project.liveUrl!),
                  child: Text(
                    'Open Live Demo in browser',
                    style: TextStyle(color: AppColors.cyan),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScreenshotPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image, size: 28, color: AppColors.textSecondary),
          const SizedBox(height: 10),
          Text(
            'No screenshot available',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
