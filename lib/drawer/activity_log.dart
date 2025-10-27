import 'package:flutter/material.dart';

class ActivityLogPage extends StatelessWidget {
  const ActivityLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const SizedBox(
        child: Text("Activity Log", style: TextStyle(color: Colors.black)),
      ),
    );
  }
}
