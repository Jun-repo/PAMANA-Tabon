import 'package:flutter/material.dart';

class FilePage extends StatefulWidget {
  const FilePage({super.key});

  @override
  State<FilePage> createState() => _FilePageState();
}

class _FilePageState extends State<FilePage> {
  // Lists
  final List<String> galleryList = [
    "NATIONAL ETHNOGRAPHIC",
    "ARCHAELOGICAL COLLECTION",
    "BOTANICAL COLLECTION",
    "ZOOLOGICAL COLLECTION",
    "GEOLOGICAL COLLECTION",
    "EXHIBTION SYSTEMS",
    "EXHIBTION COLLATERALS",
    "EQUIPMENT UNITS AND FIXTURES",
  ];

  final List<String> repositoryList = [
    "REPOSITORY MONITORING CHECKLIST",
    "ARCHEOLOGICAL SPECIMEN INVENTORY RECORD",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Files", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Box with send icon
            TextField(
              decoration: InputDecoration(
                hintText: "Search files...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 110, 7, 7),
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 110, 7, 7),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 110, 7, 7),
                    width: 2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: ListView(
                children: [
                  // Gallery Section (horizontal)
                  _buildHorizontalSection("Gallery", galleryList),
                  const SizedBox(height: 16),
                  // Repository Section (horizontal)
                  _buildHorizontalSection("Repository", repositoryList),
                  const SizedBox(height: 24),
                  // Recent Activity Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Activity Log",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.more_vert),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildActivityTile(
                    "Downloaded file 'Report1.pdf'",
                    "2 hrs ago",
                  ),
                  _buildActivityTile(
                    "Downloaded file 'Report2.pdf'",
                    "5 hrs ago",
                  ),
                  _buildActivityTile("Deleted 'Old_Data.xlsx'", "1 day ago"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title with arrow button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              onPressed: () {
                // Navigate to full grid page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        FullCategoryPage(title: title, items: items),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTile(String activity, String time) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundColor: Color.fromARGB(255, 110, 7, 7),
        child: Icon(Icons.insert_drive_file, color: Colors.white),
      ),
      title: Text(activity),
      subtitle: Text(time),
    );
  }
}

// New Page to show full list in Grid
class FullCategoryPage extends StatelessWidget {
  final String title;
  final List<String> items;

  const FullCategoryPage({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: const Color.fromARGB(255, 110, 7, 7),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 columns
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3 / 2,
          ),
          itemBuilder: (context, index) {
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    items[index],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
