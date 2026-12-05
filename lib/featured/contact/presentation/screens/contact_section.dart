// lib/featured/contact/presentation/screens/contact_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constance/app_constance.dart';
import '../../../../shared/widget/section_header.dart';
import '../../../../core/utils/url_lunch.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.bgPrimary,
            AppColors.bgSecondary.withValues(alpha: 0.4),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.sectionPaddingV,
        horizontal: AppSizes.sectionPaddingH,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxWidth),
          child: Column(
            children: [
              const SectionHeader(
                label: "Let's Talk",
                title: 'Get In Touch',
                subtitle:
                    "Have a project in mind? Let's build something amazing together.",
              ),
              const SizedBox(height: 32),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: _ContactInfo(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  static const _contacts = [
    (
      Icons.email_rounded,
      'Email',
      AppConstants.email,
      'mailto:${AppConstants.email}',
      AppColors.cyan,
    ),
    (
      Icons.chat_rounded,
      'WhatsApp',
      AppConstants.whatsApp,
      AppConstants.whatsAppUrl,
      AppColors.purple,
    ),
    (
      Icons.phone_rounded,
      'Phone',
      AppConstants.whatsApp,
      'tel:+8801907158352',
      AppColors.pink,
    ),
    (
      Icons.work_rounded,
      'LinkedIn',
      'linkedin.com/in/ardeveloper3',
      AppConstants.linkedin,
      AppColors.cyan,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          "Let's create something amazing together.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "I'm always open to discussing new projects, creative ideas, or opportunities to be part of your vision.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 32),
        ..._contacts.map(
          (contact) => _ContactItem(
            icon: contact.$1,
            label: contact.$2,
            value: contact.$3,
            url: contact.$4,
            color: contact.$5,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1, end: 0);
  }
}

class _ContactItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final String url;
  final Color color;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.url,
    required this.color,
  });

  @override
  State<_ContactItem> createState() => _ContactItemState();
}

class _ContactItemState extends State<_ContactItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        link: true,
        label: '${widget.label}: ${widget.value}',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.5)
                  : AppColors.borderGlass,
            ),
            color: _hovered
                ? widget.color.withValues(alpha: 0.05)
                : Colors.transparent,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => launchUrlString(widget.url),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: widget.color.withValues(alpha: 0.1),
                      border: Border.all(
                        color: widget.color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          widget.value,
                          style: TextStyle(
                            fontSize: 14,
                            color: _hovered
                                ? widget.color
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: _hovered ? widget.color : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
