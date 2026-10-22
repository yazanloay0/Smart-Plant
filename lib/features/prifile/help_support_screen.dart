import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const Color green = Color(0xFF34785A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpColors.surface,
      appBar: AppBar(
        backgroundColor: SpColors.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Help & Support',
          style: SpTypography.titleMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2E8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.support_agent,
                  size: 55,
                  color: green,
                ),
                SizedBox(height: 12),
                Text(
                  'How can we help you?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Find answers and learn how to get the best '
                  'experience with SmartPlant.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF52665A),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.eco_outlined,
                  size: 30,
                  color: green,
                ),
                SizedBox(height: 8),
                Text(
                  'SmartPlant',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Helping you care for your plants.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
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
      style: SpTypography.titleMd.copyWith(
        color: SpColors.onSurface,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _faqTile({
    required String question,
    required String answer,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        iconColor: green,
        collapsedIconColor: Colors.grey,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answer,
            style: TextStyle(
              color: Colors.grey.shade700,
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
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF2E8),
          child: Icon(icon, color: green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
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
