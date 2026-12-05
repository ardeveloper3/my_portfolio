import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constance/app_constance.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widget/remote_image.dart';
import '../../../../shared/widget/section_header.dart';
import '../../../projects/provider/project_provider.dart';
import '../../../projects/presentation/screens/project_detail_page.dart';

class RoboticsSection extends ConsumerWidget {
  const RoboticsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(roboticsProjectsProvider);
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
                label: 'Robotics',
                title: 'Building Intelligent Machines',
                subtitle:
                    'Robotics projects combining embedded systems, sensors, control, and creative problem solving.',
              ),
              const SizedBox(height: 32),
              LayoutBuilder(
                builder: (_, constraints) {
                  final cardSize = isMobile ? 250.0 : 300.0;
                  return SizedBox(
                    height: cardSize,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (
                              var index = 0;
                              index < projects.length;
                              index++
                            ) ...[
                              if (index > 0) const SizedBox(width: 16),
                              SizedBox.square(
                                dimension: cardSize,
                                child: _RoboticsCard(
                                  project: projects[index],
                                  index: index,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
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

class _RoboticsCard extends StatefulWidget {
  final ProjectModel project;
  final int index;

  const _RoboticsCard({required this.project, required this.index});

  @override
  State<_RoboticsCard> createState() => _RoboticsCardState();
}

class _RoboticsCardState extends State<_RoboticsCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProjectDetailPage(project: project),
              ),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _hovered
                      ? [
                          project.accentColor.withValues(alpha: 0.18),
                          AppColors.bgCard,
                        ]
                      : [AppColors.bgCard, AppColors.bgSecondary],
                ),
                border: Border.all(
                  color: _hovered
                      ? project.accentColor.withValues(alpha: 0.6)
                      : AppColors.borderGlass,
                ),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: project.accentColor.withValues(alpha: 0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (project.coverImageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: double.infinity,
                        height: 124,
                        child: ColoredBox(
                          color: project.accentColor.withValues(alpha: 0.06),
                          child: RemoteImage(
                            url: project.coverImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_) => ColoredBox(
                              color: project.accentColor.withValues(alpha: 0.1),
                              child: Icon(
                                Icons.precision_manufacturing_outlined,
                                color: project.accentColor,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.precision_manufacturing_outlined,
                        color: project.accentColor,
                        size: 20,
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_outward,
                        color: project.accentColor,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    project.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      project.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: project.tags.take(3).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: project.accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            color: project.accentColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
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
