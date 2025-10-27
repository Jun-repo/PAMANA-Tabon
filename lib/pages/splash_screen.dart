// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pamana_quezon/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  bool _isFirstTime = true;
  bool _showGetStarted = false;

  late AnimationController _logoController;
  late AnimationController _titleController;
  late AnimationController _subtitleController;
  late AnimationController _getStartedController;

  late Animation<Offset> _logoOffset;
  late Animation<Offset> _titleOffset;
  late Animation<double> _getStartedOpacity;

  @override
  void initState() {
    super.initState();
    _checkFirstTime();

    // Initialize animation controllers
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _subtitleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _getStartedController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Create animations
    _logoOffset = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));

    _titleOffset = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _titleController, curve: Curves.easeOut));

    _getStartedOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _getStartedController, curve: Curves.easeIn),
    );

    // Trigger staggered animations
    _startAnimations();
  }

  Future<void> _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    _titleController.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    _subtitleController.forward();

    // Show get started button after all animations
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _showGetStarted = true);
    _getStartedController.forward();
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirstTime = prefs.getBool('isFirstTime') ?? true;

    setState(() => _isFirstTime = isFirstTime);

    if (!isFirstTime) {
      Timer(const Duration(seconds: 3), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const GlobalAppWrapper()),
        );
      });
    }
  }

  void _showTermsAndConditions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TermsAndConditionsPage()),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _titleController.dispose();
    _subtitleController.dispose();
    _getStartedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 110, 7, 7),
      body: _isFirstTime ? _buildFirstTimeSplash() : _buildRegularSplash(),
    );
  }

  Widget _buildFirstTimeSplash() {
    return Stack(
      children: [
        // Background gradient
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromARGB(255, 110, 7, 7),
                Color.fromARGB(255, 70, 5, 5),
              ],
            ),
          ),
        ),

        // Center content (logo + title + subtitle)
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated logo
                SlideTransition(
                  position: _logoOffset,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 200,
                      width: 200,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Animated title
                SlideTransition(
                  position: _titleOffset,
                  child: Column(
                    children: const [
                      Text(
                        "Welcome to",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4),
                      Text(
                        "PAMANA-Tabon",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),

        // Get Started Button (fixed at bottom with animation)
        if (_showGetStarted)
          Positioned(
            bottom: 80,
            left: 40,
            right: 40,
            child: AnimatedBuilder(
              animation: _getStartedController,
              builder: (context, child) {
                return Opacity(
                  opacity: _getStartedOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - _getStartedOpacity.value)),
                    child: child,
                  ),
                );
              },
              child: ElevatedButton(
                onPressed: _showTermsAndConditions,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color.fromARGB(255, 110, 7, 7),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                  shadowColor: Colors.black.withOpacity(0.3),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Get Started",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),

        // Footer
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Column(
            children: [
              const Text(
                "The Goal Gridlockers",
                style: TextStyle(fontSize: 12, color: Colors.white60),
              ),
              const SizedBox(height: 5),
              Text(
                "Version 1.0.0",
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegularSplash() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "PAMANA-Tabon",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Image.asset('assets/icons/logo.jpg', height: 94, width: 94),
          const SizedBox(height: 20),
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Terms and Conditions Page
class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  bool _agreeToTerms = false;
  final ScrollController _scrollController = ScrollController();

  void _continueToLogin() async {
    // Mark as not first time
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstTime', false);

    // Navigate to login
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const GlobalAppWrapper()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
        title: const Text(
          "Terms and Conditions",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Terms Content
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTermSection(
                    "1. Introduction",
                    "This Terms and Conditions Agreement (\"Agreement\") outlines the terms under which the Developer grants the National Museum – Quezon, Palawan (Tabon) (\"Client\") the right to use the PAMANA-Tabon Application, a Gallery and Repository Monitoring Checklist System.\n\nBy accepting and using this application, the Client acknowledges that they have read, understood, and agreed to comply with all the terms stated herein.",
                  ),

                  _buildTermSection(
                    "2. Ownership and Intellectual Property",
                    "The PAMANA-Tabon system, including but not limited to its source code, database structure, design, interface, and all related digital components, is the intellectual property of the Developer.\n\nThe Client is granted a free license to use the PAMANA-Tabon application for official and internal purposes of the National Museum – Quezon, Palawan.\n\nHowever, ownership of the application, source codes, and development assets remains solely with the Developer.\n\nThe Client is not authorized to alter, reproduce, modify, distribute, or reverse-engineer any part of the system.\n\nNo other developers, IT staff, or third parties are allowed to modify or enhance the application without the Developer's prior written consent.",
                  ),

                  _buildTermSection(
                    "3. Usage Rights",
                    "The PAMANA-Tabon application is provided free of charge for use by the IT Technician and Supervising Head of the National Museum – Quezon, Palawan, for the purpose of:\n\n• Monitoring and documenting gallery and repository checklists;\n\n• Maintaining records and reports related to exhibit and collection care; and\n\n• Supporting museum operations in line with institutional standards.\n\nThis free use license is non-transferable, non-exclusive, and limited to the specific office of the National Museum in Quezon, Palawan.",
                  ),

                  _buildTermSection(
                    "4. Developer's Rights and Restrictions",
                    "The Developer retains the right to:\n\n• Manage and oversee any system updates or technical adjustments;\n\n• Control access to the source code and backend configurations;\n\n• Protect the system from unauthorized duplication or modification; and\n\n• Withdraw or suspend usage rights in cases of misuse or breach of this Agreement.\n\nAny form of modification, enhancement, or system editing performed by other developers or unauthorized personnel without permission from the Developer is strictly prohibited and considered a violation of intellectual property rights.",
                  ),

                  _buildTermSection(
                    "5. Maintenance and Technical Support",
                    "While the PAMANA-Tabon application itself is free to use, the maintenance, updates, troubleshooting, and technical support services provided by the Developer are not free of charge.\n\nAny request for maintenance, system improvement, data restoration, or technical service shall be covered under a separate service agreement or maintenance contract between the Developer and the Client.\n\nCharges for such services shall be mutually agreed upon and billed accordingly.\n\nThe Developer is not obliged to perform maintenance or updates unless officially requested and contracted by the Client.",
                  ),

                  _buildTermSection(
                    "6. Data Ownership and Confidentiality",
                    "All data entered and stored in the PAMANA-Tabon system belongs exclusively to the National Museum – Quezon, Palawan.\n\nHowever, the system structure, database design, and operational framework remain the property of the Developer.\n\nThe Developer shall treat all museum data as confidential and will not use or disclose any information without the Client's written consent.",
                  ),

                  _buildTermSection(
                    "7. Limitations of Liability",
                    "The Developer shall not be held liable for:\n\n• Data loss, corruption, or errors caused by improper use of the system;\n\n• System failures or issues resulting from unauthorized modification or use;\n\n• Delays in technical assistance not covered by a maintenance agreement; or\n\n• Damages arising from the misuse or mismanagement of the application by the Client.\n\nUse of the system signifies that the Client accepts all associated responsibilities and limitations.",
                  ),

                  _buildTermSection(
                    "8. Amendments",
                    "The Developer reserves the right to amend or update these Terms and Conditions at any time, with notice provided to the Client. Continued use of the application after notification constitutes acceptance of any changes made.",
                  ),

                  _buildTermSection(
                    "9. Governing Law",
                    "This Agreement shall be governed by and construed in accordance with the laws of the Republic of the Philippines, under the jurisdiction of Quezon, Palawan.",
                  ),

                  _buildTermSection(
                    "10. Acknowledgment",
                    "By using the PAMANA-Tabon system, the National Museum – Quezon, Palawan acknowledges and agrees that:\n\n• The application is provided free for institutional use;\n\n• The source codes and all technical assets remain under the ownership of the Developer;\n\n• Only the Developer is authorized to modify or maintain the system; and\n\n• Any maintenance or support services provided by the Developer are subject to service fees.",
                  ),

                  // Developer Information
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(top: 20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 250, 250, 250),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Developer Information",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 110, 7, 7),
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildDeveloperInfo(
                          "Developed by:",
                          "[Borris, Oliver, Detomas, Ellen May, Dictor, Reymond Jey, Jalbuena, Christian, Niez, Diane Jean, Perido, Anna Grace, Vergara, Mark Justine]",
                        ),
                        _buildDeveloperInfo(
                          "Contact Person:",
                          "Diane Jean, Niez",
                        ),
                        _buildDeveloperInfo("Email:", "dianeniez.o4@gmail.com"),
                        _buildDeveloperInfo("Phone:", "09516723213"),
                        _buildDeveloperInfo(
                          "Address:",
                          "Alfonso XIII, Quezon, Palawan",
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Effective Date: January 01, 2026",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Bottom Section with Checkbox and Button
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Agreement Checkbox
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _agreeToTerms,
                        onChanged: (value) {
                          setState(() => _agreeToTerms = value ?? false);
                        },
                        activeColor: const Color.fromARGB(255, 110, 7, 7),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _agreeToTerms = !_agreeToTerms);
                          },
                          child: const Text(
                            "I agree to the Terms and Conditions",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Continue Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _agreeToTerms ? _continueToLogin : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 110, 7, 7),
                      disabledBackgroundColor: Colors.grey[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: const Text(
                      "Continue",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermSection(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 110, 7, 7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
