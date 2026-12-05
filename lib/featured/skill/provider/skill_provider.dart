// lib/featured/skill/provider/skill_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/theme/app_theme.dart';

class SkillModel {
  final String name;
  final double level; // 0.0 - 1.0
  final Color color;
  final String category;
  final IconData icon;

  const SkillModel({
    required this.name,
    required this.level,
    required this.color,
    required this.category,
    required this.icon,
  });
}

final skillCategoryProvider = StateProvider<String>((ref) => 'All');

final skillsProvider = Provider<List<SkillModel>>((ref) {
  return const [
    SkillModel(
      name: 'Flutter',
      level: 0.95,
      color: AppColors.cyan,
      category: 'Mobile',
      icon: Icons.phone_android,
    ),
    SkillModel(
      name: 'Dart',
      level: 0.93,
      color: AppColors.cyan,
      category: 'Mobile',
      icon: Icons.code,
    ),
    SkillModel(
      name: 'Firebase',
      level: 0.85,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.cloud_outlined,
    ),
    SkillModel(
      name: 'REST API',
      level: 0.90,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.api,
    ),
    SkillModel(
      name: 'JWT Auth',
      level: 0.88,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.lock_outline,
    ),
    SkillModel(
      name: 'Serverpod',
      level: 0.80,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.dns_outlined,
    ),

    SkillModel(
      name: 'Redis',
      level: 0.72,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.storage_outlined,
    ),
    SkillModel(
      name: 'Game Dev',
      level: 0.85,
      color: AppColors.cyan,
      category: 'Game',
      icon: Icons.sports_esports_outlined,
    ),
    SkillModel(
      name: 'C++',
      level: 0.30,
      color: AppColors.cyan,
      category: 'Game',
      icon: Icons.settings_outlined,
    ),
    SkillModel(
      name: 'Flutter Flame',
      level: 0.80,
      color: AppColors.cyan,
      category: 'Game',
      icon: Icons.local_fire_department_outlined,
    ),
    SkillModel(
      name: 'UI/UX',
      level: 0.88,
      color: AppColors.cyan,
      category: 'Design',
      icon: Icons.design_services_outlined,
    ),
    SkillModel(
      name: 'Architecture',
      level: 0.95,
      color: AppColors.cyan,
      category: 'Backend',
      icon: Icons.account_tree_outlined,
    ),
  ];
});

final filteredSkillsProvider = Provider<List<SkillModel>>((ref) {
  final skills = ref.watch(skillsProvider);
  final category = ref.watch(skillCategoryProvider);
  if (category == 'All') return skills;
  return skills.where((s) => s.category == category).toList();
});

final skillCategoriesProvider = Provider<List<String>>((ref) {
  final skills = ref.watch(skillsProvider);
  final cats = skills.map((s) => s.category).toSet().toList();
  return ['All', ...cats];
});
