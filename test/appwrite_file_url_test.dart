import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolliow/core/constance/app_constance.dart';
import 'package:my_portfolliow/core/utils/appwrite_file_url.dart';
import 'package:my_portfolliow/featured/projects/provider/project_provider.dart';

void main() {
  test('converts Appwrite Console file links to file view URLs', () {
    final url = normalizeAppwriteFileUrl(
      'https://appwrite.io/projects/${AppwriteConfig.projectId}'
      '/storage/bucket-123/files/file-456',
    );

    expect(
      url,
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
      '/files/file-456/view?project=${AppwriteConfig.projectId}',
    );
  });

  test('converts Appwrite Console links that use a file query parameter', () {
    final url = normalizeAppwriteFileUrl(
      'https://appwrite.io/projects/${AppwriteConfig.projectId}'
      '/storage/bucket-123?file=file-456',
    );

    expect(
      url,
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
      '/files/file-456/view?project=${AppwriteConfig.projectId}',
    );
  });

  test('uses the Appwrite download endpoint for APK file links', () {
    final url = normalizeAppwriteFileUrl(
      'https://appwrite.io/projects/${AppwriteConfig.projectId}'
      '/storage/bucket-123?file=app-release',
      download: true,
    );

    expect(
      url,
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
      '/files/app-release/download?project=${AppwriteConfig.projectId}',
    );
  });

  test('converts the CV Appwrite link to a file download URL', () {
    expect(
      normalizeAppwriteFileUrl(AppConstants.cvFileUrl, download: true),
      '${AppwriteConfig.endpoint}/storage/buckets/6b00848700320d9d976a'
      '/files/6b13b25e002d1100bada/download?project=${AppwriteConfig.projectId}',
    );
  });

  test('leaves externally hosted image URLs unchanged', () {
    const url = 'https://images.example.com/startup.png';
    expect(normalizeAppwriteFileUrl(url), url);
  });

  test('extracts URLs from the Imageurls startup field', () {
    final urls = extractImageUrls({
      'Imageurls': [
        'https://appwrite.io/projects/${AppwriteConfig.projectId}'
            '/storage/bucket-123?file=file-456',
        'https://images.example.com/startup.png',
      ],
    });

    expect(urls, [
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
          '/files/file-456/view?project=${AppwriteConfig.projectId}',
      'https://images.example.com/startup.png',
    ]);
  });

  test('does not read image URLs from fields outside the startup schema', () {
    expect(
      extractImageUrls({
        'imageUrls': ['https://images.example.com/a.png'],
      }),
      isEmpty,
    );
    expect(
      extractImageUrls({
        'urls': ['https://images.example.com/b.png'],
      }),
      isEmpty,
    );
    expect(
      extractImageUrls({
        'screenshotUrls': ['https://images.example.com/c.png'],
      }),
      isEmpty,
    );
  });

  test('preserves commas inside feature descriptions', () {
    expect(
      normalizeFeatureList(
        'Product discovery — Search, filter and sort products by category, price or vendor.',
      ),
      [
        'Product discovery — Search, filter and sort products by category, price or vendor.',
      ],
    );
  });

  test('splits newline-delimited feature strings into separate items', () {
    expect(
      normalizeFeatureList(
        'Ride booking — Request a ride and view driver details.\nOn-demand delivery — Track order status.',
      ),
      [
        'Ride booking — Request a ride and view driver details.',
        'On-demand delivery — Track order status.',
      ],
    );
  });

  test('maps a database web project to its detail fields', () {
    final project = projectFromDatabaseRow('project-1', {
      'title': 'Portfolio Site',
      'discrption': 'A personal website.',
      'projectImages': [
        'https://appwrite.io/projects/${AppwriteConfig.projectId}'
            '/storage/bucket-123?file=cover',
      ],
      'features': ['Responsive layout', 'Project showcase'],
      'tech_points': 'Flutter, Node.js\nAppwrite',
      'github_link': 'https://github.com/example/project',
      'isweb': true,
      'web_link': 'https://example.com',
      'apk_file': 'https://example.com/app.apk',
    });

    expect(project.title, 'Portfolio Site');
    expect(project.description, 'A personal website.');
    expect(project.screenshotUrls, [
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
          '/files/cover/view?project=${AppwriteConfig.projectId}',
    ]);
    expect(project.features, ['Responsive layout', 'Project showcase']);
    expect(project.tags, ['Flutter', 'Node.js', 'Appwrite']);
    expect(project.githubUrl, 'https://github.com/example/project');
    expect(project.isWeb, isTrue);
    expect(project.webUrl, 'https://example.com');
    expect(project.apkUrl, isNull);
  });

  test('maps a private mobile project to an APK download', () {
    final project = projectFromDatabaseRow('project-2', {
      'title': 'Private App',
      'discrption': 'A mobile app.',
      'tech_points': 'Flutter, Node.js',
      'github_link': '',
      'isweb': false,
      'web_link': 'https://example.com',
      'apk_file':
          'https://appwrite.io/projects/${AppwriteConfig.projectId}'
          '/storage/bucket-123?file=app-release',
    });

    expect(project.githubUrl, isNull);
    expect(project.isWeb, isFalse);
    expect(project.webUrl, isNull);
    expect(
      project.apkUrl,
      '${AppwriteConfig.endpoint}/storage/buckets/bucket-123'
      '/files/app-release/download?project=${AppwriteConfig.projectId}',
    );
  });
}
