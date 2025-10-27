import 'package:flutter/material.dart';
import 'package:pamana_quezon/services/auth_service.dart';
import 'package:pamana_quezon/auth/reset_password_page.dart';
import '../routes/slide_route.dart';

class SecurityQuestionsPage extends StatefulWidget {
  final String username;
  const SecurityQuestionsPage({super.key, required this.username});

  @override
  State<SecurityQuestionsPage> createState() => _SecurityQuestionsPageState();
}

class _SecurityQuestionsPageState extends State<SecurityQuestionsPage> {
  final _a1Controller = TextEditingController();
  final _a2Controller = TextEditingController();
  final _a3Controller = TextEditingController();

  void _verify() async {
    bool correct = await AuthService.checkAnswers(
      widget.username,
      _a1Controller.text.trim(),
      _a2Controller.text.trim(),
      _a3Controller.text.trim(),
    );

    if (correct) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          createSlideRoute(
            ResetPasswordPage(username: widget.username),
          ), // ✅ slide
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Incorrect answers. Please try again.")),
        );
      }
    }
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,

      // ✅ Button pinned to bottom
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 110, 7, 7),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
          ),
          onPressed: _verify,
          child: const Text(
            "Verify",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ✅ Custom top bar (same as ForgotPasswordPage)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: Image.asset(
                      'assets/icons/previous.png',
                      height: 32,
                      width: 32,
                      color: Colors.grey.shade500,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 48),
                  const Text(
                    "Answer Questions",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 110, 7, 7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ✅ Scrollable form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    _buildField(
                      "What is your favorite food?",
                      _a1Controller,
                      Icons.fastfood,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      "What is the name of your first pet?",
                      _a2Controller,
                      Icons.pets,
                    ),
                    const SizedBox(height: 16),
                    _buildField(
                      "What city were you born in?",
                      _a3Controller,
                      Icons.location_city,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
