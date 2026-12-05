import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:appwrite/appwrite.dart';
import '../../../../core/constance/app_constance.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widget/section_header.dart';
import '../../../../shared/widget/remote_image.dart';
import '../../../projects/provider/project_provider.dart';
import '../../../projects/presentation/screens/project_detail_page.dart';

class StartupSection extends ConsumerWidget {
  const StartupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startups = ref.watch(startupProjectsProvider);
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
                label: 'Startups',
                title: 'Products Built to Make an Impact',
                subtitle:
                    'Early-stage products and startup ideas turned into working digital experiences.',
              ),
              const SizedBox(height: 32),
              startups.when(
                loading: () => const _StartupLoadingGrid(),
                error: (error, _) => _StartupError(
                  error: error,
                  onRetry: () => ref.invalidate(startupProjectsProvider),
                ),
                data: (projects) => _StartupGrid(projects: projects),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupGrid extends StatelessWidget {
  final List<ProjectModel> projects;

  const _StartupGrid({required this.projects});

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return const Text(
        'No startup projects available yet.',
        style: TextStyle(color: AppColors.textSecondary),
      );
    }

    final isMobile =
        MediaQuery.sizeOf(context).width < AppSizes.mobileBreakpoint;
    if (isMobile) {
      return LayoutBuilder(
        builder: (_, constraints) {
          final cardWidth = (constraints.maxWidth - 12) / 2;
          return SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: projects.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, index) => SizedBox(
                width: cardWidth,
                child: _StartupCard(project: projects[index], index: index),
              ),
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (_, constraints) {
        final crossAxis = constraints.maxWidth > 600 ? 2 : 1;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: projects.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxis,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.65,
              ),
              itemBuilder: (_, index) =>
                  _StartupCard(project: projects[index], index: index),
            ),
          ),
        );
      },
    );
  }
}

class _StartupLoadingGrid extends StatelessWidget {
  const _StartupLoadingGrid();

  @override
  Widget build(BuildContext context) {
    final isMobile =
        MediaQuery.sizeOf(context).width < AppSizes.mobileBreakpoint;
    if (isMobile) {
      return LayoutBuilder(
        builder: (_, constraints) {
          final cardWidth = (constraints.maxWidth - 12) / 2;
          return SizedBox(
            height: 236,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 2,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) => SizedBox(
                width: cardWidth,
                child: Shimmer.fromColors(
                  baseColor: AppColors.bgCard,
                  highlightColor: AppColors.bgSecondary,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (_, constraints) {
        final crossAxis = constraints.maxWidth > 600 ? 2 : 1;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: crossAxis,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxis,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.65,
              ),
              itemBuilder: (_, _) => Shimmer.fromColors(
                baseColor: AppColors.bgCard,
                highlightColor: AppColors.bgSecondary,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StartupError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _StartupError({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.cloud_off, color: AppColors.textSecondary, size: 34),
        const SizedBox(height: 12),
        const Text(
          'Startup projects could not be loaded.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }

  String get _message {
    final currentError = error;
    if (currentError is AppwriteException) {
      if (currentError.code == 401 ||
          currentError.type?.toLowerCase().contains('unauthorized') == true) {
        return 'Grant read permission to the table for the relevant users/roles.';
      }
      return 'Appwrite error ${currentError.code ?? ''}: '
          '${currentError.message ?? currentError.toString()}';
    }

    final details = currentError.toString();
    if (details.contains('401') ||
        details.toLowerCase().contains('unauthorized')) {
      return 'Grant read permission to the table for the relevant users/roles.';
    }
    return details;
  }
}

class _StartupCard extends StatefulWidget {
  final ProjectModel project;
  final int index;

  const _StartupCard({required this.project, required this.index});

  @override
  State<_StartupCard> createState() => _StartupCardState();
}

class _StartupCardState extends State<_StartupCard> {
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
    final project = widget.project;
    final isCompact =
        MediaQuery.sizeOf(context).width < AppSizes.mobileBreakpoint;
    final imageUrls = project.screenshotUrls.isNotEmpty
        ? project.screenshotUrls.take(3).toList(growable: false)
        : [if (project.coverImageUrl != null) project.coverImageUrl!];
    return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: _openDetails,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              transform: Matrix4.translationValues(
                0.0,
                _hovered ? -6.0 : 0.0,
                0.0,
              ),
              decoration: BoxDecoration(
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: project.accentColor.withValues(alpha: 0.28),
                          blurRadius: 26,
                          offset: const Offset(0, 12),
                        ),
                      ]
                    : null,
              ),
              child: ClipPath(
                clipper: _FolderCardClipper(),
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 10 : 18,
                    isCompact ? 22 : 30,
                    isCompact ? 10 : 18,
                    isCompact ? 12 : 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        project.accentColor.withValues(alpha: 0.82),
                        project.accentColor.withValues(alpha: 0.42),
                      ],
                    ),
                    border: Border.all(color: project.accentColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: isCompact ? 3 : 5,
                        child: LayoutBuilder(
                          builder: (_, constraints) {
                            const overlap = 0.52;
                            final cardWidth =
                                constraints.maxWidth /
                                (1 + (imageUrls.length - 1) * overlap);
                            final verticalOffset = constraints.maxHeight * 0.14;
                            final topStep = imageUrls.length > 1
                                ? verticalOffset / (imageUrls.length - 1)
                                : 0.0;
                            final cardHeight =
                                constraints.maxHeight - verticalOffset;

                            return Stack(
                              clipBehavior: Clip.hardEdge,
                              children: List.generate(imageUrls.length, (
                                index,
                              ) {
                                return Positioned(
                                  left: index * cardWidth * overlap,
                                  top: index * topStep,
                                  width: cardWidth,
                                  height: cardHeight,
                                  child: _StartupImage(
                                    url: imageUrls[index],
                                    color: project.accentColor,
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: isCompact ? 8 : 14),
                      if (project.startupName != null &&
                          project.startupName!.isNotEmpty) ...[
                        Text(
                          project.startupName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: isCompact ? 9 : 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: isCompact ? 2 : 4),
                      ],
                      Text(
                        project.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isCompact ? 13 : 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: isCompact ? 4 : 8),
                      Text(
                        project.description,
                        maxLines: isCompact ? 2 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: isCompact ? 10 : 12,
                          height: isCompact ? 1.25 : 1.45,
                        ),
                      ),
                    ],
                  ),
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

class _StartupImage extends StatelessWidget {
  final String? url;
  final Color color;

  const _StartupImage({required this.url, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          child: RemoteImage(
            url: url,
            loadingBuilder: (_) =>
                Center(child: Icon(Icons.image_outlined, color: color)),
            errorBuilder: (_) => Center(
              child: Icon(Icons.image_not_supported_outlined, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _FolderCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 28)
      ..quadraticBezierTo(0, 8, 18, 8)
      ..lineTo(76, 8)
      ..quadraticBezierTo(88, 8, 96, 0)
      ..lineTo(size.width - 18, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 18)
      ..lineTo(size.width, size.height - 18)
      ..quadraticBezierTo(size.width, size.height, size.width - 18, size.height)
      ..lineTo(18, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - 18)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
