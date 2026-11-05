import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const Color green = SpColors.primary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpColors.surface,
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: SpColors.primaryFixed,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: SpColors.hairline),
            ),
            child: Column(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: SpColors.surfaceContainerLowest,
                  ),
                  child: const Icon(
                    Icons.support_agent,
                    size: 32,
                    color: SpColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'How can we help you?',
                  textAlign: TextAlign.center,
                  style: SpTypography.headlineMd.copyWith(
                    color: SpColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find answers and learn how to get the best '
                  'experience with SmartPlant.',
                  textAlign: TextAlign.center,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpColors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _sectionTitle('Frequently Asked Questions'),
          const SizedBox(height: 12),
          _faqTile(
            question: 'How do I diagnose a plant disease?',
            answer: 'Open AI Plant Doctor, choose a clear photo of '
                'your plant, and tap Analyze Plant. The app will '
                'show possible conditions and care recommendations.',
          ),
          _faqTile(
            question: 'How accurate is the AI diagnosis?',
            answer: 'AI results are estimates based on the submitted '
                'image. Results may not always be correct, so check '
                'the plant carefully and consult a plant specialist '
                'if the problem persists.',
          ),
          _faqTile(
            question: 'How can I find a product?',
            answer: 'Open the store and browse product categories, '
                'or use search to find plants and gardening supplies.',
          ),
          _faqTile(
            question: 'How do I place an order?',
            answer: 'Add your chosen products to the cart and follow '
                'the checkout steps when ordering is available.',
          ),
          _faqTile(
            question: 'How can I take a better plant photo?',
            answer: 'Use good lighting, keep the affected leaves in '
                'focus, and avoid blurry or very dark photos.',
          ),
          const SizedBox(height: 28),
          _sectionTitle('Need More Help?'),
          const SizedBox(height: 12),
          _supportTile(
            icon: Icons.shopping_bag_outlined,
            title: 'Orders & Delivery',
            subtitle: 'Help with purchases and delivery',
            onTap: () => _showInfo(
              context,
              'Orders & Delivery',
              'For order or delivery questions, please contact '
                  'the SmartPlant support team when support contact '
                  'details are available.',
            ),
          ),
          _supportTile(
            icon: Icons.psychology_outlined,
            title: 'AI Plant Doctor',
            subtitle: 'Help with plant analysis',
            onTap: () => _showInfo(
              context,
              'AI Plant Doctor',
              'Choose a clear image of the plant and wait for '
                  'the analysis to finish. AI results are suggestions, '
                  'not guaranteed diagnoses.',
            ),
          ),
          _supportTile(
            icon: Icons.bug_report_outlined,
            title: 'Report a Problem',
            subtitle: 'Troubleshoot app issues',
            onTap: () => _showInfo(
              context,
              'Report a Problem',
              'If a feature is not working, try again with a stable '
                  'internet connection. For AI analysis, the backend '
                  'service must also be running.',
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SpColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SpColors.hairline),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.eco_outlined,
                  size: 30,
                  color: green,
                ),
                const SizedBox(height: 8),
                Text(
                  'SmartPlant',
                  style: SpTypography.bodyLg.copyWith(
                    fontWeight: FontWeight.w700,
                    color: green,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Helping you care for your plants.',
                  textAlign: TextAlign.center,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpColors.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: SpTypography.labelMd.copyWith(
        color: SpColors.primary,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _faqTile({
    required String question,
    required String answer,
  }) {
    return Card(
      color: SpColors.surfaceContainerLowest,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SpColors.hairline),
      ),
      child: ExpansionTile(
        iconColor: green,
        collapsedIconColor: SpColors.outline,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          question,
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answer,
            style: SpTypography.bodyMd.copyWith(
              color: SpColors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _supportTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: SpColors.surfaceContainerLowest,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SpColors.hairline),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: SpColors.primaryFixed,
          child: Icon(icon, color: green, size: 21),
        ),
        title: Text(
          title,
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: SpTypography.labelMd.copyWith(
            color: SpColors.outline,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: SpColors.outlineVariant,
        ),
        onTap: onTap,
      ),
    );
  }

  static void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Got it',
              style: TextStyle(color: green),
            ),
          ),
        ],
      ),
    );
  }
}
