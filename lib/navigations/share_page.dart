import 'package:flutter/material.dart';
import 'package:pamana_quezon/database/helpers/db_helper.dart';
import 'package:intl/intl.dart';

class SharePage extends StatefulWidget {
  const SharePage({super.key});

  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  List<Map<String, dynamic>> _monitoringData = [];

  @override
  void initState() {
    super.initState();
    _loadDataForDate(_selectedDate);
  }

  Future<void> _loadDataForDate(DateTime date) async {
    setState(() => _isLoading = true);

    try {
      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final data = await DBHelper.getDailyDataByDate(dateString);

      setState(() {
        _monitoringData = data;
      });
    } catch (e) {
      _showSnackBar('Error loading data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadDataForDate(picked);
    }
  }

  String _formatDataForExcel() {
    if (_monitoringData.isEmpty) {
      return "No data available for selected date";
    }

    final buffer = StringBuffer();

    // Header row
    buffer.writeln(
      "Date\tCategory\tSection\tStatus\tNumber Value\tRemarks\tRH %\tTemperature °C\tWorking\tNot Working\tMissing",
    );

    // Data rows
    for (final record in _monitoringData) {
      final date = record['date'] ?? '';
      final category = record['category_name'] ?? 'Unknown Category';
      final section = record['section_name'] ?? 'Unknown Section';
      final status = record['status'] ?? '';
      final numberValue = record['number_value'] ?? '';
      final remarks = record['remarks'] ?? '';
      final rhValue = record['rh_value'] ?? '';
      final temperatureValue = record['temperature_value'] ?? '';
      final workingValue = record['working_value'] ?? '';
      final notWorkingValue = record['not_working_value'] ?? '';
      final missingValue = record['missing_value'] ?? '';

      buffer.writeln(
        '$date\t$category\t$section\t$status\t$numberValue\t$remarks\t$rhValue\t$temperatureValue\t$workingValue\t$notWorkingValue\t$missingValue',
      );
    }

    return buffer.toString();
  }

  Future<void> _shareAsExcel() async {
    if (_monitoringData.isEmpty) {
      _showSnackBar('No data available to share');
      return;
    }

    final excelData = _formatDataForExcel();

    // Create a share intent with the Excel data
    // Note: In a real implementation, you would use a package like share_plus
    // to share the file. For now, we'll show a dialog with the data that can be copied.

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.share, color: Colors.green),
            SizedBox(width: 8),
            Text('Share as Excel File'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To use this data in Excel:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('1. Copy the data below'),
            const Text('2. Open Microsoft Excel'),
            const Text('3. Paste the data into a new sheet'),
            const Text('4. Use Data → Text to Columns (Tab delimited)'),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade50,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Excel Data Preview:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_monitoringData.length} records ready for Excel',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 110, 7, 7),
            ),
            onPressed: () {
              _showExcelDataDialog(excelData);
            },
            child: const Text(
              'View Data',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showExcelDataDialog(String excelData) {
    Navigator.pop(context); // Close the first dialog

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.table_chart, color: Colors.green),
            SizedBox(width: 8),
            Text('Excel Format Data'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Copy this data and paste into Excel:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: SelectableText(
                    excelData,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tip: Use "Text to Columns" feature in Excel with Tab as delimiter',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              // In a real implementation, this would copy to clipboard
              Navigator.pop(context);
              _showSnackBar(
                'Data ready for Excel - copy and paste into spreadsheet',
              );
            },
            child: const Text(
              'Copy Data',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header Card
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.share, color: Color.fromARGB(255, 110, 7, 7)),
                      SizedBox(width: 8),
                      Text(
                        'Share Monitoring Data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 110, 7, 7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Export your monitoring data as Excel format for analysis and reporting.',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Date Selector
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Selected Date:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        TextButton(
                          onPressed: () => _selectDate(context),
                          child: Row(
                            children: [
                              Text(
                                DateFormat(
                                  'MMM dd, yyyy',
                                ).format(_selectedDate),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 110, 7, 7),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.calendar_today, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Data Summary
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.assessment, color: Colors.blue, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Records Found',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        Text(
                          '${_monitoringData.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 110, 7, 7),
                          ),
                        ),
                        Text(
                          'for ${DateFormat('MMM dd, yyyy').format(_selectedDate)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _monitoringData.isEmpty ? null : _shareAsExcel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                icon: const Icon(Icons.table_chart, size: 24),
                label: const Text(
                  'Share as Excel File',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),

          // Data Preview
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _monitoringData.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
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
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _monitoringData.length,
                    itemBuilder: (context, index) {
                      final record = _monitoringData[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 1,
                        child: ListTile(
                          leading: const Icon(
                            Icons.assignment,
                            color: Colors.blue,
                          ),
                          title: Text(
                            record['category_name'] ?? 'Unknown Category',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            record['section_name'] ?? 'Unknown Section',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                          ),
                          onTap: () {
                            _showRecordDetails(record);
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

  void _showRecordDetails(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(record['category_name'] ?? 'Record Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Section:', record['section_name'] ?? ''),
              _buildDetailRow('Date:', record['date'] ?? ''),
              _buildDetailRow('Status:', record['status'] ?? 'Not specified'),
              _buildDetailRow('Number Value:', record['number_value'] ?? ''),
              _buildDetailRow('Remarks:', record['remarks'] ?? ''),
              _buildDetailRow('RH %:', record['rh_value'] ?? ''),
              _buildDetailRow(
                'Temperature °C:',
                record['temperature_value'] ?? '',
              ),
              _buildDetailRow('Working:', record['working_value'] ?? ''),
              _buildDetailRow(
                'Not Working:',
                record['not_working_value'] ?? '',
              ),
              _buildDetailRow('Missing:', record['missing_value'] ?? ''),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? 'N/A' : value)),
        ],
      ),
    );
  }
}
