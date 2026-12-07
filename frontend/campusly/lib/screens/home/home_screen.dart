// Flutter and external packages
import 'package:campusly/screens/market/marketplace_screen.dart';
import 'package:campusly/screens/notifications/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Campusly models
import 'package:campusly/models/event_model.dart';

// Campusly screens
import 'package:campusly/screens/events/events_screen.dart';
import 'package:campusly/screens/more/more_screen.dart';
import 'package:campusly/screens/notes/notes_screen.dart';

// Campusly services
import 'package:campusly/services/event_service.dart';

// Local configuration and providers
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';

// ==========================================
// HOME SCREEN
// ==========================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    CampusHomeTab(onNavigate: _navigateTo),
    const EventsScreen(),
    const NotesScreen(),
    const MarketplaceScreen(),
    const MoreScreen(),
  ];

  void _navigateTo(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  NavigationDestination _buildDestination({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    return NavigationDestination(
      icon: Icon(icon, color: AppColors.textSecondary, size: 22),

      selectedIcon: Icon(selectedIcon, color: AppColors.primary, size: 23),

      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: IndexedStack(index: _selectedIndex, children: _pages),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(
            top: BorderSide(
              color: AppColors.border.withValues(alpha: 0.5),
              width: 0.7,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: NavigationBar(
                height: 68,
                selectedIndex: _selectedIndex,
                onDestinationSelected: _navigateTo,

                backgroundColor: Colors.transparent,
                elevation: 0,
                surfaceTintColor: Colors.transparent,

                indicatorColor: AppColors.primary.withValues(alpha: 0.16),

                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

                destinations: [
                  _buildDestination(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: 'Home',
                  ),

                  _buildDestination(
                    icon: Icons.event_outlined,
                    selectedIcon: Icons.event_rounded,
                    label: 'Events',
                  ),

                  _buildDestination(
                    icon: Icons.menu_book_outlined,
                    selectedIcon: Icons.menu_book_rounded,
                    label: 'Notes',
                  ),

                  _buildDestination(
                    icon: Icons.storefront_outlined,
                    selectedIcon: Icons.storefront_rounded,
                    label: 'Market',
                  ),

                  _buildDestination(
                    icon: Icons.grid_view_outlined,
                    selectedIcon: Icons.grid_view_rounded,
                    label: 'More',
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

// ==========================================
// HOME FEED
// ==========================================

class CampusHomeTab extends StatefulWidget {
  final Function(int) onNavigate;

  const CampusHomeTab({super.key, required this.onNavigate});

  @override
  State<CampusHomeTab> createState() => _CampusHomeTabState();
}

class _CampusHomeTabState extends State<CampusHomeTab> {
  EventModel? _featuredEvent;
  bool _loadingFeaturedEvent = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadFeaturedEvent();
  }

  Future<void> _loadFeaturedEvent() async {
    try {
      final events = await EventService.getEvents();
      if (!mounted) return;

      setState(() {
        _featuredEvent = events.isNotEmpty ? events.first : null;
        _loadingFeaturedEvent = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadFeaturedEvent();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final firstName = user?.fullName.split(' ').first ?? 'Student';

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // HEADER
                _buildHeader(firstName),

                const SizedBox(height: 26),

                // SEARCH
                _buildSearch(),

                const SizedBox(height: 30),

                // QUICK ACTIONS
                SectionHeader(
                  title: 'Explore Campusly',
                  subtitle: 'Everything you need, in one place.',
                ),

                const SizedBox(height: 17),

                Row(
                  children: [
                    Expanded(
                      child: QuickActionCard(
                        title: 'Events',
                        subtitle: 'Discover',
                        icon: Icons.event_rounded,
                        color: AppColors.primary,
                        onTap: () => widget.onNavigate(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionCard(
                        title: 'Study Notes',
                        subtitle: 'Learn',
                        icon: Icons.menu_book_rounded,
                        color: AppColors.secondary,
                        onTap: () => widget.onNavigate(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionCard(
                        title: 'Marketplace',
                        subtitle: 'Explore',
                        icon: Icons.storefront_rounded,
                        color: AppColors.accent,
                        onTap: () => widget.onNavigate(3),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // FEATURED EVENT
                SectionHeader(
                  title: 'Featured',
                  subtitle: 'Something worth checking out.',
                  action: 'See all',
                  onAction: () => widget.onNavigate(1),
                ),

                const SizedBox(height: 16),

                if (_loadingFeaturedEvent)
                  const FeaturedEventSkeleton()
                else if (_featuredEvent != null)
                  FeaturedEventCard(
                    event: _featuredEvent!,
                    onTap: () => widget.onNavigate(1),
                  )
                else
                  const NoFeaturedEventCard(),

                const SizedBox(height: 32),

                // CAMPUS FEED
                SectionHeader(
                  title: 'Campus Feed',
                  subtitle: 'What students are talking about.',
                  action: 'Explore',
                ),

                const SizedBox(height: 17),

                const FeedFilters(),

                const SizedBox(height: 18),

                const CampusPostCard(
                  initials: 'CS',
                  author: 'Computer Science Community',
                  time: '2 hours ago',
                  category: 'Discussion',
                  title:
                      'Which programming language are you currently learning?',
                  description:
                      'Let us share what we are learning this semester. '
                      'I have started exploring Flutter and Dart. What about you?',
                  likes: 24,
                  comments: 12,
                ),

                const SizedBox(height: 14),

                const CampusPostCard(
                  initials: 'MU',
                  author: 'Campus Updates',
                  time: '5 hours ago',
                  category: 'Announcement',
                  title: 'Welcome to the Campusly community!',
                  description:
                      'Connect with fellow students, discover campus events, '
                      'share study resources and explore opportunities.',
                  likes: 48,
                  comments: 16,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String firstName) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 29,
                    width: 29,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),

                  const SizedBox(width: 9),

                  const Text(
                    'CAMPUSLY',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 21),

              Text(
                'Hey, $firstName 👋',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Your campus life, all in one place.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),

        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 47,
              width: 47,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                  size: 23,
                ),
              ),
            ),

            Positioned(
              right: -3,
              top: -3,
              child: Container(
                height: 19,
                constraints: const BoxConstraints(minWidth: 19),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.background,
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Text(
                    '3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const TextField(
        style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search events, notes, products...',
          hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
            size: 22,
          ),
          suffixIcon: Icon(
            Icons.tune_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }
}

// ==========================================
// SECTION HEADER
// ==========================================

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Row(
              children: [
                Text(
                  action!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primary,
                  size: 11,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ==========================================
// QUICK ACTION CARD
// ==========================================

class QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),

              const SizedBox(height: 11),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// FEATURED EVENT
// ==========================================

class FeaturedEventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const FeaturedEventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFFDD2D4A), Color(0xFF9F1833)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -35,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 150,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'CAMPUS HIGHLIGHT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),

                      const Spacer(),

                      const Icon(
                        Icons.arrow_outward_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    event.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 23),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: 16,
                      ),

                      const SizedBox(width: 6),

                      Expanded(
                        child: Text(
                          event.venue,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Explore',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeaturedEventSkeleton extends StatelessWidget {
  const FeaturedEventSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class NoFeaturedEventCard extends StatelessWidget {
  const NoFeaturedEventCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available_rounded,
            color: AppColors.primary,
            size: 40,
          ),
          SizedBox(height: 12),
          Text(
            'No upcoming events',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Check back soon for campus events.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
// ==========================================
// FEED FILTERS
// ==========================================

class FeedFilters extends StatefulWidget {
  const FeedFilters({super.key});

  @override
  State<FeedFilters> createState() => _FeedFiltersState();
}

class _FeedFiltersState extends State<FeedFilters> {
  int selectedIndex = 0;

  final filters = ['For You', 'Discussions', 'Clubs', 'Announcements'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 39,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final selected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  filters[index],
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// CAMPUS POST CARD
// ==========================================

class CampusPostCard extends StatelessWidget {
  final String initials;
  final String author;
  final String time;
  final String category;
  final String title;
  final String description;
  final int likes;
  final int comments;

  const CampusPostCard({
    super.key,
    required this.initials,
    required this.author,
    required this.time,
    required this.category,
    required this.title,
    required this.description,
    required this.likes,
    required this.comments,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AUTHOR
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      time,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // CATEGORY
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              category,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 13),

          // TITLE
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 9),

          // DESCRIPTION
          Text(
            description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.7,
            ),
          ),

          const SizedBox(height: 17),

          Divider(color: AppColors.border, height: 1),

          const SizedBox(height: 14),

          // INTERACTIONS
          Row(
            children: [
              _PostAction(icon: Icons.favorite_border_rounded, label: '$likes'),

              const SizedBox(width: 22),

              _PostAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: '$comments comments',
              ),

              const Spacer(),

              IconButton(
                onPressed: () {},
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.bookmark_border_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PostAction({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 17),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
