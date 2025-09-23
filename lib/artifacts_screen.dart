import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ArtifactsScreen extends StatefulWidget {
  final String category;

  const ArtifactsScreen({super.key, required this.category});

  @override
  State<ArtifactsScreen> createState() => _ArtifactsScreenState();
}

class _ArtifactsScreenState extends State<ArtifactsScreen> {
  final Map<String, List<String>> artifactSections = {
    "Artifact A": ["Item 1", "Item 2", "Item 3"],
    "Artifact B": ["Item 1", "Item 2"],
    "Artifact C": ["Item 1", "Item 2", "Item 3", "Item 4"],
  };

  late Map<String, bool> checked;

  @override
  void initState() {
    super.initState();
    checked = {};
    for (var section in artifactSections.entries) {
      for (var item in section.value) {
        checked["${section.key}-$item"] = false;
      }
    }
  }

  // ✅ Counts
  int get goodCount => checked.values.where((val) => val == true).length;
  int get notGoodCount => checked.values.where((val) => val == false).length;

  // 🔹 Bottom sheet for remarks
  void _showRemarksBottomSheet(String artifactName, String itemName) {
    TextEditingController remarksController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Remarks for $itemName ($artifactName)",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: remarksController,
                decoration: const InputDecoration(
                  labelText: "Enter remarks",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Saved remarks for $itemName")),
                  );
                },
                child: const Text(
                  "Save",
                  style: TextStyle(color: Colors.black),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // 🔹 Receipt-style View Page
  void _openViewPage(String artifact, String itemName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ReceiptViewPage(artifactName: artifact, itemName: itemName),
      ),
    );
  }

  // 🔹 Item card
  Widget _buildArtifactItemCard(String artifact, String itemName) {
    String key = "$artifact-$itemName";

    return GestureDetector(
      onTap: () => _showRemarksBottomSheet(artifact, itemName),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.grey[100],
        child: ListTile(
          leading: Checkbox(
            value: checked[key],
            onChanged: (val) {
              setState(() {
                checked[key] = val!;
              });
            },
            fillColor: WidgetStateProperty.resolveWith<Color>((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.green; // ✅ Checked color
              }
              return Colors.grey; // ⭕ Unchecked color
            }),
            checkColor: Colors.white, // Tick mark color
          ),

          title: Text(
            itemName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            checked[key]! ? "Good" : "Not Good",
            style: TextStyle(color: checked[key]! ? Colors.green : Colors.red),
          ),
          trailing: TextButton(
            onPressed: () => _openViewPage(artifact, itemName),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text("View"),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    DateTime now = DateTime.now();
    int currentDay = now.day;
    int weekday = now.weekday;

    List<String> days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    DateTime monday = now.subtract(Duration(days: weekday - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "today",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  // ✅ Good count
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 4),
                        Text("$goodCount"),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // ❌ Not Good count
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cancel, size: 16, color: Colors.red),
                        const SizedBox(width: 4),
                        Text("$notGoodCount"),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Time pill (unchanged)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.access_time, size: 16),
                        SizedBox(width: 4),
                        Text("1.5 of 7.5 hrs"),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Days row
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            itemBuilder: (context, index) {
              DateTime date = monday.add(Duration(days: index));
              bool isToday = date.day == currentDay;

              return Container(
                width: 60,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      days[index],
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isToday ? Colors.black : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${date.day}",
                        style: TextStyle(
                          color: isToday ? Colors.white : Colors.black,
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Artifacts - ${widget.category}"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          // Main content (list)
          ListView(
            children: [
              _buildDateHeader(),
              const SizedBox(height: 8),
              ...artifactSections.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: entry.value
                            .map(
                              (item) => _buildArtifactItemCard(entry.key, item),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),

          // ✅ Floating Bottom Navigation
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black, // semi-transparent
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.save_alt_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 🔹 Updated Receipt-style View Page
class ReceiptViewPage extends StatelessWidget {
  final String artifactName;
  final String itemName;

  const ReceiptViewPage({
    super.key,
    required this.artifactName,
    required this.itemName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "Artifact Details",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row with image + details
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: const DecorationImage(
                        image: AssetImage("assets/images/Manunggul_Jar.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artifactName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Item: $itemName",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Info section
              const Text("Date Found: 22 Sept 2025"),
              const Text("Where: Cave of Wonders"),
              const Text("Address: Ancient Valley, Sector 9"),
              const SizedBox(height: 10),
              const Text("Preservation: Gallery 1, Repository Room 3"),
              const Text("Date Stored: 01 Oct 2025"),

              const Divider(height: 30, thickness: 1),

              // QR code
              Center(
                child: QrImageView(
                  data: "artifact-$artifactName-$itemName",
                  size: 150,
                ),
              ),
              const SizedBox(height: 12),

              Center(
                child: Text(
                  "ITEMS ID: 00017829651792",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              const Center(
                child: Text(
                  "Download QR Code",
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
