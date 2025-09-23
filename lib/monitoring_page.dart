import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MonitoringPage extends StatefulWidget {
  final String title;
  final List<String> items;

  const MonitoringPage({super.key, required this.title, required this.items});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  // Track completed items
  final Set<int> completedItems = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: widget.items.isEmpty
          ? const Center(child: Text("No monitoring records available."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(widget.items[index]),
                    trailing: completedItems.contains(index)
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () {
                      _showActionSheet(context, widget.items[index], index);
                    },
                  ),
                );
              },
            ),
    );
  }

  void _showActionSheet(BuildContext context, String itemTitle, int index) {
    final TextEditingController numberController = TextEditingController();
    final TextEditingController remarksController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Action taken (Kindly indicate the number of exhibition collaterals on the corresponding action and day of monitoring/maintenance.)',
              ),
              const SizedBox(height: 8),

              // Action Taken (number input)
              TextFormField(
                controller: numberController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: "Put Number",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Remarks (text input)
              TextFormField(
                controller: remarksController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Remarks",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    String number = numberController.text.trim();
                    String remarks = remarksController.text.trim();

                    if (number.isEmpty || remarks.isEmpty) {
                      // Show warning if not filled
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please enter both number and remarks.",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    debugPrint("Item: $itemTitle");
                    debugPrint("Action taken: $number");
                    debugPrint("Remarks: $remarks");

                    // Mark item as completed
                    setState(() {
                      completedItems.add(index);
                    });

                    Navigator.pop(context); // Close bottom sheet
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 110, 7, 7),
                  ),
                  child: const Text(
                    "Save",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
