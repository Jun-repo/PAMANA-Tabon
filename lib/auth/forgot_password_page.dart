import 'package:flutter/material.dart';
import 'package:pamana_quezon/auth/security_questions_page.dart';
import '../routes/slide_route.dart'; // 👈 import helper

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _usernameController = TextEditingController();

  void _next() {
    String username = _usernameController.text.trim();

    if (username.isEmpty) return;

    Navigator.push(
      context,
      createSlideRoute(SecurityQuestionsPage(username: username)), // ✅ slide
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,

      // 🔹 Button pinned at bottom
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
          onPressed: _next,
          child: const Text(
            "Next",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // ✅ Custom top bar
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
                  Center(
                    child: const Text(
                      "Account Recovery",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 110, 7, 7),
                      ),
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
                    TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText: "Enter your username",
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Colors.grey,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(32),
                          borderSide: BorderSide.none,
                        ),
                      ),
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
