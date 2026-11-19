
import 'package:flutter/material.dart';

class WardenHelpSupportScreen extends StatefulWidget {
  const WardenHelpSupportScreen({super.key});

  @override
  State<WardenHelpSupportScreen> createState() =>
      _WardenHelpSupportScreenState();
}

class _WardenHelpSupportScreenState extends State<WardenHelpSupportScreen> {
  static const Color primaryBlue = Color(0xFF06498E);
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = Color(0xFFF5F9FF);
  static const Color textColor = Color(0xFF1E3A5F);
  static const Color secondaryTextColor = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How can I check resident details?',
      'answer':
      'Open the Residents section in your warden dashboard to view resident information, contact details, assigned rooms, and other available details.',
    },
    {
      'question': 'How can I manage room assignments?',
      'answer':
      'Open the Rooms section to check room availability and assigned beds. If you need to change a resident’s room or bed, contact the PG owner for assistance.',
    },
    {
      'question': 'How can I manage resident complaints?',
      'answer':
      'Open the Complaints section to view complaints submitted by residents. Check the complaint description, coordinate with the concerned person, and update the complaint status according to its progress.',
    },
    {
      'question': 'How can I check resident payment details?',
      'answer':
      'Open the Payments section to view available rent payment records, payment status, and pending payments. Contact the PG owner if you find any incorrect payment information.',
    },
    {
      'question': 'How can I update my profile information?',
      'answer':
      'Open your Profile section to check your personal information. If any information cannot be edited, contact your PG owner to request an update.',
    },
    {
      'question': 'What should I do if I forget my password?',
      'answer':
      'Use the Forgot Password option on the warden login screen to start the password recovery process.',
    },
    {
      'question': 'How can I check notices and announcements?',
      'answer':
      'Open the Notices section in your dashboard to view announcements and important updates shared for your PG.',
    },
    {
      'question': 'What should I do if I find an issue in the PG?',
      'answer':
      'Inform the PG owner about maintenance problems, safety concerns, or other important issues. Provide a clear description so the issue can be addressed quickly.',
    },
    {
      'question': 'Can I change my assigned working details?',
      'answer':
      'Your assigned working details, including shift timings, salary, and working days, are managed by the PG owner. Contact the owner if any changes are required.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Help & Support',
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F9FF),
              Color(0xFFF8FAFC),
              Color(0xFFEAF3FF),
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeCard(),
                const SizedBox(height: 28),
                _buildSectionTitle(
                  'Frequently Asked Questions',
                  'Find quick answers to common warden-related questions.',
                ),
                const SizedBox(height: 16),
                _buildFaqSection(),
                const SizedBox(height: 20),
                _buildInfoNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, darkBlue],
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 62,
            width: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How can we help you?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Find answers or get help with your warden responsibilities.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: secondaryTextColor,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildFaqSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(_faqs.length, (index) {
          final faq = _faqs[index];

          return Column(
            children: [
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  splashColor: primaryBlue.withValues(alpha: 0.04),
                  highlightColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  key: PageStorageKey<String>('warden_faq_$index'),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  iconColor: primaryBlue,
                  collapsedIconColor: secondaryTextColor,
                  leading: Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FF),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: primaryBlue,
                      size: 21,
                    ),
                  ),
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        faq['answer']!,
                        style: const TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (index != _faqs.length - 1)
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: borderColor,
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.10),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: primaryBlue,
            size: 21,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'For urgent resident, room, or maintenance issues, contact the PG owner directly.',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
