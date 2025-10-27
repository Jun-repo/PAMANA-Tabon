import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pamana_quezon/database/helpers/db_helper.dart';

class MonitoringPage extends StatefulWidget {
  final String title;
  final List<String> items;
  final bool isGallery;
  final Function(String, bool)? onCompletionStatusChanged;

  const MonitoringPage({
    super.key,
    required this.title,
    required this.items,
    this.isGallery = true,
    this.onCompletionStatusChanged,
  });

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final Set<int> completedItems = {};
  final Map<int, Map<String, String>> itemInputs = {};
  final Map<int, bool> _needsUpdate = {};
  String currentDate = DateTime.now().toIso8601String().split('T')[0];
  bool _isWithinTimeWindow = true;
  String _timeRemaining = '';
  bool _isFullyCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkTimeWindow();
    _loadExistingData();
  }

  void _checkTimeWindow() {
    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);

    const startTime = TimeOfDay(hour: 6, minute: 0);
    const endTime = TimeOfDay(hour: 22, minute: 0);

    _isWithinTimeWindow = _isTimeInRange(currentTime, startTime, endTime);

    if (!_isWithinTimeWindow) {
      final tomorrow = now.add(const Duration(days: 1));
      final nextStart = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        6,
        0,
      );
      final durationUntilNext = nextStart.difference(now);

      final hours = durationUntilNext.inHours;
      final minutes = durationUntilNext.inMinutes.remainder(60);

      setState(() {
        _timeRemaining = '${hours}h ${minutes}m';
      });
    }
  }

  bool _isTimeInRange(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final currentInMinutes = current.hour * 60 + current.minute;
    final startInMinutes = start.hour * 60 + start.minute;
    final endInMinutes = end.hour * 60 + end.minute;

    return currentInMinutes >= startInMinutes &&
        currentInMinutes <= endInMinutes;
  }

  Future<void> _loadExistingData() async {
    try {
      final category = await DBHelper.getGalleryCategoryByName(widget.title);
      if (category == null) return;

      final categoryId = category['id'] as int;
      final existingData = await DBHelper.getDailyDataByCategoryAndDate(
        categoryId,
        currentDate,
      );

      if (existingData.isNotEmpty) {
        setState(() {
          completedItems.clear();
          itemInputs.clear();
          _needsUpdate.clear();

          for (int i = 0; i < widget.items.length; i++) {
            final sectionName = widget.items[i];

            final sectionData = existingData.firstWhere(
              (data) => data['section_name'] == sectionName,
              orElse: () => {},
            );

            if (sectionData.isNotEmpty) {
              completedItems.add(i);
              _needsUpdate[i] =
                  false; // Already saved, no update needed initially

              itemInputs[i] = {
                'status': sectionData['status'] ?? '',
                'number': sectionData['number_value'] ?? '',
                'remarks': sectionData['remarks'] ?? '',
                'rh': sectionData['rh_value'] ?? '',
                'temperature': sectionData['temperature_value'] ?? '',
                'working': sectionData['working_value'] ?? '',
                'notWorking': sectionData['not_working_value'] ?? '',
                'missing': sectionData['missing_value'] ?? '',
              };
            }
          }

          // Check if all items are completed
          _isFullyCompleted = completedItems.length == widget.items.length;
        });
      } else {
        setState(() {
          completedItems.clear();
          itemInputs.clear();
          _needsUpdate.clear();
          _isFullyCompleted = false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading existing data: $e');
      }
    }
  }

  Future<void> _saveToDatabase() async {
    try {
      final category = await DBHelper.getGalleryCategoryByName(widget.title);
      if (category == null) return;

      final categoryId = category['id'] as int;

      for (int i = 0; i < widget.items.length; i++) {
        final sectionName = widget.items[i];
        final inputData = itemInputs[i];

        if (inputData != null) {
          final sectionId = await DBHelper.getOrCreateGallerySection(
            categoryId,
            sectionName,
          );

          final monitoringData = {
            'category_id': categoryId,
            'section_id': sectionId,
            'date': currentDate,
            'status': inputData['status'] ?? '',
            'number_value': inputData['number'] ?? '',
            'remarks': inputData['remarks'] ?? '',
            'rh_value': inputData['rh'] ?? '',
            'temperature_value': inputData['temperature'] ?? '',
            'working_value': inputData['working'] ?? '',
            'not_working_value': inputData['notWorking'] ?? '',
            'missing_value': inputData['missing'] ?? '',
          };

          await DBHelper.saveDailyMonitoringData(monitoringData);
        }
      }

      // Reset all update flags after saving
      for (int i = 0; i < widget.items.length; i++) {
        if (_needsUpdate.containsKey(i)) {
          _needsUpdate[i] = false;
        }
      }

      // Mark as fully completed
      setState(() {
        _isFullyCompleted = true;
      });

      // Notify parent about completion status
      if (widget.onCompletionStatusChanged != null) {
        widget.onCompletionStatusChanged!(widget.title, true);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data saved successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Error"),
            content: Text("Failed to save data: $e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    }
  }

  void _updateCompletionStatus() {
    final allCompleted = completedItems.length == widget.items.length;

    if (_isFullyCompleted != allCompleted) {
      setState(() {
        _isFullyCompleted = allCompleted;
      });

      // Notify parent about completion status change
      if (widget.onCompletionStatusChanged != null) {
        widget.onCompletionStatusChanged!(widget.title, allCompleted);
      }
    }
  }

  Widget _buildBottomButtons() {
    if (!_isWithinTimeWindow) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: Colors.grey[200],
        child: const Row(
          children: [
            Icon(Icons.schedule, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "Monitoring available from 6:00 AM to 10:00 PM",
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final allCompleted = completedItems.length == widget.items.length;
    final hasUpdates = _needsUpdate.values.any(
      (needsUpdate) => needsUpdate == true,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: allCompleted ? _saveToDatabase : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: allCompleted
                    ? (_isFullyCompleted && !hasUpdates
                          ? Colors.green
                          : const Color.fromARGB(255, 110, 7, 7))
                    : Colors.grey,
              ),
              child: Text(
                _isFullyCompleted && !hasUpdates ? "Completed" : "Complete",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: _showReviewDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 110, 7, 7),
              ),
              child: const Text(
                "Review",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeWindowIndicator() {
    if (_isWithinTimeWindow) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: Colors.green[50]),
        child: const Row(
          children: [
            Text(
              "Monitoring Time: 6:00 AM - 10:00 PM (Active)",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule, color: Colors.orange, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Monitoring Time: 6:00 AM - 10:00 PM (Closed)",
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    "Available in: $_timeRemaining",
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: widget.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No monitoring records available.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildTimeWindowIndicator(),
                Expanded(
                  child: _isWithinTimeWindow
                      ? ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: widget.items.length,
                          itemBuilder: (context, index) {
                            final data = itemInputs[index];
                            final isNotOk = data?['status'] == 'NOT OK';
                            final isCompleted = completedItems.contains(index);

                            return Card(
                              color: isNotOk
                                  ? Colors.red[50]
                                  : isCompleted
                                  ? Colors.grey[50]
                                  : Colors.white,
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: isCompleted
                                      ? (isNotOk ? Colors.red : Colors.white)
                                      : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              child: ListTile(
                                title: Text(
                                  widget.items[index],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? (isNotOk
                                              ? Colors.red[800]
                                              : Colors.black)
                                        : Colors.black87,
                                  ),
                                ),
                                trailing: isCompleted
                                    ? Icon(
                                        isNotOk
                                            ? Icons.cancel_rounded
                                            : Icons.check_circle,
                                        color: isNotOk
                                            ? Colors.red
                                            : Colors.green,
                                        size: 24,
                                      )
                                    : null,
                                onTap: () => _showActionSheet(
                                  context,
                                  widget.items[index],
                                  index,
                                ),
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 64,
                                color: Colors.orange,
                              ),
                              SizedBox(height: 16),
                              Text(
                                "Monitoring Closed",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Available from 6:00 AM to 10:00 PM",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                _buildBottomButtons(),
              ],
            ),
    );
  }

  void _showReviewDialog() {
    if (!_isWithinTimeWindow) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Current Progress Review",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 110, 7, 7),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Completed: ${completedItems.length}/${widget.items.length}",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),

              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: widget.items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final title = entry.value;
                      final data = itemInputs[i];
                      final isCompleted = completedItems.contains(i);

                      if (!isCompleted) {
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.radio_button_unchecked,
                              color: Colors.grey,
                            ),
                            title: Text(
                              title,
                              style: const TextStyle(color: Colors.grey),
                            ),
                            subtitle: const Text("Not started"),
                          ),
                        );
                      }

                      if (widget.title == "REPOSITORY DATA LOGGER") {
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.water_drop,
                                      size: 18,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 6),
                                    Text("RH: ${data?['rh'] ?? '-'}%"),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.thermostat,
                                      size: 18,
                                      color: Colors.redAccent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "Temperature: ${data?['temperature'] ?? '-'}°C",
                                    ),
                                  ],
                                ),
                                if ((data?['remarks'] ?? '').isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      "Remarks: ${data?['remarks']}",
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (widget.title == "REPOSITORY MONITORING CHECKLIST") {
                        final status = data?['status'];
                        final remarks = data?['remarks'] ?? '';
                        final bool noSelection =
                            status == null || status.isEmpty;

                        Color? bgColor;
                        IconData? icon;
                        Color? iconColor;

                        if (noSelection) {
                          bgColor = Colors.white;
                          icon = null;
                        } else if (status == 'OK') {
                          bgColor = Colors.green[50];
                          icon = Icons.check_circle;
                          iconColor = Colors.green;
                        } else {
                          bgColor = Colors.red[50];
                          icon = Icons.cancel_rounded;
                          iconColor = Colors.red;
                        }

                        return Card(
                          color: bgColor,
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: icon != null
                                ? Icon(icon, color: iconColor)
                                : const Icon(
                                    Icons.help_outline,
                                    color: Colors.grey,
                                  ),
                            title: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!noSelection) Text("Status: $status"),
                                if (remarks.isNotEmpty)
                                  Text("Remarks: $remarks"),
                                if (noSelection)
                                  const Text(
                                    "No status selected.",
                                    style: TextStyle(color: Colors.black54),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }

                      final isNotOk = data?['status'] == 'NOT OK';
                      final remarks = data?['remarks'] ?? 'N/A';
                      return Card(
                        color: isNotOk ? Colors.red[50] : Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          leading: Icon(
                            isNotOk ? Icons.cancel_rounded : Icons.check_circle,
                            color: isNotOk ? Colors.red : Colors.green,
                          ),
                          title: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (data?['status'] != null)
                                Text("Status: ${data!['status']}"),
                              if (remarks.isNotEmpty) Text("Remarks: $remarks"),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Close",
                    style: TextStyle(
                      color: Color.fromARGB(255, 110, 7, 7),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActionSheet(BuildContext context, String itemTitle, int index) {
    if (!_isWithinTimeWindow) return;

    bool isEquipmentSection = widget.title == "EQUIPMENT UNITS AND FIXTURES";
    bool isRepositoryChecklist =
        widget.title == "REPOSITORY MONITORING CHECKLIST";
    bool isRepositoryDataLogger = widget.title == "REPOSITORY DATA LOGGER";

    final TextEditingController remarksController = TextEditingController(
      text: itemInputs[index]?['remarks'] ?? "",
    );
    final TextEditingController numberController = TextEditingController(
      text: itemInputs[index]?['number'] ?? "",
    );
    final TextEditingController workingController = TextEditingController(
      text: itemInputs[index]?['working'] ?? "",
    );
    final TextEditingController notWorkingController = TextEditingController(
      text: itemInputs[index]?['notWorking'] ?? "",
    );
    final TextEditingController missingController = TextEditingController(
      text: itemInputs[index]?['missing'] ?? "",
    );

    String selectedStatus = itemInputs[index]?['status'] ?? 'OK';

    // Check if this item already has data (for dynamic button text)
    final bool hasExistingData = completedItems.contains(index);
    final String bottomSheetButtonText = hasExistingData ? "Update" : "Save";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      itemTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (isRepositoryChecklist) ...[
                      const Text("Select Status:"),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text("OK"),
                              value: 'OK',
                              groupValue: selectedStatus,
                              onChanged: (val) =>
                                  setModalState(() => selectedStatus = val!),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text("NOT OK"),
                              value: 'NOT OK',
                              groupValue: selectedStatus,
                              onChanged: (val) =>
                                  setModalState(() => selectedStatus = val!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (selectedStatus == 'NOT OK')
                        TextField(
                          controller: remarksController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: "Remarks (Required)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                    ] else if (isRepositoryDataLogger) ...[
                      TextField(
                        controller: numberController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Relative Humidity (RH%)",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: workingController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Temperature (°C)",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: remarksController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Remarks (optional)",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ] else if (isEquipmentSection) ...[
                      TextField(
                        controller: workingController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Working",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: notWorkingController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Not Working",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: missingController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Missing",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: remarksController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Remarks",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Action taken (Kindly indicate number + remarks)',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: numberController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Input Number",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: remarksController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: "Input Remarks",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (isRepositoryChecklist &&
                              selectedStatus == 'NOT OK' &&
                              remarksController.text.trim().isEmpty) {
                            showDialog(
                              context: context,
                              builder: (_) => Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        color: Colors.orange,
                                        size: 48,
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        "Remarks Required",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        "Please provide a remark for items marked as NOT OK.",
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color.fromARGB(
                                            255,
                                            110,
                                            7,
                                            7,
                                          ),
                                        ),
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text(
                                          "OK",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                            return;
                          }

                          setState(() {
                            if (isRepositoryChecklist) {
                              itemInputs[index] = {
                                "status": selectedStatus,
                                "remarks": selectedStatus == 'NOT OK'
                                    ? remarksController.text.trim()
                                    : '',
                              };
                            } else if (isRepositoryDataLogger) {
                              itemInputs[index] = {
                                "rh": numberController.text.trim(),
                                "temperature": workingController.text.trim(),
                                "remarks": remarksController.text.trim(),
                              };
                            } else if (isEquipmentSection) {
                              itemInputs[index] = {
                                "working": workingController.text.trim(),
                                "notWorking": notWorkingController.text.trim(),
                                "missing": missingController.text.trim(),
                                "remarks": remarksController.text.trim(),
                              };
                            } else {
                              itemInputs[index] = {
                                "number": numberController.text.trim(),
                                "remarks": remarksController.text.trim(),
                              };
                            }
                            completedItems.add(index);
                            _needsUpdate[index] =
                                true; // Mark as needing update

                            // Update completion status
                            _updateCompletionStatus();
                          });

                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 110, 7, 7),
                        ),
                        child: Text(
                          bottomSheetButtonText,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
