// lib/features/experience/presentation/screens/experience_section.dart
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constance/app_constance.dart';
import '../../../../shared/widget/section_header.dart';
import '../../../../shared/widget/glass_card.dart';

class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});

  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection> {
  bool _visible = false;

  static const _experiences = [
    _Experience(
      period: 'Sep 2023 – Apr 2024',
      role: 'Senior Flutter Developer',
      company: 'Wezio Technologies · New Delhi, India',
      description:
          'Led development of production Flutter apps for logistics, sports, and utilities. '
          'Built Moon Sport with live scores and event management, and SharLink with maps '
          'and live bus tracking. Collaborated with design, QA, and backend teams, and '
          'supported junior developers through code reviews and mentorship.',
      tags: ['Flutter', 'Maps', 'Real-time features', 'Agile'],
      icon: Icons.work_outline,
      isCurrent: false,
    ),
    _Experience(
      period: 'May 2023 – Aug 2023',
      role: 'Flutter App Developer',
      company: 'Sky IT Solutions · Dhaka, Bangladesh',
      description:
          'Developed and deployed scalable mobile apps for local clients. Integrated APIs, '
          'Firebase services, and real-time database features while working with stakeholders '
          'to shape clean user experiences and deliver on schedule.',
      tags: ['Flutter', 'APIs', 'Firebase', 'Real-time database'],
      icon: Icons.work_outline,
      isCurrent: false,
    ),
    _Experience(
      period: 'Jan 2023 – Aug 2023',
      role: 'Flutter Development Intern + Instructor',
      company: 'IT Lab Plus · Bhola, Barisal',
      description:
          'Led practical Flutter training for beginner and intermediate students, mentoring '
          'learners one-on-one. Reviewed code and taught Git best practices, helped troubleshoot '
          'development issues, and guided students through app deployment.',
      tags: ['Flutter', 'Git', 'Mentoring', 'Code review'],
      icon: Icons.school_outlined,
      isCurrent: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key('experience-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) {
          setState(() => _visible = true);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgPrimary,
              AppColors.bgSecondary.withValues(alpha: 0.3),
              AppColors.bgPrimary,
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.sectionPaddingV,
          horizontal: AppSizes.sectionPaddingH,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                const SectionHeader(
                  label: 'Journey',
                  title: 'My Experience',
                  subtitle: 'The path that shaped me as a developer.',
                ),
                const SizedBox(height: 32),
                ..._experiences.asMap().entries.map((e) {
                  return _TimelineItem(
                    experience: e.value,
                    index: e.key,
                    isLast: e.key == _experiences.length - 1,
                    visible: _visible,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Experience {
  final String period;
  final String role;
  final String company;
  final String description;
  final List<String> tags;
  final IconData icon;
  final bool isCurrent;

  const _Experience({
    required this.period,
    required this.role,
    required this.company,
    required this.description,
    required this.tags,
    required this.icon,
    required this.isCurrent,
  });
}

class _TimelineItem extends StatelessWidget {
  final _Experience experience;
  final int index;
  final bool isLast;
  final bool visible;

  const _TimelineItem({
    required this.experience,
    required this.index,
    required this.isLast,
    required this.visible,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: Duration(milliseconds: 600 + index * 150),
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0.1, 0),
        duration: Duration(milliseconds: 600 + index * 150),
        curve: Curves.easeOut,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline column
              SizedBox(
                width: 60,
                child: Column(
                  children: [
                    // Dot
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: experience.isCurrent
                            ? AppColors.cyan.withValues(alpha: 0.15)
                            : AppColors.bgCard,
                        border: Border.all(
                          color: experience.isCurrent
                              ? AppColors.cyan
                              : AppColors.borderGlass,
                          width: experience.isCurrent ? 2 : 1,
                        ),
                        boxShadow: experience.isCurrent
                            ? [
                                BoxShadow(
                                  color: AppColors.cyan.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Icon(
                          experience.icon,
                          size: 20,
                          color: AppColors.cyan,
                        ),
                      ),
                    ),
                    // Line
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 1,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.cyan.withValues(alpha: 0.3),
                                AppColors.borderGlass,
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              // Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 32),
                  child: GlassCard(
                    glowColor: experience.isCurrent ? AppColors.cyan : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (experience.isCurrent)
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: AppColors.cyan.withValues(
                                          alpha: 0.1,
                                        ),
                                        border: Border.all(
                                          color: AppColors.cyan.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.cyan,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Text(
                                            'Current',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.cyan,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  Text(
                                    experience.role,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    experience.company,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.cyan,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: AppColors.bgPrimary,
                                border: Border.all(
                                  color: AppColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                experience.period,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          experience.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: experience.tags.map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: AppColors.purple.withValues(alpha: 0.08),
                                border: Border.all(
                                  color: AppColors.purple.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.purple,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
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
