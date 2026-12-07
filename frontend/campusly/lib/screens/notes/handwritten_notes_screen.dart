import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/app_colors.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/notes_service.dart';

class HandwrittenNotesScreen extends StatefulWidget {
  const HandwrittenNotesScreen({super.key});

  @override
  State<HandwrittenNotesScreen> createState() => _HandwrittenNotesScreenState();
}

class _HandwrittenNotesScreenState extends State<HandwrittenNotesScreen> {
  final ImagePicker _picker = ImagePicker();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController unitController = TextEditingController();

  final List<XFile> pages = [];

  String selectedYear = 'First Year';
  String selectedSemester = 'Semester 1';

  bool isCreatingPdf = false;
  bool isUploading = false;

  String selectedVisibility = 'private';

  final List<String> visibilityOptions = ['private', 'campus'];

  final List<String> years = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year',
    'Fifth Year',
    'Sixth Year',
  ];

  @override
  void dispose() {
    titleController.dispose();
    unitController.dispose();
    super.dispose();
  }

  // PICK IMAGES FROM GALLERY
  Future<void> pickFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 85);

      if (images.isNotEmpty) {
        setState(() {
          pages.addAll(images);
        });
      }
    } catch (e) {
      showMessage('Unable to select images.');
    }
  }

  // TAKE A PHOTO
  Future<void> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          pages.add(image);
        });
      }
    } catch (e) {
      showMessage('Unable to open camera.');
    }
  }

  // REMOVE A PAGE
  void removePage(int index) {
    setState(() {
      pages.removeAt(index);
    });
  }

  // CREATE PDF
  Future<void> createPdf() async {
    if (pages.isEmpty) {
      showMessage('Add handwritten pages first.');
      return;
    }

    if (titleController.text.trim().isEmpty) {
      showMessage('Enter a title for your notes.');
      return;
    }

    if (unitController.text.trim().isEmpty) {
      showMessage('Enter the unit name.');
      return;
    }

    final authProvider = context.read<AuthProvider>();

    final token = authProvider.token;
    final user = authProvider.user;

    if (token == null || user == null) {
      showMessage('Please log in before uploading notes.');
      return;
    }

    if (user.course.trim().isEmpty) {
      showMessage('Your course information is missing from your profile.');
      return;
    }

    setState(() {
      isCreatingPdf = true;
      isUploading = false;
    });

    try {
      // STEP 1: Create PDF
      final pdf = pw.Document();

      for (final page in pages) {
        final imageBytes = await File(page.path).readAsBytes();

        final pdfImage = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(20),
            build: (context) {
              return pw.Center(
                child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
              );
            },
          ),
        );
      }

      // STEP 2: Save PDF locally
      final directory = await getApplicationDocumentsDirectory();

      final safeTitle = titleController.text
          .trim()
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '_');

      final fileName =
          '${safeTitle}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      if (!mounted) return;

      // STEP 3: Upload to backend
      setState(() {
        isUploading = true;
      });

      final response = await NotesService.uploadNote(
        file: file,
        token: token,
        title: titleController.text.trim(),
        course: user.course,
        academicYear: selectedYear,
        semester: selectedSemester,
        unitName: unitController.text.trim(),
        noteType: 'handwritten',
        visibility: selectedVisibility,
        pageCount: pages.length,
      );

      if (!mounted) return;

      setState(() {
        isCreatingPdf = false;
        isUploading = false;
      });

      showMessage(response['message'] ?? 'Notes uploaded successfully!');

      // STEP 4: Show sharing options
      await showPdfSuccess(file);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isCreatingPdf = false;
        isUploading = false;
      });

      showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // SUCCESS DIALOG
  Future<void> showPdfSuccess(File file) async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'PDF Created Successfully!',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          content: const Text(
            'Your handwritten pages have been combined into one PDF.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Done',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);

                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path)],
                    text: titleController.text.trim(),
                  ),
                );
              },
              icon: const Icon(Icons.share_rounded, size: 17),
              label: const Text('Share PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: AppColors.textSecondary),),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.card,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Handwritten Notes',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIntro(),
                    const SizedBox(height: 25),
                    _buildUploadActions(),
                    const SizedBox(height: 28),
                    _buildDetailsForm(),
                    const SizedBox(height: 28),
                    _buildPagesSection(),
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDD2D4A), Color(0xFF951B35)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.document_scanner_rounded,
            color: Colors.white,
            size: 35,
          ),
          const SizedBox(height: 15),
          const Text(
            'Turn your handwriting into digital notes.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan your lecture notes, arrange pages and create a PDF to share.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Add your pages',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: _uploadButton(
                icon: Icons.camera_alt_rounded,
                title: 'Take Photos',
                subtitle: 'Use your camera',
                onTap: takePhoto,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _uploadButton(
                icon: Icons.photo_library_rounded,
                title: 'Gallery',
                subtitle: 'Select multiple pages',
                onTap: pickFromGallery,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _uploadButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 27),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Note Information',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 15),
        _textField(
          controller: titleController,
          label: 'Note Title',
          hint: 'e.g. Introduction to Programming',
          icon: Icons.title_rounded,
        ),
        const SizedBox(height: 13),
        _textField(
          controller: unitController,
          label: 'Unit Name',
          hint: 'e.g. Computer Programming I',
          icon: Icons.menu_book_rounded,
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _dropdown(
                label: 'Academic Year',
                value: selectedYear,
                items: years,
                onChanged: (value) {
                  setState(() {
                    selectedYear = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _dropdown(
                label: 'Semester',
                value: selectedSemester,
                items: const ['Semester 1', 'Semester 2'],
                onChanged: (value) {
                  setState(() {
                    selectedSemester = value!;
                  });
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        _dropdown(
          label: 'Who can access these notes?',
          value: selectedVisibility,
          items: visibilityOptions,
          onChanged: (value) {
            setState(() {
              selectedVisibility = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 19),
            filled: true,
            fillColor: AppColors.surface,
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
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.card,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 10,
              ),
              items: items.map((item) {
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your Pages',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${pages.length} pages',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        const Text(
          'Hold and drag a page to change its order.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        const SizedBox(height: 15),
        if (pages.isEmpty)
          _emptyPages()
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: pages.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) {
                  newIndex -= 1;
                }

                final page = pages.removeAt(oldIndex);
                pages.insert(newIndex, page);
              });
            },
            itemBuilder: (context, index) {
              return _pageCard(index, key: ValueKey(pages[index].path));
            },
          ),
      ],
    );
  }

  Widget _emptyPages() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: AppColors.textSecondary,
            size: 38,
          ),
          SizedBox(height: 10),
          Text(
            'No pages added yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Take a photo or select images from your gallery.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _pageCard(int index, {required Key key}) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Image.file(
              File(pages[index].path),
              height: 75,
              width: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 75,
                width: 60,
                child: Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Page ${index + 1}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Handwritten image',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => removePage(index),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 20,
            ),
          ),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.drag_indicator_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: isCreatingPdf ? null : createPdf,
          icon: isCreatingPdf
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.picture_as_pdf_rounded),
          label: Text(
            isUploading
                ? 'Uploading to Campusly...'
                : isCreatingPdf
                ? 'Creating PDF...'
                : 'Create & Upload PDF',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}
