// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:pamana_quezon/auth/login_page.dart';
import 'package:pamana_quezon/database/helpers/db_helper.dart';
import 'package:pamana_quezon/pages/exit_confirmation.dart';
import 'package:pamana_quezon/pages/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database and gallery data
  await DBHelper.database;
  await DBHelper.initializeGalleryData();
  runApp(const MuseumApp());
}

class MuseumApp extends StatelessWidget {
  const MuseumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Montserrat',
        primaryColor: const Color.fromARGB(255, 110, 7, 7),
      ),
      home: const SplashScreen(),
      builder: EasyLoading.init(),
    );
  }
}

class GlobalAppWrapper extends StatelessWidget {
  const GlobalAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ExitConfirmationWrapper(child: LoginPage());
  }
}
