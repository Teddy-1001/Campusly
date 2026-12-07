import 'package:campusly/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../config/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final courseController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedUniversity;
  String? selectedYear;
  bool isLoading = false;

  final universities = ['Machakos University'];

  final studyYears = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year',
    'Fifth Year',
    'Sixth Year',
  ];

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    courseController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField(
          initialValue: value,
          dropdownColor: AppColors.card,
          decoration: InputDecoration(hintText: hint),
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> registerUser() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        courseController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty ||
        selectedUniversity == null ||
        selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );

      return;
    }
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiService.register(
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        university: selectedUniversity!,
        course: courseController.text.trim(),
        yearOfStudy: selectedYear!,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Account created successfully'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Join Campusly',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Create your student account and become part of your campus community.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),

              const SizedBox(height: 30),

              CustomTextField(
                label: 'Full Name',
                hint: 'Enter your full name',
                icon: Icons.person_outline,
                controller: nameController,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                label: 'University Email',
                hint: 'Enter your university email',
                icon: Icons.email_outlined,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),

              buildDropdown(
                label: 'University',
                hint: 'Select your university',
                value: selectedUniversity,
                items: universities,
                onChanged: (value) {
                  setState(() {
                    selectedUniversity = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              CustomTextField(
                label: 'Course / Programme',
                hint: 'e.g. Bachelor of Computer Science',
                icon: Icons.school_outlined,
                controller: courseController,
              ),

              const SizedBox(height: 20),

              buildDropdown(
                label: 'Year of Study',
                hint: 'Select your study year',
                value: selectedYear,
                items: studyYears,
                onChanged: (value) {
                  setState(() {
                    selectedYear = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              CustomTextField(
                label: 'Password',
                hint: 'Create a password',
                icon: Icons.lock_outline,
                controller: passwordController,
                obscureText: true,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                label: 'Confirm Password',
                hint: 'Confirm your password',
                icon: Icons.lock_outline,
                controller: confirmPasswordController,
                obscureText: true,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : registerUser,
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create Account'),
                ),
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  'By registering, you agree to our Terms of Service and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
