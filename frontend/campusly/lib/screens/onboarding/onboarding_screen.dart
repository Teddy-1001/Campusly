import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../../config/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      'icon': Icons.event_available_rounded,
      'title': 'Discover Campus Life',
      'description':
          'Stay updated with campus events, university news, '
          'announcements and exciting opportunities.',
      'color': AppColors.primary,
    },

    {
      'icon': Icons.menu_book_rounded,
      'title': 'Learn & Share Together',
      'description':
          'Access study materials, share notes, past papers '
          'and discuss academic topics with fellow students.',
      'color': AppColors.secondary,
    },

    {
      'icon': Icons.storefront_rounded,
      'title': 'Your Campus Marketplace',
      'description':
          'Buy, sell and discover products and services '
          'within your university community.',
      'color': AppColors.accent,
    },
  ];

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void skipOnboarding() {
    _pageController.animateToPage(
      pages.length - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(
            children: [
              // Top navigation
              Align(
                alignment: Alignment.centerRight,

                child: TextButton(
                  onPressed: skipOnboarding,

                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),

              // Onboarding pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,

                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },

                  itemBuilder: (context, index) {
                    final page = pages[index];

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        // Illustration
                        Container(
                          width: 210,
                          height: 210,

                          decoration: BoxDecoration(
                            color: (page['color'] as Color).withValues(
                              alpha: 0.12,
                            ),

                            borderRadius: BorderRadius.circular(50),
                          ),

                          child: Icon(
                            page['icon'] as IconData,
                            size: 95,
                            color: page['color'] as Color,
                          ),
                        ),

                        const SizedBox(height: 50),

                        // Title
                        Text(
                          page['title'] as String,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Description
                        Text(
                          page['description'] as String,

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                            height: 1.7,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Page indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: List.generate(
                  pages.length,

                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),

                    margin: const EdgeInsets.symmetric(horizontal: 4),

                    width: currentPage == index ? 28 : 8,
                    height: 8,

                    decoration: BoxDecoration(
                      color: currentPage == index
                          ? AppColors.primary
                          : AppColors.border,

                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // Continue button
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: nextPage,

                  child: Text(
                    currentPage == pages.length - 1
                        ? 'Get Started'
                        : 'Continue',

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
