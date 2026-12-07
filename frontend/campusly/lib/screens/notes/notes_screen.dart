import 'package:campusly/screens/notes/pdf_viewer_screen.dart';
import 'package:campusly/screens/notifications/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/notes_service.dart';
import 'handwritten_notes_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  int selectedTab = 0;

  String selectedYear = 'All Years';
  String selectedSemester = 'All Semesters';

  final TextEditingController searchController = TextEditingController();

  final List<String> tabs = [
    'My Notes',
    'Explore',
    'Handwritten',
    'Shared',
    'Downloads',
  ];

  final List<String> academicYears = [
    'All Years',
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
  ];

  final List<String> semesters = [
    'All Semesters',
    'Semester 1',
    'Semester 2',
    'Semester 3',
  ];

  List<Map<String, dynamic>> notes = [];

  bool isLoadingNotes = true;
  String? notesError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNotes();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD NOTES FROM BACKEND
  // ============================================================

  Future<void> _loadNotes() async {
    if (!mounted) return;

    setState(() {
      isLoadingNotes = true;
      notesError = null;
    });

    try {
      final token = context.read<AuthProvider>().token;

      if (token == null || token.isEmpty) {
        throw Exception('Please sign in to access notes.');
      }

      List<Map<String, dynamic>> fetchedNotes;

      if (selectedTab == 0) {
        fetchedNotes = await NotesService.fetchMyNotes(token: token);
      } else if (selectedTab == 4) {
        fetchedNotes = [];
      } else {
        fetchedNotes = await NotesService.fetchExploreNotes(token: token);
      }

      final formattedNotes = fetchedNotes.map((note) {
        final noteType = (note['note_type'] ?? note['noteType'] ?? '')
            .toString()
            .toLowerCase();

        return {
          ...note,
          'title': note['title'] ?? 'Untitled Note',
          'unit': note['unit_name'] ?? note['unitName'] ?? 'Unknown Unit',
          'year':
              note['academic_year'] ?? note['academicYear'] ?? 'Unknown Year',
          'semester': note['semester'] ?? 'Unknown Semester',
          'type': 'PDF',
          'pages': note['page_count'] ?? note['pageCount'] ?? 0,
          'author': selectedTab == 0
              ? 'You'
              : note['uploader_name'] ??
                    note['author_name'] ??
                    note['uploaded_by_name'] ??
                    'Campusly Student',
          'downloads': note['download_count'] ?? note['downloads'] ?? 0,
          'handwritten': noteType == 'handwritten',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        notes = formattedNotes;
        isLoadingNotes = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        notesError = error.toString().replaceFirst('Exception: ', '');
        isLoadingNotes = false;
      });
    }
  }

  // ============================================================
  // FILTER NOTES
  // ============================================================

  List<Map<String, dynamic>> get filteredNotes {
    final search = searchController.text.toLowerCase().trim();

    return notes.where((note) {
      final title = note['title'].toString().toLowerCase();
      final unit = note['unit'].toString().toLowerCase();
      final author = note['author'].toString().toLowerCase();

      final matchesSearch =
          search.isEmpty ||
          title.contains(search) ||
          unit.contains(search) ||
          author.contains(search);

      final matchesYear =
          selectedYear == 'All Years' ||
          note['year'].toString() == selectedYear;

      final matchesSemester =
          selectedSemester == 'All Semesters' ||
          note['semester'].toString() == selectedSemester;

      final matchesTab = switch (selectedTab) {
        0 => true,
        1 => true,
        2 => note['handwritten'] == true,
        3 => note['author'] != 'You',
        4 => true,
        _ => true,
      };

      return matchesSearch && matchesYear && matchesSemester && matchesTab;
    }).toList();
  }

  // ============================================================
  // CHANGE TAB
  // ============================================================

  void _changeTab(int index) {
    if (selectedTab == index) return;

    setState(() {
      selectedTab = index;
      selectedYear = 'All Years';
      selectedSemester = 'All Semesters';
    });

    _loadNotes();
  }

  // ============================================================
  // MAIN PAGE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadNotes,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 26),
                      _buildWelcomeCard(),
                      const SizedBox(height: 24),
                      _buildSearchField(),
                      const SizedBox(height: 20),
                      _buildQuickActions(),
                      const SizedBox(height: 28),
                      _buildTabs(),
                      const SizedBox(height: 20),
                      _buildFilters(),
                      const SizedBox(height: 25),
                      _buildNotesHeader(),
                      const SizedBox(height: 16),
                      _buildNotesList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CAMPUSLY',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Academic Notes',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        _headerButton(icon: Icons.notifications_none_rounded, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_)=> NotificationsScreen(),),);
        }),
        const SizedBox(width: 10),
        _headerButton(
          icon: Icons.add_rounded,
          backgroundColor: AppColors.primary,
          iconColor: Colors.white,
          onTap: _showUploadOptions,
        ),
      ],
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? backgroundColor,
    Color? iconColor,
  }) {
    return Material(
      color: backgroundColor ?? AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: iconColor ?? AppColors.textPrimary),
        ),
      ),
    );
  }

  // ============================================================
  // WELCOME CARD
  // ============================================================

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFDD2D4A), Color(0xFF9E203B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your learning library',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Learn. Share. Grow together.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Explore resources',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.menu_book_rounded,
            size: 65,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (_) => setState(() {}),
        style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search notes, units or students...',
          hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
          ),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _quickAction(
            icon: Icons.draw_rounded,
            title: 'Handwritten',
            subtitle: 'Written notes',
            color: const Color(0xFFFFB45C),
            onTap: () => _changeTab(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickAction(
            icon: Icons.share_rounded,
            title: 'Shared Notes',
            subtitle: 'From students',
            color: const Color(0xFF70A7FF),
            onTap: () => _changeTab(3),
          ),
        ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TABS
  // ============================================================

  Widget _buildTabs() {
    return SizedBox(
      height: 43,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final isSelected = selectedTab == index;

          return GestureDetector(
            onTap: () => _changeTab(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // FILTERS
  // ============================================================

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: _filterDropdown(
            value: selectedYear,
            items: academicYears,
            onChanged: (value) {
              setState(() {
                selectedYear = value!;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _filterDropdown(
            value: selectedSemester,
            items: semesters,
            onChanged: (value) {
              setState(() {
                selectedSemester = value!;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.card,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ============================================================
  // NOTES HEADER
  // ============================================================

  Widget _buildNotesHeader() {
    String heading = switch (selectedTab) {
      0 => 'My Notes',
      1 => 'Explore Notes',
      2 => 'Handwritten Notes',
      3 => 'Shared Notes',
      4 => 'Downloads',
      _ => 'Notes',
    };

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Find the resources you need to study.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        Text(
          '${filteredNotes.length} items',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // NOTES LIST
  // ============================================================

  Widget _buildNotesList() {
    if (isLoadingNotes) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 55),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (notesError != null) {
      return _buildErrorState();
    }

    if (filteredNotes.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: filteredNotes.map((note) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: _noteCard(note),
        );
      }).toList(),
    );
  }

  // ============================================================
  // NOTE CARD
  // ============================================================

  Widget _noteCard(Map<String, dynamic> note) {
    final isHandwritten = note['handwritten'] == true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note['title'].toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      note['unit'].toString(),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                color: AppColors.card,
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'share') {
                    _showShareOptions(note);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'share',
                    child: Text('Share note'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _tag(note['year'].toString(), const Color(0xFF70A7FF)),
              _tag(note['semester'].toString(), const Color(0xFFB38BFF)),
              _tag(
                isHandwritten ? 'Handwritten' : 'Digital PDF',
                isHandwritten
                    ? const Color(0xFFFFB45C)
                    : const Color(0xFF65C9A5),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Divider(color: AppColors.border, height: 1),

          const SizedBox(height: 13),

          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                color: AppColors.textSecondary,
                size: 15,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  note['author'].toString(),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              Icon(
                Icons.description_outlined,
                color: AppColors.textSecondary,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${note['pages']} pages',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.download_rounded,
                color: AppColors.textSecondary,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${note['downloads']}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PdfViewerScreen(
                          noteId: note['id'].toString(),
                          title: note['title'].toString(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('View'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showShareOptions(note),
                  icon: const Icon(Icons.share_outlined, size: 16),
                  label: const Text('Share'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            selectedTab == 4
                ? Icons.download_for_offline_outlined
                : Icons.menu_book_outlined,
            size: 45,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 15),
          Text(
            selectedTab == 0
                ? 'No notes uploaded yet'
                : selectedTab == 4
                ? 'No downloads yet'
                : 'No notes found',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            selectedTab == 0
                ? 'Upload your first study material and keep everything organised.'
                : 'Try changing your filters or search for something else.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.6,
            ),
          ),
          if (selectedTab == 0) ...[
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _showUploadOptions,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Upload a note'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppColors.error, size: 40),
          const SizedBox(height: 13),
          Text(
            'Could not load notes',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            notesError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _loadNotes,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // UPLOAD OPTIONS
  // ============================================================

  void _showUploadOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Add study material',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Choose how you want to add your notes.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),
                _uploadOption(
                  icon: Icons.picture_as_pdf_rounded,
                  title: 'Upload PDF notes',
                  subtitle: 'Upload an existing PDF document.',
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'PDF upload will be connected to the upload form.',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _uploadOption(
                  icon: Icons.draw_rounded,
                  title: 'Handwritten notes',
                  subtitle: 'Scan or upload handwritten pages.',
                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      this.context,
                      MaterialPageRoute(
                        builder: (_) => const HandwrittenNotesScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _uploadOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SHARE OPTIONS
  // ============================================================

  void _showShareOptions(Map<String, dynamic> note) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share note',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  note['title'].toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.link_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'Copy note link',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Sharing links will be connected next.'),
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.people_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'Share with campus',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Campus sharing will be connected next.'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
