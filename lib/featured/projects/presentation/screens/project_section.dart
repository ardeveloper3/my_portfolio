// lib/featured/projects/presentation/screens/project_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constance/app_constance.dart';
import '../../../../shared/widget/section_header.dart';
import '../../../../shared/widget/remote_image.dart';
import '../../provider/project_provider.dart';
import 'project_detail_page.dart';
import '../../../../core/utils/url_lunch.dart';

class ProjectsSection extends ConsumerWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final activeFilter = ref.watch(projectFilterProvider);
    final isMobile =
        MediaQuery.sizeOf(context).width < AppSizes.mobileBreakpoint;
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 48 : AppSizes.sectionPaddingV,
        horizontal: isMobile ? 12 : AppSizes.sectionPaddingH,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              const SectionHeader(
                label: 'Portfolio',
                title: 'Featured Projects',
                subtitle:
                    'Explore my web and mobile projects, their features, and the technology behind them.',
              ),
              const SizedBox(height: 32),
              projects.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(color: AppColors.cyan),
                ),
                error: (_, _) => Column(
                  children: [
                    const Text(
                      'Projects could not be loaded.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => ref.invalidate(projectsProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
                data: (allProjects) {
                  final categories = [
                    'All',
                    ...allProjects.map((project) => project.category).toSet(),
                  ];
                  final visibleProjects = activeFilter == 'All'
                      ? allProjects
                      : allProjects
                            .where(
                              (project) => project.category == activeFilter,
                            )
                            .toList(growable: false);

                  return Column(
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: categories.map((category) {
                          return _FilterTab(
                            label: category,
                            isActive: activeFilter == category,
                            onTap: () =>
                                ref.read(projectFilterProvider.notifier).state =
                                    category,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      if (visibleProjects.isEmpty)
                        const Text(
                          'No projects available yet.',
                          style: TextStyle(color: AppColors.textSecondary),
                        )
                      else
                        LayoutBuilder(
                          builder: (_, constraints) {
                            if (isMobile) {
                              final cardWidth = (constraints.maxWidth - 32) / 2;
                              return SizedBox(
                                height: 280,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: visibleProjects.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (_, index) => SizedBox(
                                    width: cardWidth,
                                    child: _ProjectCard(
                                      project: visibleProjects[index],
                                      index: index,
                                    ),
                                  ),
                                ),
                              );
                            }
                            final crossAxis = constraints.maxWidth > 600
                                ? 2
                                : 1;
                            return Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1080,
                                ),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxis,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                        childAspectRatio: 1.4,
                                      ),
                                  itemCount: visibleProjects.length,
                                  itemBuilder: (_, index) => _ProjectCard(
                                    project: visibleProjects[index],
                                    index: index,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterTab extends StatefulWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_FilterTab> createState() => _FilterTabState();
}

class _FilterTabState extends State<_FilterTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: widget.isActive
                ? AppColors.cyan.withValues(alpha: 0.15)
                : _hovered
                ? (isDark ? AppColors.bgCard : AppColors.bgSecondary)
                : Colors.transparent,
            border: Border.all(
              color: widget.isActive
                  ? AppColors.cyan.withValues(alpha: 0.6)
                  : AppColors.borderSubtle,
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: widget.isActive ? AppColors.cyan : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final int index;

  const _ProjectCard({required this.project, required this.index});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  void _openDetails() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProjectDetailPage(project: widget.project),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: _openDetails,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              transform: Matrix4.translationValues(
                0.0,
                _hovered ? -6.0 : 0.0,
                0.0,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _hovered
                      ? [
                          p.accentColor.withValues(alpha: isDark ? 0.12 : 0.08),
                          isDark ? AppColors.bgCard : Colors.white,
                        ]
                      : [
                          isDark ? AppColors.bgCard : Colors.white,
                          isDark
                              ? AppColors.bgSecondary
                              : AppColors.bgSecondary,
                        ],
                ),
                border: Border.all(
                  color: _hovered
                      ? p.accentColor.withValues(alpha: 0.5)
                      : AppColors.borderGlass,
                  width: _hovered ? 1.5 : 1,
                ),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: p.accentColor.withValues(alpha: 0.2),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _ProjectFolderCard(
                  project: p,
                  isDark: isDark,
                  onGithubTap: p.githubUrl == null
                      ? null
                      : () => launchUrlString(p.githubUrl!),
                  onLiveTap: _openDetails,
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: widget.index * 100),
          duration: 500.ms,
        )
        .slideY(begin: 0.2, end: 0);
  }
}

class _ProjectFolderCard extends StatelessWidget {
  final ProjectModel project;
  final bool isDark;
  final VoidCallback? onGithubTap;
  final VoidCallback? onLiveTap;

  const _ProjectFolderCard({
    required this.project,
    required this.isDark,
    required this.onGithubTap,
    required this.onLiveTap,
  });

  @override
  Widget build(BuildContext context) {
    final projectName = project.projectName?.trim();
    final folderColor = project.accentColor;
    final folderLight = Color.lerp(folderColor, Colors.white, 0.18)!;
    final folderDark = Color.lerp(folderColor, Colors.black, 0.22)!;
    final foreground = folderDark.computeLuminance() > 0.45
        ? AppColors.bgPrimary
        : Colors.white;
    final mutedForeground = foreground.withValues(alpha: 0.78);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < 180;
        final faceTop = constraints.maxHeight * (isCompact ? 0.3 : 0.39);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      folderLight.withValues(alpha: isDark ? 0.32 : 0.16),
                      folderColor.withValues(alpha: isDark ? 0.22 : 0.12),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: width * 0.18,
              width: width * 0.3,
              height: 24,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: folderColor.withValues(alpha: 0.72),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: width * 0.1,
              right: width * 0.1,
              height: faceTop + 8,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final imageUrls = project.screenshotUrls.isEmpty
                      ? [project.coverImageUrl]
                      : project.screenshotUrls;
                  const overlap = 0.52;
                  final cardWidth =
                      constraints.maxWidth /
                      (1 + (imageUrls.length - 1) * overlap);
                  final verticalOffset = constraints.maxHeight * 0.14;
                  final topStep = imageUrls.length > 1
                      ? verticalOffset / (imageUrls.length - 1)
                      : 0.0;
                  final cardHeight = constraints.maxHeight - verticalOffset;

                  return Stack(
                    children: List.generate(imageUrls.length, (index) {
                      final imageUrl = imageUrls[index];
                      return Positioned(
                        left: index * cardWidth * overlap,
                        top: index * topStep,
                        width: cardWidth,
                        height: cardHeight,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgSecondary,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: imageUrl == null
                                  ? ColoredBox(
                                      color: folderColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      child: Icon(
                                        Icons.image_outlined,
                                        color: folderColor,
                                        size: 30,
                                      ),
                                    )
                                  : RemoteImage(
                                      url: imageUrl,
                                      loadingBuilder: (_) => Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          color: folderColor,
                                        ),
                                      ),
                                      errorBuilder: (_) => Center(
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: folderColor,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
            Positioned(
              top: faceTop - 12,
              left: width * 0.035,
              right: width * 0.035,
              height: 28,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: folderLight,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                    bottom: Radius.circular(8),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.52),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Positioned(
              top: faceTop,
              left: width * 0.035,
              right: width * 0.035,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: folderDark.withValues(alpha: 0.26),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [folderLight, folderColor, folderDark],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isCompact ? 10 : 17,
                        isCompact ? 10 : 18,
                        isCompact ? 10 : 17,
                        isCompact ? 8 : 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _categoryIcon(project.category),
                                size: 15,
                                color: foreground,
                              ),
                              SizedBox(width: isCompact ? 3 : 6),
                              Expanded(
                                child: Text(
                                  project.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: foreground,
                                    fontSize: isCompact ? 9 : 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (!isCompact)
                                Text(
                                  '${project.tags.length} technologies',
                                  style: TextStyle(
                                    color: mutedForeground,
                                    fontSize: 10,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: isCompact ? 5 : 10),
                          if (!isCompact &&
                              projectName != null &&
                              projectName.isNotEmpty)
                            Text(
                              projectName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: mutedForeground,
                                fontSize: 12,
                              ),
                            ),
                          Text(
                            project.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: isCompact ? 13 : 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: isCompact ? 3 : 6),
                          Text(
                            project.description,
                            maxLines: isCompact ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: mutedForeground,
                              fontSize: isCompact ? 9 : 11,
                              height: isCompact ? 1.15 : 1.35,
                            ),
                          ),
                          SizedBox(height: isCompact ? 5 : 9),
                          Wrap(
                            spacing: isCompact ? 3 : 5,
                            runSpacing: isCompact ? 3 : 5,
                            children: project.tags.take(isCompact ? 2 : 3).map((
                              tag,
                            ) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: foreground.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: foreground.withValues(alpha: 0.22),
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: foreground,
                                    fontSize: isCompact ? 8 : 9,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const Spacer(),
                          if (onGithubTap != null || onLiveTap != null)
                            Row(
                              children: [
                                if (onGithubTap != null)
                                  Expanded(
                                    child: _FolderActionButton(
                                      label: isCompact ? 'Code' : 'GitHub',
                                      icon: Icons.code,
                                      foreground: foreground,
                                      onTap: onGithubTap!,
                                      compact: isCompact,
                                    ),
                                  ),
                                if (onGithubTap != null && onLiveTap != null)
                                  const SizedBox(width: 8),
                                if (onLiveTap != null)
                                  Expanded(
                                    child: _FolderActionButton(
                                      label: isCompact
                                          ? 'Open'
                                          : 'View Project',
                                      icon: Icons.arrow_forward,
                                      foreground: foreground,
                                      onTap: onLiveTap!,
                                      filled: true,
                                      compact: isCompact,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category.toLowerCase()) {
      'mobile' => Icons.phone_iphone,
      'web' => Icons.language,
      'backend' => Icons.dns_outlined,
      'game' => Icons.sports_esports_outlined,
      'ai' => Icons.auto_awesome_outlined,
      _ => Icons.folder_outlined,
    };
  }
}

class _FolderActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color foreground;
  final VoidCallback onTap;
  final bool filled;
  final bool compact;

  const _FolderActionButton({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.onTap,
    this.filled = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? foreground.withValues(alpha: 0.14) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 3 : 8,
            vertical: compact ? 6 : 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: foreground.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: compact ? 11 : 14, color: foreground),
              SizedBox(width: compact ? 2 : 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: compact ? 8 : 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
