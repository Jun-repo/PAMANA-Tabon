import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecentsPage extends StatefulWidget {
  const RecentsPage({super.key});

  @override
  State<RecentsPage> createState() => _RecentsPageState();
}

class _RecentsPageState extends State<RecentsPage> {
  int _selectedIndex = 0;

  final List<String> _tabs = ["Daily", "Weekly", "Monthly"];

  // Generate daily cards (Mon → Sun of current week)
  List<String> _getDailyItems() {
    DateTime now = DateTime.now();
    int currentWeekday = now.weekday; // Mon=1, Sun=7
    DateTime monday = now.subtract(Duration(days: currentWeekday - 1));

    return List.generate(7, (i) {
      DateTime day = monday.add(Duration(days: i));
      return DateFormat('EEEE, MMM dd').format(day); // Monday, Sep 22
    });
  }

  // Generate weekly cards (weeks of the current month)
  List<String> _getWeeklyItems() {
    DateTime now = DateTime.now();
    DateTime firstDay = DateTime(now.year, now.month, 1);
    DateTime lastDay = DateTime(now.year, now.month + 1, 0);

    List<String> weeks = [];
    int weekIndex = 1;
    DateTime weekStart = firstDay;

    while (weekStart.isBefore(lastDay)) {
      DateTime weekEnd = weekStart.add(const Duration(days: 6));
      if (weekEnd.isAfter(lastDay)) weekEnd = lastDay;

      String range =
          "${DateFormat('MMM dd').format(weekStart)} - ${DateFormat('MMM dd').format(weekEnd)}";
      weeks.add("Week $weekIndex ($range)");

      weekIndex++;
      weekStart = weekStart.add(const Duration(days: 7));
    }

    return weeks;
  }

  // Generate monthly cards (Jan → Dec)
  List<String> _getMonthlyItems() {
    return List.generate(12, (i) {
      DateTime month = DateTime(DateTime.now().year, i + 1, 1);
      return DateFormat('MMMM yyyy').format(month); // January 2025
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> items;
    if (_selectedIndex == 0) {
      items = _getDailyItems();
    } else if (_selectedIndex == 1) {
      items = _getWeeklyItems();
    } else {
      items = _getMonthlyItems();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Recents", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),

          // Toggle
          Center(
            child: ToggleButtons(
              isSelected: List.generate(
                _tabs.length,
                (index) => index == _selectedIndex,
              ),
              onPressed: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              borderRadius: BorderRadius.circular(12),
              selectedColor: Colors.white,
              color: Colors.black,
              fillColor: const Color.fromARGB(255, 110, 7, 7),
              constraints: const BoxConstraints(minWidth: 100, minHeight: 40),
              children: _tabs.map((t) => Text(t)).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Cards
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.insert_drive_file,
                      color: Color.fromARGB(255, 110, 7, 7),
                    ),
                    title: Text(
                      items[index],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      debugPrint("Tapped: ${items[index]}");
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
