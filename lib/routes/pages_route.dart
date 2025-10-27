// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pamana_quezon/navigations/share_page.dart';
import 'package:pamana_quezon/pages/exit_confirmation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:pamana_quezon/drawer/activity_log.dart';
import 'package:pamana_quezon/drawer/system_management.dart';
import 'package:pamana_quezon/drawer/user_management.dart';
import 'package:pamana_quezon/navigations/file_page.dart';
import 'package:pamana_quezon/navigations/home_page.dart';
import 'package:sqflite/sqflite.dart';

class PagesRoute extends StatefulWidget {
  final String username;
  final String email;

  const PagesRoute({super.key, required this.username, required this.email});

  @override
  PagesRouteState createState() => PagesRouteState();
}

class PagesRouteState extends State<PagesRoute> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [HomePage(), FilePage(), SharePage()];

  void _onSelectDrawerItem(int index) {
    Navigator.pop(context); // close drawer

    Widget page;
    switch (index) {
      case 0:
        page = const ActivityLogPage();
        break;
      case 1:
        page = const UserManagementPage();
        break;
      case 2:
        page = const SystemManagementPage();
        break;
      case 3:
        _exportDatabase();
        return; // Don't navigate for export
      default:
        return;
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          final tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          final offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  Future<void> _exportDatabase() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Exporting database...'),
            ],
          ),
        ),
      );

      // Get database path
      final databasesPath = await getDatabasesPath();
      final dbFile = File('$databasesPath/pamana.db');

      if (!await dbFile.exists()) {
        Navigator.pop(context);
        _showSnackBar('Database file not found');
        return;
      }

      // Use app's documents directory (always accessible)
      final appDocDir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${appDocDir.path}/DatabaseExports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final exportFile = File('${exportDir.path}/pamana_backup_$timestamp.db');

      // Read and write the file
      final bytes = await dbFile.readAsBytes();
      await exportFile.writeAsBytes(bytes);

      Navigator.pop(context);

      // Show success with share option
      await _showExportSuccessDialog(exportFile.path);
    } catch (e) {
      Navigator.pop(context);
      _showSnackBar('Export failed: $e');
      if (kDebugMode) {
        print('Export error: $e');
      }
    }
  }

  Future<void> _showExportSuccessDialog(String filePath) async {
    final fileName = filePath.split('/').last;
    final file = File(filePath);
    final fileSize = await _getFileSize(filePath);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Export Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('File: $fileName'),
            Text('Size: $fileSize'),
            const SizedBox(height: 16),
            const Text(
              'Database has been exported to app storage. You can share it or move it to your preferred location.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _shareFile(file);
            },
            child: const Text('Share File'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareFile(File file) async {
    try {
      final xFile = XFile(file.path);
      await Share.shareXFiles(
        [xFile],
        text:
            'PAMANA-Tabon Database Backup - ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
        subject: 'PAMANA-Tabon Database Export',
      );
    } catch (e) {
      _showSnackBar('Sharing failed: $e');
      if (kDebugMode) {
        print('Share error: $e');
      }
    }
  }

  Future<String> _getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      final stat = await file.stat();
      final sizeInBytes = stat.size;

      if (sizeInBytes < 1024) {
        return '${sizeInBytes}B';
      } else if (sizeInBytes < 1024 * 1024) {
        return '${(sizeInBytes / 1024).toStringAsFixed(2)}KB';
      } else {
        return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)}MB';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.toLowerCase().contains('fail')
            ? Colors.red
            : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExitConfirmationWrapper(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 110, 7, 7),
          iconTheme: const IconThemeData(color: Colors.white),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                radius: 22,
                child: CircleAvatar(
                  backgroundImage: const AssetImage('assets/icons/logo.jpg'),
                  radius: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                "PAMANA-Tabon",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        drawer: Drawer(
          backgroundColor: Colors.white,
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(widget.username),
                accountEmail: Text(widget.email),
                currentAccountPicture: const CircleAvatar(
                  backgroundImage: AssetImage('assets/icons/logo.jpg'),
                ),
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 110, 7, 7),
                ),
              ),
              // Existing menu items
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text("Activity Log"),
                onTap: () => _onSelectDrawerItem(0),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text("User Management"),
                onTap: () => _onSelectDrawerItem(1),
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text("System Administration"),
                onTap: () => _onSelectDrawerItem(2),
              ),

              const Divider(),

              // Export DB Button
              ListTile(
                leading: const Icon(Icons.backup, color: Colors.blue),
                title: const Text(
                  "Export Database",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () => _onSelectDrawerItem(3),
              ),

              const Spacer(),

              // App info and version
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'PAMANA-Tabon v1.0',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Database Export & Share Feature',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: IndexedStack(index: _selectedIndex, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          selectedItemColor: const Color.fromARGB(255, 110, 7, 7),
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_copy_outlined),
              label: "Files",
            ),
            BottomNavigationBarItem(icon: Icon(Icons.share), label: "Share"),
          ],
        ),
      ),
    );
  }
}
