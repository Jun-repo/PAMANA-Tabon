import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pamana_quezon/database/helpers/db_helper.dart';
import 'package:table_calendar/table_calendar.dart';

class FilePage extends StatefulWidget {
  const FilePage({super.key});

  @override
  State<FilePage> createState() => _FilePageState();
}

class _FilePageState extends State<FilePage> {
  DateTime selectedDate = DateTime.now();
  DateTime focusedDate = DateTime.now();
  bool showMonthCalendar = false;
  bool showMonthPicker = false;
  bool showYearPicker = false;
  List<Map<String, dynamic>> monitoringData = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMonitoringData();
  }

  Future<void> _loadMonitoringData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final dateString = DateFormat('yyyy-MM-dd').format(selectedDate);
      final data = await DBHelper.getDailyDataByDate(dateString);

      // Group data by category
      final Map<String, List<Map<String, dynamic>>> groupedData = {};

      for (var record in data) {
        final categoryName =
            record['category_name'] as String? ?? 'Unknown Category';
        if (!groupedData.containsKey(categoryName)) {
          groupedData[categoryName] = [];
        }
        groupedData[categoryName]!.add(record);
      }

      // Convert to list for display
      setState(() {
        monitoringData = groupedData.entries.map((entry) {
          return {
            'category': entry.key,
            'sections': entry.value,
            'isExpanded': false,
          };
        }).toList();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error loading monitoring data: $e');
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      selectedDate = date;
      focusedDate = date;
    });
    _loadMonitoringData();
  }

  void _toggleCategoryExpansion(int index) {
    setState(() {
      monitoringData[index]['isExpanded'] =
          !monitoringData[index]['isExpanded'];
    });
  }

  String _getStatusIcon(Map<String, dynamic> sectionData) {
    final status = sectionData['status'] as String? ?? '';
    final numberValue = sectionData['number_value'] as String? ?? '';
    final remarks = sectionData['remarks'] as String? ?? '';

    if (status == 'NOT OK') return '❌';
    if (status == 'OK') return '✅';
    if ((numberValue.isNotEmpty &&
            int.tryParse(numberValue) != null &&
            int.parse(numberValue) > 0) ||
        remarks.isNotEmpty) {
      return '✅';
    }

    return '⏳'; // Pending
  }

  String _getSectionSummary(Map<String, dynamic> sectionData) {
    final status = sectionData['status'] as String? ?? '';
    final numberValue = sectionData['number_value'] as String? ?? '';
    final remarks = sectionData['remarks'] as String? ?? '';
    final rhValue = sectionData['rh_value'] as String? ?? '';
    final temperatureValue = sectionData['temperature_value'] as String? ?? '';
    final workingValue = sectionData['working_value'] as String? ?? '';
    final notWorkingValue = sectionData['not_working_value'] as String? ?? '';
    final missingValue = sectionData['missing_value'] as String? ?? '';

    // Repository Data Logger
    if (rhValue.isNotEmpty || temperatureValue.isNotEmpty) {
      return 'RH: ${rhValue.isNotEmpty ? rhValue : '-'}% | Temp: ${temperatureValue.isNotEmpty ? temperatureValue : '-'}°C';
    }

    // Equipment Units
    if (workingValue.isNotEmpty ||
        notWorkingValue.isNotEmpty ||
        missingValue.isNotEmpty) {
      return 'Working: ${workingValue.isNotEmpty ? workingValue : '0'} | Not Working: ${notWorkingValue.isNotEmpty ? notWorkingValue : '0'} | Missing: ${missingValue.isNotEmpty ? missingValue : '0'}';
    }

    // Status-based sections
    if (status.isNotEmpty) {
      return 'Status: $status${remarks.isNotEmpty ? ' - $remarks' : ''}';
    }

    // Number-based sections
    if (numberValue.isNotEmpty && int.tryParse(numberValue) != null) {
      final number = int.parse(numberValue);
      if (number > 0) {
        return 'Completed: $number${remarks.isNotEmpty ? ' - $remarks' : ''}';
      }
    }

    return remarks.isNotEmpty ? remarks : 'No data entered';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.grey.shade300,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE').format(selectedDate), // Monday
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              DateFormat('d. MMMM yyyy').format(selectedDate),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.calendar_month,
              color: Color.fromARGB(255, 110, 7, 7),
            ),
            onPressed: () {
              setState(() {
                showMonthCalendar = !showMonthCalendar;
                showMonthPicker = false;
                showYearPicker = false;
              });
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.grey.shade300,
        child: Column(
          children: [
            // Calendar Section
            if (showMonthCalendar) _buildCalendarSection(),
            if (!showMonthCalendar) _buildWeekStrip(),

            // Data Display Section
            Expanded(child: _buildDataDisplay()),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarSection() {
    if (showMonthPicker) {
      return _buildMonthPicker();
    } else if (showYearPicker) {
      return _buildYearPicker();
    } else {
      return _buildMonthCalendar();
    }
  }

  Widget _buildWeekStrip() {
    return SizedBox(
      height: 80,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final date = selectedDate.add(Duration(days: index - 3));
          final isSelected = isSameDay(date, selectedDate);

          return GestureDetector(
            onTap: () => _onDateChanged(date),
            child: Container(
              width: 50,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color.fromARGB(255, 110, 7, 7)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date).toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMonthCalendar() {
    return Column(
      children: [
        // Custom header with Month (left) and Year (right)
        Container(
          padding: const EdgeInsets.all(6),
          color: const Color.fromARGB(255, 110, 7, 7),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => setState(() => showMonthPicker = true),
                  child: Text(
                    DateFormat.MMMM().format(focusedDate),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => showYearPicker = true),
                  child: Text(
                    DateFormat.y().format(focusedDate),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        TableCalendar(
          firstDay: DateTime.utc(2010, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: focusedDate,
          calendarFormat: CalendarFormat.month,
          startingDayOfWeek: StartingDayOfWeek.sunday,
          selectedDayPredicate: (day) => isSameDay(selectedDate, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              selectedDate = selectedDay;
              focusedDate = focusedDay;
              showMonthCalendar = false;
            });
            _loadMonitoringData();
          },
          headerVisible: false,
          daysOfWeekStyle: const DaysOfWeekStyle(
            weekdayStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            weekendStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          calendarStyle: const CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Color.fromARGB(255, 110, 7, 7),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthPicker() {
    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 2.5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 12,
        itemBuilder: (context, index) {
          final month = DateFormat.MMMM().format(DateTime(0, index + 1));
          final isCurrentMonth = focusedDate.month == index + 1;

          return GestureDetector(
            onTap: () {
              setState(() {
                focusedDate = DateTime(focusedDate.year, index + 1, 1);
                showMonthPicker = false;
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: isCurrentMonth
                    ? const Color.fromARGB(255, 110, 7, 7)
                    : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                month,
                style: TextStyle(
                  color: isCurrentMonth ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildYearPicker() {
    return Expanded(
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 1.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 21,
        itemBuilder: (context, index) {
          final year = 2010 + index;
          final isCurrentYear = focusedDate.year == year;

          return GestureDetector(
            onTap: () {
              setState(() {
                focusedDate = DateTime(year, focusedDate.month, 1);
                showYearPicker = false;
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: isCurrentYear
                    ? const Color.fromARGB(255, 110, 7, 7)
                    : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                year.toString(),
                style: TextStyle(
                  color: isCurrentYear ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDataDisplay() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (monitoringData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No monitoring data found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              'Select another date or check back later',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: monitoringData.length,
      itemBuilder: (context, index) {
        final category = monitoringData[index];
        final categoryName = category['category'] as String;
        final sections = category['sections'] as List<Map<String, dynamic>>;
        final isExpanded = category['isExpanded'] as bool;

        // Calculate completion status
        final totalSections = sections.length;
        final completedSections = sections.where((section) {
          final status = _getStatusIcon(section);
          return status == '✅' || status == '❌';
        }).length;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: const Color.fromARGB(255, 110, 7, 7),
              child: Text(
                completedSections.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              categoryName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              '$completedSections/$totalSections sections completed',
            ),
            trailing: Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: const Color.fromARGB(255, 110, 7, 7),
            ),
            onExpansionChanged: (expanded) => _toggleCategoryExpansion(index),
            children: [
              if (isExpanded)
                ...sections.map((section) {
                  final sectionName =
                      section['section_name'] as String? ?? 'Unknown Section';
                  final summary = _getSectionSummary(section);

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getStatusIcon(section),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sectionName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                summary,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                  // ignore: unnecessary_to_list_in_spreads
                }).toList(),
            ],
          ),
        );
      },
    );
  }
}
