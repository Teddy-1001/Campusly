import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';

  final List<Map<String, String>> faqs = [
    {
      'question': 'What is Campusly?',
      'answer':
      'Campusly is a student community platform where university students '
          'can discover campus events, share academic notes, participate '
          'in discussions, join clubs and connect with other students.',
    },
    {
      'question': 'How do I join a club?',
      'answer':
      'Open the Clubs & Societies section, browse available clubs and '
          'select the club you are interested in. Open its details page '
          'and tap the Join Club button.',
    },
    {
      'question': 'How can I create an event?',
      'answer':
      'Visit the Events section and use the create event option. Provide '
          'the event title, description, date, location and poster. '
          'Some event publishing permissions may require verification.',
    },
    {
      'question': 'Can I share academic notes?',
      'answer':
      'Yes! Visit the Notes section to explore and share academic '
          'materials with other students. Make sure you have permission '
          'to share any material you upload.',
    },
    {
      'question': 'How do I change my profile information?',
      'answer':
      'Open More, select My Profile and access the profile editing '
          'options to update your student information.',
    },
    {
      'question': 'How do I report inappropriate content?',
      'answer':
      'You can use the Report a Problem option on this page to describe '
          'an issue. Include enough information to help the support '
          'team understand what happened.',
    },
    {
      'question': 'Can I sell items on Campusly?',
      'answer':
      'Yes! The Marketplace allows students to discover and list items. '
          'Always communicate carefully and verify transactions before '
          'making payments.',
    },
    {
      'question': 'How do I protect my account?',
      'answer':
      'Use a strong password, avoid sharing your login credentials and '
          'sign out when using shared devices. Never share sensitive '
          'account information with other users.',
    },
  ];

  List<Map<String, String>> get filteredFaqs {
    if (searchQuery.trim().isEmpty) return faqs;

    return faqs.where((faq) {
      final question = faq['question']!.toLowerCase();
      final answer = faq['answer']!.toLowerCase();

      return question.contains(searchQuery.toLowerCase()) ||
          answer.contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),

                  const SizedBox(height: 25),

                  _buildHero(),

                  const SizedBox(height: 25),

                  _buildSearch(),

                  const SizedBox(height: 30),

                  _buildSectionHeading('FREQUENTLY ASKED QUESTIONS'),

                  const SizedBox(height: 13),

                  _buildFaqs(),

                  const SizedBox(height: 30),

                  _buildSectionHeading('CONTACT US'),

                  const SizedBox(height: 13),

                  _buildContactCard(),

                  const SizedBox(height: 30),

                  _buildSectionHeading('MORE HELP'),

                  const SizedBox(height: 13),

                  _buildMoreHelp(),

                  const SizedBox(height: 30),

                  _buildFooter(),

                  const SizedBox(height: 25),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 17,
            ),
          ),
        ),

        const SizedBox(width: 15),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Help & Support',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'We are here to help you.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // HERO
  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.25),
            AppColors.card,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppColors.primary,
              size: 29,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'How can we help you?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Find answers to common questions or get assistance '
                'with your Campusly experience.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 17),

          Row(
            children: [
              const Icon(
                Icons.circle,
                color: AppColors.success,
                size: 8,
              ),
              const SizedBox(width: 7),
              Text(
                'Campusly Help Centre',
                style: TextStyle(
                  color: AppColors.success,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SEARCH
  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 12,
      ),
      decoration: InputDecoration(
        hintText: 'Search for help...',
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
          size: 21,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() => searchQuery = '');
          },
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.textSecondary,
            size: 19,
          ),
        )
            : null,
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  // SECTION HEADING
  Widget _buildSectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }

  // FAQ LIST
  Widget _buildFaqs() {
    final questions = filteredFaqs;

    if (questions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: AppColors.textSecondary,
              size: 35,
            ),
            SizedBox(height: 12),
            Text(
              'No results found',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try searching with different keywords.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(questions.length, (index) {
          final faq = questions[index];

          return Column(
            children: [
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  splashColor: AppColors.primary.withValues(alpha: 0.05),
                  highlightColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    17,
                  ),
                  iconColor: AppColors.primary,
                  collapsedIconColor: AppColors.textSecondary,
                  leading: Container(
                    height: 32,
                    width: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: AppColors.primary,
                      size: 17,
                    ),
                  ),
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        faq['answer']!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (index != questions.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppColors.border,
                  indent: 15,
                  endIndent: 15,
                ),
            ],
          );
        }),
      ),
    );
  }

  // CONTACT CARD
  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildContactOption(
            icon: Icons.email_outlined,
            title: 'Email Support',
            subtitle: 'Send us your questions',
            onTap: () {
              _showContactDialog(
                'Email Support',
                'Our support email address will be displayed here '
                    'once the official Campusly support channel is configured.',
              );
            },
          ),

          Divider(
            height: 25,
            color: AppColors.border,
          ),

          _buildContactOption(
            icon: Icons.bug_report_outlined,
            title: 'Report a Problem',
            subtitle: 'Tell us about an issue',
            onTap: _showReportDialog,
          ),

          Divider(
            height: 25,
            color: AppColors.border,
          ),

          _buildContactOption(
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            subtitle: 'Help us improve Campusly',
            onTap: _showFeedbackDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildContactOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.textSecondary,
            size: 14,
          ),
        ],
      ),
    );
  }

  // MORE HELP
  Widget _buildMoreHelp() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildMoreHelpTile(
            icon: Icons.groups_rounded,
            title: 'Community Guidelines',
            subtitle: 'Learn how to stay safe and respectful',
            onTap: _showGuidelines,
          ),

          Divider(
            height: 1,
            color: AppColors.border,
            indent: 15,
            endIndent: 15,
          ),

          _buildMoreHelpTile(
            icon: Icons.info_outline_rounded,
            title: 'About Campusly',
            subtitle: 'Learn more about our platform',
            onTap: _showAbout,
          ),
        ],
      ),
    );
  }

  Widget _buildMoreHelpTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }

  // REPORT PROBLEM DIALOG
  void _showReportDialog() {
    final formKey = GlobalKey<FormState>();
    final descriptionController = TextEditingController();

    String selectedCategory = 'Technical Issue';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Report a Problem',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What is the issue about?',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        dropdownColor: AppColors.card,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                        decoration: _dialogInputDecoration(),
                        items: [
                          'Technical Issue',
                          'Account Problem',
                          'Events',
                          'Discussions',
                          'Marketplace',
                          'Other',
                        ].map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedCategory = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Describe the problem',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: descriptionController,
                        maxLines: 4,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                        decoration: _dialogInputDecoration(
                          hint: 'Tell us what happened...',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please describe the problem';
                          }

                          if (value.trim().length < 10) {
                            return 'Please provide more details';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Report prepared. Submission will be available '
                              'when support services are connected.',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );

                    descriptionController.dispose();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      descriptionController.dispose();
    });
  }

  // FEEDBACK DIALOG
  void _showFeedbackDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Send Feedback',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
            decoration: _dialogInputDecoration(
              hint: 'Share your thoughts with us...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Thank you for your feedback!',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Send'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  // CONTACT INFORMATION
  void _showContactDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  // COMMUNITY GUIDELINES
  void _showGuidelines() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 25, 22, 35),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Community Guidelines',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Help us build a safe and welcoming student community.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 22),

              _guidelineItem(
                Icons.handshake_outlined,
                'Respect everyone',
                'Treat other students with kindness and respect.',
              ),

              _guidelineItem(
                Icons.verified_user_outlined,
                'Share responsibly',
                'Post accurate information and respect other people’s work.',
              ),

              _guidelineItem(
                Icons.block_rounded,
                'Avoid harmful content',
                'Do not post harassment, threats or discriminatory content.',
              ),

              _guidelineItem(
                Icons.security_outlined,
                'Protect your privacy',
                'Avoid sharing passwords or sensitive personal information.',
              ),

              _guidelineItem(
                Icons.campaign_outlined,
                'Keep the community relevant',
                'Use the appropriate sections when sharing content.',
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Got it',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _guidelineItem(
      IconData icon,
      String title,
      String description,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 21,
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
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

  // ABOUT
  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 35,
                ),
              ),

              const SizedBox(height: 17),

              const Text(
                'Campusly',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Your campus. Your community.',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Campusly brings university students together through '
                    'events, academic resources, discussions, clubs and '
                    'campus activities.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  // FOOTER
  Widget _buildFooter() {
    return const Center(
      child: Column(
        children: [
          Text(
            'NEED MORE HELP?',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Campusly • Made for students, by students.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dialogInputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
      ),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}