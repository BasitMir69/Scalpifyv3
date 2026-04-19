import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_router.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoScreen(
      title: 'Help & Support',
      sections: [
        _InfoSection(
          heading: 'Need help with your account?',
          body:
              'Reach us at support@scalpify.app and include your account email for faster support.',
        ),
        _InfoSection(
          heading: 'Scan assistance',
          body:
              'Use bright lighting, keep camera steady, and capture clear scalp regions for best AI results.',
        ),
      ],
    );
  }
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoScreen(
      title: 'FAQ',
      sections: [
        _InfoSection(
          heading: 'How often should I scan?',
          body:
              'We recommend one scan per week for consistent progress tracking.',
        ),
        _InfoSection(
          heading: 'Can I change my treatment plan?',
          body:
              'Yes. Treatment recommendations can evolve as your scan insights improve.',
        ),
      ],
    );
  }
}

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoScreen(
      title: 'Terms & Conditions',
      sections: [
        _InfoSection(
          heading: 'Medical disclaimer',
          body:
              'Scalpify insights are informational and do not replace professional medical advice.',
        ),
        _InfoSection(
          heading: 'Acceptable use',
          body:
              'Use the app responsibly and avoid uploading non-consensual or irrelevant content.',
        ),
      ],
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _InfoScreen(
      title: 'Privacy Policy',
      sections: [
        _InfoSection(
          heading: 'Data handling',
          body:
              'We process account and scan metadata to provide your progress tracking experience.',
        ),
        _InfoSection(
          heading: 'Your control',
          body:
              'You can request account deletion and data removal by contacting support.',
        ),
      ],
    );
  }
}

class _InfoScreen extends StatelessWidget {
  const _InfoScreen({required this.title, required this.sections});

  final String title;
  final List<_InfoSection> sections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            try {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.profile);
              }
            } catch (_) {
              context.go(AppRoutes.profile);
            }
          },
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sections.length,
        itemBuilder: (context, index) {
          final section = sections[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.heading,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(section.body),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoSection {
  const _InfoSection({required this.heading, required this.body});

  final String heading;
  final String body;
}
