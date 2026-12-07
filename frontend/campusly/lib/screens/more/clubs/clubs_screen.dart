import 'package:flutter/material.dart';

import 'package:campusly/config/app_colors.dart';

import 'data/sample_clubs.dart';
import 'package:campusly/models/club_model.dart';
import 'club_details_screen.dart';
import 'widgets/club_card.dart';
import 'widgets/club_category_filter.dart';
import 'widgets/club_search_bar.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedCategory = 'All';
  int _selectedTab = 0;
  final Set<int> _joinedClubIds = {};

  final List<String> _categories = [
    'All',
    'Technology',
    'Academic',
    'Religious',
    'Arts',
    'Environment',
  ];

  List<ClubModel> get _filteredClubs {
    final query = _searchController.text.trim().toLowerCase();

    return sampleClubs.where((club) {
      final matchesSearch =
          club.name.toLowerCase().contains(query) ||
              club.category.toLowerCase().contains(query) ||
              club.description.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'All' ||
              club.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<ClubModel> get _displayedClubs {
    if (_selectedTab == 1) {
      return _filteredClubs
          .where((club) => _joinedClubIds.contains(club.id))
          .toList();
    }

    return _filteredClubs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clubs = _displayedClubs;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // HEADER
                  _buildHeader(),

                  const SizedBox(height: 24),

                  // INTRO CARD
                  _buildIntroCard(),

                  const SizedBox(height: 25),

                  _buildTabs(),

                  const SizedBox(height: 20),

                  // SEARCH
                  ClubSearchBar(
                    controller: _searchController,
                    onChanged: (_) {
                      setState(() {});
                    },
                  ),

                  const SizedBox(height: 22),

                  // CATEGORIES
                  const Text(
                    'Explore categories',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 13),

                  ClubCategoryFilter(
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onSelected: (category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),

                  const SizedBox(height: 27),

                  // CLUB LIST HEADER
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedCategory == 'All'
                              ? 'Discover clubs'
                              : _selectedCategory,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),

                      Text(
                        '${clubs.length} ${clubs.length == 1 ? 'club' : 'clubs'}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Find your community and meet like-minded students.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 17),

                  // CLUBS
                  if (clubs.isEmpty)
                    _buildEmptyState()
                  else
                    ...clubs.map(
                          (club) => Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: ClubCard(
                          club: club,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClubDetailsScreen(
                                  club: club,
                                  initiallyJoined: _joinedClubIds.contains(club.id),
                                  onMembershipChanged: (joined) {
                                    setState(() {
                                      if (joined) {
                                        _joinedClubIds.add(club.id);
                                      } else {
                                        _joinedClubIds.remove(club.id);
                                      }
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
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
        // Back button
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 19,
            ),
          ),
        ),

        const SizedBox(width: 14),

        // Page title and subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Clubs & Societies',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Discover your people. Find your community.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Clubs icon
        Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.groups_rounded,
            color: AppColors.primary,
            size: 23,
          ),
        ),
      ],
    );
  }

  // INTRO CARD
  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFDD2D4A),
            Color(0xFF921B35),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -20,
            child: Icon(
              Icons.diversity_3_rounded,
              size: 110,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 23,
              ),

              const SizedBox(height: 17),

              const Text(
                'Find your community.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Meet new people, explore your interests, '
                    'develop skills and make your campus experience memorable.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    color: Colors.white,
                    size: 17,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '${sampleClubs.length} communities to explore',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.textSecondary,
            size: 42,
          ),

          const SizedBox(height: 14),

          const Text(
            'No clubs found',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Try another search or select a different category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),

          TextButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _selectedCategory = 'All';
              });
            },
            child: const Text(
              'Clear filters',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _buildTab('Discover', 0),
          _buildTab('My Clubs', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // TEMPORARY CLUB PREVIEW
  void _showClubPreview(ClubModel club) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Text(
                club.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                club.fullDescription,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  const Icon(
                    Icons.groups_rounded,
                    color: AppColors.primary,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    '${club.members} members',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Close preview',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }
}