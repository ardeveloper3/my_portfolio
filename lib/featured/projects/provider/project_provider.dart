// lib/features/projects/providers/projects_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:appwrite/appwrite.dart';
import '../../../core/constance/app_constance.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/appwrite_file_url.dart';

class ProjectModel {
  final String id;
  final String? projectName;
  final String? startupName;
  final String title;
  final String description;
  final List<String> tags;
  final String? githubUrl;
  final String? liveUrl;
  final List<String> screenshotUrls;
  final List<String> features;
  final String? apkUrl;
  final bool isWeb;
  final String? webUrl;
  final String? coverImageUrl;
  final Color accentColor;
  final String category;

  const ProjectModel({
    required this.id,
    this.projectName,
    this.startupName,
    required this.title,
    required this.description,
    required this.tags,
    this.githubUrl,
    this.liveUrl,
    this.screenshotUrls = const [],
    this.features = const [],
    this.apkUrl,
    this.isWeb = false,
    this.webUrl,
    this.coverImageUrl,
    required this.accentColor,
    required this.category,
  });
}

final projectFilterProvider = StateProvider<String>((ref) => 'All');

final appwriteClientProvider = Provider<Client>((ref) {
  return Client()
    ..setEndpoint(AppwriteConfig.endpoint)
    ..setProject(AppwriteConfig.projectId);
});

final appwriteTablesProvider = Provider<TablesDB>((ref) {
  return TablesDB(ref.watch(appwriteClientProvider));
});

final projectsProvider = FutureProvider<List<ProjectModel>>((ref) async {
  final response = await ref
      .read(appwriteTablesProvider)
      .listRows(
        databaseId: AppwriteConfig.databaseId,
        tableId: AppwriteConfig.projectsTableId,
      );

  return response.rows
      .map((row) => projectFromDatabaseRow(row.$id, row.data))
      .toList(growable: false);
});

final startupProjectsProvider = FutureProvider<List<ProjectModel>>((ref) async {
  final response = await ref
      .read(appwriteTablesProvider)
      .listRows(
        databaseId: AppwriteConfig.databaseId,
        tableId: AppwriteConfig.startupsTableId,
      );

  return response.rows
      .map((row) => _projectFromStartupRow(row.$id, row.data))
      .toList(growable: false);
});

ProjectModel _projectFromStartupRow(String id, Map<String, dynamic> data) {
  final screenshotUrls = extractImageUrls(data);

  return ProjectModel(
    id: id,
    startupName: _textValue(
      data['startUpName'] ?? data['startupName'],
      fallback: '',
    ),
    title: _textValue(data['title'], fallback: 'Startup project'),
    description: _textValue(
      data['discription'] ?? data['description'],
      fallback: 'A startup project built to solve a real-world problem.',
    ),
    tags: const ['Startup'],
    screenshotUrls: screenshotUrls,
    features: normalizeFeatureList(data['features']),
    isWeb: data['isWeb'] == true,
    webUrl: _optionalUrl(data['webUrl']),
    apkUrl: _optionalUrl(data['apk'], download: true),
    coverImageUrl: screenshotUrls.isEmpty ? null : screenshotUrls.first,
    accentColor: AppColors.cyan,
    category: 'Startup',
  );
}

ProjectModel projectFromDatabaseRow(String id, Map<String, dynamic> data) {
  final screenshotUrls = _projectImageUrls(data['projectImages']);
  final isWeb = data['isweb'] == true;

  return ProjectModel(
    id: id,
    title: _textValue(data['title'], fallback: 'Project'),
    description: _textValue(
      data['discrption'] ?? data['discription'] ?? data['description'],
      fallback: 'Project description is not available.',
    ),
    tags: normalizeTagList(data['tech_points']),
    githubUrl: _optionalUrl(data['github_link']),
    screenshotUrls: screenshotUrls,
    features: normalizeFeatureList(data['features']),
    isWeb: isWeb,
    webUrl: isWeb ? _optionalUrl(data['web_link']) : null,
    apkUrl: isWeb ? null : _optionalUrl(data['apk_file'], download: true),
    coverImageUrl: screenshotUrls.isEmpty ? null : screenshotUrls.first,
    accentColor: AppColors.cyan,
    category: isWeb ? 'Web' : 'Mobile',
  );
}

String _textValue(dynamic value, {required String fallback}) {
  return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}

String? _optionalUrl(dynamic value, {bool download = false}) {
  if (value is! String || value.trim().isEmpty) return null;
  return normalizeAppwriteFileUrl(value, download: download);
}

List<String> normalizeFeatureList(dynamic value) {
  final values = switch (value) {
    List<dynamic> list => list,
    String text => text.split(RegExp(r'[\r\n]+')),
    _ => const <dynamic>[],
  };
  return values
      .whereType<String>()
      .map((feature) => feature.trim())
      .where((feature) => feature.isNotEmpty)
      .toList(growable: false);
}

List<String> normalizeTagList(dynamic value) {
  final values = switch (value) {
    List<dynamic> list => list,
    String text => text.split(RegExp(r'[,;\r\n]+')),
    _ => const <dynamic>[],
  };
  return values
      .whereType<String>()
      .map((tag) => tag.trim())
      .where((tag) => tag.isNotEmpty)
      .toList(growable: false);
}

List<String> _projectImageUrls(dynamic value) {
  final values = switch (value) {
    List<dynamic> list => list,
    String url => [url],
    _ => const <dynamic>[],
  };
  return values
      .whereType<String>()
      .map((url) => normalizeAppwriteFileUrl(url))
      .where((url) => url.isNotEmpty)
      .toList(growable: false);
}

final roboticsProjectsProvider = Provider<List<ProjectModel>>((ref) {
  return const [
    ProjectModel(
      id: 'smart_water_tank',
      title: 'Smart Water Tank Controller',
      description:
          'An automatic water-level controller that monitors a storage tank and switches off the filling motor when the water reaches its set limit, helping prevent overflow.',
      tags: ['Arduino', 'Level Sensor', 'Relay', 'Pump Control'],
      screenshotUrls: ['assets/images/smart_water_tank.png'],
      features: [
        'Monitors the water level inside the tank.',
        'Automatically stops the filling motor at the configured upper limit.',
        'Helps prevent tank overflow and unnecessary pump operation.',
      ],
      coverImageUrl: 'assets/images/smart_water_tank.png',
      accentColor: AppColors.cyan,
      category: 'Robotics',
    ),
    ProjectModel(
      id: 'smart_dustbin',
      title: 'Smart Dustbin',
      description:
          'A hands-free dustbin concept that detects a nearby user and opens its lid automatically, making everyday waste disposal more convenient and hygienic.',
      tags: ['Arduino', 'IR Sensor', 'Servo Motor', 'Automation'],
      screenshotUrls: ['assets/images/smart_dustbin.png'],
      features: [
        'Detects a hand or user near the dustbin.',
        'Opens the lid automatically using a servo motor.',
        'Closes the lid after use for hands-free waste disposal.',
      ],
      coverImageUrl: 'assets/images/smart_dustbin.png',
      accentColor: AppColors.cyan,
      category: 'Robotics',
    ),
  ];
});
